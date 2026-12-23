import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/widgets.dart';

import '../buttons/material3_button.dart';
import '../cards/material3_card.dart';
import '../navbars/material3_bottom_nav_bar.dart';

/// Concrete [FlawlessComponentRenderer] mapping Flawless UI facades to the
/// Material 3 component implementations.
class Material3ComponentRenderer implements FlawlessComponentRenderer {
  /// Creates a Material 3 component renderer.
  const Material3ComponentRenderer();

  @override
  String get designSystemId => 'material3';

  @override
  Widget buildButton(BuildContext context, FlawlessButtonProps props) {
    return FlawlessMaterial3Button(
      label: props.label,
      onPressed: props.onPressed,
      variant: props.variant,
      size: props.size,
      radius: props.radius,
      isLoading: props.isLoading,
      leadingIcon: props.leadingIcon,
      trailingIcon: props.trailingIcon,
    );
  }

  @override
  Widget buildCard(BuildContext context, FlawlessCardProps props) {
    return FlawlessMaterial3Card(
      header: props.header,
      footer: props.footer,
      media: props.media,
      margin: props.margin,
      variant: props.variant,
      padding: props.padding,
      onTap: props.onTap,
      child: props.child,
    );
  }

  @override
  Widget buildBottomNavBar(
    BuildContext context,
    FlawlessBottomNavBarProps props,
  ) {
    return FlawlessMaterial3BottomNavBar(
      items: props.items,
      currentIndex: props.currentIndex,
      onChanged: props.onChanged,
    );
  }
}

/// Entry point for registering the Material 3 component renderer with a
/// [FlawlessRendererRegistry].
abstract final class FlawlessMaterial3 {
  /// Default Material 3 component renderer instance.
  static const Material3ComponentRenderer renderer =
      Material3ComponentRenderer();

  /// Registers [renderer] with [registry], defaulting to
  /// [FlawlessRendererRegistry.instance].
  static void register([FlawlessRendererRegistry? registry]) {
    (registry ?? FlawlessRendererRegistry.instance).register(renderer);
  }
}
