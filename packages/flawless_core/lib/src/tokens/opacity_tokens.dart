/// Typed opacity design tokens aligned with W3C DTCG conventions.
library;

import 'token_interpolation.dart';

/// Semantic opacity scale normalized between `0.0` and `1.0`.
class FlawlessOpacityScale {
  /// Opacity applied to disabled interactive controls.
  final double disabled;

  /// Subtle background wash or divider opacity.
  final double subtle;

  /// Secondary or muted foreground opacity.
  final double muted;

  /// Light translucent surface opacity.
  final double translucent;

  /// Frosted surface fill opacity.
  final double frosted;

  /// Fully opaque value.
  final double opaque;

  /// Creates an opacity token scale.
  const FlawlessOpacityScale({
    required this.disabled,
    required this.subtle,
    required this.muted,
    required this.translucent,
    required this.frosted,
    required this.opaque,
  });

  /// Standard semantic opacity scale.
  static const FlawlessOpacityScale standard = FlawlessOpacityScale(
    disabled: 0.45,
    subtle: 0.08,
    muted: 0.55,
    translucent: 0.42,
    frosted: 0.58,
    opaque: 1.0,
  );

  /// Linearly interpolates between two [FlawlessOpacityScale] instances.
  static FlawlessOpacityScale lerp(
    FlawlessOpacityScale a,
    FlawlessOpacityScale b,
    double t,
  ) {
    return FlawlessOpacityScale(
      disabled: lerpDoubleValue(a.disabled, b.disabled, t),
      subtle: lerpDoubleValue(a.subtle, b.subtle, t),
      muted: lerpDoubleValue(a.muted, b.muted, t),
      translucent: lerpDoubleValue(a.translucent, b.translucent, t),
      frosted: lerpDoubleValue(a.frosted, b.frosted, t),
      opaque: lerpDoubleValue(a.opaque, b.opaque, t),
    );
  }

  /// Returns a copy with the specified values replaced.
  FlawlessOpacityScale copyWith({
    double? disabled,
    double? subtle,
    double? muted,
    double? translucent,
    double? frosted,
    double? opaque,
  }) {
    return FlawlessOpacityScale(
      disabled: disabled ?? this.disabled,
      subtle: subtle ?? this.subtle,
      muted: muted ?? this.muted,
      translucent: translucent ?? this.translucent,
      frosted: frosted ?? this.frosted,
      opaque: opaque ?? this.opaque,
    );
  }

  /// Serializes this scale to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'disabled': disabled,
        'subtle': subtle,
        'muted': muted,
        'translucent': translucent,
        'frosted': frosted,
        'opaque': opaque,
      };

  /// Deserializes a [FlawlessOpacityScale] from a JSON map.
  factory FlawlessOpacityScale.fromJson(Map<String, dynamic> json) {
    return FlawlessOpacityScale(
      disabled: (json['disabled'] as num).toDouble(),
      subtle: (json['subtle'] as num).toDouble(),
      muted: (json['muted'] as num).toDouble(),
      translucent: (json['translucent'] as num).toDouble(),
      frosted: (json['frosted'] as num).toDouble(),
      opaque: (json['opaque'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessOpacityScale &&
          disabled == other.disabled &&
          subtle == other.subtle &&
          muted == other.muted &&
          translucent == other.translucent &&
          frosted == other.frosted &&
          opaque == other.opaque;

  @override
  int get hashCode =>
      Object.hash(disabled, subtle, muted, translucent, frosted, opaque);
}
