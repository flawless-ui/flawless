import 'package:flawless_glass_components/flawless_glass_components.dart';
import 'package:flawless_material3_components/flawless_material3_components.dart';
import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_playground/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    FlawlessGlass.register();
    FlawlessMaterial3.register();
    FlawlessNeumorphic.register();
  });

  testWidgets('Playground launches cleanly, switches tabs, and switches themes',
      (
    tester,
  ) async {
    await tester.pumpWidget(const FlawlessPlaygroundApp());
    // Use finite pumps because the live skeleton shimmer animates continuously.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 400));

    // Starts on Onboarding tab and flows seamlessly into Blocks on finish.
    expect(find.text('Flawless Playground'), findsOneWidget);
    expect(find.text('One UI, any aesthetic.'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Motion that feels physical.'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Watch to Desktop, once.'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('CORE COMPONENT SUITE (15 BLOCKS)'), findsOneWidget);

    // Switch to Neumorphic design system live.
    await tester.tap(find.text('Neumorphic'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(tester.takeException(), isNull);

    // Switch through Devices and Motion tabs via bottom nav icons.
    await tester.tap(find.byIcon(Icons.devices_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('MULTI-DEVICE IR STUDIO'), findsOneWidget);
    expect(find.text('Watch'), findsOneWidget);
    expect(find.text('Fold Cover'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.animation_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('COMPARE ALL 5 SPRINGS'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Dark mode updates brightness and scaffold background across all 3 systems',
    (tester) async {
      await tester.pumpWidget(const FlawlessPlaygroundApp());
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 400));

      // Navigate from Onboarding to Blocks where theme controls live.
      await tester.tap(find.byIcon(Icons.widgets_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      ThemeData currentTheme() =>
          Theme.of(tester.element(find.text('Flawless Playground')));

      // Starts in Light Glass mode.
      expect(currentTheme().brightness, Brightness.light);
      expect(currentTheme().scaffoldBackgroundColor, const Color(0xFFEAECEF));

      // Toggle to Dark Mode under Glass.
      await tester.tap(find.byIcon(Icons.dark_mode_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(currentTheme().brightness, Brightness.dark);
      expect(currentTheme().scaffoldBackgroundColor, const Color(0xFF0E1117));

      // Switch to Material 3 while in Dark Mode.
      await tester.tap(find.text('Material 3'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(currentTheme().brightness, Brightness.dark);
      expect(currentTheme().scaffoldBackgroundColor, const Color(0xFF111318));

      // Switch to Neumorphic while in Dark Mode.
      await tester.tap(find.text('Neumorphic'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(currentTheme().brightness, Brightness.dark);
      expect(currentTheme().scaffoldBackgroundColor, const Color(0xFF1E222A));

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Batch 2 overlays open Dialog and Toast cleanly', (tester) async {
    await tester.pumpWidget(const FlawlessPlaygroundApp());
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byIcon(Icons.widgets_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    await tester.scrollUntilVisible(
      find.text('Dialog'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -240));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Dialog'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Export Screen'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Export Screen'), findsNothing);

    await tester.tap(find.text('Toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Tokens Synced'), findsOneWidget);

    // Advance past auto-dismiss + exit transition so no pending timers remain.
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Tokens Synced'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
