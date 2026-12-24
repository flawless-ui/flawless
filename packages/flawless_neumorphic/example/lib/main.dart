import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

void main() {
  FlawlessNeumorphic.register();
  runApp(const NeumorphicExampleApp());
}

class NeumorphicExampleApp extends StatelessWidget {
  const NeumorphicExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: createNeumorphicTheme(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FlawlessCard(
              padding: FlawlessCardPadding.lg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Neumorphic / Soft UI'),
                  const SizedBox(height: 16),
                  FlawlessButton(
                    label: 'Press Soft Control',
                    radius: FlawlessButtonRadius.pill,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
