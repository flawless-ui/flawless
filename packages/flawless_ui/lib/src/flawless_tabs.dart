import 'package:flutter/widgets.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware sliding spring segmented tabs facade widget.
class FlawlessTabs extends StatelessWidget {
  /// Ordered segment labels.
  final List<String> tabs;

  /// Zero-based index of the active segment.
  final int selectedIndex;

  /// Callback invoked when the user selects a segment.
  final ValueChanged<int> onChanged;

  /// Creates design-system-aware segmented tabs.
  const FlawlessTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildTabs(
      context,
      FlawlessTabsProps(
        tabs: tabs,
        selectedIndex: selectedIndex,
        onChanged: onChanged,
      ),
    );
  }
}
