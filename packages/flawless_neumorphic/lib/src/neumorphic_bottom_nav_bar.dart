import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Soft-extruded ceramic Neumorphic bottom navigation bar.
class FlawlessNeumorphicBottomNavBar extends StatelessWidget {
  /// Ordered navigation items.
  final List<FlawlessBottomNavItem> items;

  /// Active tab index.
  final int currentIndex;

  /// Callback invoked when a tab is tapped.
  final ValueChanged<int> onChanged;

  /// Creates a Neumorphic bottom navigation bar.
  const FlawlessNeumorphicBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final radius = BorderRadius.circular(tokens.radius.xl);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: radius,
          boxShadow: [
            for (final layer in tokens.surface.shadows)
              BoxShadow(
                color: parseFlawlessHex(layer.color, fallback: cs.shadow)
                    .withValues(alpha: layer.opacity),
                blurRadius: layer.blurRadius,
                offset: Offset(layer.offsetX, layer.offsetY),
              ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color:
                            i == currentIndex ? cs.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(tokens.radius.md),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            IconData(
                              // ignore: non_const_argument_for_const_parameter
                              items[i].iconCodePoint,
                              fontFamily: 'MaterialIcons',
                            ),
                            size: 20,
                            color: i == currentIndex
                                ? cs.onPrimary
                                : cs.onSurface.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            items[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  fontWeight: i == currentIndex
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: i == currentIndex
                                      ? cs.onPrimary
                                      : cs.onSurface.withValues(alpha: 0.62),
                                ),
                          ),
                        ],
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
