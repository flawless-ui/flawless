import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware spring toggle switch facade widget.
class FlawlessSwitch extends StatelessWidget {
  /// Current toggle state.
  final bool value;

  /// Callback invoked when toggled; `null` disables the control.
  final ValueChanged<bool>? onChanged;

  /// Optional label displayed beside the switch.
  final String? label;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates a design-system-aware switch.
  const FlawlessSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildSwitch(
      context,
      FlawlessSwitchProps(
        value: value,
        onChanged: onChanged,
        label: label,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
