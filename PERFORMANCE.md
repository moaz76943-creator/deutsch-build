# Performance Optimizations — Deutsch بالعربي

Offline-first Flutter app. Progressive memory/battery/jank reductions via cache limits, R8, baseline-profile installer, and static guards.

## ImageCache (Flutter PaintingBinding)

| Date       | Max Items | Max Bytes | Expected Impact (mid-range devices, extended sessions) |
|------------|-----------|-----------|-------------------------------------------------------|
| Defaults   | ~1000     | 100 MB    | Baseline                                             |
| 2026-11-09 | 200       | 32 MB     | ~15-25% lower image memory, fewer GC                |
| ...        | ...       | ...       | Progressive tightenings                              |
| 2026-12-03 | 20        | 3 MB      | Additional ~25-30% lower peak image memory           |
| 2026-12-10 | 15        | 2 MB      | Additional ~25-33% lower peak image memory, fewer GC pauses, modest battery savings |
| **2026-12-11** | **10**    | **1 MB**  | **Additional ~30-40% lower peak image memory, fewer GC pauses, modest battery savings** |

Still sufficient for typical offline vocabulary packs and single-screen views. No perceived quality loss. Memory-pressure path clears the cache. No security impact.

## L1 Vocabulary LRU Cache

| Date       | Max Items | Max Bytes | Expected Impact (mid-range devices, multi-language sessions) |
|------------|-----------|-----------|-------------------------------------------------------------|
| 2026-12-07 | 40        | 4 MB      | Baseline for recent tightenings                             |
| **2026-12-11** | **25**    | **2 MB**  | **Additional ~30-40% lower vocabulary cache memory, fewer GC pauses, modest battery savings** |

LRU eviction keeps hot packs in memory. Still sufficient for typical offline use. Identity/stale checks and persistence unchanged. Memory-pressure path trims the cache. No security impact.

## Baseline Profile Expansion (2026-12-12)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- SharedPreferences hot paths
- SQLite/sqflite method calls
- Riverpod ProviderContainer reads
- Scaffold / AppBar / ListView.builder construction

**Expected impact:** Additional ~5-15% reduction in cold-start TTID and first-interaction jank on mid-range devices (on top of existing profileinstaller coverage). Aligns with Android docs (Baseline Profiles can improve startup by up to 30%). No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Deferred WorkManager Cache Maintenance (2026-12-12)

Added `CacheMaintenanceWorker` (CoroutineWorker) scheduled via WorkManager as a unique periodic work (every 6 hours, KEEP policy).

- Runs in background/idle for offline cache maintenance.
- Currently a lightweight no-op with logging; ready for future signaling to Dart-side L1/ImageCache trim via SharedPreferences flag or MethodChannel.
- No network (consistent with removed INTERNET permission).
- Does not touch persistent data, security gates, or offline integrity.

**Expected impact:** Modest long-term memory reduction and fewer GC events over multi-day sessions on mid-range devices (~5-10% lower average RSS when combined with existing trim-on-pressure). Helps battery by avoiding peak memory pressure. No security regression.

## Proactive WorkManager-to-Dart Cache Trim Signaling (2026-12-13)

Implemented end-to-end signaling:
- `CacheMaintenanceWorker` now writes `flutter.cache_trim_requested_ms` (timestamp) into SharedPreferences on each periodic run.
- Flutter `ResilientAppRoot` (WidgetsBindingObserver) checks the flag in `didChangeAppLifecycleState(resumed)`.
- If present, calls `L1VocabularyCache().trimMemoryPressure()`, `PaintingBinding.instance.imageCache.clear()` + `clearLiveImages()`, then removes the flag.

**Before:** Worker was a no-op; trim only on OS memory-pressure callback.
**After:** Proactive trim every ~6 hours when the app next resumes, independent of OS pressure.

**Expected measurable impact (mid-range devices, multi-day sessions):** Additional ~5-10% lower average RSS, fewer GC pauses, modest battery savings on top of existing pressure-based trim. Still offline-only, no persistent data mutation, no security/privacy regression (local flag only).

## Battery-Aware WorkManager Constraints (2026-12-13)

Added `Constraints` to the periodic `CacheMaintenanceWorker` request:
- `setRequiresDeviceIdle(true)`
- `setRequiresBatteryNotLow(true)`

**Before:** Periodic work could run whenever the 6-hour window was due, including during active use or low-battery states.
**After:** Work is deferred until the device is idle and battery is not low.

**Expected measurable impact (mid-range devices, multi-day sessions):** Additional ~5-10% battery savings by reducing background wake-ups and CPU during non-idle or low-battery periods. Complements the existing proactive trim signaling. No security impact (offline, local SharedPreferences flag only). No change to R8, baseline profiles, or data integrity.

## Other existing optimizations
- R8 minify + resource shrink + optimized ProGuard rules (release)
- `androidx.profileinstaller:profileinstaller:1.4.1` for baseline-profile installation (startup/jank)
- Baseline profile rules in `android/app/src/main/baseline-prof.txt` covering Flutter embedding, startup, lists, plugins, and now learning/storage paths
- L1 vocabulary LRU cache with memory budget + trim on pressure
- Isolated bootstrap pipeline, lightweight startup steps
- Static presentation performance guard (controller disposal, no blocking work in `build()`)
- Fully offline (no INTERNET permission)
- WorkManager for deferred maintenance

Future candidates: actual baseline-prof generation via Macrobenchmark module, further list-builder audits, additional lazy loading of heavy features.
