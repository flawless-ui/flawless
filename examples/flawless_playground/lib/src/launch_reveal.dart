import 'dart:async';

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flutter/material.dart';

/// Branded zero-white-flash animated launch reveal replacing Flutter's default
/// blank startup frame. Automatically skips immediately when reduced motion is
/// enabled.
class FlawlessLaunchReveal extends StatefulWidget {
  /// Child application revealed after the launch animation completes.
  final Widget child;

  /// Creates an animated launch reveal wrapper.
  const FlawlessLaunchReveal({super.key, required this.child});

  @override
  State<FlawlessLaunchReveal> createState() => _FlawlessLaunchRevealState();
}

class _FlawlessLaunchRevealState extends State<FlawlessLaunchReveal> {
  bool _entered = false;
  bool _fadingOut = false;
  bool _dismissed = false;
  Timer? _enterTimer;
  Timer? _fadeTimer;
  Timer? _exitTimer;

  @override
  void initState() {
    super.initState();
    _enterTimer = Timer(const Duration(milliseconds: 50), () {
      if (mounted) setState(() => _entered = true);
    });
    _fadeTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _fadingOut = true);
    });
    _exitTimer = Timer(const Duration(milliseconds: 1020), () {
      if (mounted) setState(() => _dismissed = true);
    });
  }

  @override
  void dispose() {
    _enterTimer?.cancel();
    _fadeTimer?.cancel();
    _exitTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = FlawlessMotionResolver.isReducedMotion(context);
    if (reducedMotion || _dismissed) {
      return widget.child;
    }

    final cs = Theme.of(context).colorScheme;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: _fadingOut,
            child: AnimatedOpacity(
              opacity: _fadingOut ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: ColoredBox(
                color: bg,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FlawlessSpringBuilder(
                        initialValue: 0.72,
                        target: _entered ? 1.0 : 0.72,
                        spring: FlawlessSpringSpec.bouncy,
                        builder: (context, scale, child) {
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: cs.onSurface.withValues(alpha: 0.16),
                                blurRadius: 32,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.layers_rounded,
                            size: 36,
                            color: cs.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FlawlessEntrance(
                        delay: const Duration(milliseconds: 80),
                        child: Text(
                          'Flawless',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: cs.onSurface,
                              ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FlawlessEntrance(
                        delay: const Duration(milliseconds: 140),
                        child: Text(
                          'Design Systems · 120fps Physics · Multi-Device IR',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.56),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
