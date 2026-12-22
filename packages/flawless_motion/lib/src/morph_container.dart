import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'motion_scope.dart';
import 'spring_builder.dart';

/// Spring-driven container that smoothly morphs its dimensions, corner radius,
/// and padding using velocity-preserving physics.
///
/// Designed for concentric pill-to-sheet morphs, expanding cards, and fluid
/// adaptive controls while staying isolated inside a [RepaintBoundary].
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

class _FlawlessMorphContainerState extends State<FlawlessMorphContainer> {
  double? _fromWidth;
  double? _toWidth;
  double? _fromHeight;
  double? _toHeight;
  late BorderRadius _fromRadius;
  late BorderRadius _toRadius;
  late EdgeInsets _fromPadding;
  late EdgeInsets _toPadding;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _fromWidth = widget.width;
    _toWidth = widget.width;
    _fromHeight = widget.height;
    _toHeight = widget.height;
    _fromRadius = widget.borderRadius;
    _toRadius = widget.borderRadius;
    _fromPadding = widget.padding.resolve(TextDirection.ltr);
    _toPadding = _fromPadding;
  }

  @override
  void didUpdateWidget(covariant FlawlessMorphContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextPadding = widget.padding.resolve(TextDirection.ltr);
    final changed = widget.width != oldWidget.width ||
        widget.height != oldWidget.height ||
        widget.borderRadius != oldWidget.borderRadius ||
        nextPadding != _toPadding;

    if (changed) {
      _fromWidth = _toWidth;
      _toWidth = widget.width;
      _fromHeight = _toHeight;
      _toHeight = widget.height;
      _fromRadius = _toRadius;
      _toRadius = widget.borderRadius;
      _fromPadding = _toPadding;
      _toPadding = nextPadding;
      _generation++;
    }
  }

  double? _lerpNullable(double? a, double? b, double t) {
    if (a == null || b == null) return b;
    return a + (b - a) * t;
  }

  @override
  Widget build(BuildContext context) {
    final springSpec =
        widget.spring ?? FlawlessMotionResolver.tokensOf(context).springGentle;

    if (FlawlessMotionResolver.isReducedMotion(context)) {
      return _buildSurface(
        width: widget.width,
        height: widget.height,
        borderRadius: widget.borderRadius,
        padding: widget.padding,
      );
    }

    return FlawlessMotionBoundary(
      child: FlawlessSpringBuilder(
        key: ValueKey(_generation),
        initialValue: _generation == 0 ? 1.0 : 0.0,
        target: 1.0,
        spring: springSpec,
        builder: (context, progress, _) {
          final clamped = progress.clamp(0.0, 1.35);
          final w = _lerpNullable(_fromWidth, _toWidth, progress);
          final h = _lerpNullable(_fromHeight, _toHeight, progress);
          final radius = BorderRadius.lerp(
                _fromRadius,
                _toRadius,
                clamped.clamp(0.0, 1.0),
              ) ??
              _toRadius;
          final pad = EdgeInsets.lerp(
                _fromPadding,
                _toPadding,
                clamped.clamp(0.0, 1.0),
              ) ??
              _toPadding;

          return _buildSurface(
            width: w != null && w < 0 ? 0 : w,
            height: h != null && h < 0 ? 0 : h,
            borderRadius: radius,
            padding: pad,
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
        child: Padding(
          padding: padding,
          child: widget.child,
        ),
      ),
    );
  }
}
