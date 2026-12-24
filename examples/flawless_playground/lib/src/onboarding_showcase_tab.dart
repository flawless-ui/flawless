import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Flagship 3-step interactive onboarding showcase demonstrating morphing
/// brand emblems, spring page indicators, and zero-toy production craft.
class OnboardingShowcaseTab extends StatefulWidget {
  /// Optional callback invoked when the user finishes onboarding on the last
  /// slide (for example, navigating into the Blocks showcase).
  final VoidCallback? onCompleted;

  /// Creates the Onboarding Showcase tab.
  const OnboardingShowcaseTab({super.key, this.onCompleted});

  @override
  State<OnboardingShowcaseTab> createState() => _OnboardingShowcaseTabState();
}

class _OnboardingShowcaseTabState extends State<OnboardingShowcaseTab> {
  int _step = 0;

  static const _slides = [
    (
      icon: Icons.palette_rounded,
      eyebrow: 'SWAPPABLE DESIGN SYSTEMS',
      title: 'One UI, any aesthetic.',
      body:
          'Morph cleanly between Glass (Frosted, Translucent, Liquid), Material 3, Neumorphic, or your own brand tokens.',
    ),
    (
      icon: Icons.auto_awesome_motion_rounded,
      eyebrow: '120FPS SPRING PHYSICS',
      title: 'Motion that feels physical.',
      body:
          'Interruptible Newtonian springs, tactile press compression, and automatic reduced-motion respect out of the box.',
    ),
    (
      icon: Icons.devices_rounded,
      eyebrow: 'CANONICAL MULTI-DEVICE IR',
      title: 'Watch to Desktop, once.',
      body:
          'Author screens in Flawless IR, validate 120fps GPU budgets, and emit clean, zero-lock-in Flutter code.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final slide = _slides[_step];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            FlawlessCard(
              padding: FlawlessCardPadding.lg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  FlawlessMorphContainer(
                    width: 84 + (_step * 8.0),
                    height: 84 + (_step * 8.0),
                    borderRadius: BorderRadius.circular(26 + (_step * 4.0)),
                    spring: FlawlessSpringSpec.bouncy,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      boxShadow: [
                        BoxShadow(
                          color: cs.onSurface.withValues(alpha: 0.16),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          slide.icon,
                          key: ValueKey(_step),
                          size: 38,
                          color: cs.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Column(
                      key: ValueKey(_step),
                      children: [
                        Text(
                          slide.eyebrow,
                          style: tt.labelSmall?.copyWith(
                            letterSpacing: 0.9,
                            color: cs.onSurface.withValues(alpha: 0.56),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: tt.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.body,
                          textAlign: TextAlign.center,
                          style: tt.bodyMedium?.copyWith(
                            height: 1.45,
                            color: cs.onSurface.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FlawlessMorphContainer(
                            width: i == _step ? 28 : 8,
                            height: 8,
                            borderRadius: BorderRadius.circular(999),
                            spring: FlawlessSpringSpec.snappy,
                            decoration: BoxDecoration(
                              color: i == _step
                                  ? cs.primary
                                  : cs.onSurface.withValues(alpha: 0.18),
                            ),
                            child: const SizedBox.shrink(),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_step > 0) ...[
                        Expanded(
                          child: FlawlessButton(
                            label: 'Back',
                            variant: FlawlessButtonVariant.surface,
                            radius: FlawlessButtonRadius.pill,
                            onPressed: () => setState(() => _step -= 1),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 2,
                        child: FlawlessButton(
                          label: _step < _slides.length - 1
                              ? 'Continue'
                              : 'Get Started',
                          radius: FlawlessButtonRadius.pill,
                          onPressed: () {
                            if (_step < _slides.length - 1) {
                              setState(() => _step += 1);
                            } else if (widget.onCompleted != null) {
                              widget.onCompleted!();
                            } else {
                              setState(() => _step = 0);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
