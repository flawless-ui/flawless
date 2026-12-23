/// Typed corner-radius design tokens aligned with W3C DTCG conventions.
library;

import 'token_interpolation.dart';

/// Semantic corner-radius scale in logical pixels.
class FlawlessRadiusScale {
  /// Zero rounding (sharp corners).
  final double none;

  /// Extra-small corner radius.
  final double xs;

  /// Small corner radius.
  final double sm;

  /// Medium default corner radius.
  final double md;

  /// Large corner radius.
  final double lg;

  /// Extra-large corner radius.
  final double xl;

  /// Double-extra-large corner radius for prominent cards and sheets.
  final double xxl;

  /// Full pill/circular corner radius.
  final double full;

  /// Creates a corner-radius token scale.
  const FlawlessRadiusScale({
    required this.none,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.full,
  });

  /// Standard balanced corner-radius scale.
  static const FlawlessRadiusScale standard = FlawlessRadiusScale(
    none: 0,
    xs: 4,
    sm: 8,
    md: 12,
    lg: 18,
    xl: 24,
    xxl: 32,
    full: 999,
  );

  /// Linearly interpolates between two [FlawlessRadiusScale] instances.
  static FlawlessRadiusScale lerp(
    FlawlessRadiusScale a,
    FlawlessRadiusScale b,
    double t,
  ) {
    return FlawlessRadiusScale(
      none: lerpDoubleValue(a.none, b.none, t),
      xs: lerpDoubleValue(a.xs, b.xs, t),
      sm: lerpDoubleValue(a.sm, b.sm, t),
      md: lerpDoubleValue(a.md, b.md, t),
      lg: lerpDoubleValue(a.lg, b.lg, t),
      xl: lerpDoubleValue(a.xl, b.xl, t),
      xxl: lerpDoubleValue(a.xxl, b.xxl, t),
      full: lerpDoubleValue(a.full, b.full, t),
    );
  }

  /// Returns a copy with the specified values replaced.
  FlawlessRadiusScale copyWith({
    double? none,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? full,
  }) {
    return FlawlessRadiusScale(
      none: none ?? this.none,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      full: full ?? this.full,
    );
  }

  /// Serializes this scale to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'none': none,
        'xs': xs,
        'sm': sm,
        'md': md,
        'lg': lg,
        'xl': xl,
        'xxl': xxl,
        'full': full,
      };

  /// Deserializes a [FlawlessRadiusScale] from a JSON map.
  factory FlawlessRadiusScale.fromJson(Map<String, dynamic> json) {
    return FlawlessRadiusScale(
      none: (json['none'] as num).toDouble(),
      xs: (json['xs'] as num).toDouble(),
      sm: (json['sm'] as num).toDouble(),
      md: (json['md'] as num).toDouble(),
      lg: (json['lg'] as num).toDouble(),
      xl: (json['xl'] as num).toDouble(),
      xxl: (json['xxl'] as num).toDouble(),
      full: (json['full'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessRadiusScale &&
          none == other.none &&
          xs == other.xs &&
          sm == other.sm &&
          md == other.md &&
          lg == other.lg &&
          xl == other.xl &&
          xxl == other.xxl &&
          full == other.full;

  @override
  int get hashCode => Object.hash(none, xs, sm, md, lg, xl, xxl, full);
}
