import 'dart:math' as math;

import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'motion_scope.dart';
import 'spring_physics.dart';

/// Spring-driven container that smoothly morphs its dimensions, corner radius,
/// and padding using velocity-preserving physics.
///
/// Designed for concentric pill-to-sheet morphs, expanding cards, and fluid
/// adaptive controls while staying isolated inside a [RepaintBoundary].
///
/// The inner content is laid out at its target resting bounds inside an
/// [OverflowBox] clipped by [ClipRRect], preventing transient `RenderFlex`
/// overflows while the outer surface animates between compact and expanded
/// sizes.
class FlawlessMorphContainer extends StatefulWidget {
  /// Target width in logical pixels (or `null` to expand to parent width).
  final double? width;

  /// Target height in logical pixels (or `null` to wrap child height).
  final double? height;

  /// Target corner radius.
  final BorderRadius borderRadius;

  /// Target internal padding.
  final EdgeInsetsGeometry padding;

  /// Optional decoration whose color, gradient, border, and shadows frame the
  /// morphing container.
  ///
  /// When provided, the container applies the interpolated [borderRadius] to
  /// both clipping and decoration geometry when possible.
  final BoxDecoration? decoration;

  /// Optional spring specification override.
  ///
  /// Defaults to the active design system's `motion.springGentle`.
  final FlawlessSpringSpec? spring;

  /// Alignment of [child] within the container bounds.
  final AlignmentGeometry alignment;

  /// Child widget rendered inside the morphing surface.
  final Widget child;

  /// Creates a spring-morphing container.
  const FlawlessMorphContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.padding = EdgeInsets.zero,
    this.decoration,
    this.spring,
    this.alignment = Alignment.center,
  });

  @override
  State<FlawlessMorphContainer> createState() => _FlawlessMorphContainerState();
}

class _FlawlessMorphContainerState extends State<FlawlessMorphContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  double? _fromWidth;
  double? _toWidth;
  double? _curWidth;

  double? _fromHeight;
  double? _toHeight;
  double? _curHeight;

  late BorderRadius _fromRadius;
  late BorderRadius _toRadius;
  late BorderRadius _curRadius;

  late EdgeInsets _fromPadding;
  late EdgeInsets _toPadding;
  late EdgeInsets _curPadding;

  @override
  void initState() {
    super.initState();
    _fromWidth = widget.width;
    _toWidth = widget.width;
    _curWidth = widget.width;

    _fromHeight = widget.height;
    _toHeight = widget.height;
    _curHeight = widget.height;

    _fromRadius = widget.borderRadius;
    _toRadius = widget.borderRadius;
    _curRadius = widget.borderRadius;

    final resolvedPadding = widget.padding.resolve(TextDirection.ltr);
    _fromPadding = resolvedPadding;
    _toPadding = resolvedPadding;
    _curPadding = resolvedPadding;

    _controller = AnimationController.unbounded(vsync: this, value: 1.0)
      ..addListener(_handleTick);
  }

  void _handleTick() {
    final progress = _controller.value;
    final clamped = progress.clamp(0.0, 1.0);
    final w = _lerpNullable(_fromWidth, _toWidth, progress);
    final h = _lerpNullable(_fromHeight, _toHeight, progress);
    _curWidth = w != null && w < 0 ? 0.0 : w;
    _curHeight = h != null && h < 0 ? 0.0 : h;
    _curRadius =
        BorderRadius.lerp(_fromRadius, _toRadius, clamped) ?? _toRadius;
    _curPadding =
        EdgeInsets.lerp(_fromPadding, _toPadding, clamped) ?? _toPadding;
  }

  @override
  void didUpdateWidget(covariant FlawlessMorphContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextPadding = widget.padding.resolve(TextDirection.ltr);
    final changed = widget.width != oldWidget.width ||
        widget.height != oldWidget.height ||
        widget.borderRadius != oldWidget.borderRadius ||
        nextPadding != _toPadding;

    if (!changed) return;

    _toWidth = widget.width;
    _toHeight = widget.height;
    _toRadius = widget.borderRadius;
    _toPadding = nextPadding;

    if (FlawlessMotionResolver.isReducedMotion(context)) {
      _controller.stop();
      _controller.value = 1.0;
      _fromWidth = _toWidth;
      _curWidth = _toWidth;
      _fromHeight = _toHeight;
      _curHeight = _toHeight;
      _fromRadius = _toRadius;
      _curRadius = _toRadius;
      _fromPadding = _toPadding;
      _curPadding = _toPadding;
      return;
    }

    // Capture live mid-flight geometry so retargeting never snaps or jumps.
    _fromWidth = _curWidth ?? _toWidth;
    _fromHeight = _curHeight ?? _toHeight;
    _fromRadius = _curRadius;
    _fromPadding = _curPadding;

    final springSpec =
        widget.spring ?? FlawlessMotionResolver.tokensOf(context).springGentle;
    final simulation = FlawlessSpring(springSpec).createSimulation(
      start: 0.0,
      end: 1.0,
    );
    _controller.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTick);
    _controller.dispose();
    super.dispose();
  }

  double? _lerpNullable(double? a, double? b, double t) {
    if (a == null || b == null) return b;
    return a + (b - a) * t;
  }

  @override
  Widget build(BuildContext context) {
    if (FlawlessMotionResolver.isReducedMotion(context)) {
      return _buildSurface(
        width: widget.width,
        height: widget.height,
        borderRadius: widget.borderRadius,
        padding: widget.padding,
      );
    }

    return FlawlessMotionBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return _buildSurface(
            width: _curWidth,
            height: _curHeight,
            borderRadius: _curRadius,
            padding: _curPadding,
          );
        },
      ),
    );
  }

  Widget _buildSurface({
    required double? width,
    required double? height,
    required BorderRadius borderRadius,
    required EdgeInsetsGeometry padding,
  }) {
    final baseDecoration = widget.decoration;
    final effectiveDecoration = baseDecoration?.copyWith(
      borderRadius: borderRadius,
    );

    return Container(
      width: width,
      height: height,
      alignment: widget.alignment,
      decoration: effectiveDecoration,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isAnimating = _controller.isAnimating;
            final layoutW =
                isAnimating && _fromWidth != null && _toWidth != null
                    ? math.max(_fromWidth!, _toWidth!)
                    : _toWidth;
            final layoutH =
                isAnimating && _fromHeight != null && _toHeight != null
                    ? math.max(_fromHeight!, _toHeight!)
                    : _toHeight;
            final maxW = layoutW ?? constraints.maxWidth;
            final maxH = layoutH ?? constraints.maxHeight;
            if (!maxW.isFinite || !maxH.isFinite) {
              return Padding(
                padding: padding,
                child: widget.child,
              );
            }
            return OverflowBox(
              alignment: widget.alignment,
              minWidth: 0,
              maxWidth: maxW,
              minHeight: 0,
              maxHeight: maxH,
              child: SizedBox(
                width: layoutW,
                height: layoutH,
                child: Padding(
                  padding: padding,
                  child: widget.child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
