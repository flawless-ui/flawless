import 'package:flawless_core/flawless_core.dart';
import 'package:test/test.dart';

class ExampleColorScheme implements FlawlessColorScheme {
  @override
  String get primary => '#6200EE';
  @override
  String get secondary => '#03DAC6';
  @override
  String get background => '#FFFFFF';
  @override
  String get surface => '#F5F5F5';
  @override
  String get error => '#B00020';
  @override
  String get onPrimary => '#FFFFFF';
  @override
  String get onSecondary => '#000000';
  @override
  String get onBackground => '#000000';
  @override
  String get onSurface => '#000000';
  @override
  String get onError => '#FFFFFF';
}

class ExampleTypography implements FlawlessTypography {
  @override
  FlawlessTextStyle get displayLarge => ExampleTextStyle();
  @override
  FlawlessTextStyle get displayMedium => ExampleTextStyle();
  @override
  FlawlessTextStyle get displaySmall => ExampleTextStyle();
  @override
  FlawlessTextStyle get headlineLarge => ExampleTextStyle();
  @override
  FlawlessTextStyle get headlineMedium => ExampleTextStyle();
  @override
  FlawlessTextStyle get headlineSmall => ExampleTextStyle();
  @override
  FlawlessTextStyle get bodyLarge => ExampleTextStyle();
  @override
  FlawlessTextStyle get bodyMedium => ExampleTextStyle();
  @override
  FlawlessTextStyle get bodySmall => ExampleTextStyle();
}

class ExampleTextStyle implements FlawlessTextStyle {
  @override
  String get fontFamily => 'Roboto';
  @override
  double get fontSize => 16.0;
  @override
  double get letterSpacing => 0.5;
  @override
  double get height => 1.2;
  @override
  String get fontWeight => 'normal';
}

class ExampleComponentProperties implements FlawlessComponentProperties {
  @override
  Map<String, dynamic> get properties =>
      {'borderRadius': 8.0, 'elevation': 2.0};
}

class ExampleDesignSystem implements FlawlessDesignSystem {
  @override
  String get id => 'example';
  @override
  FlawlessColorScheme get colorScheme => ExampleColorScheme();
  @override
  FlawlessTypography get typography => ExampleTypography();
  @override
  Map<String, FlawlessComponentProperties> get componentProperties => {
        'button': ExampleComponentProperties(),
        'card': ExampleComponentProperties(),
      };
  @override
  FlawlessSpacing get spacing => _ExampleSpacing();
  @override
  FlawlessMotion get motion => _ExampleMotion();
  @override
  FlawlessDesignTokens get tokens => FlawlessDesignTokens.standard;
}

class _ExampleSpacing implements FlawlessSpacing {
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

class _ExampleMotion implements FlawlessMotion {
  @override
  Duration get fast => const Duration(milliseconds: 150);
  @override
  Duration get normal => const Duration(milliseconds: 250);
  @override
  Duration get slow => const Duration(milliseconds: 350);
  @override
  String get easingStandard => 'standard';
  @override
  String get easingDecelerate => 'decelerate';
  @override
  String get easingAccelerate => 'accelerate';
}

void main() {
  group('FlawlessDesignSystem', () {
    final designSystem = ExampleDesignSystem();

    test('Primary color is correct', () {
      expect(designSystem.colorScheme.primary, equals('#6200EE'));
    });

    test('Button border radius is correct', () {
      expect(
          designSystem
              .componentProperties['button']?.properties['borderRadius'],
          equals(8.0));
    });
  });

  group('FlawlessComponentPropertiesReader', () {
    test('prefers active values over defaults', () {
      const reader = FlawlessComponentPropertiesReader(
        defaults: {'borderRadius': 8.0, 'enabled': true, 'label': 'Default'},
        active: {'borderRadius': 12.0, 'label': 'Active'},
      );

      expect(reader.doubleValue('borderRadius'), 12.0);
      expect(reader.boolValue('enabled'), true);
      expect(reader.stringValue('label'), 'Active');
    });

    test('mergedMap merges defaults and active maps', () {
      const reader = FlawlessComponentPropertiesReader(
        defaults: {
          'padding': {'h': 12.0, 'v': 8.0, 'x': 1.0},
        },
        active: {
          'padding': {'h': 16.0},
        },
      );

      final merged = reader.mergedMap('padding');
      expect(merged['h'], 16.0);
      expect(merged['v'], 8.0);
      expect(merged['x'], 1.0);
    });

    test('throws a StateError when a typed getter cannot resolve', () {
      const reader = FlawlessComponentPropertiesReader(
        defaults: {'borderRadius': 'not-a-number'},
      );

      expect(
          () => reader.doubleValue('borderRadius'), throwsA(isA<StateError>()));
    });
  });

  group('Component enums', () {
    test('enums have stable index ordering (smoke)', () {
      expect(FlawlessButtonSize.values, [
        FlawlessButtonSize.sm,
        FlawlessButtonSize.md,
        FlawlessButtonSize.lg,
      ]);

      expect(FlawlessCardPadding.values, [
        FlawlessCardPadding.none,
        FlawlessCardPadding.sm,
        FlawlessCardPadding.md,
        FlawlessCardPadding.lg,
      ]);
    });
  });

  group('Typed W3C DTCG tokens JSON round-trip', () {
    test('FlawlessRadiusScale round-trips and supports equality', () {
      const scale = FlawlessRadiusScale.standard;
      final restored = FlawlessRadiusScale.fromJson(scale.toJson());
      expect(restored, equals(scale));
      expect(scale.copyWith(md: 16).md, 16);
    });

    test('FlawlessOpacityScale round-trips and supports equality', () {
      const scale = FlawlessOpacityScale.standard;
      expect(FlawlessOpacityScale.fromJson(scale.toJson()), equals(scale));
      expect(scale.copyWith(frosted: 0.7).frosted, 0.7);
    });

    test('FlawlessElevationScale round-trips layered shadows', () {
      const elevation = FlawlessElevationScale.standard;
      final restored = FlawlessElevationScale.fromJson(elevation.toJson());
      expect(restored, equals(elevation));
      expect(restored.md.length, 2);
    });

    test('FlawlessSurfaceTokens frosted and solid round-trip cleanly', () {
      expect(
        FlawlessSurfaceTokens.fromJson(FlawlessSurfaceTokens.frosted.toJson()),
        equals(FlawlessSurfaceTokens.frosted),
      );
      expect(
        FlawlessSurfaceTokens.fromJson(FlawlessSurfaceTokens.solid.toJson()),
        equals(FlawlessSurfaceTokens.solid),
      );
    });

    test('FlawlessMotionTokens and FlawlessSpringSpec round-trip cleanly', () {
      expect(
        FlawlessSpringSpec.fromJson(FlawlessSpringSpec.bouncy.toJson()),
        equals(FlawlessSpringSpec.bouncy),
      );
      expect(
        FlawlessMotionTokens.fromJson(FlawlessMotionTokens.standard.toJson()),
        equals(FlawlessMotionTokens.standard),
      );
    });

    test('FlawlessBreakpointScale resolves device form factors accurately', () {
      const bp = FlawlessBreakpointScale.standard;
      expect(bp.resolveFormFactor(200), FlawlessDeviceFormFactor.watch);
      expect(bp.resolveFormFactor(390), FlawlessDeviceFormFactor.phone);
      expect(bp.resolveFormFactor(834), FlawlessDeviceFormFactor.tablet);
      expect(bp.resolveFormFactor(1440), FlawlessDeviceFormFactor.desktop);
      expect(FlawlessBreakpointScale.fromJson(bp.toJson()), equals(bp));
    });

    test('FlawlessDensity exposes expected scale factors', () {
      expect(FlawlessDensity.compact.scaleFactor, 0.85);
      expect(FlawlessDensity.comfortable.scaleFactor, 1.0);
      expect(FlawlessDensity.spacious.scaleFactor, 1.15);
    });

    test('FlawlessDesignTokens full bundle round-trips cleanly', () {
      const tokens = FlawlessDesignTokens.standard;
      final restored = FlawlessDesignTokens.fromJson(tokens.toJson());
      expect(restored, equals(tokens));
    });

    test('FlawlessButtonStyleSpec and FlawlessCardStyleSpec round-trip', () {
      const buttonSpec = FlawlessButtonStyleSpec(
        radii: {
          FlawlessButtonRadius.none: 0,
          FlawlessButtonRadius.md: 18,
          FlawlessButtonRadius.pill: 999,
        },
        paddings: {
          FlawlessButtonSize.sm:
              FlawlessEdgePadding(horizontal: 14, vertical: 10),
          FlawlessButtonSize.md:
              FlawlessEdgePadding(horizontal: 18, vertical: 12),
        },
        iconOnlyPadding: {
          FlawlessButtonSize.sm: 6,
          FlawlessButtonSize.md: 8,
        },
        iconOnlySize: {
          FlawlessButtonSize.sm: 18,
          FlawlessButtonSize.md: 20,
        },
        surface: FlawlessSurfaceTokens.frosted,
        disabledOpacity: 0.45,
        iconGap: 10,
        loaderStrokeWidth: 2.2,
        pressScale: 0.965,
        pressHighlightBoost: 0.08,
      );
      expect(
        FlawlessButtonStyleSpec.fromJson(buttonSpec.toJson()),
        equals(buttonSpec),
      );

      const cardSpec = FlawlessCardStyleSpec(
        borderRadius: 32,
        surface: FlawlessSurfaceTokens.frosted,
        paddings: {
          FlawlessCardPadding.none:
              FlawlessEdgePadding(horizontal: 0, vertical: 0),
          FlawlessCardPadding.md:
              FlawlessEdgePadding(horizontal: 20, vertical: 18),
        },
        pressScale: 0.985,
      );
      expect(
        FlawlessCardStyleSpec.fromJson(cardSpec.toJson()),
        equals(cardSpec),
      );
    });
  });

  group('Pure-Dart token interpolation (lerp)', () {
    test('FlawlessDesignTokens.lerp returns endpoints at t=0 and t=1', () {
      const a = FlawlessDesignTokens.standard;
      final b = a.copyWith(
        radius: a.radius.copyWith(md: 24, lg: 36),
        opacity: a.opacity.copyWith(frosted: 0.9),
        surface: FlawlessSurfaceTokens.frosted,
        density: FlawlessDensity.compact,
      );

      expect(FlawlessDesignTokens.lerp(a, b, 0.0), equals(a));
      expect(FlawlessDesignTokens.lerp(a, b, 1.0), equals(b));
    });

    test('FlawlessDesignTokens.lerp smoothly interpolates midpoint values', () {
      const a = FlawlessDesignTokens(
        radius: FlawlessRadiusScale.standard,
        opacity: FlawlessOpacityScale.standard,
        elevation: FlawlessElevationScale.standard,
        surface: FlawlessSurfaceTokens.solid,
        motion: FlawlessMotionTokens.standard,
        breakpoints: FlawlessBreakpointScale.standard,
        density: FlawlessDensity.comfortable,
      );
      final b = a.copyWith(
        radius: a.radius.copyWith(md: 24),
        surface: FlawlessSurfaceTokens.frosted,
        density: FlawlessDensity.compact,
      );

      final mid = FlawlessDesignTokens.lerp(a, b, 0.5);
      expect(mid.radius.md, closeTo(18.0, 0.001));
      expect(mid.surface.blurSigma, closeTo(10.0, 0.001));
      expect(mid.surface.fillTopOpacity, closeTo(0.79, 0.001));
      expect(mid.surface.treatment, FlawlessSurfaceTreatment.frosted);
      expect(mid.density, FlawlessDensity.compact);
      expect(mid.surface.shadows.length, 2);
      // Mismatched shadow list length pads the shorter solid list cleanly.
      expect(mid.surface.shadows[1].opacity, closeTo(0.011, 0.001));
      expect(mid.surface.border, isNotNull);
      expect(mid.surface.specularRim, isNotNull);
      expect(mid.surface.border!.opacity, closeTo(0.5, 0.001));
      expect(mid.surface.specularRim!.topOpacity, closeTo(0.5, 0.001));

      final early = FlawlessDesignTokens.lerp(a, b, 0.25);
      expect(early.surface.treatment, FlawlessSurfaceTreatment.solid);
      expect(early.density, FlawlessDensity.comfortable);
    });

    test('lerpShadowLayers handles mismatched lengths and hex color blending',
        () {
      const single = [
        FlawlessShadowLayer(
          color: '#000000',
          opacity: 1.0,
          blurRadius: 10.0,
          offsetY: 4.0,
        ),
      ];
      const pair = [
        FlawlessShadowLayer(
          color: '#FFFFFF',
          opacity: 0.5,
          blurRadius: 20.0,
          offsetY: 8.0,
        ),
        FlawlessShadowLayer(
          color: '#FF0000',
          opacity: 0.4,
          blurRadius: 12.0,
          offsetY: 6.0,
        ),
      ];

      final mid = lerpShadowLayers(single, pair, 0.5);
      expect(mid.length, 2);
      expect(mid[0].color, '#808080');
      expect(mid[0].opacity, closeTo(0.75, 0.001));
      expect(mid[0].blurRadius, closeTo(15.0, 0.001));
      expect(mid[1].color, '#FF0000');
      expect(mid[1].opacity, closeTo(0.2, 0.001));
      expect(mid[1].blurRadius, closeTo(6.0, 0.001));
    });
  });
}
