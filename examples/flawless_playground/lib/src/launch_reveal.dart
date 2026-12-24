import 'dart:async';

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flutter/material.dart';

/// Branded zero-white-flash animated launch reveal replacing Flutter's default
/// blank startup frame.
///
/// Users can customize the brand [logo], [title], [subtitle], spring curve
/// ([spring]), and timing ([holdDuration], [fadeDuration]), or supply a full
/// custom [splashBuilder] (for example, a Rive or Lottie animation). Always
/// skips immediately when reduced motion is enabled.
class FlawlessLaunchReveal extends StatefulWidget {
  /// Child application revealed after the launch animation completes.
  final Widget child;

  /// Optional custom brand logo widget displayed inside the default reveal.
  final Widget? logo;

  /// Primary brand title displayed inside the default reveal.
  final String title;

  /// Optional subtitle displayed below [title] inside the default reveal.
  final String? subtitle;

  /// Physics spring driving the default logo entrance scale animation.
  final FlawlessSpringSpec spring;

  /// Duration to hold the splash screen before fading out.
  final Duration holdDuration;

  /// Duration of the cross-fade transition into [child].
  final Duration fadeDuration;

  /// Optional full custom splash builder overriding the default logo/title
  /// layout while retaining fade-out handoff and reduced-motion skipping.
  final Widget Function(BuildContext context, bool entered)? splashBuilder;

  /// Creates an animated launch reveal wrapper.
  const FlawlessLaunchReveal({
    super.key,
    required this.child,
    this.logo,
    this.title = 'Flawless',
    this.subtitle = 'Design Systems · 120fps Physics · Multi-Device IR',
    this.spring = FlawlessSpringSpec.bouncy,
    this.holdDuration = const Duration(milliseconds: 700),
    this.fadeDuration = const Duration(milliseconds: 300),
    this.splashBuilder,
  });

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
    _fadeTimer = Timer(widget.holdDuration, () {
      if (mounted) setState(() => _fadingOut = true);
    });
    _exitTimer = Timer(
      widget.holdDuration +
          widget.fadeDuration +
          const Duration(milliseconds: 20),
      () {
        if (mounted) setState(() => _dismissed = true);
      },
    );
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

    final splashContent = widget.splashBuilder != null
        ? widget.splashBuilder!(context, _entered)
        : Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FlawlessSpringBuilder(
                  initialValue: 0.72,
                  target: _entered ? 1.0 : 0.72,
                  spring: widget.spring,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: widget.logo ??
                      Container(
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
                    widget.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: cs.onSurface,
                        ),
                  ),
                ),
                if (widget.subtitle != null) ...[
                  const SizedBox(height: 6),
                  FlawlessEntrance(
                    delay: const Duration(milliseconds: 140),
                    child: Text(
                      widget.subtitle!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.56),
                          ),
                    ),
                  ),
                ],
              ],
            ),
          );

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: _fadingOut,
            child: AnimatedOpacity(
              opacity: _fadingOut ? 0.0 : 1.0,
              duration: widget.fadeDuration,
              curve: Curves.easeOutCubic,
              child: ColoredBox(color: bg, child: splashContent),
            ),
          ),
        ),
      ],
    );
  }
}
