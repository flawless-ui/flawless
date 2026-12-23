import 'package:flutter_test/flutter_test.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';
import 'package:flawless_core/flawless_core.dart';

class MockThemePersistence implements ThemePersistence {
  ThemeMode? _mode;
  @override
  Future<ThemeMode?> loadThemeMode() async => _mode;
  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _mode = mode;
  }
}

class MockDesignSystemPersistence implements DesignSystemPersistence {
  String? _id;
  @override
  Future<String?> loadDesignSystemId() async => _id;
  @override
  Future<void> saveDesignSystemId(String id) async {
    _id = id;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('FlawlessThemeController', () {
    test('default theme mode is system', () async {
      final controller =
          FlawlessThemeController(persistence: MockThemePersistence());
      expect(controller.themeMode, ThemeMode.system);
    });

    test('setThemeMode updates and persists', () async {
      final mockPersistence = MockThemePersistence();
      final controller = FlawlessThemeController(persistence: mockPersistence);
      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);
      expect(await mockPersistence.loadThemeMode(), ThemeMode.dark);
    });

    test('setThemeMode notifies listeners', () async {
      final controller =
          FlawlessThemeController(persistence: MockThemePersistence());
      var notified = 0;
      controller.addListener(() {
        notified += 1;
      });

      await controller.setThemeMode(ThemeMode.light);
      expect(notified, greaterThanOrEqualTo(1));
    });
  });

  group('FlawlessThemeControllerProvider', () {
    testWidgets('of(context) returns the provided controller', (tester) async {
      final controller =
          FlawlessThemeController(persistence: MockThemePersistence());

      await tester.pumpWidget(
        MaterialApp(
          home: FlawlessThemeControllerProvider(
            controller: controller,
            child: Builder(
              builder: (context) {
                final resolved = FlawlessThemeControllerProvider.of(context);
                expect(identical(resolved, controller), true);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    });
  });

  group('FlawlessTheme nested overrides', () {
    testWidgets(
        'inherited FlawlessTheme overrides ThemeExtension design system',
        (tester) async {
      final rootDesignSystem = _TestDesignSystem('root');
      final nestedDesignSystem = _TestDesignSystem('nested');

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              FlawlessThemeExtension(designSystem: rootDesignSystem)
            ],
          ),
          home: FlawlessTheme(
            designSystem: nestedDesignSystem,
            child: Builder(
              builder: (context) {
                final resolved = FlawlessTheme.designSystemOf(
                  context,
                  fallback: _TestDesignSystem('fallback'),
                );
                expect(identical(resolved, nestedDesignSystem), true);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    });
  });

  group('Design-system switching & FlawlessThemeController', () {
    test('setDesignSystemId updates, notifies, and persists', () async {
      final dsPersistence = MockDesignSystemPersistence();
      final controller = FlawlessThemeController(
        persistence: MockThemePersistence(),
        designSystemPersistence: dsPersistence,
        initialDesignSystemId: 'glass',
      );
      var notifications = 0;
      controller.addListener(() => notifications += 1);

      expect(controller.designSystemId, 'glass');
      await controller.setDesignSystemId('glass');
      expect(notifications, 0);

      await controller.setDesignSystemId('material3');
      expect(controller.designSystemId, 'material3');
      expect(await dsPersistence.loadDesignSystemId(), 'material3');
      expect(notifications, 1);
    });

    testWidgets(
        'FlawlessThemeControllerProvider.maybeOf returns null if absent',
        (tester) async {
      FlawlessThemeController? resolved;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = FlawlessThemeControllerProvider.maybeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolved, isNull);
    });
  });

  group('createFlawlessThemeData & FlawlessThemeExtension.lerp', () {
    test('maps colorScheme, scaffold background, and attaches extension', () {
      const ds = _TestDesignSystem('solid', primaryHex: '#123456');
      final theme = createFlawlessThemeData(designSystem: ds);
      expect(theme.colorScheme.primary, const Color(0xFF123456));
      final ext = theme.extension<FlawlessThemeExtension>();
      expect(ext, isNotNull);
      expect(identical(ext!.designSystem, ds), isTrue);
      expect(ext.tokens, equals(ds.tokens));
    });

    test('FlawlessThemeExtension.lerp interpolates typed tokens', () {
      final from = FlawlessThemeExtension(
        designSystem: const _TestDesignSystem('a'),
        tokens: FlawlessDesignTokens.standard.copyWith(
          surface: FlawlessSurfaceTokens.solid,
        ),
      );
      final to = FlawlessThemeExtension(
        designSystem: const _TestDesignSystem('b'),
        tokens: FlawlessDesignTokens.standard.copyWith(
          surface: FlawlessSurfaceTokens.frosted,
        ),
      );

      final mid = from.lerp(to, 0.5);
      expect(mid.designSystem.id, 'b');
      expect(mid.tokens!.surface.blurSigma, closeTo(10.0, 0.001));
      expect(mid.morphProgress, closeTo(0.5, 0.001));
    });
  });

  group('FlawlessAnimatedTheme morphing', () {
    final solidDs = _TestDesignSystem(
      'solid',
      primaryHex: '#000000',
      customTokens: FlawlessDesignTokens.standard.copyWith(
        surface: FlawlessSurfaceTokens.solid,
      ),
    );
    final glassDs = _TestDesignSystem(
      'glass',
      primaryHex: '#FFFFFF',
      customTokens: FlawlessDesignTokens.standard.copyWith(
        surface: FlawlessSurfaceTokens.frosted,
      ),
    );

    testWidgets(
        'morphs ThemeData and typed tokens across frames and settles at target',
        (tester) async {
      Color? seenPrimary;
      double? seenBlur;
      bool? seenMorphing;

      Widget buildApp(FlawlessDesignSystem ds) {
        return MaterialApp(
          home: FlawlessAnimatedTheme(
            designSystem: ds,
            child: Builder(
              builder: (context) {
                seenPrimary = Theme.of(context).colorScheme.primary;
                seenBlur = FlawlessTheme.tokensOf(context).surface.blurSigma;
                seenMorphing = FlawlessTheme.isMorphingOf(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(buildApp(solidDs));
      expect(seenPrimary, const Color(0xFF000000));
      expect(seenBlur, 0.0);
      expect(seenMorphing, isFalse);

      await tester.pumpWidget(buildApp(glassDs));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));

      expect(seenMorphing, isTrue);
      expect(seenBlur, greaterThan(0.0));
      expect(seenBlur, lessThan(20.0));
      expect(seenPrimary, isNot(const Color(0xFF000000)));
      expect(seenPrimary, isNot(const Color(0xFFFFFFFF)));

      // Retarget mid-flight back to solid.
      await tester.pumpWidget(buildApp(solidDs));
      await tester.pumpAndSettle();

      expect(seenPrimary, const Color(0xFF000000));
      expect(seenBlur, 0.0);
      expect(seenMorphing, isFalse);
    });

    testWidgets('snaps immediately under MediaQuery disableAnimations',
        (tester) async {
      double? seenBlur;
      bool? seenMorphing;

      Widget buildApp(FlawlessDesignSystem ds) {
        return MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: FlawlessAnimatedTheme(
              designSystem: ds,
              child: Builder(
                builder: (context) {
                  seenBlur = FlawlessTheme.tokensOf(context).surface.blurSigma;
                  seenMorphing = FlawlessTheme.isMorphingOf(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildApp(solidDs));
      await tester.pumpWidget(buildApp(glassDs));
      expect(seenBlur, 20.0);
      expect(seenMorphing, isFalse);
    });

    testWidgets('snaps immediately when reducedMotion is true', (tester) async {
      double? seenBlur;

      Widget buildApp(FlawlessDesignSystem ds) {
        return MaterialApp(
          home: FlawlessAnimatedTheme(
            designSystem: ds,
            reducedMotion: true,
            child: Builder(
              builder: (context) {
                seenBlur = FlawlessTheme.tokensOf(context).surface.blurSigma;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(buildApp(solidDs));
      await tester.pumpWidget(buildApp(glassDs));
      expect(seenBlur, 20.0);
    });
  });
}

class _TestDesignSystem implements FlawlessDesignSystem {
  @override
  final String id;
  final String primaryHex;
  final FlawlessDesignTokens? customTokens;

  const _TestDesignSystem(
    this.id, {
    this.primaryHex = '#0B0F1A',
    this.customTokens,
  });

  @override
  FlawlessColorScheme get colorScheme => _TestColorScheme(primaryHex);

  @override
  FlawlessTypography get typography => _TestTypography();

  @override
  Map<String, FlawlessComponentProperties> get componentProperties => const {};

  @override
  FlawlessSpacing get spacing => _TestSpacing();

  @override
  FlawlessMotion get motion => _TestMotion();

  @override
  FlawlessDesignTokens get tokens =>
      customTokens ?? FlawlessDesignTokens.standard;
}

class _TestColorScheme implements FlawlessColorScheme {
  final String seed;
  const _TestColorScheme(this.seed);

  @override
  String get primary => seed;
  @override
  String get secondary => seed;
  @override
  String get background => seed;
  @override
  String get surface => seed;
  @override
  String get error => seed;
  @override
  String get onPrimary => seed;
  @override
  String get onSecondary => seed;
  @override
  String get onBackground => seed;
  @override
  String get onSurface => seed;
  @override
  String get onError => seed;
}

class _TestTypography implements FlawlessTypography {
  @override
  FlawlessTextStyle get displayLarge => const _TestTextStyle();
  @override
  FlawlessTextStyle get displayMedium => const _TestTextStyle();
  @override
  FlawlessTextStyle get displaySmall => const _TestTextStyle();
  @override
  FlawlessTextStyle get headlineLarge => const _TestTextStyle();
  @override
  FlawlessTextStyle get headlineMedium => const _TestTextStyle();
  @override
  FlawlessTextStyle get headlineSmall => const _TestTextStyle();
  @override
  FlawlessTextStyle get bodyLarge => const _TestTextStyle();
  @override
  FlawlessTextStyle get bodyMedium => const _TestTextStyle();
  @override
  FlawlessTextStyle get bodySmall => const _TestTextStyle();
}

class _TestTextStyle implements FlawlessTextStyle {
  const _TestTextStyle();

  @override
  String get fontFamily => 'Roboto';
  @override
  double get fontSize => 14;
  @override
  double get letterSpacing => 0;
  @override
  double get height => 1;
  @override
  String get fontWeight => 'normal';
}

class _TestSpacing implements FlawlessSpacing {
  @override
  double get xxs => 1;
  @override
  double get xs => 2;
  @override
  double get sm => 3;
  @override
  double get md => 4;
  @override
  double get lg => 5;
  @override
  double get xl => 6;
  @override
  double get xxl => 7;
}

class _TestMotion implements FlawlessMotion {
  @override
  Duration get fast => const Duration(milliseconds: 1);
  @override
  Duration get normal => const Duration(milliseconds: 2);
  @override
  Duration get slow => const Duration(milliseconds: 3);
  @override
  String get easingStandard => 'standard';
  @override
  String get easingDecelerate => 'decelerate';
  @override
  String get easingAccelerate => 'accelerate';
}
