# Quickstart Guide: Photo Album Organizer

**Feature**: Photo Album Organizer  
**Last Updated**: 2025-10-20  
**Estimated Setup Time**: 10-15 minutes

## Prerequisites

Before you begin, ensure you have:

- **Node.js**: Version 18.0 or higher ([Download](https://nodejs.org/))
- **npm**: Version 9.0 or higher (comes with Node.js)
- **Modern Browser**: Chrome 90+, Firefox 88+, Safari 14+, or Edge 90+
- **Operating System**: Windows 10+, macOS 10.15+, or Linux
- **Disk Space**: ~100MB for dependencies + space for your photos

### Check Your Setup

```bash
node --version   # Should show v18.0.0 or higher
npm --version    # Should show 9.0.0 or higher
```

## Installation

### 1. Clone or Navigate to Project

```powershell
# If starting fresh
git clone <repository-url>
cd photo-album-organizer

# Or navigate to existing project
cd path\to\photo-album-organizer
```

### 2. Install Dependencies

```powershell
npm install
```

**What gets installed**:
- `vite` - Build tool and dev server
- `better-sqlite3` - SQLite database driver
- `vitest` - Unit testing framework
- `@playwright/test` - E2E testing framework
- `eslint` - Code linting

**Expected output**: ~50-80 packages installed in ~30-60 seconds

### 3. Initialize Database

```powershell
npm run db:init
```

This creates the SQLite database file with the schema defined in `contracts/database-schema.sql`.

**Database location**: `./data/photos.db`

## Development

### Start Development Server

```powershell
npm run dev
```

**What happens**:
- Vite dev server starts on `http://localhost:5173`
- Hot Module Replacement (HMR) enabled
- Browser should automatically open

**Expected output**:
```
VITE v5.x.x ready in 234 ms

➜  Local:   http://localhost:5173/
➜  Network: use --host to expose
➜  press h + enter to show help
```

### Project Structure Overview

```
photo-album-organizer/
├── src/
│   ├── main.js              ← Application entry point
│   ├── db/                  ← Database operations
│   ├── services/            ← Business logic
│   ├── ui/                  ← UI components
│   ├── utils/               ← Helper functions
│   └── styles/              ← CSS files
├── tests/                   ← Test files
├── public/                  ← Static assets
└── data/                    ← SQLite database (created on init)
```

## Usage

### First Launch

1. **Open the application**: Navigate to `http://localhost:5173` in your browser
2. **Grant file permissions**: Click "Select Photo Folder" to grant access to your photos
3. **Create your first album**: Click "+ New Album" button
4. **Add photos**: Drag photos from your computer or click "Add Photos"

### Basic Operations

#### Create an Album

1. Click "+ New Album" button on main page
2. Enter album name (e.g., "Summer Vacation 2024")
3. Click "Create"
4. Album appears with current date

#### Add Photos to Album

1. Open an album by clicking on it
2. Click "Add Photos" button
3. Select photos from file picker dialog
4. Photos appear in tile grid layout

#### Reorder Albums

1. On main page, hover over an album card
2. Click and hold the drag handle (⋮⋮ icon)
3. Drag to new position
4. Release to drop
5. New order is automatically saved

#### View Photo Details

1. Open an album
2. Click on any photo in the tile grid
3. Photo opens in full-size modal view
4. Use arrow keys or buttons to navigate between photos
5. Press Escape or click X to close

#### Remove Photo from Album

1. Open the album
2. Click on photo to select (checkbox appears)
3. Click "Remove from Album" button
4. Confirm in dialog
5. Photo removed from album (but not deleted from computer)

#### Delete Album

1. On main page, click "⋯" menu on album card
2. Select "Delete Album"
3. Choose what to do with photos:
   - Keep photos in system (available for other albums)
   - Remove photos from system entirely
4. Confirm deletion

### Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Tab` | Navigate between albums/photos |
| `Enter` | Open selected album/photo |
| `Escape` | Close modal/dialog |
| `Arrow Keys` | Navigate in photo grid |
| `Space` | Select/deselect photo |
| `Ctrl/Cmd + A` | Select all photos in album |
| `Delete` | Remove selected photos from album |

## Testing

### Run Unit Tests

```powershell
npm run test
```

Tests business logic, database operations, and utilities.

**Expected**: All tests pass, coverage report generated

### Run Integration Tests

```powershell
npm run test:integration
```

Tests UI interactions, drag-and-drop, photo loading.

### Run E2E Tests

```powershell
npm run test:e2e
```

Tests complete user journeys across the application.

**Note**: Playwright installs browsers on first run (~300MB download)

### Run All Tests

```powershell
npm run test:all
```

### Watch Mode (for development)

```powershell
npm run test:watch
```

Tests automatically rerun when files change.

## Building for Production

### Create Production Build

```powershell
npm run build
```

**Output location**: `./dist/` folder

**What gets optimized**:
- JavaScript minified and bundled
- CSS minified
- Assets optimized
- Source maps generated

### Preview Production Build

```powershell
npm run preview
```

Serves the production build locally at `http://localhost:4173`

## Linting and Code Quality

### Run Linter

```powershell
npm run lint
```

Checks code style and potential errors.

### Auto-fix Linting Issues

```powershell
npm run lint:fix
```

Automatically fixes fixable linting issues.

## Database Management

### Reset Database

```powershell
npm run db:reset
```

**Warning**: Deletes all albums and photo metadata (photos on disk are not affected)

### Backup Database

```powershell
npm run db:backup
```

Creates backup in `./data/backups/photos-{timestamp}.db`

### View Database (Optional)

Install a SQLite viewer:
- [DB Browser for SQLite](https://sqlitebrowser.org/) (recommended)
- [SQLite Viewer VS Code Extension](https://marketplace.visualstudio.com/items?itemName=alexcvzz.vscode-sqlite)

Open `./data/photos.db` to inspect tables and data.

## Troubleshooting

### Port Already in Use

**Error**: `Port 5173 is already in use`

**Solution**: Kill the process or use a different port:
```powershell
npm run dev -- --port 3000
```

### Database Locked

**Error**: `database is locked`

**Solution**: 
1. Close all application instances
2. Delete `./data/photos.db-wal` and `./data/photos.db-shm` files
3. Restart application

### Photos Not Loading

**Symptoms**: Photos show as broken images

**Causes & Solutions**:
1. **Files moved**: Photos must stay in original location
   - Solution: Re-add photos or update file paths
2. **Permission denied**: Browser lost file access permission
   - Solution: Click "Select Photo Folder" again
3. **Unsupported format**: File type not supported
   - Solution: Convert to JPEG, PNG, GIF, or WebP

### Slow Performance with Large Albums

**Symptoms**: Lag when scrolling through albums with 200+ photos

**Solutions**:
1. Split large albums into smaller ones
2. Clear browser cache: `Ctrl+Shift+Delete`
3. Restart browser to free memory
4. Check browser console for warnings

### Build Fails

**Error**: `Build failed with X errors`

**Solutions**:
1. Clear node modules and reinstall:
   ```powershell
   Remove-Item -Recurse -Force node_modules
   Remove-Item package-lock.json
   npm install
   ```
2. Check Node.js version: Must be 18.0+
3. Check for syntax errors: `npm run lint`

## Browser Compatibility

### Fully Supported

- Chrome 90+ ✅
- Edge 90+ ✅
- Firefox 88+ ✅ (limited drag-drop on some versions)
- Safari 14+ ⚠️ (File System API requires user approval each session)

### Feature Detection

The app detects browser capabilities and shows warnings for:
- Missing File System Access API support
- IndexedDB not available
- CSS Grid not supported

### Fallback Behaviors

- **No File System API**: Uses file input + session storage (photos lost on page refresh)
- **Touch devices**: Drag-and-drop uses touch events instead of mouse events

## Performance Benchmarks

Expected performance on modern hardware:

| Operation | Target | Acceptable |
|-----------|--------|------------|
| Create album | <100ms | <500ms |
| Add photo | <200ms | <1s |
| Open album (50 photos) | <500ms | <2s |
| Drag-and-drop feedback | <100ms | <200ms |
| Scroll 200 photos | 60fps | 30fps |
| Initial page load | <1.5s | <3s |

**If performance is worse**: Check browser console for memory warnings

## Data Locations

### Database

- **Location**: `./data/photos.db`
- **Backups**: `./data/backups/`
- **Size**: ~100 bytes per photo, ~200 bytes per album

### Thumbnails (Future)

- **Location**: `./data/thumbnails/`
- **Format**: WebP, 300x300px
- **Size**: ~10-30KB per thumbnail

### Logs (Development)

- **Location**: Browser console (F12 → Console tab)
- **Persistence**: Not saved (only in browser session)

## Next Steps

### After Setup

1. ✅ Create your first album
2. ✅ Add sample photos (use test fixtures in `tests/fixtures/`)
3. ✅ Test drag-and-drop reordering
4. ✅ Explore keyboard navigation
5. ✅ Check responsive layout (resize browser window)

### For Developers

1. Read [data-model.md](./data-model.md) to understand data structure
2. Read [research.md](./research.md) for technical decisions
3. Run tests: `npm run test:all`
4. Review constitution principles in `.specify/memory/constitution.md`
5. Follow TDD workflow: Tests first, then implementation

### Common Development Tasks

```powershell
# Start dev server with logging
npm run dev -- --debug

# Run specific test file
npm run test -- src/db/albums.test.js

# Build and analyze bundle size
npm run build -- --mode analyze

# Run linter on specific file
npx eslint src/main.js
```

## Getting Help

### Documentation

- [Plan](./plan.md) - Implementation plan and architecture
- [Data Model](./data-model.md) - Database schema and entities
- [Research](./research.md) - Technical decisions and rationale

### Logs

Check browser console (F12) for:
- Error messages
- Performance warnings
- Debug information

### Common Issues

See [Troubleshooting](#troubleshooting) section above.

## Summary

You should now have:
- ✅ Development environment running
- ✅ Database initialized
- ✅ Application accessible at `http://localhost:5173`
- ✅ Understanding of basic operations
- ✅ Tests passing

**Ready to start developing!** 🎉

Follow the [TDD workflow](../.specify/memory/constitution.md) and refer to the task list in `tasks.md` (generate with `/speckit.tasks` command).
