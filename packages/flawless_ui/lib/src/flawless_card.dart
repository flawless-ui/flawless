import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

export 'package:flawless_core/flawless_core.dart'
    show FlawlessCardVariant, FlawlessCardPadding;

/// A design-system-aware card facade.
///
/// Resolves its concrete implementation from [FlawlessRendererRegistry] using
/// the active `FlawlessDesignSystem` provided by `flawless_theme`.
class FlawlessCard extends StatelessWidget {
  /// The main content of the card.
  final Widget child;

  /// Optional header content displayed above [child].
  final Widget? header;

  /// Optional footer content displayed below [child].
  final Widget? footer;

  /// Optional media content displayed at the top of the card.
  final Widget? media;

  /// External margin around the card.
  final EdgeInsetsGeometry? margin;

  /// The visual variant of the card.
  final FlawlessCardVariant variant;

  /// The padding token used to resolve internal spacing.
  final FlawlessCardPadding padding;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Creates a design-system-aware Flawless card.
  const FlawlessCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.media,
    this.margin,
    this.variant = FlawlessCardVariant.elevated,
    this.padding = FlawlessCardPadding.md,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildCard(
      context,
      FlawlessCardProps(
        child: child,
        header: header,
        footer: footer,
        media: media,
        margin: margin,
        variant: variant,
        padding: padding,
        onTap: onTap,
      ),
    );
  }
}
