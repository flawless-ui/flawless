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

    expect(find.text('Flawless Playground'), findsOneWidget);
    expect(find.text('BATCH 1 COMPONENT SUITE'), findsOneWidget);

    // Switch to Neumorphic design system live.
    await tester.tap(find.text('Neumorphic'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(tester.takeException(), isNull);

    // Switch through Devices, Motion, and Onboard tabs.
    await tester.tap(find.text('Devices'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('MULTI-DEVICE IR STUDIO'), findsOneWidget);

    await tester.tap(find.text('Motion'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('COMPARE ALL 5 SPRINGS'), findsOneWidget);

    await tester.tap(find.text('Onboard'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('One UI, any aesthetic.'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Dark mode updates brightness and scaffold background across all 3 systems',
    (tester) async {
      await tester.pumpWidget(const FlawlessPlaygroundApp());
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 400));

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
}
