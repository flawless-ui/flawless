import 'package:flawless_material3_components/flawless_material3_components.dart';
import 'package:flawless_material3_theme/flawless_material3_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FlawlessMaterial3Button renders and responds to tap',
      (WidgetTester tester) async {
    bool pressed = false;
    final material3DesignSystem = Material3DesignSystem();
    await tester.pumpWidget(
      MaterialApp(
        theme: createMaterial3Theme(designSystem: material3DesignSystem),
        home: Scaffold(
          body: FlawlessMaterial3Button(
            label: 'Test Button',
            onPressed: () {
              pressed = true;
            },
          ),
        ),
      ),
    );
    expect(find.text('Test Button'), findsOneWidget);
    await tester.tap(find.text('Test Button'));
    expect(pressed, isTrue);
  });

  testWidgets(
      'FlawlessMaterial3.register dispatches UI facades to Material 3 widgets',
      (WidgetTester tester) async {
    final registry = FlawlessRendererRegistry();
    FlawlessMaterial3.register(registry);

    await tester.pumpWidget(
      MaterialApp(
        theme: createMaterial3Theme(designSystem: Material3DesignSystem()),
        home: FlawlessRendererScope(
          registry: registry,
          child: Scaffold(
            body: const FlawlessCard(
              child: FlawlessButton(label: 'M3 Facade'),
            ),
            bottomNavigationBar: FlawlessBottomNavBar(
              items: const [
                FlawlessBottomNavItem(iconCodePoint: 0xe318, label: 'Home'),
                FlawlessBottomNavItem(iconCodePoint: 0xe491, label: 'Profile'),
              ],
              currentIndex: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.byType(FlawlessMaterial3Card), findsOneWidget);
    expect(find.byType(FlawlessMaterial3Button), findsOneWidget);
    expect(find.byType(FlawlessMaterial3BottomNavBar), findsOneWidget);
  });

  testWidgets('icon-only 42x42 pill button renders cleanly with zero overflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: createMaterial3Theme(designSystem: Material3DesignSystem()),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 42,
              height: 42,
              child: FlawlessMaterial3Button(
                label: '',
                radius: FlawlessButtonRadius.pill,
                leadingIcon: const Icon(Icons.visibility_rounded),
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final iconSize = tester.getSize(find.byIcon(Icons.visibility_rounded));
    expect(iconSize.width, greaterThanOrEqualTo(18.0));
  });
}
