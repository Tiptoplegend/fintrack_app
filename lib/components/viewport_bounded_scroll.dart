import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Scrolls only when layout proves content is taller than the viewport.
class ViewportBoundedScroll extends StatefulWidget {
  const ViewportBoundedScroll({
    super.key,
    required this.child,
    this.bottomInset = 0,
  });

  final Widget child;
  final double bottomInset;

  @override
  State<ViewportBoundedScroll> createState() => _ViewportBoundedScrollState();
}

class _ViewportBoundedScrollState extends State<ViewportBoundedScroll> {
  final GlobalKey _contentKey = GlobalKey();
  final ScrollController _controller = ScrollController();
  bool _canScroll = false;
  double _viewportHeight = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _remeasure());
  }

  void _remeasure() {
    if (!mounted) return;

    final viewport = _viewportHeight;
    if (viewport <= 0 || !viewport.isFinite) return;

    final contentCtx = _contentKey.currentContext;
    if (contentCtx == null) return;

    final render = contentCtx.findRenderObject();
    if (render is! RenderBox || !render.hasSize) return;

    final contentHeight = render.size.height + widget.bottomInset;
    final canScroll = contentHeight > viewport + 1;

    if (!canScroll && _controller.hasClients) {
      _controller.jumpTo(0);
    }

    if (canScroll != _canScroll) {
      setState(() => _canScroll = canScroll);
    }
  }

  double _resolveViewportHeight(BoxConstraints constraints, BuildContext context) {
    if (constraints.maxHeight.isFinite && constraints.maxHeight > 0) {
      return constraints.maxHeight;
    }
    final media = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    return media.height - padding.top - padding.bottom;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportHeight = _resolveViewportHeight(constraints, context);
        _viewportHeight = viewportHeight;

        WidgetsBinding.instance.addPostFrameCallback((_) => _remeasure());

        final paddedChild = Padding(
          padding: EdgeInsets.only(bottom: widget.bottomInset),
          child: SizeChangedLayoutNotifier(
            child: KeyedSubtree(
              key: _contentKey,
              child: widget.child,
            ),
          ),
        );

        return NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            _remeasure();
            return false;
          },
          child: SizedBox(
            height: viewportHeight,
            width: double.infinity,
            child: _canScroll
                ? SingleChildScrollView(
                    primary: false,
                    controller: _controller,
                    physics: const ClampingScrollPhysics(),
                    child: paddedChild,
                  )
                : Align(
                    alignment: Alignment.topCenter,
                    child: paddedChild,
                  ),
          ),
        );
      },
    );
  }
}