# flawless_neumorphic

Official **Neumorphic / Soft UI** design system and pluggable renderer pack for **Flawless UI** — delivering ceramic soft-extruded surfaces, paired highlight/shade elevation, and tactile spring press physics.

## Usage

```dart
import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

void main() {
  FlawlessNeumorphic.register();
  runApp(
    MaterialApp(
      theme: createNeumorphicTheme(
        designSystem: const NeumorphicDesignSystem(),
      ),
      home: const Scaffold(
        body: Center(
          child: FlawlessCard(
            child: FlawlessButton(label: 'Tactile Soft UI'),
          ),
        ),
      ),
    ),
  );
}
```
