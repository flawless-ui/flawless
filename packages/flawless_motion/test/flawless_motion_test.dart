import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlawlessSpring & FlawlessSpringCurve', () {
    test('maps FlawlessSpringSpec to SpringDescription accurately', () {
      const spring = FlawlessSpring(FlawlessSpringSpec.bouncy);
      final desc = spring.toDescription();
      expect(desc.mass, FlawlessSpringSpec.bouncy.mass);
      expect(desc.stiffness, FlawlessSpringSpec.bouncy.stiffness);
      expect(desc.damping, FlawlessSpringSpec.bouncy.damping);
    });

    test('FlawlessSpringCurve starts at 0 and settles at 1', () {
      final curve = FlawlessSpringCurve(
        spec: FlawlessSpringSpec.snappy,
        durationSeconds: 0.8,
      );
      expect(curve.transform(0.0), 0.0);
      expect(curve.transform(1.0), 1.0);
      expect(curve.transform(0.3), greaterThan(0.5));
    });

    test('spring presets have distinct speed and overshoot characteristics',
        () {
      final stiffSim = const FlawlessSpring(FlawlessSpringSpec.stiff)
          .createSimulation(start: 0.0, end: 1.0);
      final snappySim = const FlawlessSpring(FlawlessSpringSpec.snappy)
          .createSimulation(start: 0.0, end: 1.0);
      final standardSim = const FlawlessSpring(FlawlessSpringSpec.standard)
          .createSimulation(start: 0.0, end: 1.0);
      final gentleSim = const FlawlessSpring(FlawlessSpringSpec.gentle)
          .createSimulation(start: 0.0, end: 1.0);
      final bouncySim = const FlawlessSpring(FlawlessSpringSpec.bouncy)
          .createSimulation(start: 0.0, end: 1.0);

      // At t = 100ms, strict ordering: stiff > snappy > standard > gentle.
      expect(stiffSim.x(0.10), greaterThan(snappySim.x(0.10)));
      expect(snappySim.x(0.10), greaterThan(standardSim.x(0.10)));
      expect(standardSim.x(0.10), greaterThan(gentleSim.x(0.10)));
      expect(stiffSim.x(0.10) - standardSim.x(0.10), greaterThan(0.35));

      // At t = 220ms, standard has clearly pulled ahead of gentle (> 0.20 gap).
      expect(standardSim.x(0.22) - gentleSim.x(0.22), greaterThan(0.20));

      // Overshoot profile distinguishes stiff (monotonic), snappy (subtle), and bouncy.
      double peakOf(SpringSimulation sim) => List.generate(
            80,
            (i) => sim.x(i * 0.01),
          ).reduce((a, b) => a > b ? a : b);

      expect(peakOf(stiffSim), lessThanOrEqualTo(1.01));
      expect(peakOf(snappySim), greaterThan(1.01));
      expect(peakOf(snappySim), lessThan(1.06));
      expect(peakOf(bouncySim), greaterThan(1.05));
    });
  });

  group('FlawlessSpringBuilder', () {
    testWidgets('converges smoothly and handles mid-flight retargeting',
        (tester) async {
      double latest = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: FlawlessSpringBuilder(
            initialValue: 0,
            target: 100,
            spring: FlawlessSpringSpec.snappy,
            builder: (_, value, __) {
              latest = value;
              return Text(value.toStringAsFixed(0));
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(latest, greaterThan(0));
      expect(latest, lessThan(120));

      // Retarget mid-flight.
      await tester.pumpWidget(
        MaterialApp(
          home: FlawlessSpringBuilder(
            initialValue: 0,
            target: 200,
            spring: FlawlessSpringSpec.snappy,
            builder: (_, value, __) {
              latest = value;
              return Text(value.toStringAsFixed(0));
            },
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect((latest - 200).abs(), lessThan(0.5));
    });

    testWidgets('snaps immediately under FlawlessReducedMotionScope',
        (tester) async {
      double latest = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: FlawlessReducedMotionScope(
            enabled: true,
            child: FlawlessSpringBuilder(
              initialValue: 0,
              target: 150,
              builder: (_, value, __) {
                latest = value;
                return Text('$value');
              },
            ),
          ),
        ),
      );

      expect(latest, 150);
    });
  });

  group('FlawlessTactilePress', () {
    testWidgets('scales down on press, releases, and invokes onTap',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: FlawlessTactilePress(
                pressedScale: 0.9,
                onTap: () => tapped = true,
                child: const SizedBox(
                  width: 100,
                  height: 48,
                  child: Text('Tap me'),
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tap me')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));

      final pressedTransform = tester.widget<Transform>(
        find.descendant(
          of: find.byType(FlawlessTactilePress),
          matching: find.byType(Transform),
        ),
      );
      expect(pressedTransform.transform.storage[0], lessThan(0.99));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('disables scale under reduced motion', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: FlawlessReducedMotionScope(
            enabled: true,
            child: Scaffold(
              body: Center(
                child: FlawlessTactilePress(
                  pressedScale: 0.85,
                  onTap: () {},
                  child: const Text('Static'),
                ),
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Static')),
      );
      await tester.pump();

      final transform = tester.widget<Transform>(
        find.descendant(
          of: find.byType(FlawlessTactilePress),
          matching: find.byType(Transform),
        ),
      );
      expect(transform.transform.storage[0], 1.0);
      await gesture.up();
    });
  });

  group('FlawlessEntrance & FlawlessStaggeredColumn', () {
    testWidgets('renders staggered children and settles cleanly',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlawlessStaggeredColumn(
              spacing: 8,
              staggerDelay: Duration(milliseconds: 20),
              children: [
                Text('Row 1'),
                Text('Row 2'),
                Text('Row 3'),
              ],
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();

      expect(find.text('Row 1'), findsOneWidget);
      expect(find.text('Row 2'), findsOneWidget);
      expect(find.text('Row 3'), findsOneWidget);
    });

    testWidgets('renders immediately when reduced motion is enabled',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FlawlessReducedMotionScope(
            enabled: true,
            child: FlawlessEntrance(
              delay: Duration(milliseconds: 500),
              child: Text('Instant'),
            ),
          ),
        ),
      );

      expect(find.text('Instant'), findsOneWidget);
    });
  });

  group('FlawlessMorphContainer', () {
    testWidgets('morphs dimensions and radius smoothly with spring physics',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: FlawlessMorphContainer(
                width: 140,
                height: 48,
                borderRadius: BorderRadius.all(Radius.circular(24)),
                child: Text('Morph'),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(FlawlessMorphContainer)).width, 140);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: FlawlessMorphContainer(
                width: 280,
                height: 120,
                borderRadius: BorderRadius.all(Radius.circular(32)),
                spring: FlawlessSpringSpec.snappy,
                child: Text('Morph'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final finalSize = tester.getSize(find.byType(FlawlessMorphContainer));
      expect((finalSize.width - 280).abs(), lessThan(1.0));
      expect((finalSize.height - 120).abs(), lessThan(1.0));
    });

    testWidgets(
        'does not overflow when morphing between pill and tall multi-line column',
        (tester) async {
      for (final preset in [
        FlawlessSpringSpec.snappy,
        FlawlessSpringSpec.stiff,
      ]) {
        Widget buildLab({required bool expanded}) {
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: FlawlessMorphContainer(
                  width: expanded ? 330 : 200,
                  height: expanded ? 148 : 54,
                  borderRadius: BorderRadius.circular(expanded ? 28 : 999),
                  padding: EdgeInsets.all(expanded ? 20 : 12),
                  spring: preset,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 110),
                    child: expanded
                        ? const Column(
                            key: ValueKey(true),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Spring preset'),
                              SizedBox(height: 6),
                              Text('mass 1.0 · stiffness · damping'),
                              SizedBox(height: 8),
                              Text('Tap to collapse pill'),
                            ],
                          )
                        : const Center(
                            key: ValueKey(false),
                            child: Text('Tap to Morph Pill'),
                          ),
                  ),
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildLab(expanded: false));
        expect(tester.takeException(), isNull);

        // Expand pill -> tall column and check intermediate frames.
        await tester.pumpWidget(buildLab(expanded: true));
        for (final ms in [0, 16, 32, 60, 110, 140]) {
          await tester.pump(Duration(milliseconds: ms));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Collapse tall column -> pill and check intermediate frames.
        await tester.pumpWidget(buildLab(expanded: false));
        for (final ms in [0, 16, 32, 60, 110, 140]) {
          await tester.pump(Duration(milliseconds: ms));
          expect(tester.takeException(), isNull);
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('FlawlessAnimatedNumber', () {
    testWidgets('formats grouped currency and settles to target value',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlawlessAnimatedNumber(
              value: 21530.86,
              prefix: r'$',
              decimalDigits: 2,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text(r'$21,530.86', findRichText: true), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FlawlessAnimatedNumber(
              value: 22000.00,
              prefix: r'$',
              decimalDigits: 2,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text(r'$22,000.00', findRichText: true), findsOneWidget);
    });
  });

  group('FlawlessReducedMotionScope precedence', () {
    testWidgets('scoped override takes precedence over MediaQuery',
        (tester) async {
      bool? resolved;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: FlawlessReducedMotionScope(
              enabled: false,
              child: Builder(
                builder: (context) {
                  resolved = FlawlessMotionResolver.isReducedMotion(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );

      expect(resolved, isFalse);
    });
  });
}
