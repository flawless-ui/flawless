import 'dart:ui';

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';

/// Token-driven adaptive surface container shared by `flawless_ui` default
/// component renderers.
///
/// Automatically responds to the active `FlawlessDesignTokens.surface`
/// treatment (`solid`, `frosted`, `translucent`, `liquid`, or `neumorphic`)
/// with zero hardcoded colors.
class FlawlessAdaptiveSurface extends StatelessWidget {
  /// Child widget rendered inside the surface.
  final Widget child;

  /// Optional corner radius override (defaults to `tokens.radius.md`).
  final BorderRadius? borderRadius;

  /// Internal padding applied inside the surface.
  final EdgeInsetsGeometry padding;

  /// Optional explicit highlight state (for selected/focused controls).
  final bool highlighted;

  /// Whether to apply a `BackdropFilter` blur layer on blurred treatments.
  ///
  /// Set to `false` for nested controls inside an already-blurred glass card
  /// to keep text razor-sharp and avoid stacked `BackdropFilter` GPU cost.
  final bool enableBlur;

  /// Whether this surface floats above a dimmed modal scrim (such as a dialog
  /// or bottom sheet).
  ///
  /// On neumorphic themes, modal surfaces replace bright outer highlight halos
  /// with clean ambient elevation shadows and a crisp ceramic edge border so
  /// they never glow awkwardly over a dark scrim.
  final bool isModalSurface;

  /// Creates an adaptive token-driven surface.
  const FlawlessAdaptiveSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding = EdgeInsets.zero,
    this.highlighted = false,
    this.enableBlur = true,
    this.isModalSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final surface = tokens.surface;
    final radius = borderRadius ?? BorderRadius.circular(tokens.radius.md);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isBlurred = surface.treatment == FlawlessSurfaceTreatment.frosted ||
        surface.treatment == FlawlessSurfaceTreatment.translucent ||
        surface.treatment == FlawlessSurfaceTreatment.liquid;
    final isNeumorphic =
        surface.treatment == FlawlessSurfaceTreatment.neumorphic;

    final outerShadows = isModalSurface && isNeumorphic
        ? _resolveShadowLayers(tokens.elevation.lg, cs)
        : _resolveShadows(surface, cs);
    final borderColor = highlighted
        ? cs.primary.withValues(alpha: isBlurred ? 0.55 : 0.72)
        : (isBlurred
            ? (isDark ? cs.onSurface : cs.surface)
                .withValues(alpha: isDark ? 0.22 : 0.85)
            : (isNeumorphic
                ? (isModalSurface
                    ? (isDark ? cs.onSurface : cs.surface)
                        .withValues(alpha: isDark ? 0.12 : 0.72)
                    : cs.onSurface.withValues(alpha: 0.04))
                : cs.onSurface.withValues(alpha: 0.12)));

    final interior = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: isBlurred
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (isDark ? cs.surface : cs.surface).withValues(
                    alpha: (surface.fillTopOpacity * (isDark ? 0.52 : 1.0))
                        .clamp(0.18, 0.92),
                  ),
                  (isDark ? cs.surface : cs.surface).withValues(
                    alpha: (surface.fillBottomOpacity * (isDark ? 0.44 : 1.0))
                        .clamp(0.12, 0.86),
                  ),
                ],
              )
            : (isNeumorphic
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                          cs.surface, Colors.white, isDark ? 0.045 : 0.26)!,
                      Color.lerp(
                          cs.surface, Colors.black, isDark ? 0.14 : 0.035)!,
                    ],
                  )
                : null),
        color: isBlurred || isNeumorphic ? null : cs.surface,
        border: Border.all(
          color: borderColor,
          width: highlighted ? 1.4 : (isBlurred ? 1.1 : 1.0),
        ),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );

    final clipped = ClipRRect(
      borderRadius: radius,
      child: enableBlur && isBlurred && surface.blurSigma > 0
          ? BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: surface.blurSigma.clamp(0.0, 28.0),
                sigmaY: surface.blurSigma.clamp(0.0, 28.0),
              ),
              child: interior,
            )
          : interior,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: outerShadows,
      ),
      child: clipped,
    );
  }

  List<BoxShadow> _resolveShadows(
    FlawlessSurfaceTokens surface,
    ColorScheme cs,
  ) {
    return _resolveShadowLayers(surface.shadows, cs);
  }

  List<BoxShadow> _resolveShadowLayers(
    List<FlawlessShadowLayer> layers,
    ColorScheme cs,
  ) {
    if (layers.isEmpty) return const [];
    return [
      for (final layer in layers)
        BoxShadow(
          color: parseFlawlessHex(layer.color, fallback: cs.shadow)
              .withValues(alpha: layer.opacity),
          blurRadius: layer.blurRadius,
          spreadRadius: layer.spreadRadius,
          offset: Offset(layer.offsetX, layer.offsetY),
        ),
    ];
  }
}

/// Parses a `#RRGGBB` or `#AARRGGBB` hex string safely with a theme fallback.
Color parseFlawlessHex(String hex, {required Color fallback}) {
  var normalized = hex.replaceFirst('#', '');
  if (normalized.length == 6) {
    normalized = 'FF$normalized';
  }
  final parsed = int.tryParse(normalized, radix: 16);
  return parsed != null ? Color(parsed) : fallback;
}
