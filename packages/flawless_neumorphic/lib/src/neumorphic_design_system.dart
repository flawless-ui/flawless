/// Neumorphic (Soft UI) design-system tokens and Flutter theme builder.
library;

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';

/// Light ceramic color scheme for Neumorphic / Soft UI.
class NeumorphicLightColorScheme implements FlawlessColorScheme {
  /// Creates the light Neumorphic color scheme.
  const NeumorphicLightColorScheme();

  @override
  String get primary => '#1F2937';
  @override
  String get secondary => '#64748B';
  @override
  String get background => '#E8ECF2';
  @override
  String get surface => '#E8ECF2';
  @override
  String get error => '#DC2626';
  @override
  String get onPrimary => '#FFFFFF';
  @override
  String get onSecondary => '#0F172A';
  @override
  String get onBackground => '#1E2430';
  @override
  String get onSurface => '#1E2430';
  @override
  String get onError => '#FFFFFF';
}

/// Dark matte color scheme for Neumorphic / Soft UI.
class NeumorphicDarkColorScheme implements FlawlessColorScheme {
  /// Creates the dark Neumorphic color scheme.
  const NeumorphicDarkColorScheme();

  @override
  String get primary => '#E2E8F0';
  @override
  String get secondary => '#94A3B8';
  @override
  String get background => '#1E222A';
  @override
  String get surface => '#1E222A';
  @override
  String get error => '#F87171';
  @override
  String get onPrimary => '#0F172A';
  @override
  String get onSecondary => '#E2E8F0';
  @override
  String get onBackground => '#E6EAF2';
  @override
  String get onSurface => '#E6EAF2';
  @override
  String get onError => '#1E222A';
}

/// Typography tokens for Neumorphic / Soft UI.
class NeumorphicTypography implements FlawlessTypography {
  /// Creates the Neumorphic typography scale.
  const NeumorphicTypography();

  @override
  FlawlessTextStyle get displayLarge =>
      const _NeumorphicTextStyle(fontSize: 54, fontWeight: 'w600');
  @override
  FlawlessTextStyle get displayMedium =>
      const _NeumorphicTextStyle(fontSize: 42, fontWeight: 'w600');
  @override
  FlawlessTextStyle get displaySmall =>
      const _NeumorphicTextStyle(fontSize: 34, fontWeight: 'w600');
  @override
  FlawlessTextStyle get headlineLarge =>
      const _NeumorphicTextStyle(fontSize: 28, fontWeight: 'w600');
  @override
  FlawlessTextStyle get headlineMedium =>
      const _NeumorphicTextStyle(fontSize: 24, fontWeight: 'w600');
  @override
  FlawlessTextStyle get headlineSmall =>
      const _NeumorphicTextStyle(fontSize: 20, fontWeight: 'w600');
  @override
  FlawlessTextStyle get bodyLarge =>
      const _NeumorphicTextStyle(fontSize: 16, fontWeight: 'w500');
  @override
  FlawlessTextStyle get bodyMedium =>
      const _NeumorphicTextStyle(fontSize: 14, fontWeight: 'normal');
  @override
  FlawlessTextStyle get bodySmall =>
      const _NeumorphicTextStyle(fontSize: 12, fontWeight: 'normal');
}

class _NeumorphicTextStyle implements FlawlessTextStyle {
  @override
  final String fontFamily = 'Roboto';
  @override
  final double fontSize;
  @override
  final double letterSpacing = 0.1;
  @override
  final double height = 1.25;
  @override
  final String fontWeight;

  const _NeumorphicTextStyle({
    required this.fontSize,
    required this.fontWeight,
  });
}

class _NeumorphicSpacing implements FlawlessSpacing {
  const _NeumorphicSpacing();

  @override
  double get xxs => 4;
  @override
  double get xs => 8;
  @override
  double get sm => 12;
  @override
  double get md => 16;
  @override
  double get lg => 24;
  @override
  double get xl => 32;
  @override
  double get xxl => 40;
}

/// Official Neumorphic / Soft UI design system for Flawless.
class NeumorphicDesignSystem implements FlawlessDesignSystem {
  /// Target brightness controlling highlight/shade shadow balance.
  final Brightness brightness;

  /// Creates a Neumorphic design system.
  const NeumorphicDesignSystem({this.brightness = Brightness.light});

  @override
  String get id => 'neumorphic';

  @override
  FlawlessColorScheme get colorScheme => brightness == Brightness.dark
      ? const NeumorphicDarkColorScheme()
      : const NeumorphicLightColorScheme();

  @override
  FlawlessTypography get typography => const NeumorphicTypography();

  @override
  Map<String, FlawlessComponentProperties> get componentProperties => const {};

  @override
  FlawlessSpacing get spacing => const _NeumorphicSpacing();

  @override
  FlawlessMotion get motion => FlawlessMotionTokens.standard;

  @override
  FlawlessDesignTokens get tokens => FlawlessDesignTokens(
        radius: const FlawlessRadiusScale(
          none: 0,
          xs: 6,
          sm: 12,
          md: 18,
          lg: 24,
          xl: 28,
          xxl: 32,
          full: 999,
        ),
        opacity: FlawlessOpacityScale.standard,
        elevation: FlawlessElevationScale.standard,
        surface: brightness == Brightness.dark
            ? const FlawlessSurfaceTokens(
                treatment: FlawlessSurfaceTreatment.neumorphic,
                fillColor: '#1E222A',
                fillTopOpacity: 1.0,
                fillBottomOpacity: 1.0,
                blurSigma: 0.0,
                innerGlowOpacity: 0.0,
                shadows: [
                  FlawlessShadowLayer(
                    color: '#2A303C',
                    opacity: 0.82,
                    blurRadius: 14,
                    offsetX: -6,
                    offsetY: -6,
                  ),
                  FlawlessShadowLayer(
                    color: '#0D1014',
                    opacity: 0.72,
                    blurRadius: 16,
                    offsetX: 6,
                    offsetY: 6,
                  ),
                ],
              )
            : const FlawlessSurfaceTokens(
                treatment: FlawlessSurfaceTreatment.neumorphic,
                fillColor: '#E8ECF2',
                fillTopOpacity: 1.0,
                fillBottomOpacity: 1.0,
                blurSigma: 0.0,
                innerGlowOpacity: 0.0,
                shadows: [
                  FlawlessShadowLayer(
                    color: '#FFFFFF',
                    opacity: 0.92,
                    blurRadius: 14,
                    offsetX: -6,
                    offsetY: -6,
                  ),
                  FlawlessShadowLayer(
                    color: '#9BA8BC',
                    opacity: 0.44,
                    blurRadius: 16,
                    offsetX: 6,
                    offsetY: 6,
                  ),
                ],
              ),
        motion: FlawlessMotionTokens.standard,
        breakpoints: FlawlessBreakpointScale.standard,
        density: FlawlessDensity.comfortable,
      );
}

/// Builds a Flutter [ThemeData] configured for [NeumorphicDesignSystem].
ThemeData createNeumorphicTheme({
  NeumorphicDesignSystem? designSystem,
  Brightness brightness = Brightness.light,
}) {
  final effectiveSystem =
      designSystem ?? NeumorphicDesignSystem(brightness: brightness);
  return createFlawlessThemeData(
    designSystem: effectiveSystem,
    brightness: brightness,
  );
}
