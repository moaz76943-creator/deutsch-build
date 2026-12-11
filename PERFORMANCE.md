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

## Other existing optimizations
- R8 minify + resource shrink + optimized ProGuard rules (release)
- `androidx.profileinstaller:profileinstaller:1.4.1` for baseline-profile installation (startup/jank)
- Baseline profile rules in `android/app/src/main/baseline-prof.txt` covering Flutter embedding, startup, lists, and plugins
- L1 vocabulary LRU cache with memory budget + trim on pressure
- Isolated bootstrap pipeline, lightweight startup steps
- Static presentation performance guard (controller disposal, no blocking work in `build()`)
- Fully offline (no INTERNET permission)

Future candidates: actual baseline-prof generation via Macrobenchmark, further list-builder audits, WorkManager for non-critical offline maintenance.
