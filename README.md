<p align="center">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset=".github/assets/logo-dark.svg">
   <source media="(prefers-color-scheme: light)" srcset=".github/assets/logo-light.svg">
   <img alt="Flawless logo" src=".github/assets/logo-light.svg" width="400">
 </picture>
</p>

<p align="center">
  <a href="https://pub.dev/packages/flawless_ui"><img src="https://img.shields.io/pub/v/flawless_ui?include_prereleases&label=flawless_ui&color=blue" alt="Pub Version"></a>
  <a href="https://github.com/flawless-ui/flawless/actions/workflows/verify.yml"><img src="https://github.com/flawless-ui/flawless/actions/workflows/verify.yml/badge.svg" alt="Build Status"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License"></a>
  <a href="https://discord.gg/J7MuwrAPCT"><img src="https://img.shields.io/discord/1478174538104836227?label=discord&color=7289da" alt="Discord"></a>
  <a href="https://github.com/invertase/melos"><img src="https://img.shields.io/badge/maintained%20with-melos-f700ff.svg?style=flat-square" alt="Melos"></a>
</p>

# Headless Design Systems, 120fps Physics Motion & Multi-Device IR for Flutter

**Flawless** lets you author screens once with **15 token-driven UI components**, **interruptible Newtonian spring physics**, and a **pure-Dart multi-device IR** — then morph live between **Glass** (`frosted`, `translucent`, `liquid`), **Material 3**, **Neumorphic / Soft UI**, or your own custom design system in Light & Dark modes.

- **Zero hardcoded styling**: W3C DTCG-aligned typed design tokens (`color`, `typography`, `spacing`, `radius`, `elevation`, `surface`, `blur`, `motion`, `spring`, `breakpoint`, `density`).
- **Pluggable renderer registry**: Swap or isolate design systems per subtree via `FlawlessRendererRegistry` — official and community packs plug in with zero edits to `flawless_ui`.
- **120fps physics motion**: Calibrated springs (`stiff`, `snappy`, `bouncy`, `standard`, `gentle`), tactile press feedback, morphing containers, animated numbers, and automatic `MediaQuery.disableAnimations` respect.
- **Multi-device by default**: Author once for `watch`, `phone`, `foldableCompact`, `foldableExpanded`, `tablet`, and `desktop` with deterministic Flutter Dart codegen.
- **Universal MCP ready**: Pure-Dart `flawless_mcp` stdio server lets any MCP-compatible IDE or agent inspect schemas, validate 120fps GPU/accessibility rules, and emit clean Dart.

---

## 60-Second Quick Start

Add the packages you need to any Flutter project:

```sh
flutter pub add flawless_core flawless_theme flawless_motion flawless_ui flawless_glass_theme flawless_glass_components
```

Register a design system pack and render adaptive components in minutes:

```dart
import 'package:flawless_glass_components/flawless_glass_components.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

void main() {
  FlawlessGlass.register();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const designSystem = GlassDesignSystem.frosted();
    final theme = createGlassTheme(
      designSystem: designSystem,
      brightness: Brightness.light,
    );

    return MaterialApp(
      theme: theme,
      builder: (_, child) => FlawlessAnimatedTheme(
        designSystem: designSystem,
        data: theme,
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: Center(
          child: FlawlessCard(
            padding: FlawlessCardPadding.lg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Hello, Flawless'),
                const SizedBox(height: 16),
                FlawlessButton(
                  label: 'Continue',
                  radius: FlawlessButtonRadius.pill,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

Swap `GlassDesignSystem.frosted()` for `GlassDesignSystem.liquid()`, `Material3DesignSystem()`, or `NeumorphicDesignSystem()` — your screens stay untouched.

---

## The Flawless Suite (11 Packages)

| Package | Layer | Purpose |
| :--- | :--- | :--- |
| **`flawless_core`** | Pure Dart | Typed W3C DTCG tokens, component specs, canonical Flawless IR v1, validator, and deterministic Dart codegen. |
| **`flawless_motion`** | Runtime | Physics springs, tactile press states, staggered entrances, morphing containers, and animated numbers. |
| **`flawless_theme`** | Runtime | `FlawlessTheme`, spring-driven `FlawlessAnimatedTheme` morphing, subtree overrides, and persistence. |
| **`flawless_ui`** | Facade | 15 design-system-agnostic UI components + pluggable `FlawlessRendererRegistry`. |
| **`flawless_glass_theme`** | Pack | Light & Dark Glassmorphism tokens (`frosted`, `translucent`, `liquid`). |
| **`flawless_glass_components`** | Pack | Frosted glass button, card, and bottom navigation bar with specular rim lighting. |
| **`flawless_material3_theme`** | Pack | Light & Dark Material 3 token definitions. |
| **`flawless_material3_components`** | Pack | Material 3 button, card, and bottom navigation bar implementations. |
| **`flawless_neumorphic`** | Pack | Light & Dark ceramic Neumorphic / Soft UI theme pack and components. |
| **`flawless_mcp`** | Tooling | Universal vendor-neutral stdio JSON-RPC 2.0 MCP server (8 tools, 3 resources, 4 validated presets). |
| **`flawless_cli`** | Tooling | Optional headless sync & repository orchestration (`init`, `add`, `sync`, `pull`, `doctor`). |

---

## Interactive Playground

Explore all 15 components, live W3C DTCG token sliders, Light/Dark morphing across Glass/Material 3/Neumorphic, realistic device frames (`watch`, `phone`, `foldableCompact`, `foldableExpanded`, `tablet`, `desktop`), physics springs, and onboarding flow:

```sh
cd examples/flawless_playground
flutter run -d chrome
```

---

## Universal MCP Server (`flawless_mcp`)

Connect any MCP-compatible IDE or agent over stdio JSON-RPC 2.0:

```json
{
  "mcpServers": {
    "flawless": {
      "command": "dart",
      "args": ["run", "packages/flawless_mcp/bin/flawless_mcp.dart"]
    }
  }
}
```

Exposes 8 tools (`list_components`, `get_component_schema`, `list_presets_by_category`, `get_design_system`, `list_motion_presets`, `validate_ir`, `render_to_dart`, `apply_theme_tokens`) and 3 resources (`flawless://schema/ir-v1`, `flawless://guidelines/craft-and-gpu`, `flawless://tokens/w3c-dtcg`).

---

## Optional CLI Propagation

For teams managing existing Git repositories and CI workflows:

```sh
dart pub global activate flawless_cli
flawless_cli init --with-sample --wire-main
flawless_cli add theme glass
```

---

## Workspace Structure

```text
flawless/
├── packages/
│   ├── flawless_core                  # Pure Dart tokens, specs, IR v1 & codegen
│   ├── flawless_motion                # 120fps physics motion primitives
│   ├── flawless_theme                 # Theme morphing & subtree overrides
│   ├── flawless_ui                    # 15 facade widgets & renderer registry
│   ├── flawless_glass_theme           # Glassmorphism light/dark tokens
│   ├── flawless_glass_components      # Glassmorphism component pack
│   ├── flawless_material3_theme       # Material 3 light/dark tokens
│   ├── flawless_material3_components  # Material 3 component pack
│   ├── flawless_neumorphic            # Neumorphic / Soft UI pack
│   ├── flawless_mcp                   # Universal stdio MCP server
│   └── flawless_cli                   # Optional CLI sync tool
├── examples/
│   ├── flawless_playground            # Interactive multi-device & token playground
│   └── showcase_apps/                 # Reference showcase apps (e.g., Liquid Fintech)
└── community/
    ├── proposals/                     # RFCs & component specs
    └── experimental/                  # Community labs
```

---

## Development & Quality

Managed as a Melos 7 Dart Pub workspace:

```sh
dart run melos bootstrap
dart run melos run format:verify
dart run melos run analyze
dart run melos run test
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md) for architectural laws, naming standards, and PR expectations.

## Code of Conduct

In order to ensure that the Flawless community is welcoming to all, please review and abide by the [Code of Conduct](https://www.contributor-covenant.org/version/3/0/code_of_conduct/). Any violations may be reported to the Flawless Team at flawless@codelabmw.dev.

## Security Vulnerabilities

If you discover a security vulnerability within Flawless, please send an e-mail to flawless@codelabmw.dev. All security vulnerabilities will be promptly addressed.

## License

Open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
