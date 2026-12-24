import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware structured list-tile facade widget.
class FlawlessListTile extends StatelessWidget {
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

  /// Whether to wrap the row in an adaptive surface container.
  final bool showSurface;

  /// Creates a design-system-aware structured list tile.
  const FlawlessListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.dense = false,
    this.showSurface = true,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildListTile(
      context,
      FlawlessListTileProps(
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: trailing,
        onTap: onTap,
        selected: selected,
        dense: dense,
        showSurface: showSurface,
      ),
    );
  }
}
