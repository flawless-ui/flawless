import 'package:flawless_glass_components/flawless_glass_components.dart';
import 'package:flawless_material3_components/flawless_material3_components.dart';
import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_playground/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    FlawlessGlass.register();
    FlawlessMaterial3.register();
    FlawlessNeumorphic.register();
  });

  testWidgets('Playground launches cleanly, switches tabs, and switches themes',
      (tester) async {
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
}
