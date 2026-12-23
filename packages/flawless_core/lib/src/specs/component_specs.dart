/// Typed, serializable component style specifications for Flawless.
library;

import '../component_enums.dart';
import '../tokens/surface_tokens.dart';

/// Symmetric horizontal and vertical padding in logical pixels.
class FlawlessEdgePadding {
  /// Horizontal inset in logical pixels.
  final double horizontal;

  /// Vertical inset in logical pixels.
  final double vertical;

  /// Creates a symmetric edge padding token.
  const FlawlessEdgePadding({
    required this.horizontal,
    required this.vertical,
  });

  /// Serializes this padding to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'horizontal': horizontal,
        'vertical': vertical,
      };

  /// Deserializes a [FlawlessEdgePadding] from a JSON map.
  factory FlawlessEdgePadding.fromJson(Map<String, dynamic> json) {
    return FlawlessEdgePadding(
      horizontal: (json['horizontal'] as num).toDouble(),
      vertical: (json['vertical'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessEdgePadding &&
          horizontal == other.horizontal &&
          vertical == other.vertical;

  @override
  int get hashCode => Object.hash(horizontal, vertical);
}

/// Typed button styling specification eliminating untyped property lookups.
class FlawlessButtonStyleSpec {
  /// Corner radius mapping per [FlawlessButtonRadius] token.
  final Map<FlawlessButtonRadius, double> radii;

  /// Padding mapping per [FlawlessButtonSize] for labeled buttons.
  final Map<FlawlessButtonSize, FlawlessEdgePadding> paddings;

  /// Uniform padding mapping per [FlawlessButtonSize] for icon-only buttons.
  final Map<FlawlessButtonSize, double> iconOnlyPadding;

  /// Icon size mapping per [FlawlessButtonSize] for icon-only buttons.
  final Map<FlawlessButtonSize, double> iconOnlySize;

  /// Base surface tokens applied to button containers.
  final FlawlessSurfaceTokens surface;

  /// Opacity applied when the button is disabled.
  final double disabledOpacity;

  /// Gap between icon and label in logical pixels.
  final double iconGap;

  /// Stroke width of the loading indicator.
  final double loaderStrokeWidth;

  /// Scale factor applied while the button is pressed.
  final double pressScale;

  /// Additional specular highlight boost while pressed.
  final double pressHighlightBoost;

  /// Creates a typed button style specification.
  const FlawlessButtonStyleSpec({
    required this.radii,
    required this.paddings,
    required this.iconOnlyPadding,
    required this.iconOnlySize,
    required this.surface,
    required this.disabledOpacity,
    required this.iconGap,
    required this.loaderStrokeWidth,
    required this.pressScale,
    required this.pressHighlightBoost,
  });

  /// Serializes this button spec to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'radii': {for (final e in radii.entries) e.key.name: e.value},
        'paddings': {
          for (final e in paddings.entries) e.key.name: e.value.toJson(),
        },
        'iconOnlyPadding': {
          for (final e in iconOnlyPadding.entries) e.key.name: e.value,
        },
        'iconOnlySize': {
          for (final e in iconOnlySize.entries) e.key.name: e.value,
        },
        'surface': surface.toJson(),
        'disabledOpacity': disabledOpacity,
        'iconGap': iconGap,
        'loaderStrokeWidth': loaderStrokeWidth,
        'pressScale': pressScale,
        'pressHighlightBoost': pressHighlightBoost,
      };

  /// Deserializes a [FlawlessButtonStyleSpec] from a JSON map.
  factory FlawlessButtonStyleSpec.fromJson(Map<String, dynamic> json) {
    final radiiJson = json['radii'] as Map<String, dynamic>;
    final paddingsJson = json['paddings'] as Map<String, dynamic>;
    final iconPadJson = json['iconOnlyPadding'] as Map<String, dynamic>;
    final iconSizeJson = json['iconOnlySize'] as Map<String, dynamic>;

    return FlawlessButtonStyleSpec(
      radii: {
        for (final r in FlawlessButtonRadius.values)
          if (radiiJson.containsKey(r.name))
            r: (radiiJson[r.name] as num).toDouble(),
      },
      paddings: {
        for (final s in FlawlessButtonSize.values)
          if (paddingsJson.containsKey(s.name))
            s: FlawlessEdgePadding.fromJson(
              paddingsJson[s.name] as Map<String, dynamic>,
            ),
      },
      iconOnlyPadding: {
        for (final s in FlawlessButtonSize.values)
          if (iconPadJson.containsKey(s.name))
            s: (iconPadJson[s.name] as num).toDouble(),
      },
      iconOnlySize: {
        for (final s in FlawlessButtonSize.values)
          if (iconSizeJson.containsKey(s.name))
            s: (iconSizeJson[s.name] as num).toDouble(),
      },
      surface: FlawlessSurfaceTokens.fromJson(
        json['surface'] as Map<String, dynamic>,
      ),
      disabledOpacity: (json['disabledOpacity'] as num).toDouble(),
      iconGap: (json['iconGap'] as num).toDouble(),
      loaderStrokeWidth: (json['loaderStrokeWidth'] as num).toDouble(),
      pressScale: (json['pressScale'] as num).toDouble(),
      pressHighlightBoost: (json['pressHighlightBoost'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessButtonStyleSpec &&
          _mapEquals(radii, other.radii) &&
          _mapEquals(paddings, other.paddings) &&
          _mapEquals(iconOnlyPadding, other.iconOnlyPadding) &&
          _mapEquals(iconOnlySize, other.iconOnlySize) &&
          surface == other.surface &&
          disabledOpacity == other.disabledOpacity &&
          iconGap == other.iconGap &&
          loaderStrokeWidth == other.loaderStrokeWidth &&
          pressScale == other.pressScale &&
          pressHighlightBoost == other.pressHighlightBoost;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(radii.entries.map((e) => Object.hash(e.key, e.value))),
        Object.hashAll(
          paddings.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        Object.hashAll(
          iconOnlyPadding.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        Object.hashAll(
          iconOnlySize.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        surface,
        disabledOpacity,
        iconGap,
        loaderStrokeWidth,
        pressScale,
        pressHighlightBoost,
      );
}

/// Typed card styling specification eliminating untyped property lookups.
class FlawlessCardStyleSpec {
  /// Card corner radius in logical pixels.
  final double borderRadius;

  /// Surface material, blur, border, rim, and elevation tokens.
  final FlawlessSurfaceTokens surface;

  /// Padding mapping per [FlawlessCardPadding] preset.
  final Map<FlawlessCardPadding, FlawlessEdgePadding> paddings;

  /// Scale factor applied while an interactive card is pressed.
  final double pressScale;

  /// Creates a typed card style specification.
  const FlawlessCardStyleSpec({
    required this.borderRadius,
    required this.surface,
    required this.paddings,
    required this.pressScale,
  });

  /// Serializes this card spec to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'borderRadius': borderRadius,
        'surface': surface.toJson(),
        'paddings': {
          for (final e in paddings.entries) e.key.name: e.value.toJson(),
        },
        'pressScale': pressScale,
      };

  /// Deserializes a [FlawlessCardStyleSpec] from a JSON map.
  factory FlawlessCardStyleSpec.fromJson(Map<String, dynamic> json) {
    final paddingsJson = json['paddings'] as Map<String, dynamic>;
    return FlawlessCardStyleSpec(
      borderRadius: (json['borderRadius'] as num).toDouble(),
      surface: FlawlessSurfaceTokens.fromJson(
        json['surface'] as Map<String, dynamic>,
      ),
      paddings: {
        for (final p in FlawlessCardPadding.values)
          if (paddingsJson.containsKey(p.name))
            p: FlawlessEdgePadding.fromJson(
              paddingsJson[p.name] as Map<String, dynamic>,
            ),
      },
      pressScale: (json['pressScale'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessCardStyleSpec &&
          borderRadius == other.borderRadius &&
          surface == other.surface &&
          _mapEquals(paddings, other.paddings) &&
          pressScale == other.pressScale;

  @override
  int get hashCode => Object.hash(
        borderRadius,
        surface,
        Object.hashAll(
          paddings.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        pressScale,
      );
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
