import 'package:flawless_glass_components/flawless_glass_components.dart';
import 'package:flawless_glass_components/src/specular_rim_painter.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('FlawlessGlassButton renders and responds to tap',
      (WidgetTester tester) async {
    var pressed = false;
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: Scaffold(
          body: FlawlessGlassButton(
            label: 'Glass Button',
            onPressed: () {
              pressed = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('Glass Button'), findsOneWidget);
    await tester.tap(find.text('Glass Button'));
    expect(pressed, isTrue);
  });

  testWidgets('FlawlessGlassButton renders all variants and icon-only mode',
      (WidgetTester tester) async {
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: Scaffold(
          body: Column(
            children: [
              for (final variant in FlawlessButtonVariant.values)
                FlawlessGlassButton(
                  label: variant.name,
                  variant: variant,
                  radius: FlawlessButtonRadius.pill,
                  onPressed: () {},
                ),
              const SizedBox(
                width: 48,
                height: 48,
                child: FlawlessGlassButton(
                  label: '',
                  variant: FlawlessButtonVariant.surface,
                  radius: FlawlessButtonRadius.pill,
                  leadingIcon: Icon(Icons.more_horiz),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    for (final variant in FlawlessButtonVariant.values) {
      expect(find.text(variant.name), findsOneWidget);
    }
    expect(find.byIcon(Icons.more_horiz), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SpecularRimPainter,
      ),
      findsNWidgets(FlawlessButtonVariant.values.length + 1),
    );
  });

  testWidgets('FlawlessGlassButton applies tactile press scale and releases',
      (WidgetTester tester) async {
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: Scaffold(
          body: Center(
            child: FlawlessGlassButton(
              label: 'Press',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Press')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    final pressedScale = tester.widget<AnimatedScale>(
      find.byType(AnimatedScale),
    );
    expect(pressedScale.scale, lessThan(1.0));

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));

    final releasedScale = tester.widget<AnimatedScale>(
      find.byType(AnimatedScale),
    );
    expect(releasedScale.scale, 1.0);
  });

  testWidgets('FlawlessGlassButton respects disableAnimations',
      (WidgetTester tester) async {
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Center(
              child: FlawlessGlassButton(
                label: 'Reduced',
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Reduced')),
    );
    await tester.pump();

    final animatedScale = tester.widget<AnimatedScale>(
      find.byType(AnimatedScale),
    );
    expect(animatedScale.scale, 1.0);
    expect(animatedScale.duration, Duration.zero);

    await gesture.up();
  });

  testWidgets('FlawlessGlassButton disables interaction when loading',
      (WidgetTester tester) async {
    var tapped = false;
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: Scaffold(
          body: FlawlessGlassButton(
            label: 'Sending',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FlawlessGlassButton));
    expect(tapped, isFalse);
  });

  testWidgets('FlawlessGlassCard renders unclipped outer shadows, rim, and tap',
      (WidgetTester tester) async {
    var tapped = false;
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: Scaffold(
          body: FlawlessGlassCard(
            onTap: () => tapped = true,
            child: const Text('Card Child'),
          ),
        ),
      ),
    );

    expect(find.byType(FlawlessGlassCard), findsOneWidget);
    expect(find.text('Card Child'), findsOneWidget);

    final cardContainer = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(FlawlessGlassCard),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = cardContainer.decoration! as BoxDecoration;
    expect(decoration.boxShadow, isNotNull);
    expect(decoration.boxShadow!.length, 2);

    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SpecularRimPainter,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Card Child'));
    expect(tapped, isTrue);
  });

  testWidgets(
      'FlawlessGlassButton icon-only circular button preserves readable icon size',
      (WidgetTester tester) async {
    final ds = GlassDesignSystem();

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: ds),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 42,
              height: 42,
              child: FlawlessGlassButton(
                label: '',
                variant: FlawlessButtonVariant.surface,
                size: FlawlessButtonSize.md,
                radius: FlawlessButtonRadius.pill,
                leadingIcon: Icon(Icons.notifications_rounded),
              ),
            ),
          ),
        ),
      ),
    );

    final iconSize = tester.getSize(find.byIcon(Icons.notifications_rounded));
    expect(iconSize.width, greaterThanOrEqualTo(18.0));
    expect(iconSize.height, greaterThanOrEqualTo(18.0));
  });

  testWidgets('FlawlessGlass.register dispatches UI facades to Glass widgets',
      (WidgetTester tester) async {
    final registry = FlawlessRendererRegistry();
    FlawlessGlass.register(registry);

    await tester.pumpWidget(
      MaterialApp(
        theme: createGlassTheme(designSystem: GlassDesignSystem()),
        home: FlawlessRendererScope(
          registry: registry,
          child: Scaffold(
            body: const FlawlessCard(
              child: FlawlessButton(label: 'Glass Facade'),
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

    expect(find.byType(FlawlessGlassCard), findsOneWidget);
    expect(find.byType(FlawlessGlassButton), findsOneWidget);
    expect(find.byType(FlawlessGlassBottomNavBar), findsOneWidget);
  });
}
