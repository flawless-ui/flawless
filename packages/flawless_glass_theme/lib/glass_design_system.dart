/// Glass (glassmorphism) design tokens and component properties for Flawless.
library;

import 'package:flawless_core/flawless_core.dart';

/// Glass (glassmorphism) color tokens for Flawless.
class GlassColorScheme implements FlawlessColorScheme {
  @override
  String get primary => '#111318';
  @override
  String get secondary => '#64748B';
  @override
  String get background => '#EAECEF';
  @override
  String get surface => '#FFFFFF';
  @override
  String get error => '#EF4444';
  @override
  String get onPrimary => '#FFFFFF';
  @override
  String get onSecondary => '#0F172A';
  @override
  String get onBackground => '#111318';
  @override
  String get onSurface => '#111318';
  @override
  String get onError => '#FFFFFF';
}

/// Glass typography tokens for Flawless.
class GlassTypography implements FlawlessTypography {
  @override
  FlawlessTextStyle get displayLarge =>
      GlassTextStyle(fontSize: 56, fontWeight: 'bold');
  @override
  FlawlessTextStyle get displayMedium =>
      GlassTextStyle(fontSize: 44, fontWeight: 'bold');
  @override
  FlawlessTextStyle get displaySmall =>
      GlassTextStyle(fontSize: 34, fontWeight: 'bold');
  @override
  FlawlessTextStyle get headlineLarge =>
      GlassTextStyle(fontSize: 30, fontWeight: 'bold');
  @override
  FlawlessTextStyle get headlineMedium =>
      GlassTextStyle(fontSize: 26, fontWeight: 'bold');
  @override
  FlawlessTextStyle get headlineSmall =>
      GlassTextStyle(fontSize: 22, fontWeight: 'bold');
  @override
  FlawlessTextStyle get bodyLarge =>
      GlassTextStyle(fontSize: 16, fontWeight: 'normal');
  @override
  FlawlessTextStyle get bodyMedium =>
      GlassTextStyle(fontSize: 14, fontWeight: 'normal');
  @override
  FlawlessTextStyle get bodySmall =>
      GlassTextStyle(fontSize: 12, fontWeight: 'normal');
}

/// A concrete implementation of [FlawlessTextStyle] for the glass design system.
class GlassTextStyle implements FlawlessTextStyle {
  @override
  final String fontFamily;
  @override
  final double fontSize;
  @override
  final double letterSpacing;
  @override
  final double height;
  @override
  final String fontWeight;

  GlassTextStyle({
    this.fontFamily = 'Roboto',
    required this.fontSize,
    this.letterSpacing = 0.2,
    this.height = 1.25,
    required this.fontWeight,
  });
}

/// Default component properties for glass buttons.
///
/// Defines sizing, radii, frosted surface diffusion, directional specular rim
/// lighting, layered elevation shadows, and tactile press feedback tokens.
class GlassButtonComponentProperties implements FlawlessComponentProperties {
  /// Creates the default glass button component properties.
  GlassButtonComponentProperties();

  /// Map of default property values used by glass buttons.
  @override
  Map<String, dynamic> get properties => {
        'borderRadius': 18.0,
        'radii': {
          'none': 0.0,
          'sm': 14.0,
          'md': 18.0,
          'lg': 24.0,
          'pill': 999.0,
        },
        'disabledOpacity': 0.45,
        'outlineBorderWidth': 1.2,
        'padding': {
          'sm': {'h': 14.0, 'v': 10.0},
          'md': {'h': 18.0, 'v': 12.0},
          'lg': {'h': 22.0, 'v': 14.0},
        },
        'iconOnlyPadding': {
          'sm': 6.0,
          'md': 8.0,
          'lg': 10.0,
        },
        'iconOnlySize': {
          'sm': 18.0,
          'md': 20.0,
          'lg': 22.0,
        },
        'iconGap': 10.0,
        'loaderStrokeWidth': 2.2,
        'glassBlurSigma': 16.0,
        'glassOpacity': 0.85,
        'variantFillOpacity': {
          'primary': 0.98,
          'secondary': 0.62,
          'surface': 0.76,
          'outline': 0.0,
          'ghost': 0.42,
          'destructive': 0.92,
          'inverse': 0.94,
        },
        'borderOpacity': 0.45,
        'variantBorderOpacity': {
          'primary': 0.24,
          'secondary': 0.72,
          'surface': 0.90,
          'outline': 0.26,
          'ghost': 0.65,
          'destructive': 0.32,
          'inverse': 0.28,
        },
        'highlightOpacity': 0.16,
        'specularTopColor': '#FFFFFF',
        'specularBottomColor': '#FFFFFF',
        'specularWidth': 1.5,
        'outerEdgeOpacity': 0.04,
        'variantSpecularTopOpacity': {
          'primary': 0.28,
          'secondary': 1.0,
          'surface': 1.0,
          'outline': 0.30,
          'ghost': 0.95,
          'destructive': 0.30,
          'inverse': 0.28,
        },
        'variantSpecularBottomOpacity': {
          'primary': 0.06,
          'secondary': 0.52,
          'surface': 0.56,
          'outline': 0.14,
          'ghost': 0.48,
          'destructive': 0.14,
          'inverse': 0.08,
        },
        'shadowOpacity': 0.045,
        'ambientShadowColor': '#0F172A',
        'ambientShadowBlur': 22.0,
        'ambientShadowOffsetY': 8.0,
        'contactShadowColor': '#0F172A',
        'contactShadowBlur': 6.0,
        'contactShadowOffsetY': 2.0,
        'variantShadowOpacity': {
          'primary': 0.14,
          'secondary': 0.045,
          'surface': 0.045,
          'outline': 0.0,
          'ghost': 0.02,
          'destructive': 0.12,
          'inverse': 0.10,
        },
        'variantContactShadowOpacity': {
          'primary': 0.08,
          'secondary': 0.02,
          'surface': 0.02,
          'outline': 0.0,
          'ghost': 0.01,
          'destructive': 0.06,
          'inverse': 0.06,
        },
        'pressScale': 0.965,
        'pressDurationMs': 110,
        'releaseDurationMs': 240,
        'pressHighlightBoost': 0.08,
        'colors': {
          'primary': {
            'background': '#14161B',
            'backgroundTop': '#2E323B',
            'backgroundBottom': '#111318',
            'foreground': '#FFFFFF',
            'border': '#FFFFFF',
          },
          'secondary': {
            'background': '#FFFFFF',
            'backgroundTop': '#FFFFFF',
            'backgroundBottom': '#F4F5F7',
            'foreground': '#7C8492',
            'border': '#FFFFFF',
          },
          'surface': {
            'background': '#FFFFFF',
            'backgroundTop': '#FFFFFF',
            'backgroundBottom': '#F4F5F7',
            'foreground': '#262B35',
            'border': '#FFFFFF',
          },
          'outline': {
            'background': 'transparent',
            'foreground': '#111318',
            'border': '#111318',
          },
          'ghost': {
            'background': '#FFFFFF',
            'backgroundTop': '#FFFFFF',
            'backgroundBottom': '#F4F5F7',
            'foreground': '#8B929E',
            'border': '#FFFFFF',
          },
          'destructive': {
            'background': '#FEE2E2',
            'backgroundTop': '#FEE2E2',
            'backgroundBottom': '#FECACA',
            'foreground': '#7F1D1D',
            'border': '#EF4444',
          },
          'inverse': {
            'background': '#F3F4F6',
            'backgroundTop': '#FFFFFF',
            'backgroundBottom': '#E5E7EB',
            'foreground': '#111318',
            'border': '#FFFFFF',
          },
        },
      };
}

/// Default component properties for glass cards.
///
/// Defines frosted surface diffusion, directional specular rim lighting,
/// layered ambient and contact elevation shadows, and tactile press tokens.
class GlassCardComponentProperties implements FlawlessComponentProperties {
  /// Creates the default glass card component properties.
  GlassCardComponentProperties();

  /// Map of default property values used by glass cards.
  @override
  Map<String, dynamic> get properties => {
        'borderRadius': 32.0,
        'borderWidth': 1.2,
        'glassBlurSigma': 20.0,
        'glassOpacity': 0.78,
        'tintColor': '#FFFFFF',
        'tintTopOpacity': 0.58,
        'tintBottomOpacity': 0.40,
        'borderColor': '#FFFFFF',
        'borderOpacity': 0.42,
        'highlightColor': '#FFFFFF',
        'highlightOpacity': 0.20,
        'innerGlowOpacity': 0.20,
        'specularTopColor': '#FFFFFF',
        'specularTopOpacity': 1.0,
        'specularBottomColor': '#FFFFFF',
        'specularBottomOpacity': 0.55,
        'specularWidth': 1.8,
        'outerEdgeOpacity': 0.045,
        'shadowOpacity': 0.04,
        'ambientShadowColor': '#0F172A',
        'ambientShadowOpacity': 0.04,
        'ambientShadowBlur': 36.0,
        'ambientShadowOffsetY': 14.0,
        'contactShadowColor': '#0F172A',
        'contactShadowOpacity': 0.022,
        'contactShadowBlur': 8.0,
        'contactShadowOffsetY': 2.0,
        'pressScale': 0.985,
        'pressDurationMs': 120,
        'padding': {
          'none': {'h': 0.0, 'v': 0.0},
          'sm': {'h': 14.0, 'v': 14.0},
          'md': {'h': 20.0, 'v': 18.0},
          'lg': {'h': 24.0, 'v': 22.0},
        },
      };
}

/// Default component properties for glass bottom navigation.
class GlassBottomNavComponentProperties implements FlawlessComponentProperties {
  /// Creates the default glass bottom navigation component properties.
  GlassBottomNavComponentProperties();

  /// Map of default property values used by glass bottom navigation.
  @override
  Map<String, dynamic> get properties => {
        'inactiveOpacity': 0.68,
        'height': 72.0,
        'containerRadius': 28.0,
        'containerPaddingH': 12.0,
        'containerPaddingV': 10.0,
        'itemRadius': 18.0,
        'itemPaddingH': 14.0,
        'itemPaddingV': 10.0,
        'itemGap': 8.0,
        'glassBlurSigma': 3.0,
        'glassOpacity': 0.02,
        'borderOpacity': 0.10,
        'highlightOpacity': 0.14,
        'shadowOpacity': 0.06,
      };
}

/// Glass (glassmorphism) design system implementation for Flawless.
///
/// Supports three built-in optical surface treatments:
/// - [GlassDesignSystem.frosted] (default milky diffusion)
/// - [GlassDesignSystem.translucent] (lightweight airy glass)
/// - [GlassDesignSystem.liquid] (high-refraction deep blur & luminous rim)
class GlassDesignSystem implements FlawlessDesignSystem {
  /// Active optical surface treatment for this design system instance.
  final FlawlessSurfaceTreatment surfaceTreatment;

  /// Creates a Glass design system using [surfaceTreatment] (defaults to
  /// [FlawlessSurfaceTreatment.frosted]).
  const GlassDesignSystem({
    this.surfaceTreatment = FlawlessSurfaceTreatment.frosted,
  });

  /// Frosted glass preset with milky luminance headroom and soft elevation.
  const GlassDesignSystem.frosted()
      : surfaceTreatment = FlawlessSurfaceTreatment.frosted;

  /// Lightweight translucent glass preset with restrained diffusion.
  const GlassDesignSystem.translucent()
      : surfaceTreatment = FlawlessSurfaceTreatment.translucent;

  /// High-clarity refractive liquid glass preset with luminous bevel rim.
  const GlassDesignSystem.liquid()
      : surfaceTreatment = FlawlessSurfaceTreatment.liquid;

  @override
  String get id => 'glass';

  @override
  FlawlessColorScheme get colorScheme => GlassColorScheme();

  @override
  FlawlessTypography get typography => GlassTypography();

  @override
  Map<String, FlawlessComponentProperties> get componentProperties => {
        'button': GlassButtonComponentProperties(),
        'card': GlassCardComponentProperties(),
        'bottomNav': GlassBottomNavComponentProperties(),
      };

  @override
  FlawlessSpacing get spacing => _GlassSpacing();

  @override
  FlawlessMotion get motion => _GlassMotion();

  @override
  FlawlessDesignTokens get tokens => FlawlessDesignTokens(
        radius: const FlawlessRadiusScale(
          none: 0,
          xs: 6,
          sm: 14,
          md: 18,
          lg: 24,
          xl: 28,
          xxl: 32,
          full: 999,
        ),
        opacity: FlawlessOpacityScale.standard,
        elevation: FlawlessElevationScale.standard,
        surface: switch (surfaceTreatment) {
          FlawlessSurfaceTreatment.translucent => const FlawlessSurfaceTokens(
              treatment: FlawlessSurfaceTreatment.translucent,
              fillColor: '#FFFFFF',
              fillTopOpacity: 0.36,
              fillBottomOpacity: 0.24,
              blurSigma: 10.0,
              innerGlowOpacity: 0.10,
              specularRim: FlawlessSpecularRimTokens(
                topColor: '#FFFFFF',
                topOpacity: 0.85,
                bottomColor: '#FFFFFF',
                bottomOpacity: 0.38,
                width: 1.2,
                midOpacityFactor: 0.65,
                outerEdgeOpacity: 0.035,
              ),
              shadows: [
                FlawlessShadowLayer(
                  color: '#0F172A',
                  opacity: 0.045,
                  blurRadius: 16,
                  offsetY: 6,
                ),
                FlawlessShadowLayer(
                  color: '#0F172A',
                  opacity: 0.02,
                  blurRadius: 6,
                  offsetY: 2,
                ),
              ],
            ),
          FlawlessSurfaceTreatment.liquid => const FlawlessSurfaceTokens(
              treatment: FlawlessSurfaceTreatment.liquid,
              fillColor: '#FFFFFF',
              fillTopOpacity: 0.48,
              fillBottomOpacity: 0.28,
              blurSigma: 28.0,
              innerGlowOpacity: 0.28,
              specularRim: FlawlessSpecularRimTokens(
                topColor: '#FFFFFF',
                topOpacity: 1.0,
                bottomColor: '#FFFFFF',
                bottomOpacity: 0.68,
                width: 2.1,
                midOpacityFactor: 0.78,
                outerEdgeOpacity: 0.055,
              ),
              shadows: [
                FlawlessShadowLayer(
                  color: '#0F172A',
                  opacity: 0.08,
                  blurRadius: 42,
                  offsetY: 18,
                ),
                FlawlessShadowLayer(
                  color: '#0F172A',
                  opacity: 0.04,
                  blurRadius: 12,
                  offsetY: 4,
                ),
              ],
            ),
          _ => FlawlessSurfaceTokens.frosted,
        },
        motion: const FlawlessMotionTokens(
          fast: Duration(milliseconds: 160),
          normal: Duration(milliseconds: 280),
          slow: Duration(milliseconds: 420),
          easingStandard: 'glass_standard',
          easingDecelerate: 'glass_decelerate',
          easingAccelerate: 'glass_accelerate',
          springStandard: FlawlessSpringSpec.standard,
          springSnappy: FlawlessSpringSpec.snappy,
          springGentle: FlawlessSpringSpec.gentle,
          springBouncy: FlawlessSpringSpec.bouncy,
          pressScale: 0.965,
          pressDuration: Duration(milliseconds: 110),
          releaseDuration: Duration(milliseconds: 240),
        ),
        breakpoints: FlawlessBreakpointScale.standard,
        density: FlawlessDensity.comfortable,
      );
}

class _GlassSpacing implements FlawlessSpacing {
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

class _GlassMotion implements FlawlessMotion {
  @override
  Duration get fast => const Duration(milliseconds: 160);
  @override
  Duration get normal => const Duration(milliseconds: 280);
  @override
  Duration get slow => const Duration(milliseconds: 420);

  @override
  String get easingStandard => 'glass_standard';
  @override
  String get easingDecelerate => 'glass_decelerate';
  @override
  String get easingAccelerate => 'glass_accelerate';
}
