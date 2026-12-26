/// Reusable high-performance ListView that applies the app's proven defaults.
///
/// Defaults:
/// - [cacheExtent] = [kListCacheExtent] (300) for smooth flings without excess memory.
/// - [addAutomaticKeepAlives] = [kListAddAutomaticKeepAlives] (false) to reduce retained off-screen widgets.
/// - Optional [isolatePaint] wraps items in [RepaintBoundary] for lower overdraw/GC.
///
/// Use this instead of raw [ListView.builder] for vocabulary, curriculum, grammar, and reading lists.
/// Security and offline integrity are unaffected (pure UI widget).
library;

import 'package:flutter/material.dart';

import 'list_view_optimizations.dart';

class OptimizedListView extends StatelessWidget {
  const OptimizedListView.builder({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
    this.cacheExtent = kListCacheExtent,
    this.addAutomaticKeepAlives = kListAddAutomaticKeepAlives,
    this.isolatePaint = false,
    this.scrollController,
    this.physics,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry? padding;
  final double cacheExtent;
  final bool addAutomaticKeepAlives;
  final bool isolatePaint;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: padding ?? const EdgeInsets.only(bottom: kListBottomPadding),
      cacheExtent: cacheExtent,
      addAutomaticKeepAlives: addAutomaticKeepAlives,
      physics: physics,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        final child = itemBuilder(context, index);
        return isolatePaint ? RepaintBoundary(child: child) : child;
      },
    );
  }
}
