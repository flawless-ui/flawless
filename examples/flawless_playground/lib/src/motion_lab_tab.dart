import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Interactive Physics Motion Lab inside the Flawless Playground.
class MotionLabTab extends StatefulWidget {
  /// Creates the Motion Lab tab.
  const MotionLabTab({super.key});

  @override
  State<MotionLabTab> createState() => _MotionLabTabState();
}

class _MotionLabTabState extends State<MotionLabTab> {
  String _springName = 'snappy';
  bool _compareEnd = false;
  bool _expanded = false;
  bool _reducedMotion = false;
  double _metric = 12840.50;

  static const _springs = <String, FlawlessSpringSpec>{
    'stiff': FlawlessSpringSpec.stiff,
    'snappy': FlawlessSpringSpec.snappy,
    'bouncy': FlawlessSpringSpec.bouncy,
    'standard': FlawlessSpringSpec.standard,
    'gentle': FlawlessSpringSpec.gentle,
  };

  FlawlessSpringSpec get _activeSpring =>
      _springs[_springName] ?? FlawlessSpringSpec.snappy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return FlawlessReducedMotionScope(
      enabled: _reducedMotion,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          FlawlessCard(
            padding: FlawlessCardPadding.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'COMPARE ALL 5 SPRINGS',
                        style: tt.labelSmall?.copyWith(
                          letterSpacing: 0.7,
                          color: cs.onSurface.withValues(alpha: 0.56),
                        ),
                      ),
                    ),
                    FlawlessButton(
                      label: 'Play',
                      size: FlawlessButtonSize.sm,
                      variant: FlawlessButtonVariant.primary,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () =>
                          setState(() => _compareEnd = !_compareEnd),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final entry in _springs.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 72,
                          child: Text(
                            entry.key,
                            style: tt.labelMedium?.copyWith(
                              fontWeight: _springName == entry.key
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _springName == entry.key
                                  ? cs.primary
                                  : cs.onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                        ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              const puckW = 24.0;
                              final usable = (constraints.maxWidth - puckW)
                                  .clamp(0.0, double.infinity);
                              final travel = usable * 0.78;
                              return SizedBox(
                                height: 18,
                                child: Stack(
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    Container(
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: cs.onSurface.withValues(
                                          alpha: 0.08,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: travel + puckW - 1,
                                      top: 2,
                                      bottom: 2,
                                      child: Container(
                                        width: 2,
                                        color: cs.onSurface.withValues(
                                          alpha: 0.28,
                                        ),
                                      ),
                                    ),
                                    FlawlessSpringBuilder(
                                      target: _compareEnd ? 1.0 : 0.0,
                                      spring: entry.value,
                                      builder: (_, val, child) =>
                                          Transform.translate(
                                        offset: Offset(travel * val, 0),
                                        child: child,
                                      ),
                                      child: Container(
                                        width: puckW,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: _springName == entry.key
                                              ? cs.primary
                                              : cs.onSurface.withValues(
                                                  alpha: 0.56,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                FlawlessSwitch(
                  value: _reducedMotion,
                  label: 'Simulate Reduced Motion',
                  onChanged: (v) => setState(() => _reducedMotion = v),
                ),
                if (_reducedMotion) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Reduced motion active — all 5 springs snap instantly (0ms, zero bounce) to respect OS accessibility.',
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.66),
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FlawlessCard(
            padding: FlawlessCardPadding.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LIVE METRIC & CONCENTRIC MORPH',
                  style: tt.labelSmall?.copyWith(
                    letterSpacing: 0.7,
                    color: cs.onSurface.withValues(alpha: 0.56),
                  ),
                ),
                const SizedBox(height: 12),
                FlawlessAnimatedNumber(
                  value: _metric,
                  prefix: r'$',
                  spring: _activeSpring,
                  style: tt.displaySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface,
                  ),
                  fractionStyle: tt.displaySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.4),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final key in _springs.keys)
                      FlawlessChip(
                        label: key,
                        selected: _springName == key,
                        onPressed: () => setState(() => _springName = key),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FlawlessButton(
                        label: r'+$420',
                        radius: FlawlessButtonRadius.pill,
                        onPressed: () => setState(() => _metric += 420),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FlawlessButton(
                        label: r'-$180',
                        variant: FlawlessButtonVariant.surface,
                        radius: FlawlessButtonRadius.pill,
                        onPressed: () => setState(
                          () => _metric = (_metric - 180).clamp(0, 999999),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Center(
                  child: FlawlessTactilePress(
                    spring: _activeSpring,
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: FlawlessMorphContainer(
                      width: _expanded ? 310 : 196,
                      height: _expanded ? 124 : 52,
                      borderRadius: BorderRadius.circular(_expanded ? 28 : 999),
                      padding: EdgeInsets.all(_expanded ? 18 : 12),
                      spring: _activeSpring,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        boxShadow: [
                          BoxShadow(
                            color: cs.onSurface.withValues(alpha: 0.14),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: _reducedMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 110),
                        child: _expanded
                            ? Column(
                                key: const ValueKey(true),
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Spring: $_springName',
                                    style: tt.titleSmall?.copyWith(
                                      color: cs.onPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'stiffness ${_activeSpring.stiffness.toInt()} · damping ${_activeSpring.damping.toInt()}',
                                    style: tt.bodySmall?.copyWith(
                                      color: cs.onPrimary.withValues(
                                        alpha: 0.78,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Center(
                                key: const ValueKey(false),
                                child: Text(
                                  'Tap to Morph Pill',
                                  style: tt.labelLarge?.copyWith(
                                    color: cs.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
