import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware status badge facade widget.
class FlawlessBadge extends StatelessWidget {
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

  /// Creates a design-system-aware status badge.
  const FlawlessBadge({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildBadge(
      context,
      FlawlessBadgeProps(
        label: label,
        count: count,
        maxCount: maxCount,
        dot: dot,
        variant: variant,
        size: size,
        tone: tone,
        leadingIcon: leadingIcon,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
