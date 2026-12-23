/// Typed surface, border, blur, and optical rim tokens aligned with W3C DTCG.
library;

import 'elevation_tokens.dart';
import 'token_interpolation.dart';

/// Material treatment applied to a UI surface.
enum FlawlessSurfaceTreatment {
  /// Opaque solid surface (e.g., Material 3).
  solid,

  /// Frosted diffusing glass surface with soft specular highlights.
  frosted,

  /// Lightweight translucent surface with minimal diffusion.
  translucent,

  /// High-clarity refractive liquid glass surface.
  liquid,

  /// Soft extruded surface using paired highlight and shade elevation.
  neumorphic,
}

/// Structural border token definition.
class FlawlessBorderTokens {
  /// Border hex color string.
  final String color;

  /// Border stroke width in logical pixels.
  final double width;

  /// Border opacity normalized between `0.0` and `1.0`.
  final double opacity;

  /// Creates a border token definition.
  const FlawlessBorderTokens({
    required this.color,
    required this.width,
    required this.opacity,
  });

  /// Linearly interpolates between two [FlawlessBorderTokens] instances.
  static FlawlessBorderTokens lerp(
    FlawlessBorderTokens a,
    FlawlessBorderTokens b,
    double t,
  ) {
    return FlawlessBorderTokens(
      color: lerpHexColor(a.color, b.color, t),
      width: lerpDoubleValue(a.width, b.width, t),
      opacity: lerpDoubleValue(a.opacity, b.opacity, t).clamp(0.0, 1.0),
    );
  }

  /// Returns a copy with the specified values replaced.
  FlawlessBorderTokens copyWith({
    String? color,
    double? width,
    double? opacity,
  }) {
    return FlawlessBorderTokens(
      color: color ?? this.color,
      width: width ?? this.width,
      opacity: opacity ?? this.opacity,
    );
  }

  /// Serializes this border token to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'color': color,
        'width': width,
        'opacity': opacity,
      };

  /// Deserializes a [FlawlessBorderTokens] from a JSON map.
  factory FlawlessBorderTokens.fromJson(Map<String, dynamic> json) {
    return FlawlessBorderTokens(
      color: json['color'] as String,
      width: (json['width'] as num).toDouble(),
      opacity: (json['opacity'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessBorderTokens &&
          color == other.color &&
          width == other.width &&
          opacity == other.opacity;

  @override
  int get hashCode => Object.hash(color, width, opacity);
}

/// Directional optical specular rim tokens for glass and luminous surfaces.
class FlawlessSpecularRimTokens {
  /// Primary highlight hex color along the upper edge and shoulders.
  final String topColor;

  /// Highlight opacity at the top edge (`0.0` to `1.0`).
  final double topOpacity;

  /// Secondary refracted hex color along the lower edge.
  final String bottomColor;

  /// Opacity at the lower edge (`0.0` to `1.0`).
  final double bottomOpacity;

  /// Rim stroke width in logical pixels.
  final double width;

  /// Midpoint opacity attenuation along the side edges.
  final double midOpacityFactor;

  /// Hairline outer edge contour opacity for crisp light-background contrast.
  final double outerEdgeOpacity;

  /// Creates directional specular rim tokens.
  const FlawlessSpecularRimTokens({
    required this.topColor,
    required this.topOpacity,
    required this.bottomColor,
    required this.bottomOpacity,
    required this.width,
    this.midOpacityFactor = 0.72,
    this.outerEdgeOpacity = 0.04,
  });

  /// Default frosted glass specular rim preset.
  static const FlawlessSpecularRimTokens frosted = FlawlessSpecularRimTokens(
    topColor: '#FFFFFF',
    topOpacity: 1.0,
    bottomColor: '#FFFFFF',
    bottomOpacity: 0.55,
    width: 1.8,
    midOpacityFactor: 0.72,
    outerEdgeOpacity: 0.045,
  );

  /// Linearly interpolates between two [FlawlessSpecularRimTokens] instances.
  static FlawlessSpecularRimTokens lerp(
    FlawlessSpecularRimTokens a,
    FlawlessSpecularRimTokens b,
    double t,
  ) {
    return FlawlessSpecularRimTokens(
      topColor: lerpHexColor(a.topColor, b.topColor, t),
      topOpacity:
          lerpDoubleValue(a.topOpacity, b.topOpacity, t).clamp(0.0, 1.0),
      bottomColor: lerpHexColor(a.bottomColor, b.bottomColor, t),
      bottomOpacity:
          lerpDoubleValue(a.bottomOpacity, b.bottomOpacity, t).clamp(0.0, 1.0),
      width: lerpDoubleValue(a.width, b.width, t),
      midOpacityFactor: lerpDoubleValue(
        a.midOpacityFactor,
        b.midOpacityFactor,
        t,
      ).clamp(0.0, 1.0),
      outerEdgeOpacity: lerpDoubleValue(
        a.outerEdgeOpacity,
        b.outerEdgeOpacity,
        t,
      ).clamp(0.0, 1.0),
    );
  }

  /// Returns a copy with the specified values replaced.
  FlawlessSpecularRimTokens copyWith({
    String? topColor,
    double? topOpacity,
    String? bottomColor,
    double? bottomOpacity,
    double? width,
    double? midOpacityFactor,
    double? outerEdgeOpacity,
  }) {
    return FlawlessSpecularRimTokens(
      topColor: topColor ?? this.topColor,
      topOpacity: topOpacity ?? this.topOpacity,
      bottomColor: bottomColor ?? this.bottomColor,
      bottomOpacity: bottomOpacity ?? this.bottomOpacity,
      width: width ?? this.width,
      midOpacityFactor: midOpacityFactor ?? this.midOpacityFactor,
      outerEdgeOpacity: outerEdgeOpacity ?? this.outerEdgeOpacity,
    );
  }

  /// Serializes this specular rim token to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'topColor': topColor,
        'topOpacity': topOpacity,
        'bottomColor': bottomColor,
        'bottomOpacity': bottomOpacity,
        'width': width,
        'midOpacityFactor': midOpacityFactor,
        'outerEdgeOpacity': outerEdgeOpacity,
      };

  /// Deserializes a [FlawlessSpecularRimTokens] from a JSON map.
  factory FlawlessSpecularRimTokens.fromJson(Map<String, dynamic> json) {
    return FlawlessSpecularRimTokens(
      topColor: json['topColor'] as String,
      topOpacity: (json['topOpacity'] as num).toDouble(),
      bottomColor: json['bottomColor'] as String,
      bottomOpacity: (json['bottomOpacity'] as num).toDouble(),
      width: (json['width'] as num).toDouble(),
      midOpacityFactor: (json['midOpacityFactor'] as num?)?.toDouble() ?? 0.72,
      outerEdgeOpacity: (json['outerEdgeOpacity'] as num?)?.toDouble() ?? 0.04,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessSpecularRimTokens &&
          topColor == other.topColor &&
          topOpacity == other.topOpacity &&
          bottomColor == other.bottomColor &&
          bottomOpacity == other.bottomOpacity &&
          width == other.width &&
          midOpacityFactor == other.midOpacityFactor &&
          outerEdgeOpacity == other.outerEdgeOpacity;

  @override
  int get hashCode => Object.hash(
        topColor,
        topOpacity,
        bottomColor,
        bottomOpacity,
        width,
        midOpacityFactor,
        outerEdgeOpacity,
      );
}

/// Complete surface styling definition combining fill, blur, border, rim,
/// and layered shadow tokens.
class FlawlessSurfaceTokens {
  /// Surface material treatment.
  final FlawlessSurfaceTreatment treatment;

  /// Base fill hex color string.
  final String fillColor;

  /// Fill opacity at the top/leading gradient stop.
  final double fillTopOpacity;

  /// Fill opacity at the bottom/trailing gradient stop.
  final double fillBottomOpacity;

  /// Backdrop blur sigma (`0.0` disables backdrop blur).
  final double blurSigma;

  /// Subtle top inner luminescence veil opacity (`0.0` to `1.0`).
  final double innerGlowOpacity;

  /// Optional structural border definition.
  final FlawlessBorderTokens? border;

  /// Optional directional optical specular rim definition.
  final FlawlessSpecularRimTokens? specularRim;

  /// Layered elevation shadows rendered outside the clipped surface bounds.
  final List<FlawlessShadowLayer> shadows;

  /// Creates a surface token bundle.
  const FlawlessSurfaceTokens({
    required this.treatment,
    required this.fillColor,
    required this.fillTopOpacity,
    required this.fillBottomOpacity,
    required this.blurSigma,
    required this.innerGlowOpacity,
    this.border,
    this.specularRim,
    this.shadows = const [],
  });

  /// Default opaque solid surface preset (e.g., Material 3).
  static const FlawlessSurfaceTokens solid = FlawlessSurfaceTokens(
    treatment: FlawlessSurfaceTreatment.solid,
    fillColor: '#FFFFFF',
    fillTopOpacity: 1.0,
    fillBottomOpacity: 1.0,
    blurSigma: 0.0,
    innerGlowOpacity: 0.0,
    border: FlawlessBorderTokens(
      color: '#E5E7EB',
      width: 1.0,
      opacity: 1.0,
    ),
    shadows: [
      FlawlessShadowLayer(
        color: '#0F172A',
        opacity: 0.04,
        blurRadius: 12,
        offsetY: 4,
      ),
    ],
  );

  /// Default frosted glass surface preset with luminous white bevel rim.
  static const FlawlessSurfaceTokens frosted = FlawlessSurfaceTokens(
    treatment: FlawlessSurfaceTreatment.frosted,
    fillColor: '#FFFFFF',
    fillTopOpacity: 0.58,
    fillBottomOpacity: 0.40,
    blurSigma: 20.0,
    innerGlowOpacity: 0.20,
    specularRim: FlawlessSpecularRimTokens.frosted,
    shadows: [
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
  );

  /// Linearly interpolates between two [FlawlessSurfaceTokens] instances.
  ///
  /// Optional [border] and [specularRim] smoothly fade to/from zero opacity
  /// when only one side defines them.
  static FlawlessSurfaceTokens lerp(
    FlawlessSurfaceTokens a,
    FlawlessSurfaceTokens b,
    double t,
  ) {
    if (t <= 0.0) return a;
    if (t >= 1.0) return b;
    final border = (a.border == null && b.border == null)
        ? null
        : FlawlessBorderTokens.lerp(
            a.border ?? b.border!.copyWith(width: 0.0, opacity: 0.0),
            b.border ?? a.border!.copyWith(width: 0.0, opacity: 0.0),
            t,
          );
    final rim = (a.specularRim == null && b.specularRim == null)
        ? null
        : FlawlessSpecularRimTokens.lerp(
            a.specularRim ??
                b.specularRim!.copyWith(
                  topOpacity: 0.0,
                  bottomOpacity: 0.0,
                  width: 0.0,
                  outerEdgeOpacity: 0.0,
                ),
            b.specularRim ??
                a.specularRim!.copyWith(
                  topOpacity: 0.0,
                  bottomOpacity: 0.0,
                  width: 0.0,
                  outerEdgeOpacity: 0.0,
                ),
            t,
          );

    return FlawlessSurfaceTokens(
      treatment: t < 0.5 ? a.treatment : b.treatment,
      fillColor: lerpHexColor(a.fillColor, b.fillColor, t),
      fillTopOpacity:
          lerpDoubleValue(a.fillTopOpacity, b.fillTopOpacity, t).clamp(
        0.0,
        1.0,
      ),
      fillBottomOpacity:
          lerpDoubleValue(a.fillBottomOpacity, b.fillBottomOpacity, t).clamp(
        0.0,
        1.0,
      ),
      blurSigma: lerpDoubleValue(a.blurSigma, b.blurSigma, t).clamp(
        0.0,
        double.infinity,
      ),
      innerGlowOpacity:
          lerpDoubleValue(a.innerGlowOpacity, b.innerGlowOpacity, t).clamp(
        0.0,
        1.0,
      ),
      border: border,
      specularRim: rim,
      shadows: lerpShadowLayers(a.shadows, b.shadows, t),
    );
  }

  /// Returns a copy with the specified values replaced.
  FlawlessSurfaceTokens copyWith({
    FlawlessSurfaceTreatment? treatment,
    String? fillColor,
    double? fillTopOpacity,
    double? fillBottomOpacity,
    double? blurSigma,
    double? innerGlowOpacity,
    FlawlessBorderTokens? border,
    FlawlessSpecularRimTokens? specularRim,
    List<FlawlessShadowLayer>? shadows,
  }) {
    return FlawlessSurfaceTokens(
      treatment: treatment ?? this.treatment,
      fillColor: fillColor ?? this.fillColor,
      fillTopOpacity: fillTopOpacity ?? this.fillTopOpacity,
      fillBottomOpacity: fillBottomOpacity ?? this.fillBottomOpacity,
      blurSigma: blurSigma ?? this.blurSigma,
      innerGlowOpacity: innerGlowOpacity ?? this.innerGlowOpacity,
      border: border ?? this.border,
      specularRim: specularRim ?? this.specularRim,
      shadows: shadows ?? this.shadows,
    );
  }

  /// Serializes this surface token bundle to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'treatment': treatment.name,
        'fillColor': fillColor,
        'fillTopOpacity': fillTopOpacity,
        'fillBottomOpacity': fillBottomOpacity,
        'blurSigma': blurSigma,
        'innerGlowOpacity': innerGlowOpacity,
        if (border != null) 'border': border!.toJson(),
        if (specularRim != null) 'specularRim': specularRim!.toJson(),
        'shadows': shadows.map((e) => e.toJson()).toList(),
      };

  /// Deserializes a [FlawlessSurfaceTokens] from a JSON map.
  factory FlawlessSurfaceTokens.fromJson(Map<String, dynamic> json) {
    final treatmentName = json['treatment'] as String;
    final treatment = FlawlessSurfaceTreatment.values.firstWhere(
      (e) => e.name == treatmentName,
      orElse: () => FlawlessSurfaceTreatment.solid,
    );

    final borderJson = json['border'] as Map<String, dynamic>?;
    final rimJson = json['specularRim'] as Map<String, dynamic>?;
    final shadowsJson = json['shadows'] as List<dynamic>? ?? const [];

    return FlawlessSurfaceTokens(
      treatment: treatment,
      fillColor: json['fillColor'] as String,
      fillTopOpacity: (json['fillTopOpacity'] as num).toDouble(),
      fillBottomOpacity: (json['fillBottomOpacity'] as num).toDouble(),
      blurSigma: (json['blurSigma'] as num).toDouble(),
      innerGlowOpacity: (json['innerGlowOpacity'] as num).toDouble(),
      border:
          borderJson != null ? FlawlessBorderTokens.fromJson(borderJson) : null,
      specularRim:
          rimJson != null ? FlawlessSpecularRimTokens.fromJson(rimJson) : null,
      shadows: shadowsJson
          .map((e) => FlawlessShadowLayer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessSurfaceTokens &&
          treatment == other.treatment &&
          fillColor == other.fillColor &&
          fillTopOpacity == other.fillTopOpacity &&
          fillBottomOpacity == other.fillBottomOpacity &&
          blurSigma == other.blurSigma &&
          innerGlowOpacity == other.innerGlowOpacity &&
          border == other.border &&
          specularRim == other.specularRim &&
          _shadowListEquals(shadows, other.shadows);

  @override
  int get hashCode => Object.hash(
        treatment,
        fillColor,
        fillTopOpacity,
        fillBottomOpacity,
        blurSigma,
        innerGlowOpacity,
        border,
        specularRim,
        Object.hashAll(shadows),
      );
}

bool _shadowListEquals(
  List<FlawlessShadowLayer> a,
  List<FlawlessShadowLayer> b,
) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
