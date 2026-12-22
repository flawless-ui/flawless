import 'package:flutter/widgets.dart';

import 'component_props.dart';

/// Adapter contract implemented by concrete Flawless design-system packs.
///
/// Register an implementation with [FlawlessRendererRegistry] so headless
/// facade widgets in `flawless_ui` (`FlawlessButton`, `FlawlessCard`,
/// `FlawlessBottomNavBar`) dispatch dynamically without coupling `flawless_ui`
/// to any concrete theme or component package.
abstract class FlawlessComponentRenderer {
  /// Stable identifier matching `FlawlessDesignSystem.id`
  /// (for example `'material3'`, `'glass'`, or a custom brand identifier).
  String get designSystemId;

  /// Builds a button widget for the given [props].
  Widget buildButton(BuildContext context, FlawlessButtonProps props);

  /// Builds a card widget for the given [props].
  Widget buildCard(BuildContext context, FlawlessCardProps props);

  /// Builds a bottom navigation bar widget for the given [props].
  Widget buildBottomNavBar(
    BuildContext context,
    FlawlessBottomNavBarProps props,
  );
}
