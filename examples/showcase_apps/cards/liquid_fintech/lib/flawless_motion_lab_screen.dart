import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Interactive showcase demonstrating `flawless_motion` physics springs,
/// concentric morphing containers, numeric counters, staggered entrance
/// choreography, and reduced-motion accessibility under the Glass theme.
class FlawlessMotionLabScreen extends StatefulWidget {
  /// Creates the Motion Lab screen.
  const FlawlessMotionLabScreen({super.key});

  @override
  State<FlawlessMotionLabScreen> createState() =>
      _FlawlessMotionLabScreenState();
}

class _FlawlessMotionLabScreenState extends State<FlawlessMotionLabScreen> {
  double _balance = 21530.86;
  bool _expanded = false;
  bool _compareEnd = false;
  bool _reducedMotion = false;
  String _springName = 'snappy';

  static const _springs = <String, FlawlessSpringSpec>{
    'stiff': FlawlessSpringSpec.stiff,
    'snappy': FlawlessSpringSpec.snappy,
    'bouncy': FlawlessSpringSpec.bouncy,
    'standard': FlawlessSpringSpec.standard,
    'gentle': FlawlessSpringSpec.gentle,
  };

  static const _transactions = [
    ('Studio Subscription', 'Today · 09:40', r'-$29.00', Icons.layers_rounded),
    (
      'Design System Grant',
      'Yesterday',
      r'+$2,500.00',
      Icons.north_west_rounded,
    ),
    ('Cloud Build Usage', 'Dec 19', r'-$14.20', Icons.cloud_outlined),
    ('Coffee Roasters', 'Dec 18', r'-$6.50', Icons.local_cafe_outlined),
  ];

  FlawlessSpringSpec get _activeSpring =>
      _springs[_springName] ?? FlawlessSpringSpec.snappy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final canvasBg = Theme.of(context).scaffoldBackgroundColor;

    return FlawlessReducedMotionScope(
      enabled: _reducedMotion,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                canvasBg,
                Color.lerp(canvasBg, cs.onSurface, 0.025)!,
                canvasBg,
              ],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Row(
                  children: [
                    SizedBox(
                      height: 44,
                      width: 44,
                      child: FlawlessButton(
                        label: '',
                        variant: FlawlessButtonVariant.secondary,
                        radius: FlawlessButtonRadius.pill,
                        leadingIcon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Transaction History & Motion',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    Switch(
                      value: _reducedMotion,
                      onChanged: (v) => setState(() => _reducedMotion = v),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    _reducedMotion
                        ? 'Reduced motion: ON'
                        : 'Reduced motion: OFF',
                    style: textTheme.labelSmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FlawlessCard(
                  padding: FlawlessCardPadding.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LIVE BALANCE (SPRING PHYSICS)',
                        style: textTheme.labelMedium?.copyWith(
                          letterSpacing: 0.4,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FlawlessAnimatedNumber(
                        value: _balance,
                        prefix: r'$',
                        spring: _activeSpring,
                        style: textTheme.displaySmall?.copyWith(
                          fontSize: 34,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.6,
                          color: cs.onSurface,
                        ),
                        fractionStyle: textTheme.displaySmall?.copyWith(
                          fontSize: 34,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.6,
                          color: cs.onSurface.withValues(alpha: 0.4),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: FlawlessButton(
                              label: r'+$250',
                              variant: FlawlessButtonVariant.primary,
                              radius: FlawlessButtonRadius.pill,
                              onPressed: () => setState(() => _balance += 250),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FlawlessButton(
                              label: r'-$100',
                              variant: FlawlessButtonVariant.surface,
                              radius: FlawlessButtonRadius.pill,
                              onPressed: () => setState(
                                () => _balance = (_balance - 100).clamp(
                                  0,
                                  999999,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in _springs.entries)
                      ChoiceChip(
                        label: Text(entry.key),
                        selected: _springName == entry.key,
                        onSelected: (_) =>
                            setState(() => _springName = entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: FlawlessTactilePress(
                    haptic: FlawlessHapticType.selection,
                    spring: _activeSpring,
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: FlawlessMorphContainer(
                      width: _expanded ? 330 : 200,
                      height: _expanded ? 148 : 54,
                      borderRadius: BorderRadius.circular(_expanded ? 28 : 999),
                      padding: EdgeInsets.all(_expanded ? 20 : 12),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Spring: $_springName',
                                    style: textTheme.titleSmall?.copyWith(
                                      color: cs.onPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'mass ${_activeSpring.mass} · '
                                    'stiffness ${_activeSpring.stiffness.toInt()} · '
                                    'damping ${_activeSpring.damping.toInt()}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: cs.onPrimary.withValues(
                                        alpha: 0.78,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tap to collapse pill',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: cs.onPrimary.withValues(
                                        alpha: 0.65,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Center(
                                key: const ValueKey(false),
                                child: Text(
                                  'Tap to Morph Pill',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: cs.onPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildSpringComparisonCard(cs, textTheme),
                const SizedBox(height: 24),
                Text(
                  'Recent Activity',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                FlawlessStaggeredColumn(
                  spring: _activeSpring,
                  spacing: 12,
                  children: [
                    for (final tx in _transactions)
                      FlawlessCard(
                        padding: FlawlessCardPadding.md,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: cs.onSurface.withValues(alpha: 0.06),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                tx.$4,
                                size: 20,
                                color: cs.onSurface.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.$1,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    tx.$2,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: cs.onSurface.withValues(
                                        alpha: 0.55,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              tx.$3,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpringComparisonCard(ColorScheme cs, TextTheme textTheme) {
    const puckWidth = 24.0;
    const trackHeight = 10.0;

    return FlawlessCard(
      padding: FlawlessCardPadding.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'COMPARE ALL 5 SPRINGS',
                  style: textTheme.labelMedium?.copyWith(
                    letterSpacing: 0.4,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ),
              FlawlessButton(
                label: 'Play',
                variant: FlawlessButtonVariant.surface,
                radius: FlawlessButtonRadius.pill,
                onPressed: () => setState(() => _compareEnd = !_compareEnd),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final entry in _springs.entries) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 70,
                    child: Text(
                      entry.key,
                      style: textTheme.labelMedium?.copyWith(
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
                        final usable = (constraints.maxWidth - puckWidth).clamp(
                          0.0,
                          double.infinity,
                        );
                        // Reserve ~22% headroom on the right so bouncy (~1.25x)
                        // visibly overshoots the marker inside the card bounds.
                        final travel = usable * 0.78;
                        final markerX = travel + puckWidth;
                        return SizedBox(
                          height: 20,
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                height: trackHeight,
                                decoration: BoxDecoration(
                                  color: cs.onSurface.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              Positioned(
                                left: markerX - 1,
                                top: 2,
                                bottom: 2,
                                child: Container(
                                  width: 2,
                                  decoration: BoxDecoration(
                                    color: cs.onSurface.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              FlawlessSpringBuilder(
                                target: _compareEnd ? 1.0 : 0.0,
                                spring: entry.value,
                                builder: (context, value, child) {
                                  return Transform.translate(
                                    offset: Offset(travel * value, 0),
                                    child: child,
                                  );
                                },
                                child: Container(
                                  width: puckWidth,
                                  height: trackHeight,
                                  decoration: BoxDecoration(
                                    color: _springName == entry.key
                                        ? cs.primary
                                        : cs.onSurface.withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(999),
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
          ],
        ],
      ),
    );
  }
}
