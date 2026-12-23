import 'color_scheme_contract.dart';
import 'component_properties_contract.dart';
import 'motion_contract.dart';
import 'spacing_contract.dart';
import 'typography_contract.dart';
import '../tokens/design_tokens.dart';

/// Abstract contract for a design system.
abstract class FlawlessDesignSystem {
  /// Stable identifier for this design system (e.g. `'material3'`, `'glass'`).
  ///
  /// Used by pluggable renderer registries, visual editors, and serialized IR.
  String get id;

  /// Color palette contract.
  FlawlessColorScheme get colorScheme;

  /// Typography scale contract.
  FlawlessTypography get typography;

  /// Component property maps retained for backwards compatibility.
  Map<String, FlawlessComponentProperties> get componentProperties;

  /// Spacing scale contract.
  FlawlessSpacing get spacing;

  /// Motion duration and easing contract.
  FlawlessMotion get motion;

  /// Typed, serializable W3C DTCG-aligned design token bundle.
  FlawlessDesignTokens get tokens;
}
