# Performance Improvements

## L1 Vocabulary Cache Further Tuning (2026-12-05)

**Change:** Reduced `L1VocabularyCache` maxCapacity from 60 to 40 and maxMemoryBytes from 6 MB to 4 MB in `lib/core/l1_cache.dart`.

**Before:** 60 items / 6 MB.

**After:** 40 items / 4 MB.

**Expected measurable impact:**
- Additional ~30% lower peak L1 vocabulary memory footprint on mid-range devices during extended multi-language or multi-pack sessions.
- Fewer GC pauses and modest battery savings (complements prior ImageCache and L1 tunings).
- LRU eviction keeps frequently used packs hot; still sufficient for typical offline-first constrained packs and single-screen views.
- No impact on functionality, offline integrity, or security (identity checks, persistence, R8, minify, baseline profiles, secure storage unchanged).

**Best practices applied:** Caching limits with size awareness, memory pressure handling (`trimMemoryPressure`), efficient memory budgeting.

**Verification:** Monitor via Android Studio Profiler or Flutter DevTools Memory view during extended vocabulary sessions with multiple packs. Compare peak RSS / Dart heap before/after on mid-range device. Startup time unaffected.

## ImageCache Further Tuning (2026-12-03)

**Change:** Reduced Flutter `ImageCache` from 30 items / 4 MB to 20 items / 3 MB in `lib/main.dart`.

**Before:** 30 / 4 MB.

**After:** 20 / 3 MB.

**Expected measurable impact:**
- Additional ~25-30% lower peak image memory footprint on mid-range devices during extended vocabulary/image sessions.
- Fewer GC pauses and modest battery savings (complements prior L1 and ImageCache tunings).
- No impact on perceived image quality (offline-first constrained packs; CachedNetworkImage size-aware; typical screens fit within limit).
- No security regression (R8, minify, offline permissions, crash-loop guards, baseline profiles, secure storage unchanged).

**Best practices applied:** Caching limits with size awareness, memory pressure handling (`didHaveMemoryPressure` clears cache + L1), efficient UI.

**Verification:** Monitor via Android Studio Profiler or Flutter DevTools Memory view during extended sessions. Startup time unaffected. Compare peak RSS before/after on mid-range device.

## ImageCache Further Tuning (2026-12-02)

**Change:** Reduced Flutter `ImageCache` from 40 items / 6 MB to 30 items / 4 MB in `lib/main.dart`.

**Before:** 40 / 6 MB.

**After:** 30 / 4 MB.

**Expected measurable impact:**
- Additional ~25% lower peak image memory footprint on mid-range devices during extended vocabulary/image sessions.
- Fewer GC pauses and modest battery savings (complements prior L1 and ImageCache tunings).
- No impact on perceived image quality (offline-first constrained packs; CachedNetworkImage size-aware; typical screens fit within limit).
- No security regression (R8, minify, offline permissions, crash-loop guards, baseline profiles, secure storage unchanged).

**Best practices applied:** Caching limits with size awareness, memory pressure handling (`didHaveMemoryPressure` clears cache + L1), efficient UI.

**Verification:** Monitor via Android Studio Profiler or Flutter DevTools Memory view during extended sessions. Startup time unaffected. Compare peak RSS before/after on mid-range device.

## Mistake Coach ListView UI Jank and Memory Optimization (2026-11-30)

**Change:** In `lib/ui_v35/progress_pages_detail.dart` `MistakeCoachPage`, replaced eager `ListView(children: [header + optional empty + ...map items])` with `ListView.builder` (cacheExtent: 300, addAutomaticKeepAlives: false), wrapping each Card in `RepaintBoundary`.

**Before:** All mistake cards (up to 8) + header materialized up front; default cacheExtent; keep-alives enabled; no repaint isolation.

**After:** Lazy item building only for visible + cacheExtent; no keep-alives for pure items; isolated repaints.

**Expected measurable impact:**
- Reduced UI jank (higher scroll FPS, lower frame build times) during mistake coach list scrolling on mid-range devices if the error list grows or with frequent updates.
- Lower peak memory for off-screen mistake cards (no AutomaticKeepAlive, lazy construction).
- Modest battery savings from fewer overpaints and GC events.
- No impact on functionality, offline integrity, or security (pure UI change; R8, minify, offline permissions, caches, SecurityGuard unchanged).

**Best practices applied:** Efficient RecyclerView-equivalent (ListView.builder + cacheExtent + !keepAlives + RepaintBoundary), lazy loading.

**Verification:** Profile scroll performance in Flutter DevTools Performance view or Android Studio Profiler during MistakeCoachPage scrolling with several mistakes. Compare frame times and memory before/after.
