import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware circular avatar facade widget.
class FlawlessAvatar extends StatelessWidget {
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

  /// Creates a design-system-aware circular avatar.
  const FlawlessAvatar({
    super.key,
    this.initials,
    this.image,
    this.icon,
    this.size = FlawlessAvatarPresetSize.md,
    this.variant = FlawlessAvatarVariant.soft,
    this.showOnlineDot = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildAvatar(
      context,
      FlawlessAvatarProps(
        initials: initials,
        image: image,
        icon: icon,
        size: size,
        variant: variant,
        showOnlineDot: showOnlineDot,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
