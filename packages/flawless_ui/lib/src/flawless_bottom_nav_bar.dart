import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

export 'package:flawless_core/flawless_core.dart' show FlawlessBottomNavItem;

/// A design-system-aware bottom navigation bar facade.
///
/// Resolves its concrete implementation from [FlawlessRendererRegistry] using
/// the active `FlawlessDesignSystem` provided by `flawless_theme`.
class FlawlessBottomNavBar extends StatelessWidget {
  /// The items displayed in the navigation bar.
  final List<FlawlessBottomNavItem> items;

  /// The index of the currently selected item.
  final int currentIndex;

  /// Called when the user selects a different item.
  final ValueChanged<int> onChanged;

  /// Creates a design-system-aware Flawless bottom navigation bar.
  const FlawlessBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildBottomNavBar(
      context,
      FlawlessBottomNavBarProps(
        items: items,
        currentIndex: currentIndex,
        onChanged: onChanged,
      ),
    );
  }
}
