/// Spring- and curve-driven theme morphing primitives for Flawless.
library;

import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../flawless_theme.dart';

/// Immutable snapshot describing an active or completed theme morph.
class FlawlessThemeMorphData {
  /// The currently active design system exposed to descendants.
  final FlawlessDesignSystem designSystem;

  /// The design system transitioned away from, when known.
  final FlawlessDesignSystem? previousDesignSystem;

  /// The interpolated typed token bundle at [progress].
  final FlawlessDesignTokens tokens;

  /// Normalized transition progress between `0.0` and `1.0`.
  final double progress;

  /// Whether a theme morph animation is currently in flight.
  final bool isMorphing;

  /// Creates an immutable theme morph snapshot.
  const FlawlessThemeMorphData({
    required this.designSystem,
    this.previousDesignSystem,
    required this.tokens,
    required this.progress,
    required this.isMorphing,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessThemeMorphData &&
          identical(designSystem, other.designSystem) &&
          identical(previousDesignSystem, other.previousDesignSystem) &&
          tokens == other.tokens &&
          progress == other.progress &&
          isMorphing == other.isMorphing;

  @override
  int get hashCode => Object.hash(
        identityHashCode(designSystem),
        identityHashCode(previousDesignSystem),
        tokens,
        progress,
        isMorphing,
      );
}

/// Smoothly morphs between [FlawlessDesignSystem] instances and Flutter
/// [ThemeData] without unmounting its [child] subtree.
///
/// Uses Newtonian spring physics from `flawless_core` (`FlawlessSpringSpec`)
/// by default, or timed [curve] interpolation when [duration] is provided.
/// Automatically snaps instantaneously when reduced motion is enabled.
class FlawlessAnimatedTheme extends StatefulWidget {
  /// Target design system to morph toward.
  final FlawlessDesignSystem designSystem;

  /// Optional explicit Flutter [ThemeData] corresponding to [designSystem].
  ///
  /// When omitted, a theme is built automatically via
  /// [createFlawlessThemeData].
  final ThemeData? data;

  /// Optional brightness used when synthesizing [ThemeData] from
  /// [designSystem]. Defaults to the ambient `Theme.of(context).brightness`.
  final Brightness? brightness;

  /// Optional spring physics override used when [duration] is `null`.
  ///
  /// Defaults to `designSystem.tokens.motion.springStandard`.
  final FlawlessSpringSpec? spring;

  /// Optional fixed transition duration. When provided, animates using [curve]
  /// instead of a physics spring simulation.
  final Duration? duration;

  /// Curve applied when [duration] is non-null.
  final Curve curve;

  /// Optional explicit reduced-motion override.
  ///
  /// When omitted, falls back to [MediaQuery.maybeDisableAnimationsOf].
  final bool? reducedMotion;

  /// Optional callback invoked when the morph settles at its target theme.
  final VoidCallback? onEnd;

  /// Subtree that remains mounted across design-system transitions.
  final Widget child;

  /// Creates an animated Flawless theme boundary.
  const FlawlessAnimatedTheme({
    super.key,
    required this.designSystem,
    required this.child,
    this.data,
    this.brightness,
    this.spring,
    this.duration,
    this.curve = Curves.easeInOutCubicEmphasized,
    this.reducedMotion,
    this.onEnd,
  });

  @override
  State<FlawlessAnimatedTheme> createState() => _FlawlessAnimatedThemeState();
}

class _FlawlessAnimatedThemeState extends State<FlawlessAnimatedTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _initialized = false;
  late ThemeData _fromTheme;
  late ThemeData _toTheme;
  late ThemeData _curTheme;

  late FlawlessDesignTokens _fromTokens;
  late FlawlessDesignTokens _toTokens;
  late FlawlessDesignTokens _curTokens;

  late FlawlessDesignSystem _fromSystem;
  late FlawlessDesignSystem _toSystem;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1.0)
      ..addListener(_handleTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final resolvedTheme = _resolveThemeData(context);
      final resolvedTokens = widget.designSystem.tokens;
      _fromTheme = resolvedTheme;
      _toTheme = resolvedTheme;
      _curTheme = resolvedTheme;
      _fromTokens = resolvedTokens;
      _toTokens = resolvedTokens;
      _curTokens = resolvedTokens;
      _fromSystem = widget.designSystem;
      _toSystem = widget.designSystem;
      _initialized = true;
    }
  }

  @override
  void didUpdateWidget(covariant FlawlessAnimatedTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    final systemChanged =
        !identical(widget.designSystem, oldWidget.designSystem) ||
            widget.designSystem.id != oldWidget.designSystem.id;
    final themeChanged = widget.data != oldWidget.data ||
        widget.brightness != oldWidget.brightness;

    if (!systemChanged && !themeChanged) return;

    final nextTheme = _resolveThemeData(context);
    final nextTokens = widget.designSystem.tokens;
    final reduced = _isReducedMotion(context);

    if (reduced) {
      _controller.stop();
      _controller.value = 1.0;
      _fromTheme = nextTheme;
      _toTheme = nextTheme;
      _curTheme = nextTheme;
      _fromTokens = nextTokens;
      _toTokens = nextTokens;
      _curTokens = nextTokens;
      _fromSystem = widget.designSystem;
      _toSystem = widget.designSystem;
      widget.onEnd?.call();
      return;
    }

    // Capture live mid-flight values so retargeting never snaps or flickers.
    final activeSystem = _activeSystem(_controller.value.clamp(0.0, 1.0));
    _fromTheme = _curTheme;
    _fromTokens = _curTokens;
    _fromSystem = activeSystem;
    _toTheme = nextTheme;
    _toTokens = nextTokens;
    _toSystem = widget.designSystem;

    final fixedDuration = widget.duration;
    if (fixedDuration != null) {
      _controller.stop();
      _controller.value = 0.0;
      _controller
          .animateTo(1.0, duration: fixedDuration, curve: widget.curve)
          .whenComplete(_handleComplete);
      return;
    }

    final spec =
        widget.spring ?? widget.designSystem.tokens.motion.springStandard;
    final simulation = SpringSimulation(
      SpringDescription(
        mass: spec.mass,
        stiffness: spec.stiffness,
        damping: spec.damping,
      ),
      0.0,
      1.0,
      0.0,
      tolerance: const Tolerance(distance: 0.001, velocity: 0.001),
    );
    _controller.animateWith(simulation).whenComplete(_handleComplete);
  }

  void _handleTick() {
    final t = _controller.value.clamp(0.0, 1.0);
    _curTheme = ThemeData.lerp(_fromTheme, _toTheme, t);
    _curTokens = FlawlessDesignTokens.lerp(_fromTokens, _toTokens, t);
  }

  void _handleComplete() {
    if (!mounted) return;
    if (_controller.value >= 0.99 || !_controller.isAnimating) {
      _curTheme = _toTheme;
      _curTokens = _toTokens;
      _fromSystem = _toSystem;
      widget.onEnd?.call();
    }
  }

  FlawlessDesignSystem _activeSystem(double progress) {
    return progress < 0.5 ? _fromSystem : _toSystem;
  }

  bool _isReducedMotion(BuildContext context) {
    return widget.reducedMotion ??
        MediaQuery.maybeDisableAnimationsOf(context) ??
        false;
  }

  ThemeData _resolveThemeData(BuildContext context) {
    final explicit = widget.data;
    if (explicit != null) return explicit;
    final brightness = widget.brightness ?? Theme.of(context).brightness;
    return createFlawlessThemeData(
      designSystem: widget.designSystem,
      brightness: brightness,
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isReducedMotion(context)) {
      final resolvedTheme = _resolveThemeData(context);
      final resolvedTokens = widget.designSystem.tokens;
      return Theme(
        data: resolvedTheme,
        child: FlawlessTheme(
          designSystem: widget.designSystem,
          tokens: resolvedTokens,
          morphData: FlawlessThemeMorphData(
            designSystem: widget.designSystem,
            previousDesignSystem: null,
            tokens: resolvedTokens,
            progress: 1.0,
            isMorphing: false,
          ),
          child: widget.child,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = _controller.value.clamp(0.0, 1.0);
        final isMorphing = _controller.isAnimating || progress < 1.0;
        final active = isMorphing ? _activeSystem(progress) : _toSystem;
        final morphData = FlawlessThemeMorphData(
          designSystem: active,
          previousDesignSystem: isMorphing ? _fromSystem : null,
          tokens: _curTokens,
          progress: progress,
          isMorphing: isMorphing,
        );

        return Theme(
          data: _curTheme,
          child: FlawlessTheme(
            designSystem: active,
            tokens: _curTokens,
            morphData: morphData,
            child: child!,
          ),
        );
      },
    );
  }
}

/// Opt-in crossfade wrapper for concrete design-system widgets that swap
/// visual renderers (for example Glass frosted cards to Material 3 cards).
///
/// Keyed automatically by the nearest [FlawlessTheme] design-system `id` and
/// honors reduced-motion settings.
class FlawlessThemeMorphTransition extends StatelessWidget {
  /// Child surface rendered using the active design system.
  final Widget child;

  /// Crossfade duration when the active design system changes.
  final Duration duration;

  /// Optional explicit reduced-motion override.
  final bool? reducedMotion;

  /// Creates an opt-in renderer crossfade wrapper.
  const FlawlessThemeMorphTransition({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
    this.reducedMotion,
  });

  @override
  Widget build(BuildContext context) {
    final activeId =
        FlawlessTheme.maybeDesignSystemOf(context)?.id ?? 'default';
    final reduced =
        reducedMotion ?? MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey<String>(activeId),
        child: child,
      ),
    );
  }
}
