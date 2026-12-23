import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware spring checkbox facade widget.
class FlawlessCheckbox extends StatelessWidget {
  /// Current checked state.
  final bool value;

  /// Callback invoked when toggled; `null` disables the control.
  final ValueChanged<bool>? onChanged;

  /// Optional label displayed beside the checkbox.
  final String? label;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates a design-system-aware checkbox.
  const FlawlessCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildCheckbox(
      context,
      FlawlessCheckboxProps(
        value: value,
        onChanged: onChanged,
        label: label,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
