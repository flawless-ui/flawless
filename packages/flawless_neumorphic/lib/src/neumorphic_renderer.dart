import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/widgets.dart';

import 'neumorphic_bottom_nav_bar.dart';
import 'neumorphic_button.dart';
import 'neumorphic_card.dart';

/// Concrete [FlawlessComponentRenderer] mapping Flawless UI facades to
/// Neumorphic / Soft UI widgets.
class NeumorphicComponentRenderer extends FlawlessComponentRenderer {
  /// Creates a Neumorphic component renderer.
  const NeumorphicComponentRenderer();

  @override
  String get designSystemId => 'neumorphic';

  @override
  Widget buildButton(BuildContext context, FlawlessButtonProps props) {
    return FlawlessNeumorphicButton(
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
    return FlawlessNeumorphicCard(
      header: props.header,
      footer: props.footer,
      media: props.media,
      margin: props.margin,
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
    return FlawlessNeumorphicBottomNavBar(
      items: props.items,
      currentIndex: props.currentIndex,
      onChanged: props.onChanged,
    );
  }
}

/// Entry point for registering the Neumorphic renderer with a
/// [FlawlessRendererRegistry].
abstract final class FlawlessNeumorphic {
  /// Default Neumorphic component renderer instance.
  static const NeumorphicComponentRenderer renderer =
      NeumorphicComponentRenderer();

  /// Registers [renderer] with [registry], defaulting to
  /// [FlawlessRendererRegistry.instance].
  static void register([FlawlessRendererRegistry? registry]) {
    (registry ?? FlawlessRendererRegistry.instance).register(renderer);
  }
}
