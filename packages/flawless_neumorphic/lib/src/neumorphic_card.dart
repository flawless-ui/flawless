import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Soft-extruded ceramic Neumorphic card using paired highlight/shade shadows.
class FlawlessNeumorphicCard extends StatelessWidget {
  /// Primary card content.
  final Widget child;

  /// Optional header content.
  final Widget? header;

  /// Optional footer content.
  final Widget? footer;

  /// Optional media slot rendered at the top edge.
  final Widget? media;

  /// External margin.
  final EdgeInsetsGeometry? margin;

  /// Padding token.
  final FlawlessCardPadding padding;

  /// Optional tap callback.
  final VoidCallback? onTap;

  /// Creates a Neumorphic card.
  const FlawlessNeumorphicCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.media,
    this.margin,
    this.padding = FlawlessCardPadding.md,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final radius = BorderRadius.circular(tokens.radius.xl);

    final resolvedPadding = switch (padding) {
      FlawlessCardPadding.none => EdgeInsets.zero,
      FlawlessCardPadding.sm => const EdgeInsets.all(14),
      FlawlessCardPadding.md => const EdgeInsets.all(20),
      FlawlessCardPadding.lg => const EdgeInsets.all(24),
    };

    final shadows = [
      for (final layer in tokens.surface.shadows)
        BoxShadow(
          color: parseFlawlessHex(layer.color, fallback: cs.shadow)
              .withValues(alpha: layer.opacity),
          blurRadius: layer.blurRadius,
          spreadRadius: layer.spreadRadius,
          offset: Offset(layer.offsetX, layer.offsetY),
        ),
    ];

    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: radius,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (media != null) media!,
            if (header != null)
              Padding(padding: resolvedPadding, child: header!),
            Padding(padding: resolvedPadding, child: child),
            if (footer != null)
              Padding(padding: resolvedPadding, child: footer!),
          ],
        ),
      ),
    );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}
