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

class _MarkerRenderer extends FlawlessComponentRenderer {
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

  testWidgets('Batch 1 controls render, interact, and respect reduced motion',
      (tester) async {
    var switchVal = false;
    var checkVal = false;
    var chipSelected = false;
    var chipDeleted = false;
    var tabIndex = 0;
    var query = '';
    var textValue = '';

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    FlawlessTextField(
                      label: 'Email',
                      hintText: 'you@example.com',
                      onChanged: (v) => setState(() => textValue = v),
                    ),
                    const SizedBox(height: 12),
                    FlawlessSwitch(
                      value: switchVal,
                      label: 'Notifications',
                      onChanged: (v) => setState(() => switchVal = v),
                    ),
                    const SizedBox(height: 12),
                    FlawlessCheckbox(
                      value: checkVal,
                      label: 'Accept terms',
                      onChanged: (v) => setState(() => checkVal = v),
                    ),
                    const SizedBox(height: 12),
                    FlawlessChip(
                      label: 'Fintech',
                      selected: chipSelected,
                      onPressed: () =>
                          setState(() => chipSelected = !chipSelected),
                      onDeleted: () => setState(() => chipDeleted = true),
                    ),
                    const SizedBox(height: 12),
                    FlawlessSearchBar(
                      hintText: 'Search components',
                      onChanged: (v) => setState(() => query = v),
                    ),
                    const SizedBox(height: 12),
                    FlawlessTabs(
                      tabs: const ['Overview', 'Motion', 'Code'],
                      selectedIndex: tabIndex,
                      onChanged: (i) => setState(() => tabIndex = i),
                    ),
                    const SizedBox(height: 12),
                    const FlawlessProgress(value: 0.65),
                    const SizedBox(height: 12),
                    const FlawlessProgress(
                      variant: FlawlessProgressVariant.circular,
                      value: 0.72,
                    ),
                    const SizedBox(height: 12),
                    const FlawlessProgress(
                      variant: FlawlessProgressVariant.skeleton,
                      width: 180,
                      size: 16,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'hi@flawless.dev');
    expect(textValue, 'hi@flawless.dev');

    await tester.tap(find.text('Notifications'));
    await tester.pump();
    expect(switchVal, isTrue);

    await tester.tap(find.text('Accept terms'));
    await tester.pump();
    expect(checkVal, isTrue);

    await tester.tap(find.text('Fintech'));
    await tester.pump();
    expect(chipSelected, isTrue);

    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pump();
    expect(chipDeleted, isTrue);

    await tester.enterText(find.byType(TextField).last, 'Glass');
    await tester.pump();
    expect(query, 'Glass');

    await tester.tap(find.text('Motion'));
    await tester.pump();
    expect(tabIndex, 1);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Batch 2 controls and overlays render and dismiss cleanly',
      (tester) async {
    var tileTapped = false;
    var actionTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Wrap(
                      spacing: 8,
                      children: [
                        FlawlessBadge(
                            label: 'PRO', variant: FlawlessBadgeVariant.solid),
                        FlawlessBadge(count: 142),
                        FlawlessBadge(
                            dot: true, tone: FlawlessAlertVariant.error),
                        FlawlessAvatar(initials: 'james', showOnlineDot: true),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FlawlessListTile(
                      title: 'Studio Sync',
                      subtitle: 'Connected',
                      selected: tileTapped,
                      onTap: () => setState(() => tileTapped = true),
                    ),
                    const SizedBox(height: 12),
                    Builder(
                      builder: (btnContext) => Column(
                        children: [
                          FlawlessButton(
                            label: 'Open Dialog',
                            onPressed: () => showFlawlessDialog<void>(
                              context: btnContext,
                              title: 'Confirm Action',
                              description: 'Ready to proceed?',
                              actions: [
                                FlawlessButton(
                                  label: 'Done',
                                  onPressed: () =>
                                      Navigator.of(btnContext).pop(),
                                ),
                              ],
                            ),
                          ),
                          FlawlessButton(
                            label: 'Open Sheet',
                            onPressed: () => showFlawlessBottomSheet<void>(
                              context: btnContext,
                              title: 'Sheet Title',
                              description: 'Sheet body.',
                              actions: [
                                FlawlessButton(
                                  label: 'Close Sheet',
                                  onPressed: () =>
                                      Navigator.of(btnContext).pop(),
                                ),
                              ],
                            ),
                          ),
                          FlawlessButton(
                            label: 'Open Toast',
                            onPressed: () => showFlawlessToast(
                              btnContext,
                              title: 'Saved',
                              message: 'All changes synced.',
                              variant: FlawlessAlertVariant.success,
                              actionLabel: 'Undo',
                              onAction: () => actionTapped = true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('JA'), findsOneWidget);

    await tester.tap(find.text('Studio Sync'));
    await tester.pump();
    expect(tileTapped, isTrue);

    await tester.tap(find.text('Open Dialog'));
    await tester.pump();
    expect(find.text('Confirm Action'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump();
    expect(find.text('Confirm Action'), findsNothing);

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet Title'), findsOneWidget);
    await tester.tap(find.text('Close Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Sheet Title'), findsNothing);

    await tester.tap(find.text('Open Toast'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(actionTapped, isTrue);
    expect(find.text('Saved'), findsNothing);

    expect(tester.takeException(), isNull);
  });
}
