import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

export 'package:flawless_core/flawless_core.dart'
    show FlawlessButtonVariant, FlawlessButtonSize, FlawlessButtonRadius;

/// A design-system-aware button facade.
///
/// Resolves its concrete implementation from [FlawlessRendererRegistry] using
/// the active `FlawlessDesignSystem` provided by `flawless_theme`.
class FlawlessButton extends StatelessWidget {
  /// The text label displayed inside the button.
  final String label;

  /// Called when the user taps the button.
  ///
  /// When `null`, the button is considered disabled.
  final VoidCallback? onPressed;

  /// The visual style variant of the button.
  final FlawlessButtonVariant variant;

  /// The size token used to resolve padding and typography.
  final FlawlessButtonSize size;

  /// The corner radius token used to resolve button rounding.
  final FlawlessButtonRadius radius;

  /// Whether to show a loading indicator.
  final bool isLoading;

  /// Optional leading icon shown before [label].
  final Widget? leadingIcon;

  /// Optional trailing icon shown after [label].
  final Widget? trailingIcon;

  /// Creates a design-system-aware Flawless button.
  const FlawlessButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = FlawlessButtonVariant.primary,
    this.size = FlawlessButtonSize.md,
    this.radius = FlawlessButtonRadius.md,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildButton(
      context,
      FlawlessButtonProps(
        label: label,
        onPressed: onPressed,
        variant: variant,
        size: size,
        radius: radius,
        isLoading: isLoading,
        leadingIcon: leadingIcon,
        trailingIcon: trailingIcon,
      ),
    );
  }
}
