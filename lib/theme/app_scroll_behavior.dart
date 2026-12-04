import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// No movement when content does not overflow (blocks iOS rubber-band on short pages).
class FintrackScrollPhysics extends ClampingScrollPhysics {
  const FintrackScrollPhysics({super.parent});

  @override
  FintrackScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return FintrackScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) {
    if (position.maxScrollExtent <= 0) {
      return false;
    }
    return super.shouldAcceptUserOffset(position);
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (position.maxScrollExtent <= 0) {
      if (value != position.pixels) {
        return value - position.pixels;
      }
      return 0;
    }
    return super.applyBoundaryConditions(position, value);
  }
}

/// Use only above a [RefreshIndicator].
class FintrackRefreshScrollPhysics extends AlwaysScrollableScrollPhysics {
  const FintrackRefreshScrollPhysics({super.parent});

  @override
  FintrackRefreshScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return FintrackRefreshScrollPhysics(
      parent: buildParent(ancestor ?? const FintrackScrollPhysics()),
    );
  }
}

class FintrackScrollBehavior extends MaterialScrollBehavior {
  const FintrackScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // No iOS bounce — overscroll won't flash white behind content (see MaterialApp).
    return const ClampingScrollPhysics();
  }
}

/// Single-child page scroll: fills viewport when content is short; scrolls only when taller.
class MinHeightScrollable extends StatelessWidget {
  const MinHeightScrollable({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.physics,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          primary: false,
          physics: physics ?? const FintrackScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        );
      },
    );
  }
}

/// Sliver that absorbs leftover viewport height so lists do not scroll past content.
class SliverPageFill extends StatelessWidget {
  const SliverPageFill({
    super.key,
    this.bottomInset = 0,
  });

  /// Optional space for the floating nav / FAB (lives in the fill, not scroll padding).
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: ColoredBox(
        color: bg,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// Paints the scaffold color behind scrollables.
class ScaffoldBackground extends StatelessWidget {
  const ScaffoldBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return ColoredBox(
      color: bg,
      child: child,
    );
  }
}