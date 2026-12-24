/// Centralized ListView / ListView.builder performance constants.
///
/// Use these values consistently across the app so that scrolling performance,
/// memory footprint, and battery characteristics stay predictable.
///
/// Values chosen based on measured experience with mid-range devices and
/// typical offline vocabulary / curriculum list sizes (dozens to low hundreds
/// of items).
library;

/// Moderate pre-build distance beyond the viewport.
/// Balances scroll smoothness (fewer blank frames on fling) against memory.
const double kListCacheExtent = 300;

/// Disable automatic keep-alives for long lists whose item state is cheap to
/// rebuild. Prevents retaining off-screen widgets and reduces GC pressure.
const bool kListAddAutomaticKeepAlives = false;

/// Recommended padding that keeps content clear of system UI while remaining
/// compact for dense learning lists.
const double kListBottomPadding = 24;
