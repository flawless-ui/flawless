/// Glass (glassmorphism) design tokens and component properties for Flawless.
library;

import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/foundation.dart';

/// Glass (glassmorphism) light color tokens for Flawless.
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

/// Glass (glassmorphism) dark color tokens for Flawless.
class GlassDarkColorScheme implements FlawlessColorScheme {
  @override
  String get primary => '#F8FAFC';
  @override
  String get secondary => '#94A3B8';
  @override
  String get background => '#0E1117';
  @override
  String get surface => '#1A202C';
  @override
  String get error => '#F87171';
  @override
  String get onPrimary => '#0E1117';
  @override
  String get onSecondary => '#0E1117';
  @override
  String get onBackground => '#F3F5F9';
  @override
  String get onSurface => '#F3F5F9';
  @override
  String get onError => '#0E1117';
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
  /// Brightness mode used to resolve surface, rim, and shadow tokens.
  final Brightness brightness;

  /// Creates the default glass button component properties.
  GlassButtonComponentProperties({this.brightness = Brightness.light});

  /// Map of default property values used by glass buttons.
  @override
  Map<String, dynamic> get properties {
    if (brightness == Brightness.dark) {
      return {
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
        'glassOpacity': 0.78,
        'variantFillOpacity': {
          'primary': 0.96,
          'secondary': 0.68,
          'surface': 0.74,
          'outline': 0.0,
          'ghost': 0.44,
          'destructive': 0.90,
          'inverse': 0.92,
        },
        'borderOpacity': 0.32,
        'variantBorderOpacity': {
          'primary': 0.24,
          'secondary': 0.26,
          'surface': 0.32,
          'outline': 0.35,
          'ghost': 0.20,
          'destructive': 0.36,
          'inverse': 0.24,
        },
        'highlightOpacity': 0.12,
        'specularTopColor': '#FFFFFF',
        'specularBottomColor': '#FFFFFF',
        'specularWidth': 1.5,
        'outerEdgeOpacity': 0.10,
        'variantSpecularTopOpacity': {
          'primary': 0.30,
          'secondary': 0.28,
          'surface': 0.34,
          'outline': 0.35,
          'ghost': 0.22,
          'destructive': 0.32,
          'inverse': 0.28,
        },
        'variantSpecularBottomOpacity': {
          'primary': 0.10,
          'secondary': 0.10,
          'surface': 0.12,
          'outline': 0.14,
          'ghost': 0.08,
          'destructive': 0.12,
          'inverse': 0.10,
        },
        'shadowOpacity': 0.28,
        'ambientShadowColor': '#000000',
        'ambientShadowBlur': 22.0,
        'ambientShadowOffsetY': 8.0,
        'contactShadowColor': '#000000',
        'contactShadowBlur': 6.0,
        'contactShadowOffsetY': 2.0,
        'variantShadowOpacity': {
          'primary': 0.36,
          'secondary': 0.28,
          'surface': 0.30,
          'outline': 0.0,
          'ghost': 0.14,
          'destructive': 0.32,
          'inverse': 0.28,
        },
        'variantContactShadowOpacity': {
          'primary': 0.22,
          'secondary': 0.16,
          'surface': 0.18,
          'outline': 0.0,
          'ghost': 0.08,
          'destructive': 0.18,
          'inverse': 0.16,
        },
        'pressScale': 0.965,
        'pressDurationMs': 110,
        'releaseDurationMs': 240,
        'pressHighlightBoost': 0.08,
        'colors': {
          'primary': {
            'background': '#F8FAFC',
            'backgroundTop': '#FFFFFF',
            'backgroundBottom': '#E2E8F0',
            'foreground': '#0E1117',
            'border': '#FFFFFF',
          },
          'secondary': {
            'background': '#1E2534',
            'backgroundTop': '#262F42',
            'backgroundBottom': '#181E2B',
            'foreground': '#CBD5E1',
            'border': '#FFFFFF',
          },
          'surface': {
            'background': '#222A3A',
            'backgroundTop': '#2A3346',
            'backgroundBottom': '#1B2230',
            'foreground': '#F1F5F9',
            'border': '#FFFFFF',
          },
          'outline': {
            'background': 'transparent',
            'foreground': '#F1F5F9',
            'border': '#CBD5E1',
          },
          'ghost': {
            'background': '#1E2534',
            'backgroundTop': '#242C3D',
            'backgroundBottom': '#181E2B',
            'foreground': '#94A3B8',
            'border': '#FFFFFF',
          },
          'destructive': {
            'background': '#7F1D1D',
            'backgroundTop': '#991B1B',
            'backgroundBottom': '#7F1D1D',
            'foreground': '#FEE2E2',
            'border': '#F87171',
          },
          'inverse': {
            'background': '#0F172A',
            'backgroundTop': '#1E293B',
            'backgroundBottom': '#0F172A',
            'foreground': '#F8FAFC',
            'border': '#FFFFFF',
          },
        },
      };
    }

    return {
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
}

/// Default component properties for glass cards.
///
/// Defines frosted surface diffusion, directional specular rim lighting,
/// layered ambient and contact elevation shadows, and tactile press tokens.
class GlassCardComponentProperties implements FlawlessComponentProperties {
  /// Brightness mode used to resolve surface, rim, and shadow tokens.
  final Brightness brightness;

  /// Optical surface treatment preset applied to glass cards.
  final FlawlessSurfaceTreatment surfaceTreatment;

  /// Creates the default glass card component properties.
  GlassCardComponentProperties({
    this.brightness = Brightness.light,
    this.surfaceTreatment = FlawlessSurfaceTreatment.frosted,
  });

  /// Map of default property values used by glass cards.
  @override
  Map<String, dynamic> get properties {
    final isDark = brightness == Brightness.dark;
    final blurSigma = switch (surfaceTreatment) {
      FlawlessSurfaceTreatment.translucent => 10.0,
      FlawlessSurfaceTreatment.liquid => 28.0,
      _ => 20.0,
    };
    final tintTopOpacity = switch ((isDark, surfaceTreatment)) {
      (true, FlawlessSurfaceTreatment.translucent) => 0.42,
      (true, FlawlessSurfaceTreatment.liquid) => 0.54,
      (true, _) => 0.64,
      (false, FlawlessSurfaceTreatment.translucent) => 0.36,
      (false, FlawlessSurfaceTreatment.liquid) => 0.48,
      (false, _) => 0.58,
    };
    final tintBottomOpacity = switch ((isDark, surfaceTreatment)) {
      (true, FlawlessSurfaceTreatment.translucent) => 0.26,
      (true, FlawlessSurfaceTreatment.liquid) => 0.34,
      (true, _) => 0.44,
      (false, FlawlessSurfaceTreatment.translucent) => 0.24,
      (false, FlawlessSurfaceTreatment.liquid) => 0.28,
      (false, _) => 0.40,
    };
    final innerGlowOpacity = switch ((isDark, surfaceTreatment)) {
      (true, FlawlessSurfaceTreatment.translucent) => 0.05,
      (true, FlawlessSurfaceTreatment.liquid) => 0.12,
      (true, _) => 0.08,
      (false, FlawlessSurfaceTreatment.translucent) => 0.10,
      (false, FlawlessSurfaceTreatment.liquid) => 0.28,
      (false, _) => 0.20,
    };
    final specularTopOpacity = switch ((isDark, surfaceTreatment)) {
      (true, FlawlessSurfaceTreatment.translucent) => 0.24,
      (true, FlawlessSurfaceTreatment.liquid) => 0.48,
      (true, _) => 0.34,
      (false, FlawlessSurfaceTreatment.translucent) => 0.85,
      (false, FlawlessSurfaceTreatment.liquid) => 1.0,
      (false, _) => 1.0,
    };
    final specularBottomOpacity = switch ((isDark, surfaceTreatment)) {
      (true, FlawlessSurfaceTreatment.translucent) => 0.08,
      (true, FlawlessSurfaceTreatment.liquid) => 0.18,
      (true, _) => 0.10,
      (false, FlawlessSurfaceTreatment.translucent) => 0.38,
      (false, FlawlessSurfaceTreatment.liquid) => 0.68,
      (false, _) => 0.55,
    };
    final specularWidth = switch (surfaceTreatment) {
      FlawlessSurfaceTreatment.translucent => 1.2,
      FlawlessSurfaceTreatment.liquid => 2.1,
      _ => 1.8,
    };

    if (isDark) {
      return {
        'borderRadius': 32.0,
        'borderWidth': 1.2,
        'glassBlurSigma': blurSigma,
        'glassOpacity': 0.72,
        'tintColor': '#1E2534',
        'tintTopOpacity': tintTopOpacity,
        'tintBottomOpacity': tintBottomOpacity,
        'borderColor': '#FFFFFF',
        'borderOpacity': 0.20,
        'highlightColor': '#FFFFFF',
        'highlightOpacity': innerGlowOpacity,
        'innerGlowOpacity': innerGlowOpacity,
        'specularTopColor': '#FFFFFF',
        'specularTopOpacity': specularTopOpacity,
        'specularBottomColor': '#FFFFFF',
        'specularBottomOpacity': specularBottomOpacity,
        'specularWidth': specularWidth,
        'outerEdgeOpacity': 0.12,
        'shadowOpacity': 0.42,
        'ambientShadowColor': '#000000',
        'ambientShadowOpacity': 0.42,
        'ambientShadowBlur': 36.0,
        'ambientShadowOffsetY': 14.0,
        'contactShadowColor': '#000000',
        'contactShadowOpacity': 0.24,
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

    return {
      'borderRadius': 32.0,
      'borderWidth': 1.2,
      'glassBlurSigma': blurSigma,
      'glassOpacity': 0.78,
      'tintColor': '#FFFFFF',
      'tintTopOpacity': tintTopOpacity,
      'tintBottomOpacity': tintBottomOpacity,
      'borderColor': '#FFFFFF',
      'borderOpacity': 0.42,
      'highlightColor': '#FFFFFF',
      'highlightOpacity': innerGlowOpacity,
      'innerGlowOpacity': innerGlowOpacity,
      'specularTopColor': '#FFFFFF',
      'specularTopOpacity': specularTopOpacity,
      'specularBottomColor': '#FFFFFF',
      'specularBottomOpacity': specularBottomOpacity,
      'specularWidth': specularWidth,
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
}

/// Default component properties for glass bottom navigation.
class GlassBottomNavComponentProperties implements FlawlessComponentProperties {
  /// Brightness mode used to resolve surface, border, and shadow tokens.
  final Brightness brightness;

  /// Creates the default glass bottom navigation component properties.
  GlassBottomNavComponentProperties({this.brightness = Brightness.light});

  /// Map of default property values used by glass bottom navigation.
  @override
  Map<String, dynamic> get properties {
    final isDark = brightness == Brightness.dark;
    return {
      'inactiveOpacity': isDark ? 0.62 : 0.68,
      'height': 72.0,
      'containerRadius': 28.0,
      'containerPaddingH': 12.0,
      'containerPaddingV': 10.0,
      'itemRadius': 18.0,
      'itemPaddingH': 12.0,
      'itemPaddingV': 10.0,
      'itemGap': 6.0,
      'glassBlurSigma': 18.0,
      'glassOpacity': isDark ? 0.72 : 0.58,
      'borderOpacity': isDark ? 0.18 : 0.14,
      'highlightOpacity': isDark ? 0.16 : 0.65,
      'shadowOpacity': isDark ? 0.36 : 0.08,
    };
  }
}

/// Glass (glassmorphism) design system implementation for Flawless.
///
/// Supports three built-in optical surface treatments:
/// - [GlassDesignSystem.frosted] (default milky diffusion)
/// - [GlassDesignSystem.translucent] (lightweight airy glass)
/// - [GlassDesignSystem.liquid] (high-refraction deep blur & luminous rim)
///
/// Each treatment supports both [Brightness.light] and [Brightness.dark].
class GlassDesignSystem implements FlawlessDesignSystem {
  /// Active optical surface treatment for this design system instance.
  final FlawlessSurfaceTreatment surfaceTreatment;

  /// Active brightness mode for this design system instance.
  final Brightness brightness;

  /// Creates a Glass design system using [surfaceTreatment] (defaults to
  /// [FlawlessSurfaceTreatment.frosted]) and [brightness] (defaults to
  /// [Brightness.light]).
  const GlassDesignSystem({
    this.surfaceTreatment = FlawlessSurfaceTreatment.frosted,
    this.brightness = Brightness.light,
  });

  /// Frosted glass preset with milky luminance headroom and soft elevation.
  const GlassDesignSystem.frosted({this.brightness = Brightness.light})
      : surfaceTreatment = FlawlessSurfaceTreatment.frosted;

  /// Lightweight translucent glass preset with restrained diffusion.
  const GlassDesignSystem.translucent({this.brightness = Brightness.light})
      : surfaceTreatment = FlawlessSurfaceTreatment.translucent;

  /// High-clarity refractive liquid glass preset with luminous bevel rim.
  const GlassDesignSystem.liquid({this.brightness = Brightness.light})
      : surfaceTreatment = FlawlessSurfaceTreatment.liquid;

  @override
  String get id => 'glass';

  @override
  FlawlessColorScheme get colorScheme => brightness == Brightness.dark
      ? GlassDarkColorScheme()
      : GlassColorScheme();

  @override
  FlawlessTypography get typography => GlassTypography();

  @override
  Map<String, FlawlessComponentProperties> get componentProperties => {
        'button': GlassButtonComponentProperties(brightness: brightness),
        'card': GlassCardComponentProperties(
          brightness: brightness,
          surfaceTreatment: surfaceTreatment,
        ),
        'bottomNav': GlassBottomNavComponentProperties(brightness: brightness),
      };

  @override
  FlawlessSpacing get spacing => _GlassSpacing();

  @override
  FlawlessMotion get motion => _GlassMotion();

  @override
  FlawlessDesignTokens get tokens {
    final isDark = brightness == Brightness.dark;
    final surface = isDark
        ? switch (surfaceTreatment) {
            FlawlessSurfaceTreatment.translucent => const FlawlessSurfaceTokens(
                treatment: FlawlessSurfaceTreatment.translucent,
                fillColor: '#1E2534',
                fillTopOpacity: 0.42,
                fillBottomOpacity: 0.26,
                blurSigma: 10.0,
                innerGlowOpacity: 0.05,
                specularRim: FlawlessSpecularRimTokens(
                  topColor: '#FFFFFF',
                  topOpacity: 0.24,
                  bottomColor: '#FFFFFF',
                  bottomOpacity: 0.08,
                  width: 1.2,
                  midOpacityFactor: 0.65,
                  outerEdgeOpacity: 0.12,
                ),
                shadows: [
                  FlawlessShadowLayer(
                    color: '#000000',
                    opacity: 0.34,
                    blurRadius: 18,
                    offsetY: 8,
                  ),
                  FlawlessShadowLayer(
                    color: '#000000',
                    opacity: 0.20,
                    blurRadius: 6,
                    offsetY: 2,
                  ),
                ],
              ),
            FlawlessSurfaceTreatment.liquid => const FlawlessSurfaceTokens(
                treatment: FlawlessSurfaceTreatment.liquid,
                fillColor: '#1E2534',
                fillTopOpacity: 0.54,
                fillBottomOpacity: 0.34,
                blurSigma: 28.0,
                innerGlowOpacity: 0.12,
                specularRim: FlawlessSpecularRimTokens(
                  topColor: '#FFFFFF',
                  topOpacity: 0.48,
                  bottomColor: '#FFFFFF',
                  bottomOpacity: 0.18,
                  width: 2.1,
                  midOpacityFactor: 0.78,
                  outerEdgeOpacity: 0.12,
                ),
                shadows: [
                  FlawlessShadowLayer(
                    color: '#000000',
                    opacity: 0.46,
                    blurRadius: 42,
                    offsetY: 18,
                  ),
                  FlawlessShadowLayer(
                    color: '#000000',
                    opacity: 0.26,
                    blurRadius: 12,
                    offsetY: 4,
                  ),
                ],
              ),
            _ => const FlawlessSurfaceTokens(
                treatment: FlawlessSurfaceTreatment.frosted,
                fillColor: '#1E2534',
                fillTopOpacity: 0.64,
                fillBottomOpacity: 0.44,
                blurSigma: 20.0,
                innerGlowOpacity: 0.08,
                specularRim: FlawlessSpecularRimTokens(
                  topColor: '#FFFFFF',
                  topOpacity: 0.34,
                  bottomColor: '#FFFFFF',
                  bottomOpacity: 0.10,
                  width: 1.8,
                  midOpacityFactor: 0.70,
                  outerEdgeOpacity: 0.12,
                ),
                shadows: [
                  FlawlessShadowLayer(
                    color: '#000000',
                    opacity: 0.42,
                    blurRadius: 36,
                    offsetY: 14,
                  ),
                  FlawlessShadowLayer(
                    color: '#000000',
                    opacity: 0.24,
                    blurRadius: 8,
                    offsetY: 2,
                  ),
                ],
              ),
          }
        : switch (surfaceTreatment) {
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
          };

    return FlawlessDesignTokens(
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
      surface: surface,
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
