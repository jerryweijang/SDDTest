-- Database Schema for Photo Album Organizer
-- SQLite Version: 3.35+
-- Created: 2025-10-20

-- Enable foreign key constraints
PRAGMA foreign_keys = ON;

-- Performance optimizations
PRAGMA journal_mode = WAL;          -- Write-Ahead Logging for better concurrency
PRAGMA synchronous = NORMAL;        -- Balance between safety and speed
PRAGMA temp_store = MEMORY;         -- Use memory for temp tables
PRAGMA cache_size = -64000;         -- 64MB cache

-- ============================================================================
-- TABLES
-- ============================================================================

-- Album: Photo collections organized by user
CREATE TABLE IF NOT EXISTS Album (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0 AND length(trim(name)) <= 100),
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    custom_order INTEGER UNIQUE,  -- NULL for date-sorted, unique integer for custom order
    cover_photo_id INTEGER,
    
    FOREIGN KEY (cover_photo_id) REFERENCES Photo(id) ON DELETE SET NULL
);

-- Photo: Metadata about photo files (files stay on file system)
CREATE TABLE IF NOT EXISTS Photo (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    file_path TEXT NOT NULL UNIQUE,  -- Absolute path or file handle reference
    file_name TEXT NOT NULL,
    file_size INTEGER NOT NULL CHECK(file_size > 0),
    file_type TEXT NOT NULL CHECK(file_type IN ('image/jpeg', 'image/png', 'image/gif', 'image/webp')),
    width INTEGER CHECK(width IS NULL OR width > 0),
    height INTEGER CHECK(height IS NULL OR height > 0),
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    thumbnail_path TEXT  -- Path to generated thumbnail (300x300px)
);

-- AlbumPhoto: Junction table linking photos to albums
CREATE TABLE IF NOT EXISTS AlbumPhoto (
    album_id INTEGER NOT NULL,
    photo_id INTEGER NOT NULL,
    position INTEGER NOT NULL CHECK(position >= 0),  -- 0-indexed display order
    added_at TEXT NOT NULL DEFAULT (datetime('now')),
    
    PRIMARY KEY (album_id, photo_id),
    FOREIGN KEY (album_id) REFERENCES Album(id) ON DELETE CASCADE,
    FOREIGN KEY (photo_id) REFERENCES Photo(id) ON DELETE CASCADE,
    
    -- Ensure position is unique within each album
    UNIQUE(album_id, position)
);

-- Migrations: Track applied database migrations
CREATE TABLE IF NOT EXISTS Migration (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    version TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL,
    applied_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- ============================================================================
-- INDEXES
-- ============================================================================

-- Album indexes
CREATE INDEX IF NOT EXISTS idx_album_custom_order 
    ON Album(custom_order) 
    WHERE custom_order IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_album_created_at 
    ON Album(created_at DESC);

-- Photo indexes
CREATE INDEX IF NOT EXISTS idx_photo_file_path 
    ON Photo(file_path);

CREATE INDEX IF NOT EXISTS idx_photo_created_at 
    ON Photo(created_at DESC);

-- AlbumPhoto indexes
CREATE INDEX IF NOT EXISTS idx_album_photo_album 
    ON AlbumPhoto(album_id, position);

CREATE INDEX IF NOT EXISTS idx_album_photo_photo 
    ON AlbumPhoto(photo_id);

CREATE INDEX IF NOT EXISTS idx_album_photo_added 
    ON AlbumPhoto(added_at DESC);

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Trigger: Validate cover_photo_id belongs to the album
CREATE TRIGGER IF NOT EXISTS validate_cover_photo
BEFORE UPDATE OF cover_photo_id ON Album
WHEN NEW.cover_photo_id IS NOT NULL
BEGIN
    SELECT RAISE(ABORT, 'Cover photo must belong to the album')
    WHERE NOT EXISTS (
        SELECT 1 FROM AlbumPhoto 
        WHERE album_id = NEW.id AND photo_id = NEW.cover_photo_id
    );
END;

-- Trigger: Auto-reorder positions when photo removed from album
CREATE TRIGGER IF NOT EXISTS reorder_after_delete
AFTER DELETE ON AlbumPhoto
BEGIN
    UPDATE AlbumPhoto
    SET position = position - 1
    WHERE album_id = OLD.album_id 
      AND position > OLD.position;
END;

-- Trigger: Clean up orphaned photos (not in any album)
CREATE TRIGGER IF NOT EXISTS cleanup_orphaned_photos
AFTER DELETE ON AlbumPhoto
BEGIN
    DELETE FROM Photo
    WHERE id = OLD.photo_id
      AND NOT EXISTS (
          SELECT 1 FROM AlbumPhoto WHERE photo_id = OLD.photo_id
      );
END;

-- ============================================================================
-- VIEWS
-- ============================================================================

-- View: Albums with photo count and cover photo info
CREATE VIEW IF NOT EXISTS AlbumSummary AS
SELECT 
    a.id,
    a.name,
    a.created_at,
    a.custom_order,
    COUNT(ap.photo_id) as photo_count,
    COALESCE(a.cover_photo_id, (
        SELECT photo_id FROM AlbumPhoto 
        WHERE album_id = a.id 
        ORDER BY position ASC 
        LIMIT 1
    )) as effective_cover_photo_id,
    p.file_path as cover_file_path,
    p.thumbnail_path as cover_thumbnail_path
FROM Album a
LEFT JOIN AlbumPhoto ap ON a.id = ap.album_id
LEFT JOIN Photo p ON COALESCE(a.cover_photo_id, (
    SELECT photo_id FROM AlbumPhoto 
    WHERE album_id = a.id 
    ORDER BY position ASC 
    LIMIT 1
)) = p.id
GROUP BY a.id
ORDER BY 
    CASE WHEN a.custom_order IS NOT NULL THEN 0 ELSE 1 END,
    a.custom_order ASC NULLS LAST,
    a.created_at DESC;

-- View: Photos with album information
CREATE VIEW IF NOT EXISTS PhotoDetail AS
SELECT 
    p.*,
    GROUP_CONCAT(a.name, ', ') as album_names,
    COUNT(DISTINCT ap.album_id) as album_count
FROM Photo p
LEFT JOIN AlbumPhoto ap ON p.id = ap.photo_id
LEFT JOIN Album a ON ap.album_id = a.id
GROUP BY p.id;

-- ============================================================================
-- INITIAL DATA
-- ============================================================================

-- Record initial schema as migration
INSERT OR IGNORE INTO Migration (version, description) 
VALUES ('001', 'Initial schema: Album, Photo, AlbumPhoto tables');

-- ============================================================================
-- COMMON QUERIES (as comments for reference)
-- ============================================================================

/*
-- Get all albums sorted (custom order first, then by date)
SELECT * FROM AlbumSummary;

-- Get photos in a specific album (ordered by position)
SELECT p.*, ap.position, ap.added_at
FROM Photo p
JOIN AlbumPhoto ap ON p.id = ap.photo_id
WHERE ap.album_id = ?
ORDER BY ap.position ASC;

-- Add photo to album
BEGIN TRANSACTION;
-- 1. Insert photo if new
INSERT OR IGNORE INTO Photo (file_path, file_name, file_size, file_type)
VALUES (?, ?, ?, ?);
-- 2. Get photo id
SELECT id FROM Photo WHERE file_path = ?;
-- 3. Get next position
SELECT COALESCE(MAX(position) + 1, 0) FROM AlbumPhoto WHERE album_id = ?;
-- 4. Link to album
INSERT INTO AlbumPhoto (album_id, photo_id, position)
VALUES (?, ?, ?);
COMMIT;

-- Reorder albums (set custom order)
BEGIN TRANSACTION;
UPDATE Album SET custom_order = NULL;  -- Clear all
UPDATE Album SET custom_order = 0 WHERE id = ?;  -- First album
UPDATE Album SET custom_order = 1 WHERE id = ?;  -- Second album
-- ... repeat for each album
COMMIT;

-- Remove photo from album (triggers auto-reorder)
DELETE FROM AlbumPhoto 
WHERE album_id = ? AND photo_id = ?;

-- Delete album (cascades to AlbumPhoto, may trigger photo cleanup)
DELETE FROM Album WHERE id = ?;

-- Find orphaned photos (for manual cleanup)
SELECT * FROM Photo
WHERE id NOT IN (SELECT DISTINCT photo_id FROM AlbumPhoto);

-- Get album statistics
SELECT 
    COUNT(*) as total_albums,
    SUM(photo_count) as total_photos,
    AVG(photo_count) as avg_photos_per_album,
    MAX(photo_count) as max_photos_in_album
FROM AlbumSummary;
*/
