import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware selectable and dismissible chip facade widget.
class FlawlessChip extends StatelessWidget {
  /// Display label rendered inside the chip.
  final String label;

  /// Whether the chip is currently selected.
  final bool selected;

  /// Optional leading icon widget.
  final Widget? leadingIcon;

  /// Callback invoked when tapped.
  final VoidCallback? onPressed;

  /// Optional callback enabling a trailing dismiss button.
  final VoidCallback? onDeleted;

  /// Creates a design-system-aware chip.
  const FlawlessChip({
    super.key,
    required this.label,
    this.selected = false,
    this.leadingIcon,
    this.onPressed,
    this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildChip(
      context,
      FlawlessChipProps(
        label: label,
        selected: selected,
        leadingIcon: leadingIcon,
        onPressed: onPressed,
        onDeleted: onDeleted,
      ),
    );
  }
}
