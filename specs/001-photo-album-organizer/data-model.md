# Data Model: Photo Album Organizer

**Feature**: Photo Album Organizer
**Date**: 2025-10-20
**Status**: Complete

## Overview

This document defines the data entities, relationships, and validation rules for the Photo Album Organizer application. The data model supports local-first storage using SQLite for metadata while photos remain in their original file system locations.

## Entity Relationship Diagram

```
┌─────────────────────┐
│      Album          │
├─────────────────────┤
│ id (PK)             │
│ name                │
│ created_at          │
│ custom_order        │
│ cover_photo_id (FK) │
└─────────────────────┘
         │ 1
         │
         │ has many
         │
         ▼ *
┌─────────────────────┐
│   AlbumPhoto        │     ┌─────────────────────┐
├─────────────────────┤     │      Photo          │
│ album_id (FK)       │────▶├─────────────────────┤
│ photo_id (FK)       │     │ id (PK)             │
│ position            │     │ file_path           │
│ added_at            │     │ file_name           │
└─────────────────────┘     │ file_size           │
                            │ file_type           │
                            │ width               │
                            │ height              │
                            │ created_at          │
                            │ thumbnail_path      │
                            └─────────────────────┘
```

## Entities

### Album

Represents a collection of photos organized by the user.

**Attributes**:

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | INTEGER | PRIMARY KEY, AUTOINCREMENT | Unique album identifier |
| `name` | TEXT | NOT NULL, LENGTH 1-100 | User-defined album name |
| `created_at` | TEXT | NOT NULL, ISO 8601 format | Album creation timestamp (YYYY-MM-DD HH:MM:SS) |
| `custom_order` | INTEGER | NULLABLE, UNIQUE | User-defined sort order (NULL = date-sorted) |
| `cover_photo_id` | INTEGER | NULLABLE, FOREIGN KEY → Photo.id | Reference to cover photo (NULL = use first photo) |

**Validation Rules**:
- `name`: Must be 1-100 characters, trimmed of whitespace
- `name`: Must be unique per user
- `created_at`: Automatically set on creation, immutable
- `custom_order`: When set, must be unique across all albums
- `cover_photo_id`: Must reference existing photo in the album

**Business Rules**:
- Default sort: by `created_at` DESC (newest first)
- Custom sort: by `custom_order` ASC when not NULL
- Cover photo defaults to first photo added if not explicitly set
- Empty albums display placeholder image

**State Transitions**:
```
[Created] ──(add photo)──▶ [Has Photos]
[Has Photos] ──(remove all)──▶ [Empty]
[Any State] ──(delete)──▶ [Deleted]
```

### Photo

Represents metadata about a photo file stored on the user's file system.

**Attributes**:

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | INTEGER | PRIMARY KEY, AUTOINCREMENT | Unique photo identifier |
| `file_path` | TEXT | NOT NULL, UNIQUE | Absolute path or file handle reference |
| `file_name` | TEXT | NOT NULL | Original filename with extension |
| `file_size` | INTEGER | NOT NULL | File size in bytes |
| `file_type` | TEXT | NOT NULL | MIME type (image/jpeg, image/png, etc.) |
| `width` | INTEGER | NULLABLE | Image width in pixels |
| `height` | INTEGER | NULLABLE | Image height in pixels |
| `created_at` | TEXT | NOT NULL, ISO 8601 format | Photo added to system timestamp |
| `thumbnail_path` | TEXT | NULLABLE | Path to generated thumbnail (300x300px) |

**Validation Rules**:
- `file_path`: Must be absolute path or valid file handle serialization
- `file_name`: Must include valid image extension (.jpg, .jpeg, .png, .gif, .webp)
- `file_size`: Must be > 0 bytes, warn if > 20MB
- `file_type`: Must be one of: image/jpeg, image/png, image/gif, image/webp
- `width`, `height`: Must be > 0 if provided
- `created_at`: Automatically set on first add

**Business Rules**:
- Photos can exist in multiple albums (many-to-many via AlbumPhoto)
- Photos are never deleted from file system (only metadata removed)
- Thumbnail generation happens asynchronously after photo add
- Missing files (moved/deleted) are marked as "unavailable" in UI

**Derived Properties** (computed, not stored):
- `aspect_ratio`: width / height
- `file_size_mb`: file_size / (1024 * 1024)
- `display_name`: file_name without extension

### AlbumPhoto (Junction Table)

Links photos to albums with album-specific metadata.

**Attributes**:

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `album_id` | INTEGER | PRIMARY KEY, FOREIGN KEY → Album.id | Reference to album |
| `photo_id` | INTEGER | PRIMARY KEY, FOREIGN KEY → Photo.id | Reference to photo |
| `position` | INTEGER | NOT NULL | Display order within album (0-indexed) |
| `added_at` | TEXT | NOT NULL, ISO 8601 format | When photo was added to this album |

**Composite Primary Key**: (`album_id`, `photo_id`)

**Validation Rules**:
- `position`: Must be >= 0 and < total photos in album
- `position`: Must be unique within an album
- `added_at`: Automatically set when photo added to album

**Business Rules**:
- When photo removed from album, delete this record (not the Photo record)
- When album deleted, delete all AlbumPhoto records for that album
- When photo deleted from system, cascade delete all AlbumPhoto records
- Positions automatically reordered when photo removed

**Cascade Behavior**:
- ON DELETE Album → CASCADE delete AlbumPhoto
- ON DELETE Photo → CASCADE delete AlbumPhoto

## Indexes

Performance-critical indexes for common queries:

```sql
-- Album queries
CREATE INDEX idx_album_custom_order ON Album(custom_order) WHERE custom_order IS NOT NULL;
CREATE INDEX idx_album_created_at ON Album(created_at DESC);

-- Photo queries
CREATE INDEX idx_photo_file_path ON Photo(file_path);
CREATE INDEX idx_photo_created_at ON Photo(created_at DESC);

-- AlbumPhoto queries
CREATE INDEX idx_album_photo_album ON AlbumPhoto(album_id, position);
CREATE INDEX idx_album_photo_photo ON AlbumPhoto(photo_id);
CREATE INDEX idx_album_photo_added ON AlbumPhoto(added_at DESC);
```

## Common Queries

### Get All Albums (Sorted)

```sql
-- Default sort (by date, newest first)
SELECT * FROM Album 
WHERE custom_order IS NULL 
ORDER BY created_at DESC;

-- Custom sort (user reordered)
SELECT * FROM Album 
WHERE custom_order IS NOT NULL 
ORDER BY custom_order ASC;

-- Combined (custom first, then by date)
SELECT * FROM Album 
ORDER BY 
  CASE WHEN custom_order IS NOT NULL THEN 0 ELSE 1 END,
  custom_order ASC NULLS LAST,
  created_at DESC;
```

### Get Album with Cover Photo

```sql
SELECT 
  a.*,
  p.file_path AS cover_path,
  p.thumbnail_path AS cover_thumbnail
FROM Album a
LEFT JOIN Photo p ON a.cover_photo_id = p.id
WHERE a.id = ?;
```

### Get Photos in Album (Ordered)

```sql
SELECT 
  p.*,
  ap.position,
  ap.added_at
FROM Photo p
JOIN AlbumPhoto ap ON p.id = ap.photo_id
WHERE ap.album_id = ?
ORDER BY ap.position ASC;
```

### Add Photo to Album

```sql
-- 1. Insert photo if new
INSERT OR IGNORE INTO Photo (file_path, file_name, file_size, file_type, created_at)
VALUES (?, ?, ?, ?, datetime('now'));

-- 2. Get next position
SELECT COALESCE(MAX(position) + 1, 0) as next_pos
FROM AlbumPhoto
WHERE album_id = ?;

-- 3. Link to album
INSERT INTO AlbumPhoto (album_id, photo_id, position, added_at)
VALUES (?, ?, ?, datetime('now'));
```

### Reorder Albums (Drag and Drop)

```sql
-- Clear all custom orders
UPDATE Album SET custom_order = NULL;

-- Set new custom orders
UPDATE Album SET custom_order = ? WHERE id = ?;
-- (repeat for each album in new order)
```

### Remove Photo from Album

```sql
-- 1. Delete junction record
DELETE FROM AlbumPhoto 
WHERE album_id = ? AND photo_id = ?;

-- 2. Reorder remaining photos
UPDATE AlbumPhoto 
SET position = position - 1 
WHERE album_id = ? AND position > ?;
```

### Delete Album

```sql
-- Check if photos should be deleted too
SELECT COUNT(DISTINCT photo_id) as photo_count
FROM AlbumPhoto
WHERE album_id = ?;

-- Delete album (cascades to AlbumPhoto)
DELETE FROM Album WHERE id = ?;

-- Optional: Clean up orphaned photos (not in any album)
DELETE FROM Photo 
WHERE id NOT IN (SELECT DISTINCT photo_id FROM AlbumPhoto);
```

## Data Validation

### Application-Level Validation

**Album Name**:
```javascript
function validateAlbumName(name) {
  const trimmed = name.trim();
  if (trimmed.length === 0) {
    return { valid: false, error: 'Album name cannot be empty' };
  }
  if (trimmed.length > 100) {
    return { valid: false, error: 'Album name must be 100 characters or less' };
  }
  // Check for duplicate names
  if (albumNameExists(trimmed)) {
    return { valid: false, error: 'An album with this name already exists' };
  }
  return { valid: true, value: trimmed };
}
```

**Photo File**:
```javascript
function validatePhotoFile(file) {
  const validTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
  const maxSize = 20 * 1024 * 1024; // 20MB warning threshold
  
  if (!validTypes.includes(file.type)) {
    return { 
      valid: false, 
      error: `Unsupported file type. Please use: ${validTypes.join(', ')}` 
    };
  }
  
  if (file.size > maxSize) {
    return { 
      valid: true, 
      warning: 'Large file (>20MB) may impact performance' 
    };
  }
  
  return { valid: true };
}
```

## Migration Strategy

### Initial Schema (Migration 001)

Creates all tables with proper constraints and indexes.

### Future Migrations

Potential future schema changes:

- **Tags/Categories**: Add `Tag` table and `AlbumTag` junction
- **Photo Metadata**: Add EXIF data (GPS, camera, exposure)
- **User Preferences**: Add `Settings` table for app configuration
- **Album Sharing**: Add sharing metadata (if cloud sync added later)
- **Edit History**: Add audit trail for album/photo changes

## Data Integrity

### Referential Integrity

- Foreign key constraints enforced at database level
- Cascade deletes prevent orphaned records
- Transactions ensure consistency across related operations

### Consistency Rules

1. **Album Cover Photo**: Must exist in the album's photos
2. **Position Sequence**: Positions are 0-indexed and contiguous (no gaps)
3. **Custom Order**: If set, must be unique across all albums
4. **File References**: Photo records reference files that should exist (graceful degradation if missing)

### Transaction Boundaries

Critical operations requiring transactions:

- **Create album with photos**: Insert album + photos + junction records
- **Delete album**: Remove album + junction records + orphaned photos
- **Reorder albums**: Update multiple custom_order values atomically
- **Move photo between albums**: Delete + insert junction records + reorder positions

## Performance Considerations

### Query Optimization

- Use prepared statements for all queries (prevents SQL injection + faster)
- Batch inserts for multiple photos
- Index on frequently filtered/sorted columns
- Use covering indexes where possible

### Memory Management

- Lazy load photo metadata (don't load all photos upfront)
- Cache album list in memory (invalidate on changes)
- Paginate large photo sets in UI (even if loaded all at once)

### Storage Estimates

- **Album record**: ~200 bytes
- **Photo record**: ~500 bytes
- **AlbumPhoto record**: ~100 bytes
- **50 albums, 10,000 photos, 20 photos/album avg**: ~6-7 MB database size

## Testing Data Fixtures

### Sample Data Sets

**Minimal** (for unit tests):
- 3 albums (empty, 1 photo, 5 photos)
- 10 photos (various sizes and types)

**Realistic** (for integration tests):
- 20 albums
- 200 photos distributed across albums
- Custom ordering on some albums

**Stress Test** (for performance tests):
- 50 albums
- 1000 photos
- Albums with 500+ photos
- Rapid drag-drop operations

## Appendix: SQLite Pragmas

Recommended SQLite settings for optimal performance:

```sql
PRAGMA journal_mode = WAL;          -- Write-Ahead Logging for better concurrency
PRAGMA synchronous = NORMAL;        -- Balance between safety and speed
PRAGMA foreign_keys = ON;           -- Enforce foreign key constraints
PRAGMA temp_store = MEMORY;         -- Use memory for temp tables
PRAGMA cache_size = -64000;         -- 64MB cache (negative = KB)
```
