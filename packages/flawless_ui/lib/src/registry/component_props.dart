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
