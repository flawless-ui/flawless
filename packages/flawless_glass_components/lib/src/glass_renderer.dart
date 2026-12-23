import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/widgets.dart';

import 'glass_bottom_nav_bar.dart';
import 'glass_button.dart';
import 'glass_card.dart';

/// Concrete [FlawlessComponentRenderer] mapping Flawless UI facades to the
/// Glassmorphism component implementations.
class GlassComponentRenderer implements FlawlessComponentRenderer {
  /// Creates a Glass component renderer.
  const GlassComponentRenderer();

  @override
  String get designSystemId => 'glass';

  @override
  Widget buildButton(BuildContext context, FlawlessButtonProps props) {
    return FlawlessGlassButton(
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
    return FlawlessGlassCard(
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
    return FlawlessGlassBottomNavBar(
      items: props.items,
      currentIndex: props.currentIndex,
      onChanged: props.onChanged,
    );
  }
}

/// Entry point for registering the Glass component renderer with a
/// [FlawlessRendererRegistry].
abstract final class FlawlessGlass {
  /// Default Glass component renderer instance.
  static const GlassComponentRenderer renderer = GlassComponentRenderer();

  /// Registers [renderer] with [registry], defaulting to
  /// [FlawlessRendererRegistry.instance].
  static void register([FlawlessRendererRegistry? registry]) {
    (registry ?? FlawlessRendererRegistry.instance).register(renderer);
  }
}
