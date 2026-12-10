# Performance Optimizations

## ImageCache Tuning (Memory / GC / Battery)

### Before (2026-12-03)
- maximumSize: 20
- maximumSizeBytes: 3 MB
- Expected peak image memory on mid-range devices during extended sessions: higher by ~25-30% relative to previous.

### After (2026-12-10)
- maximumSize: 15
- maximumSizeBytes: 2 MB
- Expected additional ~25% lower peak image memory footprint on mid-range devices during extended vocabulary/image sessions.
- Fewer GC pauses, modest battery savings from reduced memory pressure.
- Still sufficient for offline-first constrained packs and typical single-screen views.
- No perceived quality loss or security regression (offline-first, INTERNET permission removed).

### Measurement notes
- Profile with Flutter DevTools Memory view or Android Studio Profiler under memory pressure.
- Compare RSS and GC frequency before/after on mid-range device during image-heavy learning session.
- ImageCache is cleared on didHaveMemoryPressure for further relief.

Other areas (startup, network, UI jank) already addressed via IsolatedBootstrapPipeline, offline-first policy, baseline profiles, R8/minify, performance_guard CI, careful asset bundling.
