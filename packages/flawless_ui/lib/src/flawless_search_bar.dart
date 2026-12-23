import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware clearable search bar facade widget.
class FlawlessSearchBar extends StatelessWidget {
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

  /// Creates a design-system-aware search bar.
  const FlawlessSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildSearchBar(
      context,
      FlawlessSearchBarProps(
        controller: controller,
        hintText: hintText,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onClear: onClear,
      ),
    );
  }
}
