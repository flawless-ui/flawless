/// Public Flutter UI facade and pluggable renderer registry for Flawless.
///
/// Use this package when you want Flawless components that automatically adapt
/// to the active `FlawlessDesignSystem` provided by `flawless_theme`. Concrete
/// design-system packages register their adapters with
/// `FlawlessRendererRegistry` without coupling this package to any specific
/// visual implementation.
library;

export 'src/flawless_bottom_nav_bar.dart';
export 'src/flawless_button.dart';
export 'src/flawless_card.dart';
export 'src/registry/component_props.dart';
export 'src/registry/component_renderer.dart';
export 'src/registry/default_renderer.dart';
export 'src/registry/renderer_registry.dart';
