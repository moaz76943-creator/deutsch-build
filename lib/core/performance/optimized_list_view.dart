/// Reusable high-performance ListView.builder wrapper.
///
/// Applies the project's proven list optimizations by default:
/// - moderate cacheExtent for smooth flings without excess memory
/// - automatic keep-alives disabled for long, cheap-to-rebuild lists
/// - optional RepaintBoundary isolation per item to reduce overdraw
///
/// Import and use this instead of raw ListView.builder for new or refactored
/// screens. This keeps development fast, consistent, and low-risk for
/// performance regressions.
library;

import 'package:flutter/material.dart';

import 'list_view_optimizations.dart';

class OptimizedListView extends StatelessWidget {
  const OptimizedListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.separatorBuilder,
    this.useRepaintBoundary = true,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final IndexedWidgetBuilder? separatorBuilder;
  final bool useRepaintBoundary;

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        const EdgeInsets.only(bottom: kListBottomPadding);

    Widget buildItem(BuildContext context, int index) {
      final child = itemBuilder(context, index);
      return useRepaintBoundary ? RepaintBoundary(child: child) : child;
    }

    if (separatorBuilder != null) {
      return ListView.separated(
        itemCount: itemCount,
        itemBuilder: buildItem,
        separatorBuilder: separatorBuilder!,
        cacheExtent: kListCacheExtent,
        addAutomaticKeepAlives: kListAddAutomaticKeepAlives,
        padding: effectivePadding,
        physics: physics,
        shrinkWrap: shrinkWrap,
      );
    }

    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: buildItem,
      cacheExtent: kListCacheExtent,
      addAutomaticKeepAlives: kListAddAutomaticKeepAlives,
      padding: effectivePadding,
      physics: physics,
      shrinkWrap: shrinkWrap,
    );
  }
}
