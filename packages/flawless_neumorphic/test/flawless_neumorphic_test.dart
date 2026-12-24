import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NeumorphicDesignSystem exposes id and serializable tokens', () {
    const light = NeumorphicDesignSystem(brightness: Brightness.light);
    const dark = NeumorphicDesignSystem(brightness: Brightness.dark);

    expect(light.id, 'neumorphic');
    expect(light.tokens.surface.treatment, FlawlessSurfaceTreatment.neumorphic);
    expect(light.tokens.surface.shadows.length, 2);
    expect(dark.tokens.surface.shadows.length, 2);
    expect(
      FlawlessDesignTokens.fromJson(light.tokens.toJson()),
      equals(light.tokens),
    );
  });

  testWidgets('FlawlessNeumorphic.register dispatches UI facades and taps',
      (tester) async {
    final registry = FlawlessRendererRegistry();
    FlawlessNeumorphic.register(registry);
    var tapped = false;
    var tab = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: createNeumorphicTheme(),
        home: FlawlessRendererScope(
          registry: registry,
          child: Scaffold(
            body: FlawlessCard(
              child: FlawlessButton(
                label: 'Soft Press',
                radius: FlawlessButtonRadius.pill,
                onPressed: () => tapped = true,
              ),
            ),
            bottomNavigationBar: FlawlessBottomNavBar(
              items: const [
                FlawlessBottomNavItem(iconCodePoint: 0xe318, label: 'Home'),
                FlawlessBottomNavItem(iconCodePoint: 0xe491, label: 'Profile'),
              ],
              currentIndex: tab,
              onChanged: (i) => tab = i,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(FlawlessNeumorphicCard), findsOneWidget);
    expect(find.byType(FlawlessNeumorphicButton), findsOneWidget);
    expect(find.byType(FlawlessNeumorphicBottomNavBar), findsOneWidget);

    await tester.tap(find.text('Soft Press'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);

    await tester.tap(find.text('Profile'));
    expect(tab, 1);
  });

  testWidgets('button respects disableAnimations and renders icon-only cleanly',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: createNeumorphicTheme(brightness: Brightness.dark),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 44,
                height: 44,
                child: FlawlessNeumorphicButton(
                  label: '',
                  radius: FlawlessButtonRadius.pill,
                  leadingIcon: const Icon(Icons.bolt_rounded),
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final iconSize = tester.getSize(find.byIcon(Icons.bolt_rounded));
    expect(iconSize.width, greaterThanOrEqualTo(18.0));
  });
}
