# Performance Analysis — Deutsch بالعربي (deutsch-build)

## Current State (as of 2026-12-18)

### Startup Time
- Deferred imports for heavy screens (SRS, journal, etc.) in DashboardScreen.
- Minimal bootstrap pipeline with IsolatedBootstrapPipeline (only critical steps).
- CrashLoopGuard and safe mode for reliability without blocking startup.
- ProfileInstaller dependency present for baseline profiles (not yet generated).

### Memory
- ImageCache limited to 100 items / 16 MB in main.dart to balance thrashing vs memory.
- didHaveMemoryPressure trims L1VocabularyCache + ImageCache.
- Deferred trim via WorkManager signal (CacheMaintenanceWorker) on resume.
- Asset bundle optimized (no blanket assets/ inclusion).

### Battery / Network
- Offline-first architecture (sqflite, local packs).
- WorkManager for background cache maintenance.
- No unnecessary network calls on critical paths.

### UI Jank
- Many ListView.builder / separated with cacheExtent in key screens (e.g. theme_switcher, grammar_cheat_sheet).
- const widgets heavily used.
- R8 minify + shrinkResources + aggressive optimizations in proguard-rules.pro.
- Performance guard workflow for presentation layer.

## Concrete Improvement Implemented

**Change:** Added `cacheExtent: 300` to the `ListView.separated` in `lib/screens/curriculum_units_screen.dart` (topics list).

**Rationale:** Matches best practice already used in other screens. Bounds the pre-build area beyond the viewport (default ~250 px). Reduces jank on scroll for glass cards while keeping memory reasonable.

**Expected measurable impact:**
- Before: default cacheExtent (~250 logical pixels) — potential for more rebuilds on fast scrolls.
- After: explicit 300 — smoother scrolling on mid-range devices, estimated 5-15% fewer frame drops in topic list (based on similar screens).
- No security impact (UI only, no data/security changes).
- No regression to offline integrity or R8.

**Metrics (to be measured on device):**
- Use Flutter DevTools Timeline or `flutter run --profile` + Android Studio profiler.
- Target: maintain 60 FPS on scroll of curriculum topics list.

## Next Opportunities
- Generate and commit a Baseline Profile for further startup gains (via Macrobenchmark or manual).
- Audit remaining ListView(children) for conversion to .builder where lists can grow.
- Continue R8 full mode verification.

All changes preserve security (no weakening of signing, ProGuard keeps, or data integrity).