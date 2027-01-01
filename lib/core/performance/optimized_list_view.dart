import 'package:flutter/material.dart';

import 'list_view_optimizations.dart';

/// A ListView.builder pre-configured with the app's recommended performance
/// settings for long learning lists (vocabulary, curriculum, dialogues, etc.).
///
/// Benefits:
/// - Consistent scroll smoothness and memory profile across the app.
/// - Faster development: no need to remember optimal cacheExtent / keepAlive values.
/// - Optional paint isolation reduces overdraw and GC pressure on complex items.
/// - Optional itemExtent skips layout for uniform-height items (big win for jank).
/// - Safe defaults that preserve offline-first behavior and security posture.
///
/// Prefer this over raw `ListView.builder` for new list-based screens.
class OptimizedListView extends StatelessWidget {
  const OptimizedListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
    this.wrapItemsInRepaintBoundary = true,
    this.cacheExtent = kListCacheExtent,
    this.addAutomaticKeepAlives = kListAddAutomaticKeepAlives,
    this.itemExtent,
    this.controller,
    this.physics,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry? padding;
  final bool wrapItemsInRepaintBoundary;
  final double cacheExtent;
  final bool addAutomaticKeepAlives;
  /// Fixed height for every item. When set, ListView skips per-item layout
  /// measurements — significant reduction in layout cost and jank for uniform
  /// cards (e.g. vocabulary rows, badge tiles, simple phrase items).
  final double? itemExtent;
  final ScrollController? controller;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      physics: physics,
      padding: padding ?? const EdgeInsets.only(bottom: kListBottomPadding),
      cacheExtent: cacheExtent,
      addAutomaticKeepAlives: addAutomaticKeepAlives,
      itemExtent: itemExtent,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final child = itemBuilder(context, index);
        if (wrapItemsInRepaintBoundary) {
          return RepaintBoundary(child: child);
        }
        return child;
      },
    );
  }
}
