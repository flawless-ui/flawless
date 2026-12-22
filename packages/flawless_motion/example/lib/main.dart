import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const FlawlessMotionExampleApp());
}

class FlawlessMotionExampleApp extends StatefulWidget {
  const FlawlessMotionExampleApp({super.key});

  @override
  State<FlawlessMotionExampleApp> createState() =>
      _FlawlessMotionExampleAppState();
}

class _FlawlessMotionExampleAppState extends State<FlawlessMotionExampleApp> {
  bool _expanded = false;
  double _balance = 21530.86;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: FlawlessStaggeredColumn(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 20,
            children: [
              FlawlessAnimatedNumber(
                value: _balance,
                prefix: r'$',
                style: Theme.of(context).textTheme.displaySmall,
                fractionStyle:
                    Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.45),
                        ),
              ),
              FlawlessTactilePress(
                onTap: () {
                  setState(() {
                    _expanded = !_expanded;
                    _balance += _expanded ? 250 : -250;
                  });
                },
                child: FlawlessMorphContainer(
                  width: _expanded ? 280 : 180,
                  height: _expanded ? 140 : 52,
                  borderRadius: BorderRadius.circular(_expanded ? 28 : 999),
                  spring: FlawlessSpringSpec.snappy,
                  decoration: BoxDecoration(
                    color: cs.primary,
                  ),
                  child: Center(
                    child: Text(
                      _expanded ? 'Tap to Collapse' : 'Tap to Morph',
                      style: TextStyle(color: cs.onPrimary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
