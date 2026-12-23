import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

export 'package:flawless_core/flawless_core.dart' show FlawlessTextFieldVariant;

/// Design-system-aware text input field facade widget.
class FlawlessTextField extends StatelessWidget {
  /// Optional editing controller.
  final TextEditingController? controller;

  /// Floating or inline label text.
  final String? label;

  /// Placeholder hint displayed when empty.
  final String? hintText;

  /// Optional helper caption below the input.
  final String? helperText;

  /// Optional error message overriding helper styling.
  final String? errorText;

  /// Optional leading icon widget.
  final Widget? prefixIcon;

  /// Optional trailing icon widget.
  final Widget? suffixIcon;

  /// Whether input characters are obscured.
  final bool obscureText;

  /// Whether the input accepts user interaction.
  final bool enabled;

  /// Visual variant of the field container.
  final FlawlessTextFieldVariant variant;

  /// Invoked when the text value changes.
  final ValueChanged<String>? onChanged;

  /// Invoked when the user submits the input.
  final ValueChanged<String>? onSubmitted;

  /// Creates a design-system-aware text field.
  const FlawlessTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.variant = FlawlessTextFieldVariant.filled,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildTextField(
      context,
      FlawlessTextFieldProps(
        controller: controller,
        label: label,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        obscureText: obscureText,
        enabled: enabled,
        variant: variant,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}
