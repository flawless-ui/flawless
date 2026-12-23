import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/widgets.dart';

/// Controls whether Flawless motion primitives should suppress animations
/// within a widget subtree.
///
/// Useful in automated tests, live accessibility toggles, and visual editors
/// without mutating the ambient [MediaQueryData].
class FlawlessReducedMotionScope extends InheritedWidget {
  /// When `true`, motion primitives snap immediately to target states.
  final bool enabled;

  /// Creates a reduced-motion override scope wrapping [child].
  const FlawlessReducedMotionScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  /// Returns the nearest scoped override, or `null` if none is mounted.
  static bool? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FlawlessReducedMotionScope>()
        ?.enabled;
  }

  @override
  bool updateShouldNotify(FlawlessReducedMotionScope oldWidget) {
    return oldWidget.enabled != enabled;
  }
}

/// Isolates an animated subtree in a dedicated [RepaintBoundary] to keep
/// neighboring static content free from unnecessary GPU repaints.
class FlawlessMotionBoundary extends StatelessWidget {
  /// The animated subtree to isolate.
  final Widget child;

  /// Creates a motion repaint boundary.
  const FlawlessMotionBoundary({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(child: child);
  }
}

/// Resolves motion tokens and reduced-motion preferences from [BuildContext].
abstract final class FlawlessMotionResolver {
  /// Returns the active design system's [FlawlessMotionTokens], falling back to
  /// [FlawlessMotionTokens.standard] when no theme is mounted.
  static FlawlessMotionTokens tokensOf(BuildContext context) {
    return FlawlessTheme.maybeDesignSystemOf(context)?.tokens.motion ??
        FlawlessMotionTokens.standard;
  }

  /// Returns `true` when reduced motion is enabled via either
  /// [FlawlessReducedMotionScope] or [MediaQuery.disableAnimationsOf].
  static bool isReducedMotion(BuildContext context) {
    final scoped = FlawlessReducedMotionScope.maybeOf(context);
    if (scoped != null) return scoped;
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }
}
