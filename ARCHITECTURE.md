# Architecture

Flawless is organized as strictly layered packages so design tokens stay portable and concrete widget implementations remain pluggable with zero coupling in the core facade layer.

## Dependency flow

```text
flawless_core (pure Dart — zero Flutter imports)
  -> flawless_theme (ThemeMode state, FlawlessTheme, FlawlessThemeExtension)
      -> flawless_ui (headless facade widgets + FlawlessRendererRegistry)
             ▲
             ├── flawless_material3_components (registers Material3ComponentRenderer)
             ├── flawless_glass_components     (registers GlassComponentRenderer)
             └── custom / community design-system packs
```

Concrete theme packages (`flawless_material3_theme`, `flawless_glass_theme`) depend only on `flawless_core`, `flawless_theme`, and Flutter.

## Layers

- **`flawless_core`** (pure Dart)
  - Contracts for `FlawlessDesignSystem`, color schemes, typography, spacing, and motion.
  - Typed, W3C DTCG-aligned, JSON-serializable tokens (`FlawlessDesignTokens`, radius, opacity, elevation, surface, specular rim, spring physics, breakpoints, density) and component specs.

- **`flawless_theme`**
  - Runtime theme mode controller (`FlawlessThemeController`).
  - `FlawlessTheme` (`InheritedWidget`) for subtree overrides.
  - `FlawlessThemeExtension` for integration with `ThemeData.extensions`.

- **`flawless_ui`**
  - Headless facade widgets (`FlawlessButton`, `FlawlessCard`, `FlawlessBottomNavBar`).
  - Pluggable `FlawlessComponentRenderer` adapter contract, `FlawlessRendererRegistry`, and `FlawlessRendererScope`.
  - Standalone token-driven `FlawlessDefaultRenderer` fallback so `flawless_ui` works out of the box with zero concrete theme dependencies.

- **Concrete adapter packs**
  - `flawless_material3_theme` + `flawless_material3_components` (`FlawlessMaterial3.register()`)
  - `flawless_glass_theme` + `flawless_glass_components` (`FlawlessGlass.register()`)
  - Third-party design systems register via `FlawlessRendererRegistry.instance.register(...)` or locally via `FlawlessRendererScope` with zero edits to `flawless_ui`.

## Subtree overrides

If you need two design systems on the same screen:

1. Register each concrete pack once during app startup (e.g., `FlawlessGlass.register(); FlawlessMaterial3.register();`).
2. Wrap any subtree with `FlawlessTheme(designSystem: ...)`.
3. Facade widgets under that subtree automatically resolve tokens and dispatch to the matching renderer.
