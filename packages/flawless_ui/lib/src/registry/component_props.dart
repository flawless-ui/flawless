import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a button facade widget.
class FlawlessButtonProps {
  /// The text label displayed inside the button.
  final String label;

  /// Callback invoked when the button is tapped.
  ///
  /// When `null`, the button is considered disabled.
  final VoidCallback? onPressed;

  /// Visual style variant token.
  final FlawlessButtonVariant variant;

  /// Size preset controlling padding and typography.
  final FlawlessButtonSize size;

  /// Corner radius preset.
  final FlawlessButtonRadius radius;

  /// Whether to show a loading indicator and disable taps.
  final bool isLoading;

  /// Optional leading icon widget displayed before [label].
  final Widget? leadingIcon;

  /// Optional trailing icon widget displayed after [label].
  final Widget? trailingIcon;

  /// Creates button rendering properties.
  const FlawlessButtonProps({
    required this.label,
    this.onPressed,
    this.variant = FlawlessButtonVariant.primary,
    this.size = FlawlessButtonSize.md,
    this.radius = FlawlessButtonRadius.md,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a card facade widget.
class FlawlessCardProps {
  /// The primary content displayed inside the card.
  final Widget child;

  /// Optional header content displayed above [child].
  final Widget? header;

  /// Optional footer content displayed below [child].
  final Widget? footer;

  /// Optional media content displayed at the top of the card.
  final Widget? media;

  /// External margin around the card container.
  final EdgeInsetsGeometry? margin;

  /// Visual style variant token.
  final FlawlessCardVariant variant;

  /// Internal padding preset.
  final FlawlessCardPadding padding;

  /// Optional tap callback for interactive cards.
  final VoidCallback? onTap;

  /// Creates card rendering properties.
  const FlawlessCardProps({
    required this.child,
    this.header,
    this.footer,
    this.media,
    this.margin,
    this.variant = FlawlessCardVariant.elevated,
    this.padding = FlawlessCardPadding.md,
    this.onTap,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a bottom navigation bar facade widget.
class FlawlessBottomNavBarProps {
  /// Items rendered inside the navigation bar.
  final List<FlawlessBottomNavItem> items;

  /// Zero-based index of the active item.
  final int currentIndex;

  /// Callback invoked when the user selects a different item.
  final ValueChanged<int> onChanged;

  /// Creates bottom navigation bar rendering properties.
  const FlawlessBottomNavBarProps({
    required this.items,
    required this.currentIndex,
    required this.onChanged,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a text-field facade widget.
class FlawlessTextFieldProps {
  /// Optional editing controller.
  final TextEditingController? controller;

  /// Floating or inline label text.
  final String? label;

  /// Placeholder hint displayed when empty.
  final String? hintText;

  /// Optional helper caption below the field.
  final String? helperText;

  /// Optional error message overriding helper styling.
  final String? errorText;

  /// Optional leading icon widget.
  final Widget? prefixIcon;

  /// Optional trailing icon widget.
  final Widget? suffixIcon;

  /// Whether input characters are obscured.
  final bool obscureText;

  /// Whether the field accepts user interaction.
  final bool enabled;

  /// Visual variant of the text field container.
  final FlawlessTextFieldVariant variant;

  /// Invoked when the text value changes.
  final ValueChanged<String>? onChanged;

  /// Invoked when the user submits the input.
  final ValueChanged<String>? onSubmitted;

  /// Creates text-field rendering properties.
  const FlawlessTextFieldProps({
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
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a switch facade widget.
class FlawlessSwitchProps {
  /// Current toggle state.
  final bool value;

  /// Callback invoked when toggled; `null` disables the control.
  final ValueChanged<bool>? onChanged;

  /// Optional label rendered beside the switch.
  final String? label;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates switch rendering properties.
  const FlawlessSwitchProps({
    required this.value,
    this.onChanged,
    this.label,
    this.semanticLabel,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a checkbox facade widget.
class FlawlessCheckboxProps {
  /// Current checked state.
  final bool value;

  /// Callback invoked when toggled; `null` disables the control.
  final ValueChanged<bool>? onChanged;

  /// Optional label rendered beside the checkbox.
  final String? label;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates checkbox rendering properties.
  const FlawlessCheckboxProps({
    required this.value,
    this.onChanged,
    this.label,
    this.semanticLabel,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a chip facade widget.
class FlawlessChipProps {
  /// Display label rendered inside the chip.
  final String label;

  /// Whether the chip is currently selected.
  final bool selected;

  /// Optional leading icon widget.
  final Widget? leadingIcon;

  /// Callback invoked when tapped; `null` disables selection.
  final VoidCallback? onPressed;

  /// Optional callback enabling a trailing dismiss button.
  final VoidCallback? onDeleted;

  /// Creates chip rendering properties.
  const FlawlessChipProps({
    required this.label,
    this.selected = false,
    this.leadingIcon,
    this.onPressed,
    this.onDeleted,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a search-bar facade widget.
class FlawlessSearchBarProps {
  /// Optional editing controller.
  final TextEditingController? controller;

  /// Placeholder hint text.
  final String hintText;

  /// Invoked when the query text changes.
  final ValueChanged<String>? onChanged;

  /// Invoked when the user submits the query.
  final ValueChanged<String>? onSubmitted;

  /// Optional callback invoked when the clear button is tapped.
  final VoidCallback? onClear;

  /// Creates search-bar rendering properties.
  const FlawlessSearchBarProps({
    this.controller,
    this.hintText = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a segmented tabs facade widget.
class FlawlessTabsProps {
  /// Ordered segment labels.
  final List<String> tabs;

  /// Zero-based index of the active segment.
  final int selectedIndex;

  /// Callback invoked when the user selects a segment.
  final ValueChanged<int> onChanged;

  /// Creates segmented tabs rendering properties.
  const FlawlessTabsProps({
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a progress or skeleton indicator facade widget.
class FlawlessProgressProps {
  /// Normalized progress value (`0.0..1.0`), or `null` for indeterminate mode.
  final double? value;

  /// Visual variant (`linear`, `circular`, or `skeleton`).
  final FlawlessProgressVariant variant;

  /// Optional circular diameter or skeleton height in logical pixels.
  final double? size;

  /// Optional skeleton width in logical pixels.
  final double? width;

  /// Optional label shown for screen readers or centered in rings.
  final String? semanticLabel;

  /// Creates progress indicator rendering properties.
  const FlawlessProgressProps({
    this.value,
    this.variant = FlawlessProgressVariant.linear,
    this.size,
    this.width,
    this.semanticLabel,
  });
}
