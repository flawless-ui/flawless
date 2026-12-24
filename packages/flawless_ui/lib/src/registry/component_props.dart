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

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a badge facade widget.
class FlawlessBadgeProps {
  /// Optional short text label rendered inside the badge.
  final String? label;

  /// Optional numeric count rendered when [dot] is `false` and [label] is null.
  final int? count;

  /// Maximum count displayed before formatting as `'<maxCount>+'`.
  final int maxCount;

  /// When `true`, renders a compact circular status dot.
  final bool dot;

  /// Visual style variant (`soft`, `solid`, or `outline`).
  final FlawlessBadgeVariant variant;

  /// Sizing preset (`sm`, `md`, or `lg`).
  final FlawlessBadgeSize size;

  /// Optional semantic tone (`success`, `error`, `info`, or `warning`).
  final FlawlessAlertVariant? tone;

  /// Optional leading icon widget displayed before the label.
  final Widget? leadingIcon;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates badge rendering properties.
  const FlawlessBadgeProps({
    this.label,
    this.count,
    this.maxCount = 99,
    this.dot = false,
    this.variant = FlawlessBadgeVariant.soft,
    this.size = FlawlessBadgeSize.md,
    this.tone,
    this.leadingIcon,
    this.semanticLabel,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building an avatar facade widget.
class FlawlessAvatarProps {
  /// Optional initials rendered when [image] and [icon] are omitted.
  final String? initials;

  /// Optional image provider displayed inside the circular avatar.
  final ImageProvider? image;

  /// Optional icon widget displayed when [image] is omitted.
  final Widget? icon;

  /// Preset avatar diameter token (`xs` through `xl`).
  final FlawlessAvatarPresetSize size;

  /// Visual style variant (`solid`, `soft`, or `outline`).
  final FlawlessAvatarVariant variant;

  /// Whether to render a bottom-right online presence indicator dot.
  final bool showOnlineDot;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates avatar rendering properties.
  const FlawlessAvatarProps({
    this.initials,
    this.image,
    this.icon,
    this.size = FlawlessAvatarPresetSize.md,
    this.variant = FlawlessAvatarVariant.soft,
    this.showOnlineDot = false,
    this.semanticLabel,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a structured list-tile facade widget.
class FlawlessListTileProps {
  /// Primary title text displayed inside the tile.
  final String title;

  /// Optional secondary subtitle text displayed below [title].
  final String? subtitle;

  /// Optional leading widget (for example, an avatar or icon).
  final Widget? leading;

  /// Optional trailing widget (for example, a badge, switch, or chevron).
  final Widget? trailing;

  /// Callback invoked when the tile is tapped.
  final VoidCallback? onTap;

  /// Whether the tile renders in a highlighted selected state.
  final bool selected;

  /// Whether to use tighter vertical spacing.
  final bool dense;

  /// Whether to wrap the row in a [FlawlessAdaptiveSurface].
  final bool showSurface;

  /// Creates list-tile rendering properties.
  const FlawlessListTileProps({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.dense = false,
    this.showSurface = true,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a modal dialog or bottom-sheet facade widget.
class FlawlessDialogProps {
  /// Primary heading text displayed at the top of the modal.
  final String title;

  /// Optional supporting body text displayed below [title].
  final String? description;

  /// Optional custom body content rendered beneath [description].
  final Widget? content;

  /// Optional action widgets arranged along the modal footer.
  final List<Widget> actions;

  /// Optional decorative or semantic icon rendered above or beside [title].
  final Widget? icon;

  /// Modal presentation variant (`dialog`, `bottomSheet`, or `fullScreen`).
  final FlawlessModalVariant variant;

  /// Creates modal dialog or bottom-sheet rendering properties.
  const FlawlessDialogProps({
    required this.title,
    this.description,
    this.content,
    this.actions = const [],
    this.icon,
    this.variant = FlawlessModalVariant.dialog,
  });
}

/// Immutable configuration passed to a [FlawlessComponentRenderer] when
/// building a transient toast notification facade widget.
class FlawlessToastProps {
  /// Primary message displayed inside the toast.
  final String message;

  /// Optional bold title displayed above [message].
  final String? title;

  /// Semantic status variant (`success`, `error`, `info`, or `warning`).
  final FlawlessAlertVariant variant;

  /// Optional inline action button label.
  final String? actionLabel;

  /// Callback invoked when the action button is tapped.
  final VoidCallback? onAction;

  /// Optional callback invoked when the dismiss button is tapped.
  final VoidCallback? onDismiss;

  /// Creates toast rendering properties.
  const FlawlessToastProps({
    required this.message,
    this.title,
    this.variant = FlawlessAlertVariant.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });
}
