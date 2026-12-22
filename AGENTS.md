# AGENTS.md — Flawless Engineering Guide

This guide defines the architecture, coding standards, workspace commands, and contribution rules for the **Flawless** open-source monorepo. Follow these rules on every change to keep all packages clean, composable, performant, and publication-ready.

---

## 1. Repository Overview

Flawless is a Dart Pub Workspace managed with **Melos 7.x** (`sdk: ^3.6.0`).

```text
flawless/
├── packages/                      # Publishable core, theme, UI, and CLI packages
│   ├── flawless_core              # Pure-Dart contracts, design tokens, and primitives
│   ├── flawless_theme             # ThemeMode state, FlawlessTheme, and ThemeExtension
│   ├── flawless_ui                # Design-system-aware facade widgets
│   ├── flawless_cli               # Scaffolding and project tooling CLI
│   ├── flawless_material3_theme   # Material 3 design system tokens and ThemeData factory
│   ├── flawless_material3_components # Material 3 component implementations
│   ├── flawless_glass_theme       # Glassmorphism design system tokens
│   └── flawless_glass_components  # Glassmorphism component implementations
├── community/
│   ├── proposals/                 # RFCs and markdown specs for new components or contracts
│   └── experimental/              # Community design/token lab challenges
└── examples/
    └── showcase_apps/             # Runnable showcase applications (e.g., liquid_fintech)
```

---

## 2. Architecture & Dependency Rules

Flawless enforces strict layered boundaries so design tokens stay portable and widget implementations remain swappable.

### Dependency Flow

```text
flawless_core (pure Dart — zero Flutter imports)
  -> flawless_theme (Flutter runtime orchestration & subtree overrides)
      -> flawless_ui (facade widgets & adapter boundary)
          -> concrete theme & component packages (material3, glass, ...)
```

### Non-Negotiable Rules

1. **Keep `flawless_core` pure Dart.** Never add a `flutter` dependency or `package:flutter` import to `flawless_core`.
2. **Never introduce upward or circular dependencies.** Lower layers must not depend on apps, CLI, or concrete packages above them.
3. **Preserve clean composition over inheritance.** Build UI components by composing standard Flutter widgets with design tokens and contracts. Do not introduce `BaseComponent` widget inheritance hierarchies.
4. **Support subtree overrides.** Components must resolve the active `FlawlessDesignSystem` through `FlawlessTheme` so mixed design systems can coexist on the same screen.
5. **Respect workspace resolution.** Internal package dependencies in `pubspec.yaml` must use `resolution: workspace` and package names/versions — never local `path:` overrides in committed manifests.
6. **Plan toward pluggable adapters.** When changing `flawless_ui`, minimize coupling to concrete theme packages and keep widget APIs strictly driven by `flawless_core` contracts and enums.

---

## 3. Code & Design Standards

### Token-Driven Styling
- Do not hardcode brand hex colors, magic corner radii, or arbitrary animation durations inside component widgets.
- Resolve styling and motion values from the active `FlawlessDesignSystem` and its component property contracts, with explicit, documented defaults.

### Industry-Standard Naming
- Align design-system, component, and token names with **W3C Design Tokens Community Group (DTCG)** and standard Flutter/platform conventions (`color`, `typography`, `spacing`, `radius`, `elevation`, `surface`, `blur`, `border`, `motion`, `spring`, `duration`, `easing`, `opacity`, `breakpoint`, `density`).
- Use clear, recognized design-system terminology (e.g., Material 3, Glass / Glassmorphism, Cupertino, Neumorphic / Soft UI, Minimal) — avoid informal or idiosyncratic nicknames in public APIs.

### Public API & Documentation
- Write concise, accurate Dartdoc (`///`) on every public library, class, enum, constructor, getter, and method.
- Keep comments focused on intent and invariants. Remove dead code, commented-out blocks, debug prints, and scratch notes before committing.
- Keep every package's `README.md`, `CHANGELOG.md`, `example/`, and `LICENSE` accurate and clean.

### Performance & Rendering Hygiene
- Avoid stacking unnecessary `BackdropFilter` layers or expensive offscreen passes.
- Respect reduced-motion preferences (`MediaQuery.disableAnimations`) when adding or tuning animations.
- Scope rebuilds tightly and ensure components handle tight/unbounded layout constraints gracefully (including icon-only buttons and narrow viewports).

### Testing
- Keep all unit and widget tests deterministic, fast, and independent of network access.
- Add or update tests whenever public behavior, token resolution, or CLI file transformations change.

### Formatting & Lints
- Match standard `dart format` output.
- Zero warnings or errors from `dart analyze` across all packages.

---

## 4. Workspace Commands

Run all commands from the repository root (`flawless/`):

| Command | Purpose |
| :--- | :--- |
| `dart pub get` | Resolve workspace dependencies |
| `dart run melos bootstrap` | Bootstrap the Melos 7 workspace |
| `dart run melos run get` | Run `flutter pub get` across all packages |
| `dart run melos run format` | Apply `dart format` across all packages |
| `dart run melos run format:verify` | Verify formatting across publishable packages |
| `dart run melos run analyze` | Run `dart analyze .` across publishable packages |
| `dart run melos run test` | Run all Dart and Flutter test suites |
| `dart run melos run sync:suite-version` | Sync `flawless_cli` suite version constant |
| `dart run melos run publish:dry-run` | Verify `pub.dev` publishing readiness |
| `dart run melos run preflight` | Run full release verification pipeline |

---

## 5. Contribution & PR Checklist

Before opening or merging a pull request:

1. **Branching & Scope**: Develop every change on a focused feature branch (`feat/...`, `fix/...`, `refactor/...`, `docs/...`) targeting clean, reviewable PR history. Keep changes minimal and avoid unrelated churn across packages.
2. **Commits**: Use atomic Conventional Commits (e.g., `feat(core): ...`, `fix(glass): ...`, `refactor(ui): ...`, `docs: ...`, `test(ui): ...`).
3. **Architecture**: Confirm `flawless_core` remains pure Dart and no hardcoded styling leaked into widgets.
4. **Verification**: Confirm these pass locally (matching `.github/workflows/verify.yml`):
   ```sh
   dart run melos run format:verify
   dart run melos run analyze
   dart run melos run test
   ```
5. **Visual / Motion PRs**: Include clear before/after screenshots or short recordings when changing visual output or animations, especially for `community/experimental/` lab challenges and showcase apps.
6. **Public Polish**: Verify no temporary files, secrets, or stray debug artifacts are staged.
