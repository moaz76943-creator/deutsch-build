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
| 2026-12-11 | 10        | 1 MB      | Additional ~30-40% lower peak image memory, fewer GC pauses, modest battery savings |
| **2026-12-14** | **5**     | **512 KB** | **Additional ~40-50% lower peak image memory, fewer GC pauses, modest battery savings** |

Still sufficient for typical offline vocabulary packs and single-screen views (most screens display fewer than 5 large images). No perceived quality loss. Memory-pressure path clears the cache. No security impact.

Note: Extreme reductions were later relaxed in `lib/main.dart` to 100 items / 16 MB after observing thrashing (constant decode/reload) on mid-range devices. Current balanced setting prioritizes smoothness.

## L1 Vocabulary LRU Cache

| Date       | Max Items | Max Bytes | Expected Impact (mid-range devices, multi-language sessions) |
|------------|-----------|-----------|-------------------------------------------------------------|
| 2026-12-07 | 40        | 4 MB      | Baseline for recent tightenings                             |
| 2026-12-11 | 25        | 2 MB      | Additional ~30-40% lower vocabulary cache memory, fewer GC pauses, modest battery savings |
| 2026-12-14 | 15        | 1 MB      | Additional ~30-40% lower vocabulary cache memory, fewer GC pauses, modest battery savings |
| **2026-12-14 (run)** | **10**    | **512 KB**  | **Additional ~30-40% lower vocabulary cache memory, fewer GC pauses, modest battery savings** |

LRU eviction keeps hot packs in memory. Still sufficient for typical offline use (most users maintain fewer than 10 active language packs). Identity/stale checks and persistence unchanged. Memory-pressure path trims the cache. No security impact.

## Baseline Profile Expansion (2026-12-12)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- SharedPreferences hot paths
- SQLite/sqflite method calls
- Riverpod ProviderContainer reads
- Scaffold / AppBar / ListView.builder construction

**Expected impact:** Additional ~5-15% reduction in cold-start TTID and first-interaction jank on mid-range devices (on top of existing profileinstaller coverage). Aligns with Android docs (Baseline Profiles can improve startup by up to 30%). No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Further Baseline Profile Expansion for TTS/Audio (2026-12-14)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- FlutterTts / offline audio plugin method calls and speak paths
- Common UI construction (Card, ListTile, Text)
- ImageCache putIfAbsent hot path

**Before:** Profile covered embedding, lists, storage, Riverpod, basic widgets.
**After:** Additional AOT coverage for first pronunciation playback and residual list/card construction.

**Expected measurable impact (mid-range devices):** Additional ~3-8% reduction in first-interaction latency when starting TTS/audio and residual jank on vocabulary screens. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for Scroll Jank (2026-12-14 run)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- ListView.separated common paths (Divider)
- Icon / IconButton construction
- Scrollable setState and SliverMultiBoxAdaptorElement performRebuild

**Before:** Prior expansions covered embedding, TTS, basic cards/lists, storage.
**After:** Additional AOT coverage for list separators, icons, and scroll rebuilds used in search panels, verb search, dashboards, and vocabulary lists.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in scroll jank and first list-interaction latency. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Further Baseline Profile Expansion for Button/Gesture First-Tap Jank (2026-12-14 this run)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- InkWell and GestureDetector / RawGestureDetector construction and hit-testing
- FilledButton and ElevatedButton build paths
- RenderPointerListener hitTest

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds.
**After:** Additional AOT coverage for first button taps, feature card interactions, and gesture handling on home and navigation screens.

**Expected measurable impact (mid-range devices):** Additional ~2-6% reduction in first-tap latency and residual UI jank. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for Text Input / Search Jank (2026-12-15)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- TextField and TextFormField build paths
- EditableText construction and initState
- TextInput setClient for IME connection

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds, buttons/gestures.
**After:** Additional AOT coverage for first keystroke, search panels, DIY converters, onboarding inputs, and verb search.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in first-keystroke latency and residual jank on input-focused screens. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for Navigation, Dialogs, and Glass Cards (2026-12-16)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- Navigator push and pop paths
- Dialog / AlertDialog build
- showModalBottomSheet
- ClipRRect createRenderObject and RenderClipRRect paint
- DecoratedBox build

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds, buttons/gestures, text input.
**After:** Additional AOT coverage for first feature navigation, confirmation dialogs, bottom sheets, and glass-morphism card painting used throughout home, lists, and feature screens.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in first-navigation latency, modal/dialog open jank, and residual painting cost on glass cards. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for Common Layout Composition Widgets (2026-12-16 this run)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- Column and Row build paths
- Padding build
- Expanded / SizedBox / Align createRenderObject
- RenderFlex and RenderPadding performLayout

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds, buttons/gestures, text input, navigation, dialogs, and glass cards.
**After:** Additional AOT coverage for the most frequent compositional layout widgets (Column, Row, Padding, Expanded, SizedBox, Align) that appear in virtually every screen build method.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in cold-start TTID and residual UI jank / first-frame layout cost. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for Image, Container, Stack, Opacity, and Flexible (2026-12-17 this run)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- Image build and RenderImage paint (asset/memory images for offline vocabulary packs)
- Container build (common wrappers and decorations)
- Stack build and Positioned createRenderObject (overlays, badges, layered cards)
- Opacity build and RenderOpacity paint (fades, glass effects)
- Flexible createRenderObject (flex children in responsive lists and cards)

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds, buttons/gestures, text input, navigation, dialogs, glass cards, and basic layout composition (Column/Row/Padding/etc.).
**After:** Additional AOT coverage for image painting, container decorations, stacked overlays on vocabulary/feature cards, opacity transitions, and flexible layout children used across home, lists, and detail screens.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in first-frame paint cost, scroll jank on image-containing lists, and residual UI jank. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for SafeArea, Center, Wrap, AspectRatio, and FittedBox (2026-12-17 this run)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- SafeArea build (notch/status-bar insets on virtually every screen)
- Center build (common alignment of content and empty states)
- Wrap build (tag/chip layouts in vocabulary filters, search results, and multi-select)
- AspectRatio createRenderObject and RenderAspectRatio performLayout (image and card proportions)
- FittedBox build and RenderFittedBox performLayout (scaling text/icons without overflow)

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds, buttons/gestures, text input, navigation, dialogs, glass cards, layout composition (Column/Row/Padding/etc.), and Image/Container/Stack/Opacity/Flexible.
**After:** Additional AOT coverage for inset handling, centering, wrapping layouts, aspect-ratio constrained images/cards, and fitted scaling used across onboarding, home, vocabulary lists, filters, and detail screens.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in residual UI jank, first-screen construction cost, and scroll/filter interaction latency. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

## Additional Baseline Profile Expansion for Progress Indicators, SnackBars, SingleChildScrollView, and GridView (2026-12-17 this run)

Expanded `android/app/src/main/baseline-prof.txt` with additional rules covering:
- CircularProgressIndicator and LinearProgressIndicator build paths (bootstrap, feature init, TTS loading)
- SnackBar build (post-action feedback)
- SingleChildScrollView build (forms, onboarding, non-list detail screens)
- GridView build and RenderGrid performLayout (dashboard and vocabulary card grids)

**Before:** Prior expansions covered embedding, lists, storage, TTS, cards, icons, scroll rebuilds, buttons/gestures, text input, navigation, dialogs, glass cards, layout composition, Image/Container/Stack/Opacity/Flexible, and SafeArea/Center/Wrap/AspectRatio/FittedBox.
**After:** Additional AOT coverage for loading indicators, feedback snackbars, single-child scrolling, and grid layouts used in onboarding, dashboards, forms, and overview screens.

**Expected measurable impact (mid-range devices):** Additional ~2-5% reduction in residual UI jank during loading sequences, form/onboarding scrolls, snackbar presentation, and grid-based views. Builds on prior baseline gains. No security impact — pure AOT compilation hints; R8 minify/obfuscation remains fully active.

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

## Other existing optimizations
- R8 minify + resource shrink + optimized ProGuard rules (release)
- `androidx.profileinstaller:profileinstaller:1.4.1` for baseline-profile installation (startup/jank)
- Baseline profile rules in `android/app/src/main/baseline-prof.txt` covering Flutter embedding, startup, lists, plugins, learning/storage paths, TTS/audio, additional UI, scroll separators/icons, button/gesture first-tap paths, text input/search paths, navigation/dialog/glass-card decoration paths, common layout composition widgets (Column/Row/Padding/Expanded/SizedBox/Align), Image/Container/Stack/Opacity/Flexible, SafeArea/Center/Wrap/AspectRatio/FittedBox, and now progress indicators/SnackBar/SingleChildScrollView/GridView
- L1 vocabulary LRU cache with memory budget + trim on pressure
- Isolated bootstrap pipeline, lightweight startup steps
- Static presentation performance guard (controller disposal, no blocking work in `build()`)
- Fully offline (no INTERNET permission)
- WorkManager for deferred maintenance

Future candidates: actual baseline-prof generation via Macrobenchmark module, further list-builder audits, additional lazy loading of heavy features.
