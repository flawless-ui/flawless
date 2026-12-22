import 'dart:async';

import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'motion_scope.dart';
import 'spring_builder.dart';

/// Spring-driven entrance and reveal transition isolated in a
/// [RepaintBoundary].
///
/// Combines vertical/horizontal offset translation, subtle scale, and opacity
/// into one cohesive physics-driven arrival. Renders immediately at rest when
/// reduced motion is enabled.
class FlawlessEntrance extends StatefulWidget {
  /// Child content to reveal.
  final Widget child;

  /// Whether [child] should currently be visible.
  final bool visible;

  /// Starting offset relative to the resting position.
  final Offset offset;

  /// Starting scale factor prior to arrival.
  final double initialScale;

  /// Optional delay before starting the entrance animation.
  final Duration delay;

  /// Optional spring specification override.
  ///
  /// Defaults to the active design system's `motion.springGentle`.
  final FlawlessSpringSpec? spring;

  /// Creates an entrance animation wrapper.
  const FlawlessEntrance({
    super.key,
    required this.child,
    this.visible = true,
    this.offset = const Offset(0, 18),
    this.initialScale = 0.97,
    this.delay = Duration.zero,
    this.spring,
  });

  @override
  State<FlawlessEntrance> createState() => _FlawlessEntranceState();
}

class _FlawlessEntranceState extends State<FlawlessEntrance> {
  Timer? _delayTimer;
  late bool _shown;

  @override
  void initState() {
    super.initState();
    if (!widget.visible) {
      _shown = false;
    } else if (widget.delay <= Duration.zero) {
      _shown = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.visible) {
          setState(() => _shown = true);
        }
      });
    } else {
      _shown = false;
      _delayTimer = Timer(widget.delay, () {
        if (mounted && widget.visible) {
          setState(() => _shown = true);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant FlawlessEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      _delayTimer?.cancel();
      if (!widget.visible) {
        _shown = false;
      } else if (widget.delay <= Duration.zero) {
        _shown = true;
      } else {
        _delayTimer = Timer(widget.delay, () {
          if (mounted && widget.visible) {
            setState(() => _shown = true);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FlawlessMotionResolver.isReducedMotion(context)) {
      return widget.visible ? widget.child : const SizedBox.shrink();
    }

    final springSpec =
        widget.spring ?? FlawlessMotionResolver.tokensOf(context).springGentle;

    return FlawlessMotionBoundary(
      child: FlawlessSpringBuilder(
        target: _shown ? 1.0 : 0.0,
        initialValue: 0.0,
        spring: springSpec,
        child: widget.child,
        builder: (context, progress, child) {
          final clampedOpacity = progress.clamp(0.0, 1.0);
          final dx = widget.offset.dx * (1.0 - progress);
          final dy = widget.offset.dy * (1.0 - progress);
          final scale =
              widget.initialScale + (1.0 - widget.initialScale) * progress;

          return Opacity(
            opacity: clampedOpacity,
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Arranges [children] vertically and choreographs staggered [FlawlessEntrance]
/// animations for effortless, cohesive list arrival motion.
class FlawlessStaggeredColumn extends StatelessWidget {
  /// Child widgets displayed in vertical order.
  final List<Widget> children;

  /// Delay increment applied between consecutive children.
  final Duration staggerDelay;

  /// Initial delay before the first child enters.
  final Duration initialDelay;

  /// Optional spring specification applied to every child entrance.
  final FlawlessSpringSpec? spring;

  /// Starting offset applied to every child entrance.
  final Offset offset;

  /// Starting scale applied to every child entrance.
  final double initialScale;

  /// Cross-axis alignment forwarded to the underlying [Column].
  final CrossAxisAlignment crossAxisAlignment;

  /// Main-axis size forwarded to the underlying [Column].
  final MainAxisSize mainAxisSize;

  /// Vertical gap between consecutive children in logical pixels.
  final double spacing;

  /// Creates a staggered animated column.
  const FlawlessStaggeredColumn({
    super.key,
    required this.children,
    this.staggerDelay = const Duration(milliseconds: 45),
    this.initialDelay = Duration.zero,
    this.spring,
    this.offset = const Offset(0, 16),
    this.initialScale = 0.975,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisSize = MainAxisSize.max,
    this.spacing = 0,
  });

  @override
  Widget build(BuildContext context) {
    final staggered = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0 && spacing > 0) {
        staggered.add(SizedBox(height: spacing));
      }
      staggered.add(
        FlawlessEntrance(
          delay: initialDelay + staggerDelay * i,
          offset: offset,
          initialScale: initialScale,
          spring: spring,
          child: children[i],
        ),
      );
    }

    return Column(
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: crossAxisAlignment,
      children: staggered,
    );
  }
}
