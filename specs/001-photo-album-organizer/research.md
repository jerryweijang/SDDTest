# Research: Photo Album Organizer

**Feature**: Photo Album Organizer
**Date**: 2025-10-20
**Status**: Complete

## Overview

This document captures research findings and technical decisions for implementing a local-first photo album organizer using Vite, vanilla JavaScript, and SQLite.

## Technical Decisions

### 1. Build Tool: Vite

**Decision**: Use Vite 5.x as the build tool and development server

**Rationale**:
- Lightning-fast HMR (Hot Module Replacement) for development productivity
- Native ES module support without bundling in dev mode
- Optimized production builds with Rollup
- Zero-config for vanilla JS projects
- Built-in support for modern JavaScript features
- Minimal dependencies align with "minimal libraries" requirement

**Alternatives Considered**:
- **Webpack**: Too complex for simple vanilla JS project, heavy configuration overhead
- **Parcel**: Good zero-config option but less mature ecosystem and slower build times
- **No bundler**: Would lose dev server, HMR, and production optimization benefits

**Implementation Notes**:
- Use Vite's library mode for clean ES module outputs
- Configure for multiple entry points if needed (main app + workers)
- Leverage Vite's asset handling for images and CSS

### 2. Local Database: better-sqlite3

**Decision**: Use better-sqlite3 for SQLite database operations

**Rationale**:
- Synchronous API simplifies code (no async/await complexity for DB operations)
- Fastest SQLite binding for Node.js (3-10x faster than alternatives)
- Works in Electron or similar desktop app contexts
- Type-safe prepared statements prevent SQL injection
- Transaction support for data consistency
- Well-maintained with active community

**Alternatives Considered**:
- **sql.js (WASM SQLite)**: Browser-compatible but slower, in-memory by default, larger bundle
- **IndexedDB**: Browser-native but complex API, not SQL-based, harder to query
- **LocalStorage**: Too limited (5-10MB), no structured queries, synchronous but basic

**Implementation Notes**:
- Store database file in user's app data directory
- Use WAL (Write-Ahead Logging) mode for better concurrency
- Create indexes on foreign keys and frequently queried columns
- Implement migrations system for schema evolution

### 3. Photo Storage Strategy: File System Access API

**Decision**: Use File System Access API to reference photos without copying

**Rationale**:
- Photos stay in original location (no duplication)
- User maintains control over their files
- Minimal storage overhead (only metadata in DB)
- Permission-based access model
- Modern browser support (Chrome 86+, Edge 86+, Safari 15.2+)

**Alternatives Considered**:
- **File input with blob URLs**: Creates temporary URLs, files lost on page reload
- **Copy to app storage**: Duplicates photos, wastes disk space, user confusion
- **IndexedDB for photos**: Browser storage limits (50MB-1GB), not designed for large files

**Implementation Notes**:
- Request directory handle on first use, persist permission
- Store file paths/handles in database for quick access
- Implement fallback for browsers without FS Access API (file input + session storage)
- Cache file handles to avoid repeated permission prompts

### 4. Drag and Drop Library: Native HTML5 Drag and Drop API

**Decision**: Implement drag-and-drop using native HTML5 Drag and Drop API

**Rationale**:
- Zero dependencies (aligns with minimal libraries requirement)
- Full browser support for desktop drag-drop
- Touch events can be added separately for mobile
- Complete control over visual feedback and behavior
- Performance: No library overhead

**Alternatives Considered**:
- **Sortable.js**: Popular library but adds 50KB dependency
- **react-beautiful-dnd**: Requires React framework
- **Native + Pointer Events**: More complex, unnecessary for desktop-first app

**Implementation Notes**:
- Use `draggable` attribute on album elements
- Implement dragstart, dragover, drop event handlers
- Custom drag image for better UX
- Debounce position calculations for performance
- Store new order immediately in database

### 5. Testing Framework: Vitest + Playwright

**Decision**: Use Vitest for unit tests, Playwright for integration/E2E tests

**Rationale**:
- **Vitest**: Vite-native testing (same config), fast, Jest-compatible API, ESM support
- **Playwright**: Cross-browser testing, reliable for drag-drop interactions, screenshot capabilities
- Both have excellent developer experience and active maintenance

**Alternatives Considered**:
- **Jest**: Slower, requires additional configuration for ESM, older architecture
- **Cypress**: Good but slower than Playwright, harder to debug
- **Testing Library**: Good for unit tests but doesn't replace Playwright for E2E

**Implementation Notes**:
- Vitest for all business logic (db/, services/, utils/)
- Playwright for UI interactions, especially drag-drop
- Use test fixtures for sample photos and database states
- Mock File System API in unit tests

### 6. Image Loading Strategy: All-at-once with Optimization

**Decision**: Load all images when album opens (per user choice), with optimization techniques

**Rationale**:
- User selected Option A (load all photos at once)
- Provides instant scrolling experience
- Modern browsers handle image loading efficiently
- Acceptable for albums up to 200 photos (per success criteria SC-004)

**Optimization Techniques**:
- Generate and cache thumbnails (smaller file size)
- Use `loading="lazy"` attribute as progressive enhancement
- Implement virtual DOM for very large albums (>500 photos)
- Compress thumbnails to WebP format
- Use CSS `content-visibility: auto` for off-screen images

**Alternatives Considered**:
- **Lazy loading**: Better for 1000+ photos but adds complexity, user chose against this
- **Pagination**: Breaks tile layout flow, requires additional UI elements

**Implementation Notes**:
- Create thumbnail generation service (resize to 300x300px)
- Store thumbnail paths in database
- Load thumbnails first, full image on click
- Monitor memory usage and warn user if approaching limits

### 7. Responsive Design: CSS Grid + Media Queries

**Decision**: Use CSS Grid for tile layouts with responsive breakpoints

**Rationale**:
- Native browser support (no framework needed)
- Perfect for tile/grid layouts
- Auto-fit/auto-fill for responsive columns
- Better performance than JavaScript-based masonry
- Accessibility: maintains document order

**Breakpoints**:
- Mobile (<640px): 2 columns
- Tablet (640-1024px): 3-4 columns
- Desktop (>1024px): 5-6 columns
- Large Desktop (>1920px): 8+ columns

**Implementation Notes**:
```css
.photo-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 1rem;
}
```

### 8. Accessibility Implementation

**Decision**: Implement comprehensive keyboard navigation and ARIA attributes

**Key Requirements**:
- Tab navigation through albums and photos
- Enter/Space to open albums
- Arrow keys for grid navigation
- Escape to close modals
- Screen reader announcements for drag-drop
- Focus indicators with high contrast
- Skip links for main content

**ARIA Patterns**:
- `role="grid"` for photo tile layout
- `role="gridcell"` for individual photos
- `aria-label` for album cards and actions
- `aria-live` regions for dynamic updates
- `aria-describedby` for drag-drop instructions

**Implementation Notes**:
- Test with NVDA/JAWS screen readers
- Verify WCAG 2.1 AA color contrast (4.5:1 for text)
- Ensure focus never trapped in modals
- Provide keyboard alternatives for all drag-drop actions

## Performance Benchmarks

### Target Metrics (from Success Criteria)

- **SC-003**: Drag-and-drop feedback <100ms
- **SC-004**: Smooth scrolling with 200 photos loaded
- **SC-007**: Photo upload and display <5s for 10MB images

### Optimization Strategies

1. **Database Queries**:
   - Index on `album_id`, `created_at`, `custom_order`
   - Use prepared statements
   - Batch inserts for multiple photos

2. **Image Rendering**:
   - Thumbnail generation (300x300px, WebP format)
   - Canvas-based image processing
   - CSS `transform` for smooth animations
   - `will-change` property for drag elements

3. **Memory Management**:
   - Unload images from hidden albums
   - WeakMap for caching DOM references
   - Release object URLs when not needed
   - Monitor heap size in development

## Browser Compatibility

### Minimum Requirements

- Chrome 90+ (April 2021)
- Firefox 88+ (April 2021)
- Safari 14+ (September 2020)
- Edge 90+ (April 2021)

### Feature Detection

- File System Access API (graceful degradation to file input)
- IndexedDB (required - show error if not available)
- CSS Grid (required - polyfill not practical)
- Drag and Drop API (required for core functionality)

## Security Considerations

### File Access

- User explicitly grants permission via File System Access API
- No automatic file system access
- Store minimal metadata (path, size, type - no file content)
- Clear permission requirements in UI

### Data Privacy

- All data stored locally (no cloud sync)
- No analytics or tracking
- No external network requests (except for dependencies during build)
- Database file is not encrypted (user can enable OS-level encryption)

### Input Validation

- Validate file types (JPEG, PNG, GIF, WebP)
- Check file size limits (warn if >20MB for performance)
- Sanitize album names (prevent SQL injection via parameterized queries)
- Validate drag-drop target indices

## Development Workflow

### Setup Steps

1. Initialize npm project
2. Install dependencies: `vite`, `better-sqlite3`, `vitest`, `playwright`, `eslint`
3. Configure Vite for vanilla JS
4. Set up ESLint with recommended rules
5. Initialize SQLite database with schema
6. Create development fixtures (sample photos)

### Development Commands

```bash
npm run dev          # Start Vite dev server
npm run build        # Production build
npm run preview      # Preview production build
npm run test         # Run Vitest unit tests
npm run test:e2e     # Run Playwright E2E tests
npm run lint         # Run ESLint
```

### Database Migrations

- Store migration scripts in `src/db/migrations/`
- Track applied migrations in `migrations` table
- Run migrations on app startup
- Support both up and down migrations

## Risks and Mitigations

### Risk 1: Browser Compatibility for File System Access API

**Impact**: High - Core functionality depends on it
**Probability**: Medium - Safari support is newer

**Mitigation**:
- Implement fallback using File Input API + session storage
- Show browser compatibility warning on unsupported browsers
- Provide clear upgrade path messaging

### Risk 2: Performance with Large Albums (1000+ photos)

**Impact**: Medium - User experience degrades
**Probability**: Low - Most users have <200 photos per album

**Mitigation**:
- Implement virtual scrolling if >500 photos detected
- Warn users when approaching performance limits
- Suggest splitting large albums

### Risk 3: Memory Consumption

**Impact**: Medium - Browser tab crashes
**Probability**: Low - Modern browsers handle 100-200 images well

**Mitigation**:
- Monitor memory usage during development
- Implement image unloading for inactive albums
- Use efficient thumbnail sizes (300x300px max)
- Provide user feedback on memory usage

## Next Steps

1. **Phase 1**: Create data model (data-model.md)
2. **Phase 1**: Define database schema (contracts/database-schema.sql)
3. **Phase 1**: Write quickstart guide (quickstart.md)
4. **Phase 2**: Generate task list (tasks.md via `/speckit.tasks`)
5. **Phase 3**: Begin implementation following TDD principles

## References

- [Vite Documentation](https://vitejs.dev/)
- [better-sqlite3 Documentation](https://github.com/WiseLibs/better-sqlite3)
- [File System Access API](https://developer.mozilla.org/en-US/docs/Web/API/File_System_Access_API)
- [HTML5 Drag and Drop API](https://developer.mozilla.org/en-US/docs/Web/API/HTML_Drag_and_Drop_API)
- [WCAG 2.1 Guidelines](https://www.w3.org/WAI/WCAG21/quickref/)
- [CSS Grid Layout](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_Grid_Layout)
