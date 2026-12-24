/// Public Flutter UI facade and pluggable renderer registry for Flawless.
///
/// Use this package when you want Flawless components that automatically adapt
/// to the active `FlawlessDesignSystem` provided by `flawless_theme`. Concrete
/// design-system packages register their adapters with
/// `FlawlessRendererRegistry` without coupling this package to any specific
/// visual implementation.
library;

export 'src/components/surface_chrome.dart';
export 'src/flawless_avatar.dart';
export 'src/flawless_badge.dart';
export 'src/flawless_bottom_nav_bar.dart';
export 'src/flawless_button.dart';
export 'src/flawless_card.dart';
export 'src/flawless_checkbox.dart';
export 'src/flawless_chip.dart';
export 'src/flawless_dialog.dart';
export 'src/flawless_list_tile.dart';
export 'src/flawless_progress.dart';
export 'src/flawless_search_bar.dart';
export 'src/flawless_switch.dart';
export 'src/flawless_tabs.dart';
export 'src/flawless_text_field.dart';
export 'src/flawless_toast.dart';
export 'src/registry/component_props.dart';
export 'src/registry/component_renderer.dart';
export 'src/registry/default_renderer.dart';
export 'src/registry/renderer_registry.dart';
