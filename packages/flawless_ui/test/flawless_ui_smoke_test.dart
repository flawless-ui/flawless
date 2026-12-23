import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDesignSystem implements FlawlessDesignSystem {
  @override
  final String id;

  const _FakeDesignSystem(this.id);

  @override
  FlawlessColorScheme get colorScheme => const _FakeColorScheme();

  @override
  FlawlessTypography get typography => const _FakeTypography();

  @override
  Map<String, FlawlessComponentProperties> get componentProperties => const {};

  @override
  FlawlessSpacing get spacing => const _FakeSpacing();

  @override
  FlawlessMotion get motion => FlawlessMotionTokens.standard;

  @override
  FlawlessDesignTokens get tokens => FlawlessDesignTokens.standard;
}

class _FakeColorScheme implements FlawlessColorScheme {
  const _FakeColorScheme();

  @override
  String get primary => '#111318';
  @override
  String get secondary => '#64748B';
  @override
  String get background => '#F2F3F5';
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

class _FakeTextStyle implements FlawlessTextStyle {
  const _FakeTextStyle();

  @override
  String get fontFamily => 'Roboto';
  @override
  double get fontSize => 14;
  @override
  double get letterSpacing => 0;
  @override
  double get height => 1.2;
  @override
  String get fontWeight => 'normal';
}

class _FakeTypography implements FlawlessTypography {
  const _FakeTypography();

  @override
  FlawlessTextStyle get displayLarge => const _FakeTextStyle();
  @override
  FlawlessTextStyle get displayMedium => const _FakeTextStyle();
  @override
  FlawlessTextStyle get displaySmall => const _FakeTextStyle();
  @override
  FlawlessTextStyle get headlineLarge => const _FakeTextStyle();
  @override
  FlawlessTextStyle get headlineMedium => const _FakeTextStyle();
  @override
  FlawlessTextStyle get headlineSmall => const _FakeTextStyle();
  @override
  FlawlessTextStyle get bodyLarge => const _FakeTextStyle();
  @override
  FlawlessTextStyle get bodyMedium => const _FakeTextStyle();
  @override
  FlawlessTextStyle get bodySmall => const _FakeTextStyle();
}

class _FakeSpacing implements FlawlessSpacing {
  const _FakeSpacing();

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

class _MarkerRenderer implements FlawlessComponentRenderer {
  @override
  final String designSystemId;

  const _MarkerRenderer(this.designSystemId);

  @override
  Widget buildButton(BuildContext context, FlawlessButtonProps props) {
    return Text('btn:$designSystemId:${props.label}');
  }

  @override
  Widget buildCard(BuildContext context, FlawlessCardProps props) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('card:$designSystemId'),
        props.child,
      ],
    );
  }

  @override
  Widget buildBottomNavBar(
    BuildContext context,
    FlawlessBottomNavBarProps props,
  ) {
    return Text('nav:$designSystemId:${props.currentIndex}');
  }
}

void main() {
  tearDown(() {
    FlawlessRendererRegistry.instance.clear();
  });

  testWidgets('standalone default renderer renders facades without adapters',
      (tester) async {
    var tapped = false;
    var selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FlawlessCard(
            child: FlawlessButton(
              label: 'Continue',
              onPressed: () => tapped = true,
            ),
          ),
          bottomNavigationBar: FlawlessBottomNavBar(
            items: const [
              FlawlessBottomNavItem(iconCodePoint: 0xe318, label: 'Home'),
              FlawlessBottomNavItem(iconCodePoint: 0xe491, label: 'Profile'),
            ],
            currentIndex: selected,
            onChanged: (i) => selected = i,
          ),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    expect(tapped, isTrue);

    await tester.tap(find.text('Profile'));
    expect(selected, 1);
  });

  testWidgets('custom third-party renderer plugs in via FlawlessRendererScope',
      (tester) async {
    final registry = FlawlessRendererRegistry(
      renderers: const [_MarkerRenderer('custom_brand')],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FlawlessRendererScope(
          registry: registry,
          child: FlawlessTheme(
            designSystem: const _FakeDesignSystem('custom_brand'),
            child: Scaffold(
              body: const FlawlessCard(
                child: FlawlessButton(label: 'Go'),
              ),
              bottomNavigationBar: FlawlessBottomNavBar(
                items: const [
                  FlawlessBottomNavItem(iconCodePoint: 0xe318, label: 'Home'),
                  FlawlessBottomNavItem(iconCodePoint: 0xe491, label: 'Me'),
                ],
                currentIndex: 1,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('card:custom_brand'), findsOneWidget);
    expect(find.text('btn:custom_brand:Go'), findsOneWidget);
    expect(find.text('nav:custom_brand:1'), findsOneWidget);
  });

  testWidgets('subtree FlawlessTheme override switches renderer dynamically',
      (tester) async {
    final registry = FlawlessRendererRegistry(
      renderers: const [
        _MarkerRenderer('alpha'),
        _MarkerRenderer('beta'),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FlawlessRendererScope(
          registry: registry,
          child: FlawlessTheme(
            designSystem: const _FakeDesignSystem('alpha'),
            child: const Scaffold(
              body: Column(
                children: [
                  FlawlessButton(label: 'Root'),
                  FlawlessTheme(
                    designSystem: _FakeDesignSystem('beta'),
                    child: FlawlessButton(label: 'Nested'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('btn:alpha:Root'), findsOneWidget);
    expect(find.text('btn:beta:Nested'), findsOneWidget);
  });

  test('registry register, unregister, clear, and fallback behave cleanly', () {
    final registry = FlawlessRendererRegistry();
    expect(registry.contains('alpha'), isFalse);
    expect(registry.resolve('alpha'), isA<FlawlessDefaultRenderer>());

    const alpha = _MarkerRenderer('alpha');
    registry.register(alpha);
    expect(registry.contains('alpha'), isTrue);
    expect(identical(registry.resolve('alpha'), alpha), isTrue);

    registry.unregister('alpha');
    expect(registry.contains('alpha'), isFalse);

    registry.register(alpha);
    registry.clear();
    expect(registry.contains('alpha'), isFalse);
    expect(registry.resolve(null), isA<FlawlessDefaultRenderer>());
  });
}
