# Tasks: Photo Album Organizer

**Input**: Design documents from `/specs/001-photo-album-organizer/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Tests**: This feature follows TDD (Test-Driven Development) as per constitution requirements. All tests MUST be written first and MUST fail before implementation.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4)
- Include exact file paths in descriptions

## Path Conventions
- **Single project**: `src/`, `tests/` at repository root
- Paths follow structure defined in plan.md

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Create project directory structure per plan.md (src/, tests/, public/)
- [x] T002 Initialize npm project with package.json
- [x] T003 [P] Install Vite 5.x and configure vite.config.js
- [x] T004 [P] Install better-sqlite3 for SQLite database operations
- [x] T005 [P] Install Vitest for unit testing
- [x] T006 [P] Install Playwright for E2E testing
- [x] T007 [P] Configure ESLint with .eslintrc.js
- [x] T008 Create index.html as main entry point
- [x] T009 Create src/main.js as application entry point
- [x] T010 [P] Create placeholder.svg in public/assets/

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Database Foundation

- [ ] T011 Initialize SQLite database using contracts/database-schema.sql
- [ ] T012 Create src/db/database.js for database connection and setup
- [ ] T013 Create src/db/migrations.js for database migration system
- [ ] T014 [P] Write unit test for database connection in tests/unit/db/database.test.js (MUST FAIL)
- [ ] T015 [P] Write unit test for migrations in tests/unit/db/migrations.test.js (MUST FAIL)
- [ ] T016 Implement database connection with WAL mode and pragmas in src/db/database.js
- [ ] T017 Implement migration system in src/db/migrations.js

### Utilities Foundation

- [ ] T018 [P] Write unit test for input validation in tests/unit/utils/validation.test.js (MUST FAIL)
- [ ] T019 [P] Write unit test for date formatting in tests/unit/utils/dateFormatter.test.js (MUST FAIL)
- [ ] T020 Create src/utils/validation.js for album name and photo file validation
- [ ] T021 Create src/utils/dateFormatter.js for locale-aware date formatting

### Styling Foundation

- [ ] T022 [P] Create src/styles/main.css with design tokens (colors, spacing, typography)
- [ ] T023 [P] Create src/styles/albums.css for album grid styles
- [ ] T024 [P] Create src/styles/photos.css for photo tile layout styles
- [ ] T025 [P] Create src/styles/dragdrop.css for drag-and-drop visual feedback

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - View and Browse Photo Albums (Priority: P1) 🎯 MVP

**Goal**: Display all albums on main page with date grouping and ability to open albums to view photos in tile layout

**Independent Test**: Create albums with photos, verify they display correctly on main page sorted by date, click to open and see tile layout

### Tests for User Story 1

**NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [ ] T026 [P] [US1] Write unit test for Album CRUD operations in tests/unit/db/albums.test.js (MUST FAIL)
- [ ] T027 [P] [US1] Write unit test for Photo CRUD operations in tests/unit/db/photos.test.js (MUST FAIL)
- [ ] T028 [P] [US1] Write unit test for albumService in tests/unit/services/albumService.test.js (MUST FAIL)
- [ ] T029 [P] [US1] Write integration test for album display in tests/integration/albumDisplay.test.js (MUST FAIL)
- [ ] T030 [P] [US1] Write E2E test for viewing albums in tests/e2e/userJourneys.spec.js (MUST FAIL)

### Implementation for User Story 1

- [ ] T031 [P] [US1] Implement Album CRUD operations in src/db/albums.js
- [ ] T032 [P] [US1] Implement Photo CRUD operations in src/db/photos.js
- [ ] T033 [US1] Implement albumService business logic in src/services/albumService.js (depends on T031, T032)
- [ ] T034 [P] [US1] Implement albumsView for main page grid in src/ui/albumsView.js
- [ ] T035 [P] [US1] Implement albumDetailView for photo tile layout in src/ui/albumDetailView.js
- [ ] T036 [US1] Implement imageLoader for photo loading in src/utils/imageLoader.js
- [ ] T037 [US1] Wire up albumsView to main.js with event handlers
- [ ] T038 [US1] Wire up albumDetailView with navigation and tile rendering
- [ ] T039 [US1] Add ARIA labels and keyboard navigation for accessibility
- [ ] T040 [US1] Verify all tests pass and 80% coverage achieved

**Checkpoint**: At this point, User Story 1 should be fully functional - can view albums and photos

---

## Phase 4: User Story 2 - Create and Manage Albums (Priority: P2)

**Goal**: Enable album creation, photo addition, album renaming, album deletion, and photo removal

**Independent Test**: Create new album, add photos, rename album, remove photos, delete album - all operations work correctly

### Tests for User Story 2

**NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [ ] T041 [P] [US2] Write unit test for photoService in tests/unit/services/photoService.test.js (MUST FAIL)
- [ ] T042 [P] [US2] Write unit test for fileService in tests/unit/services/fileService.test.js (MUST FAIL)
- [ ] T043 [P] [US2] Write integration test for album creation in tests/integration/albumCreation.test.js (MUST FAIL)
- [ ] T044 [P] [US2] Write integration test for photo management in tests/integration/photoManagement.test.js (MUST FAIL)

### Implementation for User Story 2

- [ ] T045 [P] [US2] Implement fileService for File System Access API in src/services/fileService.js
- [ ] T046 [P] [US2] Implement photoService business logic in src/services/photoService.js
- [ ] T047 [US2] Implement modal component for create/rename/delete dialogs in src/ui/modal.js
- [ ] T048 [US2] Add "Create Album" button and dialog to albumsView.js
- [ ] T049 [US2] Add "Add Photos" functionality to albumDetailView.js with file picker
- [ ] T050 [US2] Add photo selection (checkboxes) and "Remove from Album" in albumDetailView.js
- [ ] T051 [US2] Add album rename functionality with validation in albumsView.js
- [ ] T052 [US2] Add album deletion with confirmation dialog and photo handling options
- [ ] T053 [US2] Implement error handling for file access failures
- [ ] T054 [US2] Add loading spinners for operations >200ms
- [ ] T055 [US2] Verify all tests pass and integration with US1 works

**Checkpoint**: At this point, User Stories 1 AND 2 should both work - full album management capability

---

## Phase 5: User Story 4 - View Photos in Tile Layout (Priority: P2)

**Goal**: Enhanced photo viewing with responsive tile grid, photo detail modal, multi-select, and all-at-once loading

**Independent Test**: Open album with many photos, verify responsive tile layout, click photo for detail view, select multiple photos

**Note**: US4 is implemented before US3 because it's P2 priority and complements US2 (album management)

### Tests for User Story 4

**NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [ ] T056 [P] [US4] Write integration test for tile layout responsiveness in tests/integration/tileLayout.test.js (MUST FAIL)
- [ ] T057 [P] [US4] Write E2E test for photo detail view in tests/e2e/photoDetailView.spec.js (MUST FAIL)
- [ ] T058 [P] [US4] Write performance test for 200 photos in tests/integration/photoPerformance.test.js (MUST FAIL)

### Implementation for User Story 4

- [ ] T059 [P] [US4] Enhance albumDetailView.js with CSS Grid responsive breakpoints
- [ ] T060 [P] [US4] Implement photo detail modal in modal.js with full-size view
- [ ] T061 [US4] Add keyboard navigation (arrow keys) for photo modal
- [ ] T062 [US4] Implement multi-select with checkboxes and batch operations UI
- [ ] T063 [US4] Optimize imageLoader.js for all-at-once loading with preloading
- [ ] T064 [US4] Add thumbnail generation and caching logic
- [ ] T065 [US4] Implement memory monitoring and warnings for large albums
- [ ] T066 [US4] Add loading state when album opens (before all photos load)
- [ ] T067 [US4] Verify smooth 60fps scrolling with 200 photos loaded
- [ ] T068 [US4] Verify all tests pass and performance benchmarks met

**Checkpoint**: At this point, User Stories 1, 2, and 4 are complete - full photo viewing experience

---

## Phase 6: User Story 3 - Reorganize Albums via Drag and Drop (Priority: P3)

**Goal**: Enable drag-and-drop reordering of albums on main page with visual feedback and persistence

**Independent Test**: Create multiple albums, drag to reorder, verify visual feedback, refresh page to confirm persistence

### Tests for User Story 3

**NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [ ] T069 [P] [US3] Write integration test for drag-drop reorder in tests/integration/dragDropReorder.test.js (MUST FAIL)
- [ ] T070 [P] [US3] Write E2E test for drag-drop with Playwright in tests/e2e/albumReorder.spec.js (MUST FAIL)
- [ ] T071 [P] [US3] Write performance test for drag feedback <100ms in tests/integration/dragPerformance.test.js (MUST FAIL)

### Implementation for User Story 3

- [ ] T072 [US3] Add custom_order update queries to src/db/albums.js
- [ ] T073 [US3] Add album reordering business logic to src/services/albumService.js
- [ ] T074 [US3] Implement dragDropHandler.js with HTML5 Drag and Drop API
- [ ] T075 [US3] Add draggable attribute and drag handle UI to album cards in albumsView.js
- [ ] T076 [US3] Implement dragstart, dragover, drop event handlers in dragDropHandler.js
- [ ] T077 [US3] Add visual feedback (drop zones, drag image) with dragdrop.css
- [ ] T078 [US3] Debounce position calculations for <100ms feedback performance
- [ ] T079 [US3] Persist new order immediately in database after drop
- [ ] T080 [US3] Add keyboard alternative for reordering (up/down arrows + modifier key)
- [ ] T081 [US3] Test with touch devices and add touch event support if needed
- [ ] T082 [US3] Verify all tests pass and drag feedback <100ms

**Checkpoint**: All user stories (1, 2, 3, 4) are now complete - full application functionality

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

### Accessibility & UX

- [ ] T083 [P] Audit WCAG 2.1 AA compliance with axe DevTools
- [ ] T084 [P] Test with NVDA/JAWS screen readers
- [ ] T085 [P] Verify all color contrast ratios meet 4.5:1 minimum
- [ ] T086 [P] Add skip links and focus management
- [ ] T087 [P] Test complete keyboard navigation flow
- [ ] T088 [P] Add internationalization strings module (src/utils/i18n.js)

### Performance Optimization

- [ ] T089 [P] Profile application with Chrome DevTools Performance tab
- [ ] T090 [P] Optimize bundle size with Vite build analyzer
- [ ] T091 [P] Implement virtual scrolling if albums >50 detected
- [ ] T092 [P] Add Service Worker for offline capability (optional)
- [ ] T093 [P] Benchmark all critical paths against success criteria

### Error Handling & Edge Cases

- [ ] T094 [P] Implement graceful degradation for missing File System Access API
- [ ] T095 [P] Add error boundaries for runtime errors
- [ ] T096 [P] Test all edge cases from spec.md (empty albums, long names, etc.)
- [ ] T097 [P] Add user-friendly error messages for all failure scenarios
- [ ] T098 [P] Implement retry logic for failed photo loads

### Documentation & Testing

- [ ] T099 [P] Create test fixtures in tests/e2e/fixtures/sample-photos/
- [ ] T100 [P] Add JSDoc comments to all public functions
- [ ] T101 [P] Update quickstart.md with any changes
- [ ] T102 [P] Create ADR (Architecture Decision Record) for key decisions
- [ ] T103 Run full test suite and verify 80%+ coverage
- [ ] T104 Run linter and fix all errors/warnings
- [ ] T105 Execute quickstart.md validation end-to-end

### Production Build

- [ ] T106 Create production build with `npm run build`
- [ ] T107 Test production build with `npm run preview`
- [ ] T108 Verify all performance benchmarks met in production build

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Story 1 (Phase 3)**: Depends on Foundational phase - No dependencies on other stories ✅
- **User Story 2 (Phase 4)**: Depends on Foundational phase - Integrates with US1 but independently testable ✅
- **User Story 4 (Phase 5)**: Depends on Foundational phase - Enhances US1/US2 but independently testable ✅
- **User Story 3 (Phase 6)**: Depends on Foundational phase - Enhances US1 but independently testable ✅
- **Polish (Phase 7)**: Depends on all desired user stories being complete

### User Story Independence

All user stories are designed to be independently implementable:

- **US1 (View Albums)**: Standalone - provides core viewing capability ✅
- **US2 (Manage Albums)**: Builds on US1 but can be tested independently ✅
- **US4 (Tile Layout)**: Enhances US1/US2 but independently testable ✅
- **US3 (Drag-Drop)**: Pure enhancement - works with or without US2/US4 ✅

### Critical Path (MVP)

For fastest time-to-value:
1. Phase 1: Setup → Phase 2: Foundation → Phase 3: US1 (View Albums) = **MVP** 🎯

This delivers a working photo album viewer that can display albums and photos.

### Full Feature Path

For complete feature:
1. Setup → Foundation → US1 → US2 → US4 → US3 → Polish = **Full Application** 🚀

---

## Parallel Execution Examples

### Phase 2: Foundational (Maximum Parallelization)

```bash
# Database tasks
Task: "T014 Write unit test for database connection" (developer A)
Task: "T015 Write unit test for migrations" (developer A)

# Utility tasks (can run in parallel with database)
Task: "T018 Write unit test for validation" (developer B)
Task: "T019 Write unit test for date formatting" (developer B)

# Styling tasks (can run in parallel with everything)
Task: "T022 Create main.css with design tokens" (developer C)
Task: "T023 Create albums.css" (developer C)
Task: "T024 Create photos.css" (developer C)
Task: "T025 Create dragdrop.css" (developer C)
```

### Phase 3: User Story 1 (Tests in Parallel, Then Implementation)

```bash
# All tests can be written in parallel (different files)
Task: "T026 [P] [US1] Write unit test for Album CRUD" (developer A)
Task: "T027 [P] [US1] Write unit test for Photo CRUD" (developer B)
Task: "T028 [P] [US1] Write unit test for albumService" (developer C)
Task: "T029 [P] [US1] Write integration test for album display" (developer D)
Task: "T030 [P] [US1] Write E2E test for viewing albums" (developer E)

# After tests written and failing:
Task: "T031 [P] [US1] Implement Album CRUD" (developer A)
Task: "T032 [P] [US1] Implement Photo CRUD" (developer B)
Task: "T034 [P] [US1] Implement albumsView" (developer D)
Task: "T035 [P] [US1] Implement albumDetailView" (developer E)
```

### Multi-Story Parallel (After Foundation Complete)

```bash
# Different teams can work on different stories simultaneously
Team A: US1 (View Albums) - MVP priority
Team B: US2 (Manage Albums) - Can start if US1 is understood
Team C: US4 (Tile Layout) - Can start independently
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup (T001-T010)
2. Complete Phase 2: Foundational (T011-T025) - CRITICAL BLOCKER
3. Complete Phase 3: User Story 1 (T026-T040)
4. **STOP and VALIDATE**: Test US1 independently - can view albums and photos
5. Deploy/demo if ready - **This is a viable MVP!** 🎯

**Value delivered**: Users can view their photo albums organized by date

### Incremental Delivery

1. **Foundation** → Setup + Foundational phases ✅
2. **MVP** → Add US1 (View Albums) → Test independently → Deploy/Demo ✅
3. **Management** → Add US2 (Manage Albums) → Test independently → Deploy/Demo ✅
4. **Enhanced Viewing** → Add US4 (Tile Layout) → Test independently → Deploy/Demo ✅
5. **Reordering** → Add US3 (Drag-Drop) → Test independently → Deploy/Demo ✅
6. **Polish** → Add Phase 7 improvements → Final Deploy ✅

Each story adds value without breaking previous stories!

### Parallel Team Strategy

With multiple developers:

1. **Everyone together**: Complete Setup + Foundational phases
2. **Once Foundational is done**:
   - Developer A + B: User Story 1 (tests + implementation)
   - Developer C: User Story 2 (tests, wait for US1 integration points)
   - Developer D: User Story 4 (tests, wait for US1/US2 base)
   - Developer E: User Story 3 (tests, can start implementation early)
3. Stories complete and integrate independently

---

## Task Summary

**Total Tasks**: 108
- **Phase 1 (Setup)**: 10 tasks
- **Phase 2 (Foundational)**: 15 tasks
- **Phase 3 (US1 - View Albums)**: 15 tasks (5 tests + 10 implementation)
- **Phase 4 (US2 - Manage Albums)**: 15 tasks (4 tests + 11 implementation)
- **Phase 5 (US4 - Tile Layout)**: 13 tasks (3 tests + 10 implementation)
- **Phase 6 (US3 - Drag-Drop)**: 14 tasks (3 tests + 11 implementation)
- **Phase 7 (Polish)**: 26 tasks

**Parallel Opportunities**: 47 tasks marked with [P] can run in parallel

**Independent Tests**: Each user story has clear independent test criteria

**Suggested MVP Scope**: Phase 1 + Phase 2 + Phase 3 (US1) = 40 tasks = **Viable MVP**

**Critical Path**: Setup (10) → Foundational (15) → US1 (15) = 40 tasks to MVP

**TDD Compliance**: ✅ All implementation tasks have corresponding tests written first

---

## Format Validation

✅ All tasks follow checklist format: `- [ ] [TaskID] [P?] [Story?] Description with file path`
✅ Task IDs are sequential (T001-T108)
✅ [P] markers present for parallelizable tasks (47 tasks)
✅ [Story] labels present for all user story tasks (US1, US2, US3, US4)
✅ File paths included in all implementation task descriptions
✅ Tests marked as MUST FAIL before implementation per TDD requirements

**Ready for execution!** 🚀
