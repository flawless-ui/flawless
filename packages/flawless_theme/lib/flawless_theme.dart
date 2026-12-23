/// Shared theming state, theme-extension contracts, and animated theme
/// morphing primitives for Flawless UI.
library;

import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/animated_theme.dart';

export 'src/animated_theme.dart';
export 'src/theme_data_builder.dart';

/// Abstract persistence interface for [ThemeMode].
abstract class ThemePersistence {
  /// Loads the previously persisted [ThemeMode], if any.
  Future<ThemeMode?> loadThemeMode();

  /// Persists the selected [ThemeMode].
  Future<void> saveThemeMode(ThemeMode mode);
}

/// Abstract persistence interface for the active design-system identifier.
abstract class DesignSystemPersistence {
  /// Loads the previously persisted design-system identifier, if any.
  Future<String?> loadDesignSystemId();

  /// Persists the selected design-system identifier.
  Future<void> saveDesignSystemId(String id);
}

/// Default [ThemeMode] persistence backed by `shared_preferences`.
class SharedPreferencesThemePersistence implements ThemePersistence {
  static const _themeModeKey = 'flawless_theme_mode';

  @override
  Future<ThemeMode?> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final modeIndex = prefs.getInt(_themeModeKey);
    if (modeIndex != null) {
      return ThemeMode.values[modeIndex];
    }
    return null;
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);
  }
}

/// Default design-system persistence backed by `shared_preferences`.
class SharedPreferencesDesignSystemPersistence
    implements DesignSystemPersistence {
  static const _designSystemKey = 'flawless_design_system_id';

  @override
  Future<String?> loadDesignSystemId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_designSystemKey);
  }

  @override
  Future<void> saveDesignSystemId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_designSystemKey, id);
  }
}

/// Orchestrator for active [ThemeMode], active design-system identifier, and
/// persistence.
class FlawlessThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  /// The currently selected [ThemeMode].
  ThemeMode get themeMode => _themeMode;

  String? _designSystemId;

  /// The currently selected design-system identifier (for example `'glass'` or
  /// `'material3'`).
  String? get designSystemId => _designSystemId;

  final ThemePersistence _persistence;
  final DesignSystemPersistence? _designSystemPersistence;

  /// Creates a theme controller with optional persistence hooks and initial
  /// design-system identifier.
  FlawlessThemeController({
    ThemePersistence? persistence,
    DesignSystemPersistence? designSystemPersistence,
    String? initialDesignSystemId,
  })  : _persistence = persistence ?? SharedPreferencesThemePersistence(),
        _designSystemPersistence = designSystemPersistence,
        _designSystemId = initialDesignSystemId {
    _loadThemeMode();
    _loadDesignSystemId();
  }

  Future<void> _loadThemeMode() async {
    final mode = await _persistence.loadThemeMode();
    if (mode != null) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  Future<void> _loadDesignSystemId() async {
    final persistence = _designSystemPersistence;
    if (persistence == null) return;
    final id = await persistence.loadDesignSystemId();
    if (id != null && id != _designSystemId) {
      _designSystemId = id;
      notifyListeners();
    }
  }

  /// Updates and persists the active [ThemeMode].
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _persistence.saveThemeMode(mode);
  }

  /// Updates the active design-system identifier and persists it when a
  /// [DesignSystemPersistence] implementation is configured.
  Future<void> setDesignSystemId(String id) async {
    if (_designSystemId == id) return;
    _designSystemId = id;
    notifyListeners();
    await _designSystemPersistence?.saveDesignSystemId(id);
  }
}

/// Exposes a [FlawlessThemeController] to descendants.
class FlawlessThemeControllerProvider
    extends InheritedNotifier<FlawlessThemeController> {
  /// Creates a provider binding [controller] to [child].
  const FlawlessThemeControllerProvider({
    super.key,
    required FlawlessThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Returns the nearest [FlawlessThemeController], or `null` if absent.
  static FlawlessThemeController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FlawlessThemeControllerProvider>()
        ?.notifier;
  }

  /// Returns the nearest [FlawlessThemeController], asserting that one exists.
  static FlawlessThemeController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(
      controller != null,
      'No FlawlessThemeControllerProvider found in context',
    );
    return controller!;
  }
}

/// Flutter [ThemeExtension] carrying the active [FlawlessDesignSystem] and
/// interpolated typed [FlawlessDesignTokens].
class FlawlessThemeExtension extends ThemeExtension<FlawlessThemeExtension> {
  /// Active design system definition.
  final FlawlessDesignSystem designSystem;

  /// Optional interpolated typed design tokens.
  final FlawlessDesignTokens? tokens;

  /// Normalized theme morph progress (`0.0..1.0`).
  final double morphProgress;

  /// Creates a Flawless theme extension.
  const FlawlessThemeExtension({
    required this.designSystem,
    this.tokens,
    this.morphProgress = 1.0,
  });

  @override
  FlawlessThemeExtension copyWith({
    FlawlessDesignSystem? designSystem,
    FlawlessDesignTokens? tokens,
    double? morphProgress,
  }) {
    return FlawlessThemeExtension(
      designSystem: designSystem ?? this.designSystem,
      tokens: tokens ?? this.tokens,
      morphProgress: morphProgress ?? this.morphProgress,
    );
  }

  @override
  FlawlessThemeExtension lerp(
    ThemeExtension<FlawlessThemeExtension>? other,
    double t,
  ) {
    if (other is! FlawlessThemeExtension) return this;
    if (t <= 0.0) return this;
    if (t >= 1.0) return other;
    final fromTokens = tokens ?? designSystem.tokens;
    final toTokens = other.tokens ?? other.designSystem.tokens;
    return FlawlessThemeExtension(
      designSystem: t < 0.5 ? designSystem : other.designSystem,
      tokens: FlawlessDesignTokens.lerp(fromTokens, toTokens, t),
      morphProgress: t.clamp(0.0, 1.0),
    );
  }
}

/// Inherited design-system scope supporting nested overrides and interpolated
/// morph snapshots.
class FlawlessTheme extends InheritedWidget {
  /// The active design system for this subtree.
  final FlawlessDesignSystem designSystem;

  /// Optional interpolated typed design tokens overriding
  /// `designSystem.tokens` while a morph is in flight.
  final FlawlessDesignTokens? tokens;

  /// Optional snapshot describing an active or completed theme morph.
  final FlawlessThemeMorphData? morphData;

  /// Creates a Flawless design-system scope.
  const FlawlessTheme({
    super.key,
    required this.designSystem,
    this.tokens,
    this.morphData,
    required super.child,
  });

  /// Returns the nearest [FlawlessDesignSystem], or `null` if none is mounted.
  static FlawlessDesignSystem? maybeDesignSystemOf(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<FlawlessTheme>();
    if (inherited != null) return inherited.designSystem;

    final ext = Theme.of(context).extension<FlawlessThemeExtension>();
    return ext?.designSystem;
  }

  /// Returns the nearest [FlawlessDesignSystem], falling back to [fallback].
  static FlawlessDesignSystem designSystemOf(
    BuildContext context, {
    required FlawlessDesignSystem fallback,
  }) {
    return maybeDesignSystemOf(context) ?? fallback;
  }

  /// Returns the nearest interpolated [FlawlessDesignTokens], falling back to
  /// [FlawlessDesignTokens.standard].
  static FlawlessDesignTokens tokensOf(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<FlawlessTheme>();
    if (inherited != null) {
      return inherited.tokens ?? inherited.designSystem.tokens;
    }

    final ext = Theme.of(context).extension<FlawlessThemeExtension>();
    return ext?.tokens ??
        ext?.designSystem.tokens ??
        FlawlessDesignTokens.standard;
  }

  /// Returns the nearest [FlawlessThemeMorphData], or `null` if no
  /// [FlawlessAnimatedTheme] is mounted above [context].
  static FlawlessThemeMorphData? maybeMorphOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FlawlessTheme>()
        ?.morphData;
  }

  /// Returns whether a theme morph animation is currently active above
  /// [context].
  static bool isMorphingOf(BuildContext context) {
    return maybeMorphOf(context)?.isMorphing ?? false;
  }

  @override
  bool updateShouldNotify(FlawlessTheme oldWidget) {
    return !identical(oldWidget.designSystem, designSystem) ||
        oldWidget.tokens != tokens ||
        oldWidget.morphData != morphData;
  }
}
