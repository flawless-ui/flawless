import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

export 'package:flawless_core/flawless_core.dart' show FlawlessProgressVariant;

/// Design-system-aware linear progress bar, circular ring, or shimmer skeleton
/// facade widget.
class FlawlessProgress extends StatelessWidget {
  /// Normalized progress value (`0.0..1.0`), or `null` for indeterminate mode.
  final double? value;

  /// Visual variant (`linear`, `circular`, or `skeleton`).
  final FlawlessProgressVariant variant;

  /// Optional circular diameter or skeleton height in logical pixels.
  final double? size;

  /// Optional skeleton width in logical pixels.
  final double? width;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  /// Creates a design-system-aware progress indicator.
  const FlawlessProgress({
    super.key,
    this.value,
    this.variant = FlawlessProgressVariant.linear,
    this.size,
    this.width,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildProgress(
      context,
      FlawlessProgressProps(
        value: value,
        variant: variant,
        size: size,
        width: width,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
