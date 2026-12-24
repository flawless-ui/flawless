import 'package:flutter/widgets.dart';

import 'component_props.dart';
import 'default_renderer.dart';

/// Adapter contract extended by concrete Flawless design-system packs.
///
/// Register an implementation with [FlawlessRendererRegistry] so headless
/// facade widgets in `flawless_ui` dispatch dynamically without coupling
/// `flawless_ui` to any concrete theme or component package.
///
/// Extend this class rather than implementing it so new component builders
/// automatically inherit token-driven [FlawlessDefaultRenderer] fallbacks.
abstract class FlawlessComponentRenderer {
  /// Base constructor enabling `const` renderer subclasses.
  const FlawlessComponentRenderer();

  static const FlawlessDefaultRenderer _fallback = FlawlessDefaultRenderer();

  /// Stable identifier matching `FlawlessDesignSystem.id`
  /// (for example `'material3'`, `'glass'`, `'neumorphic'`, or a custom id).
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

  /// Builds a text-field widget for the given [props].
  Widget buildTextField(BuildContext context, FlawlessTextFieldProps props) {
    return _fallback.buildTextField(context, props);
  }

  /// Builds a switch widget for the given [props].
  Widget buildSwitch(BuildContext context, FlawlessSwitchProps props) {
    return _fallback.buildSwitch(context, props);
  }

  /// Builds a checkbox widget for the given [props].
  Widget buildCheckbox(BuildContext context, FlawlessCheckboxProps props) {
    return _fallback.buildCheckbox(context, props);
  }

  /// Builds a chip widget for the given [props].
  Widget buildChip(BuildContext context, FlawlessChipProps props) {
    return _fallback.buildChip(context, props);
  }

  /// Builds a search-bar widget for the given [props].
  Widget buildSearchBar(BuildContext context, FlawlessSearchBarProps props) {
    return _fallback.buildSearchBar(context, props);
  }

  /// Builds a segmented tabs widget for the given [props].
  Widget buildTabs(BuildContext context, FlawlessTabsProps props) {
    return _fallback.buildTabs(context, props);
  }

  /// Builds a progress or skeleton indicator widget for the given [props].
  Widget buildProgress(BuildContext context, FlawlessProgressProps props) {
    return _fallback.buildProgress(context, props);
  }

  /// Builds a badge widget for the given [props].
  Widget buildBadge(BuildContext context, FlawlessBadgeProps props) {
    return _fallback.buildBadge(context, props);
  }

  /// Builds an avatar widget for the given [props].
  Widget buildAvatar(BuildContext context, FlawlessAvatarProps props) {
    return _fallback.buildAvatar(context, props);
  }

  /// Builds a structured list-tile widget for the given [props].
  Widget buildListTile(BuildContext context, FlawlessListTileProps props) {
    return _fallback.buildListTile(context, props);
  }

  /// Builds a modal dialog or bottom-sheet widget for the given [props].
  Widget buildDialog(BuildContext context, FlawlessDialogProps props) {
    return _fallback.buildDialog(context, props);
  }

  /// Builds a toast notification widget for the given [props].
  Widget buildToast(BuildContext context, FlawlessToastProps props) {
    return _fallback.buildToast(context, props);
  }
}
