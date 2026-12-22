import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/widgets.dart';

import 'component_renderer.dart';
import 'default_renderer.dart';

/// Registry mapping design-system identifiers to concrete
/// [FlawlessComponentRenderer] adapters.
///
/// Official and community design-system packages register themselves here so
/// `flawless_ui` facade widgets remain decoupled from concrete implementations.
class FlawlessRendererRegistry {
  final Map<String, FlawlessComponentRenderer> _renderers = {};

  /// Fallback renderer used when no adapter is registered for the requested id.
  final FlawlessComponentRenderer fallback;

  /// Global default renderer registry used across an application.
  static final FlawlessRendererRegistry instance = FlawlessRendererRegistry();

  /// Creates a renderer registry optionally pre-populated with [renderers].
  FlawlessRendererRegistry({
    Iterable<FlawlessComponentRenderer> renderers = const [],
    this.fallback = const FlawlessDefaultRenderer(),
  }) {
    registerAll(renderers);
  }

  /// Registers [renderer] under its [FlawlessComponentRenderer.designSystemId].
  ///
  /// Replaces any previously registered renderer with the same identifier.
  void register(FlawlessComponentRenderer renderer) {
    _renderers[renderer.designSystemId] = renderer;
  }

  /// Registers every renderer in [renderers].
  void registerAll(Iterable<FlawlessComponentRenderer> renderers) {
    for (final renderer in renderers) {
      register(renderer);
    }
  }

  /// Removes the renderer registered under [designSystemId], if present.
  void unregister(String designSystemId) {
    _renderers.remove(designSystemId);
  }

  /// Returns whether a renderer is registered for [designSystemId].
  bool contains(String designSystemId) =>
      _renderers.containsKey(designSystemId);

  /// Clears all registered renderers from this registry.
  void clear() => _renderers.clear();

  /// Returns the registered renderer for [designSystemId], or `null` if none.
  FlawlessComponentRenderer? maybeResolve(String? designSystemId) {
    if (designSystemId == null) return null;
    return _renderers[designSystemId];
  }

  /// Returns the registered renderer for [designSystemId], or [fallback].
  FlawlessComponentRenderer resolve(String? designSystemId) {
    return maybeResolve(designSystemId) ?? fallback;
  }

  /// Resolves the active renderer for [context].
  ///
  /// Lookup order:
  /// 1. Nearest [FlawlessRendererScope] matching the active design system id.
  /// 2. Global [FlawlessRendererRegistry.instance] matching the active id.
  /// 3. Nearest [FlawlessRendererScope.fallback] or global [fallback].
  static FlawlessComponentRenderer resolveFor(BuildContext context) {
    final designSystem = FlawlessTheme.maybeDesignSystemOf(context);
    final id = designSystem?.id;
    final scoped = FlawlessRendererScope.maybeOf(context);

    return scoped?.maybeResolve(id) ??
        instance.maybeResolve(id) ??
        scoped?.fallback ??
        instance.fallback;
  }
}

/// Provides a scoped [FlawlessRendererRegistry] to a widget subtree.
///
/// Useful for isolated previews, tests, or embedding third-party design packs
/// without mutating [FlawlessRendererRegistry.instance].
class FlawlessRendererScope extends InheritedWidget {
  /// The registry exposed to descendants.
  final FlawlessRendererRegistry registry;

  /// Creates a renderer scope wrapping [child].
  const FlawlessRendererScope({
    super.key,
    required this.registry,
    required super.child,
  });

  /// Returns the nearest scoped registry, or `null` if none is mounted.
  static FlawlessRendererRegistry? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FlawlessRendererScope>()
        ?.registry;
  }

  /// Returns the nearest scoped registry, asserting that one is present.
  static FlawlessRendererRegistry of(BuildContext context) {
    final registry = maybeOf(context);
    assert(registry != null, 'No FlawlessRendererScope found in context.');
    return registry!;
  }

  @override
  bool updateShouldNotify(FlawlessRendererScope oldWidget) {
    return !identical(oldWidget.registry, registry);
  }
}
