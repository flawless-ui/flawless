import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

import 'flawless_motion_lab_screen.dart';

/// Showcase screen demonstrating the Glass design system fintech wallet card.
class FlawlessCowScreen extends StatefulWidget {
  /// Creates the C.O.W. showcase screen.
  const FlawlessCowScreen({super.key});

  @override
  State<FlawlessCowScreen> createState() => _FlawlessCowScreenState();
}

class _FlawlessCowScreenState extends State<FlawlessCowScreen> {
  bool _hideBalance = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final canvasBg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/flawless-logo.png',
                      width: MediaQuery.sizeOf(context).width * 0.36,
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 48,
                      width: 48,
                      child: FlawlessButton(
                        label: '',
                        variant: FlawlessButtonVariant.secondary,
                        size: FlawlessButtonSize.md,
                        radius: FlawlessButtonRadius.pill,
                        leadingIcon: const Icon(Icons.notifications_rounded),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                FlawlessCard(
                  padding: FlawlessCardPadding.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACCOUNT BALANCE:',
                        style: textTheme.labelMedium?.copyWith(
                          fontSize: 12.5,
                          letterSpacing: 0.4,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurface.withValues(alpha: 0.52),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _hideBalance ? '••••••••' : r'$21,530.86',
                              style: textTheme.displaySmall?.copyWith(
                                fontSize: 34,
                                fontWeight: FontWeight.w500,
                                letterSpacing: -0.6,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            height: 42,
                            width: 42,
                            child: FlawlessButton(
                              label: '',
                              variant: FlawlessButtonVariant.secondary,
                              size: FlawlessButtonSize.md,
                              radius: FlawlessButtonRadius.pill,
                              leadingIcon: Icon(
                                _hideBalance
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                              ),
                              onPressed: () {
                                setState(() => _hideBalance = !_hideBalance);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 50,
                              child: FlawlessButton(
                                label: 'Send',
                                radius: FlawlessButtonRadius.pill,
                                variant: FlawlessButtonVariant.primary,
                                leadingIcon: const Icon(
                                  Icons.north_east_rounded,
                                ),
                                onPressed: () {},
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 50,
                              child: FlawlessButton(
                                label: 'Withdraw',
                                variant: FlawlessButtonVariant.surface,
                                radius: FlawlessButtonRadius.pill,
                                onPressed: () {},
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 50,
                            width: 50,
                            child: FlawlessButton(
                              label: '',
                              variant: FlawlessButtonVariant.surface,
                              size: FlawlessButtonSize.md,
                              radius: FlawlessButtonRadius.pill,
                              leadingIcon: const Icon(Icons.more_horiz_rounded),
                              onPressed: () {},
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Center(
                  child: IntrinsicWidth(
                    child: SizedBox(
                      height: 40,
                      child: FlawlessButton(
                        label: 'Transaction History',
                        variant: FlawlessButtonVariant.ghost,
                        size: FlawlessButtonSize.sm,
                        radius: FlawlessButtonRadius.pill,
                        trailingIcon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const FlawlessMotionLabScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
