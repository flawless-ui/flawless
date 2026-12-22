# flawless_motion

Physics-based spring motion, tactile interaction states, morphing containers, and choreography primitives for **Flawless UI**.

## Features

- **Real Newtonian Spring Physics**: Interruptible, velocity-preserving `SpringSimulation` animations via `FlawlessSpring`, `FlawlessSpringCurve`, and `FlawlessSpringBuilder`.
- **Tactile Press Feedback**: `FlawlessTactilePress` pairs spring scale response, optional opacity modulation, hover cursors, and platform haptic hooks.
- **Choreography**: `FlawlessEntrance` and `FlawlessStaggeredColumn` animate mounted surfaces smoothly inside `RepaintBoundary` layers.
- **Concentric Morphs**: `FlawlessMorphContainer` smoothly interpolates size, padding, and corner radius with spring physics.
- **Animated Metrics**: `FlawlessAnimatedNumber` interpolates financial and KPI counters with optional dimmed fractional digit styling.
- **Accessibility & GPU Hygiene**: Every primitive respects `MediaQuery.disableAnimations` and `FlawlessReducedMotionScope`, and isolates animated layers with `RepaintBoundary`.

## Usage

```dart
import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flutter/material.dart';

FlawlessTactilePress(
  onTap: () {},
  haptic: FlawlessHapticType.light,
  child: FlawlessMorphContainer(
    width: expanded ? 320 : 180,
    height: expanded ? 180 : 52,
    borderRadius: BorderRadius.circular(expanded ? 28 : 999),
    spring: FlawlessSpringSpec.snappy,
    child: const Center(child: Text('Interactive Surface')),
  ),
);
```
