/// Unified W3C DTCG-aligned design token bundle for Flawless.
library;

import 'elevation_tokens.dart';
import 'layout_tokens.dart';
import 'opacity_tokens.dart';
import 'radius_tokens.dart';
import 'spring_tokens.dart';
import 'surface_tokens.dart';

/// Serializable, pure-Dart bundle of typed W3C DTCG-aligned design tokens.
///
/// Serves as the shared token contract across runtime rendering, visual
/// editors, CLI propagation, and schema-validated IR serialization.
class FlawlessDesignTokens {
  /// Semantic version of the token schema.
  final String schemaVersion;

  /// Corner-radius scale.
  final FlawlessRadiusScale radius;

  /// Opacity scale.
  final FlawlessOpacityScale opacity;

  /// Layered elevation shadow scale.
  final FlawlessElevationScale elevation;

  /// Default surface material, blur, border, and specular rim tokens.
  final FlawlessSurfaceTokens surface;

  /// Duration, easing, and spring-physics motion tokens.
  final FlawlessMotionTokens motion;

  /// Responsive device breakpoint scale.
  final FlawlessBreakpointScale breakpoints;

  /// Default visual spacing density.
  final FlawlessDensity density;

  /// Creates a unified design token bundle.
  const FlawlessDesignTokens({
    this.schemaVersion = '1.0.0',
    required this.radius,
    required this.opacity,
    required this.elevation,
    required this.surface,
    required this.motion,
    required this.breakpoints,
    this.density = FlawlessDensity.comfortable,
  });

  /// Standard default token bundle.
  static const FlawlessDesignTokens standard = FlawlessDesignTokens(
    radius: FlawlessRadiusScale.standard,
    opacity: FlawlessOpacityScale.standard,
    elevation: FlawlessElevationScale.standard,
    surface: FlawlessSurfaceTokens.solid,
    motion: FlawlessMotionTokens.standard,
    breakpoints: FlawlessBreakpointScale.standard,
    density: FlawlessDensity.comfortable,
  );

  /// Linearly interpolates between two [FlawlessDesignTokens] bundles.
  ///
  /// Continuous visual token groups (`radius`, `opacity`, `elevation`, and
  /// `surface`) interpolate smoothly across `0.0..1.0`, while discrete groups
  /// (`motion`, `breakpoints`, `density`, and `schemaVersion`) step at
  /// `t < 0.5`.
  static FlawlessDesignTokens lerp(
    FlawlessDesignTokens a,
    FlawlessDesignTokens b,
    double t,
  ) {
    if (t <= 0.0) return a;
    if (t >= 1.0) return b;
    return FlawlessDesignTokens(
      schemaVersion: t < 0.5 ? a.schemaVersion : b.schemaVersion,
      radius: FlawlessRadiusScale.lerp(a.radius, b.radius, t),
      opacity: FlawlessOpacityScale.lerp(a.opacity, b.opacity, t),
      elevation: FlawlessElevationScale.lerp(a.elevation, b.elevation, t),
      surface: FlawlessSurfaceTokens.lerp(a.surface, b.surface, t),
      motion: t < 0.5 ? a.motion : b.motion,
      breakpoints: t < 0.5 ? a.breakpoints : b.breakpoints,
      density: t < 0.5 ? a.density : b.density,
    );
  }

  /// Returns a copy with the specified token groups replaced.
  FlawlessDesignTokens copyWith({
    String? schemaVersion,
    FlawlessRadiusScale? radius,
    FlawlessOpacityScale? opacity,
    FlawlessElevationScale? elevation,
    FlawlessSurfaceTokens? surface,
    FlawlessMotionTokens? motion,
    FlawlessBreakpointScale? breakpoints,
    FlawlessDensity? density,
  }) {
    return FlawlessDesignTokens(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      radius: radius ?? this.radius,
      opacity: opacity ?? this.opacity,
      elevation: elevation ?? this.elevation,
      surface: surface ?? this.surface,
      motion: motion ?? this.motion,
      breakpoints: breakpoints ?? this.breakpoints,
      density: density ?? this.density,
    );
  }

  /// Serializes this token bundle to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'radius': radius.toJson(),
        'opacity': opacity.toJson(),
        'elevation': elevation.toJson(),
        'surface': surface.toJson(),
        'motion': motion.toJson(),
        'breakpoints': breakpoints.toJson(),
        'density': density.name,
      };

  /// Deserializes a [FlawlessDesignTokens] bundle from a JSON map.
  factory FlawlessDesignTokens.fromJson(Map<String, dynamic> json) {
    final densityName = json['density'] as String?;
    final density = FlawlessDensity.values.firstWhere(
      (e) => e.name == densityName,
      orElse: () => FlawlessDensity.comfortable,
    );

    return FlawlessDesignTokens(
      schemaVersion: json['schemaVersion'] as String? ?? '1.0.0',
      radius: FlawlessRadiusScale.fromJson(
        json['radius'] as Map<String, dynamic>,
      ),
      opacity: FlawlessOpacityScale.fromJson(
        json['opacity'] as Map<String, dynamic>,
      ),
      elevation: FlawlessElevationScale.fromJson(
        json['elevation'] as Map<String, dynamic>,
      ),
      surface: FlawlessSurfaceTokens.fromJson(
        json['surface'] as Map<String, dynamic>,
      ),
      motion: FlawlessMotionTokens.fromJson(
        json['motion'] as Map<String, dynamic>,
      ),
      breakpoints: FlawlessBreakpointScale.fromJson(
        json['breakpoints'] as Map<String, dynamic>,
      ),
      density: density,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessDesignTokens &&
          schemaVersion == other.schemaVersion &&
          radius == other.radius &&
          opacity == other.opacity &&
          elevation == other.elevation &&
          surface == other.surface &&
          motion == other.motion &&
          breakpoints == other.breakpoints &&
          density == other.density;

  @override
  int get hashCode => Object.hash(
        schemaVersion,
        radius,
        opacity,
        elevation,
        surface,
        motion,
        breakpoints,
        density,
      );
}
