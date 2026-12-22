import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'motion_scope.dart';
import 'spring_physics.dart';

/// Interruptible, velocity-preserving physics animator for scalar values.
///
/// Whenever [target] changes mid-flight, the current velocity is preserved and
/// carried seamlessly into the new `SpringSimulation` trajectory. Under reduced
/// motion, the value snaps immediately to [target].
class FlawlessSpringBuilder extends StatefulWidget {
  /// Desired target value.
  final double target;

  /// Optional starting value used only on the first build.
  ///
  /// Defaults to [target] when omitted.
  final double? initialValue;

  /// Optional spring specification override.
  ///
  /// Defaults to the active design system's `motion.springStandard`.
  final FlawlessSpringSpec? spring;

  /// Builds the subtree for the current animated value.
  final Widget Function(BuildContext context, double value, Widget? child)
      builder;

  /// Optional static child passed through to [builder] to avoid rebuilds.
  final Widget? child;

  /// Optional callback invoked when the spring settles at [target].
  final VoidCallback? onEnd;

  /// Creates a velocity-preserving spring value animator.
  const FlawlessSpringBuilder({
    super.key,
    required this.target,
    required this.builder,
    this.initialValue,
    this.spring,
    this.child,
    this.onEnd,
  });

  @override
  State<FlawlessSpringBuilder> createState() => _FlawlessSpringBuilderState();
}

class _FlawlessSpringBuilderState extends State<FlawlessSpringBuilder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _lastTarget = 0.0;

  @override
  void initState() {
    super.initState();
    final start = widget.initialValue ?? widget.target;
    _lastTarget = widget.target;
    _controller = AnimationController.unbounded(
      vsync: this,
      value: start,
    );

    if (start != widget.target) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _animateTo(widget.target);
      });
    }
  }

  @override
  void didUpdateWidget(covariant FlawlessSpringBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.target != _lastTarget) {
      _lastTarget = widget.target;
      _animateTo(widget.target);
    }
  }

  void _animateTo(double target) {
    if (FlawlessMotionResolver.isReducedMotion(context)) {
      _controller.stop();
      _controller.value = target;
      widget.onEnd?.call();
      return;
    }

    final spec = widget.spring ??
        FlawlessMotionResolver.tokensOf(context).springStandard;
    final simulation = FlawlessSpring(spec).createSimulation(
      start: _controller.value,
      end: target,
      velocity: _controller.velocity,
    );

    _controller.animateWith(simulation).whenComplete(() {
      if (mounted && (_controller.value - widget.target).abs() < 0.01) {
        widget.onEnd?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FlawlessMotionResolver.isReducedMotion(context)) {
      return widget.builder(context, widget.target, widget.child);
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) =>
          widget.builder(context, _controller.value, child),
    );
  }
}
