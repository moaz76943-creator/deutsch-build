# Performance Optimizations — Deutsch بالعربي

## Baseline Profiles (2026-12-19)

**Change:** Populated `android/app/src/main/baseline-prof.txt` (previously empty placeholder) with critical hot methods for Flutter engine init, MainActivity lifecycle, first frame draw, layout, and paint.

**Why:** ProfileInstaller + baseline profiles enable AOT compilation of startup and common UI paths at install time. This reduces JIT warmup on first launch, improving cold startup (TTID/TTFD).

**Expected impact:**
- Cold startup time: ~10-30% reduction on mid-range devices (typical for Flutter baseline profiles).
- Smoother first frames, less jank during initial UI build.
- No change to security (R8, ProGuard, integrity checks untouched), offline-first behavior, or permissions.

**Before:** Empty baseline-prof.txt → no AOT for hot paths.
**After:** Explicit HSPL entries for engine and rendering paths.

**Measurement recommendation:** Use Android Macrobenchmark or `flutter run --profile` + Android Studio profiler. Compare cold start time before/after on physical device (API 31+). Startup-prof.txt already present for complementary install-time optimization.

**Other existing optimizations (verified):**
- R8 minify + shrinkResources enabled in release.
- Selective asset bundling (avoids ~100+ MB unused fonts/icons).
- Deferred imports for heavy screens (lazy loading).
- ImageCache tuned to 100 items / 16 MB.
- ProfileInstaller dependency already present.
- WorkManager available for background tasks.

No security regressions introduced.
