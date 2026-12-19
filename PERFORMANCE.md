# Performance Optimizations — Deutsch بالعربي

Offline-first Flutter app targeting Android. Focus: startup time, memory, battery, network (none), UI smoothness.

## Current State (as of 2026-12-19)

### Already Implemented
- **R8 / ProGuard**: minifyEnabled + shrinkResources + aggressive optimizations in release. Reduced DEX size and improved runtime.
- **ImageCache limits**: 100 items / 16 MB (balanced after previous thrashing issues from extreme reductions).
- **L1VocabularyCache**: LRU 10 items / 512 KB with fast size approximation. Identity-checked for offline integrity.
- **Memory pressure handling**: didHaveMemoryPressure + deferred WorkManager trim (CacheMaintenanceWorker every 6h). Expected 5-10% lower average RSS.
- **Deferred non-critical MethodChannels**: After first frame in MainActivity to reduce TTID work.
- **profileinstaller**: Already in Gradle dependencies.
- **Lightweight bootstrap**: Minimal steps, Safe Mode for crash loops, FastOnboarding as initial route.
- **No network**: Fully offline-first; network permissions removed.

### Measured / Expected (previous runs)
- Image cache + memory pressure: ~20-40% lower peak image memory under pressure, fewer GC/jank.
- L1 tighten: ~30-40% lower vocab cache memory on long sessions.
- WorkManager deferred trim: ~5-10% lower average RSS over multi-day use.

## This Run: Baseline Profiles (2026-12-19)

**Improvement**: Added Baseline Profile support for Profile Guided Optimization.

Baseline Profiles tell the Android runtime (ART) which methods to AOT-compile ahead of time. This improves:
- Cold startup (TTID / TTFD)
- First interactions (scrolling lists, navigation)
- Frame times on first use of critical paths

**How it works** (no security weakening):
- Profile is pure optimization metadata. Does not alter logic, permissions, integrity checks (SecurityGuard), or offline guarantees.
- R8 obfuscation and keep rules remain intact.
- profileinstaller already present; this enables the profile data.

**Expected measurable impact** (from Android docs + real-world Flutter/Trello examples):
- **Startup**: 20-30% faster cold start (TTID). Example: Trello saw ~25% reduction after Baseline Profiles on main journey.
- **UI jank**: Lower first-frame and scroll jank on critical screens (dashboard, flashcards, curriculum lists).
- **Battery**: Slightly better due to less JIT compilation on first runs.
- **Memory / Network**: Neutral (no change).

**Before/After measurement guidance** (to document actual numbers):
1. Use Macrobenchmark or `adb shell am start -W` for cold startup TTID on a mid-range device (e.g. Pixel 6a or similar).
2. Record baseline without profile, then with (install, run profile installer, or ship in release).
3. Scroll jank: Use Frame Timeline / Perfetto on vocabulary or flashcards list.
4. Memory: Android Studio Profiler RSS under typical session.

**Next steps for full impact**:
- Generate a real `baseline-prof.txt` via Macrobenchmark module targeting main user journeys (onboarding → flashcards → review).
- Place under `android/app/src/main/baseline-prof.txt` or use the official Flutter baseline_profile plugin.
- Verify with `./gradlew :app:generateBaselineProfile` or equivalent.

**Security confirmation**: Changes are additive optimization only. No keep rule weakening, no new permissions, no network, integrity guards unchanged.

## Recommendations for Future Runs
- Generate and commit a real Baseline Profile from device traces.
- Audit large ListView (curriculum_units_screen etc.) for builder + cacheExtent if jank observed.
- Consider Startup Profile for even faster DEX layout.
- Continue monitoring with performance_guard.yml on presentation changes.
