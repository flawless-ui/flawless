/// Typed elevation and layered shadow tokens aligned with W3C DTCG.
library;

import 'token_interpolation.dart';

/// Describes a single box-shadow layer independent of any UI framework.
class FlawlessShadowLayer {
  /// Base hex color string (for example `#0F172A`).
  final String color;

  /// Opacity normalized between `0.0` and `1.0`.
  final double opacity;

  /// Blur radius in logical pixels.
  final double blurRadius;

  /// Spread radius in logical pixels.
  final double spreadRadius;

  /// Horizontal offset in logical pixels.
  final double offsetX;

  /// Vertical offset in logical pixels.
  final double offsetY;

  /// Creates a shadow layer definition.
  const FlawlessShadowLayer({
    required this.color,
    required this.opacity,
    required this.blurRadius,
    this.spreadRadius = 0.0,
    this.offsetX = 0.0,
    required this.offsetY,
  });

  /// Linearly interpolates between two [FlawlessShadowLayer] instances.
  static FlawlessShadowLayer lerp(
    FlawlessShadowLayer a,
    FlawlessShadowLayer b,
    double t,
  ) {
    return FlawlessShadowLayer(
      color: lerpHexColor(a.color, b.color, t),
      opacity: lerpDoubleValue(a.opacity, b.opacity, t).clamp(0.0, 1.0),
      blurRadius: lerpDoubleValue(a.blurRadius, b.blurRadius, t),
      spreadRadius: lerpDoubleValue(a.spreadRadius, b.spreadRadius, t),
      offsetX: lerpDoubleValue(a.offsetX, b.offsetX, t),
      offsetY: lerpDoubleValue(a.offsetY, b.offsetY, t),
    );
  }

  /// Returns a copy with the specified values replaced.
  FlawlessShadowLayer copyWith({
    String? color,
    double? opacity,
    double? blurRadius,
    double? spreadRadius,
    double? offsetX,
    double? offsetY,
  }) {
    return FlawlessShadowLayer(
      color: color ?? this.color,
      opacity: opacity ?? this.opacity,
      blurRadius: blurRadius ?? this.blurRadius,
      spreadRadius: spreadRadius ?? this.spreadRadius,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
    );
  }

  /// Serializes this shadow layer to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'color': color,
        'opacity': opacity,
        'blurRadius': blurRadius,
        'spreadRadius': spreadRadius,
        'offsetX': offsetX,
        'offsetY': offsetY,
      };

  /// Deserializes a [FlawlessShadowLayer] from a JSON map.
  factory FlawlessShadowLayer.fromJson(Map<String, dynamic> json) {
    return FlawlessShadowLayer(
      color: json['color'] as String,
      opacity: (json['opacity'] as num).toDouble(),
      blurRadius: (json['blurRadius'] as num).toDouble(),
      spreadRadius: (json['spreadRadius'] as num?)?.toDouble() ?? 0.0,
      offsetX: (json['offsetX'] as num?)?.toDouble() ?? 0.0,
      offsetY: (json['offsetY'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessShadowLayer &&
          color == other.color &&
          opacity == other.opacity &&
          blurRadius == other.blurRadius &&
          spreadRadius == other.spreadRadius &&
          offsetX == other.offsetX &&
          offsetY == other.offsetY;

  @override
  int get hashCode =>
      Object.hash(color, opacity, blurRadius, spreadRadius, offsetX, offsetY);
}

/// Semantic elevation scale composed of layered ambient and contact shadows.
class FlawlessElevationScale {
  /// Flat surface with no shadow.
  final List<FlawlessShadowLayer> none;

  /// Subtle hairline lift.
  final List<FlawlessShadowLayer> xs;

  /// Low elevation for interactive pills and small controls.
  final List<FlawlessShadowLayer> sm;

  /// Default elevation for cards and containers.
  final List<FlawlessShadowLayer> md;

  /// High elevation for floating navigation and menus.
  final List<FlawlessShadowLayer> lg;

  /// Maximum elevation for modal sheets and dialogs.
  final List<FlawlessShadowLayer> xl;

  /// Creates an elevation scale.
  const FlawlessElevationScale({
    required this.none,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
  });

  /// Soft diffuse elevation scale suitable for modern layered interfaces.
  static const FlawlessElevationScale standard = FlawlessElevationScale(
    none: [],
    xs: [
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.02,
        blurRadius: 6,
        offsetY: 2,
      ),
    ],
    sm: [
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.045,
        blurRadius: 16,
        offsetY: 6,
      ),
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.02,
        blurRadius: 6,
        offsetY: 2,
      ),
    ],
    md: [
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.04,
        blurRadius: 36,
        offsetY: 14,
      ),
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.022,
        blurRadius: 8,
        offsetY: 2,
      ),
    ],
    lg: [
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.08,
        blurRadius: 42,
        offsetY: 18,
      ),
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.04,
        blurRadius: 12,
        offsetY: 4,
      ),
    ],
    xl: [
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.14,
        blurRadius: 56,
        offsetY: 24,
      ),
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.06,
        blurRadius: 16,
        offsetY: 6,
      ),
    ],
  );

  /// Linearly interpolates between two [FlawlessElevationScale] instances.
  static FlawlessElevationScale lerp(
    FlawlessElevationScale a,
    FlawlessElevationScale b,
    double t,
  ) {
    return FlawlessElevationScale(
      none: lerpShadowLayers(a.none, b.none, t),
      xs: lerpShadowLayers(a.xs, b.xs, t),
      sm: lerpShadowLayers(a.sm, b.sm, t),
      md: lerpShadowLayers(a.md, b.md, t),
      lg: lerpShadowLayers(a.lg, b.lg, t),
      xl: lerpShadowLayers(a.xl, b.xl, t),
    );
  }

  /// Returns a copy with the specified elevation tiers replaced.
  FlawlessElevationScale copyWith({
    List<FlawlessShadowLayer>? none,
    List<FlawlessShadowLayer>? xs,
    List<FlawlessShadowLayer>? sm,
    List<FlawlessShadowLayer>? md,
    List<FlawlessShadowLayer>? lg,
    List<FlawlessShadowLayer>? xl,
  }) {
    return FlawlessElevationScale(
      none: none ?? this.none,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
    );
  }

  /// Serializes this elevation scale to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'none': none.map((e) => e.toJson()).toList(),
        'xs': xs.map((e) => e.toJson()).toList(),
        'sm': sm.map((e) => e.toJson()).toList(),
        'md': md.map((e) => e.toJson()).toList(),
        'lg': lg.map((e) => e.toJson()).toList(),
        'xl': xl.map((e) => e.toJson()).toList(),
      };

  /// Deserializes a [FlawlessElevationScale] from a JSON map.
  factory FlawlessElevationScale.fromJson(Map<String, dynamic> json) {
    List<FlawlessShadowLayer> parseList(String key) {
      final raw = json[key] as List<dynamic>? ?? const [];
      return raw
          .map((e) => FlawlessShadowLayer.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return FlawlessElevationScale(
      none: parseList('none'),
      xs: parseList('xs'),
      sm: parseList('sm'),
      md: parseList('md'),
      lg: parseList('lg'),
      xl: parseList('xl'),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessElevationScale &&
          _listEquals(none, other.none) &&
          _listEquals(xs, other.xs) &&
          _listEquals(sm, other.sm) &&
          _listEquals(md, other.md) &&
          _listEquals(lg, other.lg) &&
          _listEquals(xl, other.xl);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(none),
        Object.hashAll(xs),
        Object.hashAll(sm),
        Object.hashAll(md),
        Object.hashAll(lg),
        Object.hashAll(xl),
      );
}

/// Linearly interpolates two lists of [FlawlessShadowLayer]s, padding the
/// shorter list with transparent zero-blur layers matching the counterpart's
/// color.
List<FlawlessShadowLayer> lerpShadowLayers(
  List<FlawlessShadowLayer> a,
  List<FlawlessShadowLayer> b,
  double t,
) {
  final maxLength = a.length > b.length ? a.length : b.length;
  if (maxLength == 0) return const [];
  return List<FlawlessShadowLayer>.generate(maxLength, (i) {
    final layerA = i < a.length
        ? a[i]
        : FlawlessShadowLayer(
            color: b[i].color,
            opacity: 0.0,
            blurRadius: 0.0,
            spreadRadius: 0.0,
            offsetX: b[i].offsetX,
            offsetY: b[i].offsetY,
          );
    final layerB = i < b.length
        ? b[i]
        : FlawlessShadowLayer(
            color: a[i].color,
            opacity: 0.0,
            blurRadius: 0.0,
            spreadRadius: 0.0,
            offsetX: a[i].offsetX,
            offsetY: a[i].offsetY,
          );
    return FlawlessShadowLayer.lerp(layerA, layerB, t);
  });
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
