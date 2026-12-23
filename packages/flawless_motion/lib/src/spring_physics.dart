import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/physics.dart';

/// Bridges pure-Dart [FlawlessSpringSpec] definitions to Flutter physics
/// simulations and curves.
class FlawlessSpring {
  /// The underlying pure-Dart spring physics parameters.
  final FlawlessSpringSpec spec;

  /// Creates a spring wrapper from [spec].
  const FlawlessSpring(this.spec);

  /// Balanced general-purpose spring.
  static const FlawlessSpring standard =
      FlawlessSpring(FlawlessSpringSpec.standard);

  /// Crisp, low-overshoot spring for responsive controls.
  static const FlawlessSpring snappy =
      FlawlessSpring(FlawlessSpringSpec.snappy);

  /// Smooth, calm spring for large surfaces and modal transitions.
  static const FlawlessSpring gentle =
      FlawlessSpring(FlawlessSpringSpec.gentle);

  /// Expressive spring with noticeable tactile bounce.
  static const FlawlessSpring bouncy =
      FlawlessSpring(FlawlessSpringSpec.bouncy);

  /// High-stiffness spring for minimal-overshoot settling.
  static const FlawlessSpring stiff = FlawlessSpring(FlawlessSpringSpec.stiff);

  /// Converts this spring specification into a Flutter [SpringDescription].
  SpringDescription toDescription() {
    return SpringDescription(
      mass: spec.mass,
      stiffness: spec.stiffness,
      damping: spec.damping,
    );
  }

  /// Creates a [SpringSimulation] moving from [start] to [end] carrying
  /// [velocity] seamlessly into the trajectory.
  SpringSimulation createSimulation({
    required double start,
    required double end,
    double velocity = 0.0,
    Tolerance tolerance = const Tolerance(distance: 0.001, velocity: 0.001),
  }) {
    return SpringSimulation(
      toDescription(),
      start,
      end,
      velocity,
      tolerance: tolerance,
    );
  }

  /// Returns a [Curve] driven by this spring simulation.
  Curve toCurve({double durationSeconds = 1.0}) {
    return FlawlessSpringCurve(
      spec: spec,
      durationSeconds: durationSeconds,
    );
  }
}

/// A [Curve] backed directly by a Newtonian [SpringSimulation].
class FlawlessSpringCurve extends Curve {
  /// Spring parameters used to evaluate the curve.
  final FlawlessSpringSpec spec;

  /// Nominal simulation window in seconds mapped to `t == 1.0`.
  final double durationSeconds;

  late final SpringSimulation _simulation;

  /// Creates a spring-driven curve.
  FlawlessSpringCurve({
    this.spec = FlawlessSpringSpec.standard,
    this.durationSeconds = 1.0,
  }) : _simulation =
            FlawlessSpring(spec).createSimulation(start: 0.0, end: 1.0);

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    return _simulation.x(t * durationSeconds);
  }
}
