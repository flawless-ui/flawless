/// Typed spring-physics and motion tokens aligned with W3C DTCG.
library;

import '../contracts/motion_contract.dart';

/// Pure-Dart spring physics specification compatible with Flutter
/// `SpringDescription` and other physics engines.
class FlawlessSpringSpec {
  /// Mass of the simulated object.
  final double mass;

  /// Spring stiffness constant.
  final double stiffness;

  /// Damping coefficient controlling oscillation decay.
  final double damping;

  /// Creates a spring physics specification.
  const FlawlessSpringSpec({
    required this.mass,
    required this.stiffness,
    required this.damping,
  });

  /// Balanced general-purpose spring (ζ ≈ 0.94, ~380ms settle).
  static const FlawlessSpringSpec standard = FlawlessSpringSpec(
    mass: 1.0,
    stiffness: 220.0,
    damping: 28.0,
  );

  /// Crisp, lightly underdamped spring for responsive UI controls (ζ ≈ 0.75, ~190ms settle).
  static const FlawlessSpringSpec snappy = FlawlessSpringSpec(
    mass: 1.0,
    stiffness: 520.0,
    damping: 34.0,
  );

  /// Smooth, unhurried spring for large surfaces and modal transitions (ζ ≈ 0.93, ~680ms settle).
  static const FlawlessSpringSpec gentle = FlawlessSpringSpec(
    mass: 1.0,
    stiffness: 65.0,
    damping: 15.0,
  );

  /// Expressive spring with noticeable tactile bounce (ζ ≈ 0.41).
  static const FlawlessSpringSpec bouncy = FlawlessSpringSpec(
    mass: 1.0,
    stiffness: 340.0,
    damping: 15.0,
  );

  /// High-stiffness critically damped spring for instant, zero-overshoot micro-snaps (ζ ≈ 1.00, ~105ms to 90%).
  static const FlawlessSpringSpec stiff = FlawlessSpringSpec(
    mass: 1.0,
    stiffness: 1400.0,
    damping: 75.0,
  );

  /// Returns a copy with the specified values replaced.
  FlawlessSpringSpec copyWith({
    double? mass,
    double? stiffness,
    double? damping,
  }) {
    return FlawlessSpringSpec(
      mass: mass ?? this.mass,
      stiffness: stiffness ?? this.stiffness,
      damping: damping ?? this.damping,
    );
  }

  /// Serializes this spring spec to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'mass': mass,
        'stiffness': stiffness,
        'damping': damping,
      };

  /// Deserializes a [FlawlessSpringSpec] from a JSON map.
  factory FlawlessSpringSpec.fromJson(Map<String, dynamic> json) {
    return FlawlessSpringSpec(
      mass: (json['mass'] as num).toDouble(),
      stiffness: (json['stiffness'] as num).toDouble(),
      damping: (json['damping'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessSpringSpec &&
          mass == other.mass &&
          stiffness == other.stiffness &&
          damping == other.damping;

  @override
  int get hashCode => Object.hash(mass, stiffness, damping);
}

/// Complete typed motion token bundle implementing [FlawlessMotion].
class FlawlessMotionTokens implements FlawlessMotion {
  @override
  final Duration fast;

  @override
  final Duration normal;

  @override
  final Duration slow;

  @override
  final String easingStandard;

  @override
  final String easingDecelerate;

  @override
  final String easingAccelerate;

  /// Default general-purpose spring.
  final FlawlessSpringSpec springStandard;

  /// Responsive spring for micro-interactions.
  final FlawlessSpringSpec springSnappy;

  /// Calm spring for sheets, drawers, and layout morphs.
  final FlawlessSpringSpec springGentle;

  /// Playful spring for expressive tactile feedback.
  final FlawlessSpringSpec springBouncy;

  /// Scale factor applied while an interactive control is pressed.
  final double pressScale;

  /// Duration used when compressing into the pressed state.
  final Duration pressDuration;

  /// Duration used when springing back from the pressed state.
  final Duration releaseDuration;

  /// Creates a typed motion token bundle.
  const FlawlessMotionTokens({
    required this.fast,
    required this.normal,
    required this.slow,
    required this.easingStandard,
    required this.easingDecelerate,
    required this.easingAccelerate,
    required this.springStandard,
    required this.springSnappy,
    required this.springGentle,
    required this.springBouncy,
    required this.pressScale,
    required this.pressDuration,
    required this.releaseDuration,
  });

  /// Standard balanced motion token bundle.
  static const FlawlessMotionTokens standard = FlawlessMotionTokens(
    fast: Duration(milliseconds: 160),
    normal: Duration(milliseconds: 280),
    slow: Duration(milliseconds: 420),
    easingStandard: 'standard',
    easingDecelerate: 'decelerate',
    easingAccelerate: 'accelerate',
    springStandard: FlawlessSpringSpec.standard,
    springSnappy: FlawlessSpringSpec.snappy,
    springGentle: FlawlessSpringSpec.gentle,
    springBouncy: FlawlessSpringSpec.bouncy,
    pressScale: 0.965,
    pressDuration: Duration(milliseconds: 110),
    releaseDuration: Duration(milliseconds: 240),
  );

  /// Returns a copy with the specified values replaced.
  FlawlessMotionTokens copyWith({
    Duration? fast,
    Duration? normal,
    Duration? slow,
    String? easingStandard,
    String? easingDecelerate,
    String? easingAccelerate,
    FlawlessSpringSpec? springStandard,
    FlawlessSpringSpec? springSnappy,
    FlawlessSpringSpec? springGentle,
    FlawlessSpringSpec? springBouncy,
    double? pressScale,
    Duration? pressDuration,
    Duration? releaseDuration,
  }) {
    return FlawlessMotionTokens(
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      slow: slow ?? this.slow,
      easingStandard: easingStandard ?? this.easingStandard,
      easingDecelerate: easingDecelerate ?? this.easingDecelerate,
      easingAccelerate: easingAccelerate ?? this.easingAccelerate,
      springStandard: springStandard ?? this.springStandard,
      springSnappy: springSnappy ?? this.springSnappy,
      springGentle: springGentle ?? this.springGentle,
      springBouncy: springBouncy ?? this.springBouncy,
      pressScale: pressScale ?? this.pressScale,
      pressDuration: pressDuration ?? this.pressDuration,
      releaseDuration: releaseDuration ?? this.releaseDuration,
    );
  }

  /// Serializes this motion token bundle to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'fastMs': fast.inMilliseconds,
        'normalMs': normal.inMilliseconds,
        'slowMs': slow.inMilliseconds,
        'easingStandard': easingStandard,
        'easingDecelerate': easingDecelerate,
        'easingAccelerate': easingAccelerate,
        'springStandard': springStandard.toJson(),
        'springSnappy': springSnappy.toJson(),
        'springGentle': springGentle.toJson(),
        'springBouncy': springBouncy.toJson(),
        'pressScale': pressScale,
        'pressDurationMs': pressDuration.inMilliseconds,
        'releaseDurationMs': releaseDuration.inMilliseconds,
      };

  /// Deserializes a [FlawlessMotionTokens] from a JSON map.
  factory FlawlessMotionTokens.fromJson(Map<String, dynamic> json) {
    return FlawlessMotionTokens(
      fast: Duration(milliseconds: json['fastMs'] as int),
      normal: Duration(milliseconds: json['normalMs'] as int),
      slow: Duration(milliseconds: json['slowMs'] as int),
      easingStandard: json['easingStandard'] as String,
      easingDecelerate: json['easingDecelerate'] as String,
      easingAccelerate: json['easingAccelerate'] as String,
      springStandard: FlawlessSpringSpec.fromJson(
        json['springStandard'] as Map<String, dynamic>,
      ),
      springSnappy: FlawlessSpringSpec.fromJson(
        json['springSnappy'] as Map<String, dynamic>,
      ),
      springGentle: FlawlessSpringSpec.fromJson(
        json['springGentle'] as Map<String, dynamic>,
      ),
      springBouncy: FlawlessSpringSpec.fromJson(
        json['springBouncy'] as Map<String, dynamic>,
      ),
      pressScale: (json['pressScale'] as num).toDouble(),
      pressDuration: Duration(milliseconds: json['pressDurationMs'] as int),
      releaseDuration: Duration(milliseconds: json['releaseDurationMs'] as int),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessMotionTokens &&
          fast == other.fast &&
          normal == other.normal &&
          slow == other.slow &&
          easingStandard == other.easingStandard &&
          easingDecelerate == other.easingDecelerate &&
          easingAccelerate == other.easingAccelerate &&
          springStandard == other.springStandard &&
          springSnappy == other.springSnappy &&
          springGentle == other.springGentle &&
          springBouncy == other.springBouncy &&
          pressScale == other.pressScale &&
          pressDuration == other.pressDuration &&
          releaseDuration == other.releaseDuration;

  @override
  int get hashCode => Object.hash(
        fast,
        normal,
        slow,
        easingStandard,
        easingDecelerate,
        easingAccelerate,
        springStandard,
        springSnappy,
        springGentle,
        springBouncy,
        pressScale,
        pressDuration,
        releaseDuration,
      );
}
