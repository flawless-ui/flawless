import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/material.dart';

/// Vector hardware frame rendering authentic device bezels for all 6
/// [FlawlessDeviceFormFactor] targets using active theme tokens (zero
/// hardcoded hex colors).
class DeviceFrameShell extends StatelessWidget {
  /// Target device form factor controlling bezel geometry and chrome.
  final FlawlessDeviceFormFactor formFactor;

  /// Screen content rendered inside the hardware viewport.
  final Widget child;

  /// Creates a token-driven hardware frame for [formFactor].
  const DeviceFrameShell({
    super.key,
    required this.formFactor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bezelColor = Color.lerp(
      cs.onSurface,
      cs.surface,
      isDark ? 0.72 : 0.14,
    )!;
    final rimColor = Color.lerp(
      cs.onSurface,
      cs.surface,
      isDark ? 0.45 : 0.34,
    )!;
    final screenBg = Theme.of(context).scaffoldBackgroundColor;
    final lugColor = Color.lerp(
      cs.onSurface,
      cs.surface,
      isDark ? 0.62 : 0.28,
    )!;
    final chromeFg = cs.onSurface.withValues(alpha: 0.62);

    return switch (formFactor) {
      FlawlessDeviceFormFactor.watch => _buildWatch(
          bezelColor: bezelColor,
          rimColor: rimColor,
          screenBg: screenBg,
          lugColor: lugColor,
          chromeFg: chromeFg,
        ),
      FlawlessDeviceFormFactor.phone => _buildPhone(
          bezelColor: bezelColor,
          rimColor: rimColor,
          screenBg: screenBg,
          chromeFg: chromeFg,
        ),
      FlawlessDeviceFormFactor.foldableCompact => _buildFoldableCompact(
          bezelColor: bezelColor,
          rimColor: rimColor,
          screenBg: screenBg,
          chromeFg: chromeFg,
        ),
      FlawlessDeviceFormFactor.foldableExpanded => _buildFoldableExpanded(
          bezelColor: bezelColor,
          rimColor: rimColor,
          screenBg: screenBg,
          chromeFg: chromeFg,
        ),
      FlawlessDeviceFormFactor.tablet => _buildTablet(
          bezelColor: bezelColor,
          rimColor: rimColor,
          screenBg: screenBg,
          chromeFg: chromeFg,
        ),
      FlawlessDeviceFormFactor.desktop => _buildDesktop(
          context: context,
          bezelColor: bezelColor,
          rimColor: rimColor,
          screenBg: screenBg,
          chromeFg: chromeFg,
        ),
    };
  }

  Widget _buildWatch({
    required Color bezelColor,
    required Color rimColor,
    required Color screenBg,
    required Color lugColor,
    required Color chromeFg,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top watch strap lug.
        Container(
          width: 96,
          height: 22,
          decoration: BoxDecoration(
            color: lugColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: 10),
            Container(
              width: 214,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bezelColor,
                borderRadius: BorderRadius.circular(46),
                border: Border.all(color: rimColor, width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: rimColor.withValues(alpha: 0.25),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: ColoredBox(
                  color: screenBg,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '9:41',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: chromeFg,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Digital Crown and side button.
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 32,
                  decoration: BoxDecoration(
                    color: rimColor,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 6,
                  height: 22,
                  decoration: BoxDecoration(
                    color: rimColor.withValues(alpha: 0.8),
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Bottom watch strap lug.
        Container(
          width: 96,
          height: 22,
          decoration: BoxDecoration(
            color: lugColor,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhone({
    required Color bezelColor,
    required Color rimColor,
    required Color screenBg,
    required Color chromeFg,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Subtle left-side volume buttons.
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _sideButton(rimColor, height: 18),
            const SizedBox(height: 8),
            _sideButton(rimColor, height: 28),
            const SizedBox(height: 6),
            _sideButton(rimColor, height: 28),
          ],
        ),
        Container(
          width: 318,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: bezelColor,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: rimColor, width: 2.0),
            boxShadow: [
              BoxShadow(
                color: rimColor.withValues(alpha: 0.24),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: ColoredBox(
              color: screenBg,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '9:41',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: chromeFg,
                          ),
                        ),
                        // Dynamic Island pill.
                        Container(
                          width: 78,
                          height: 20,
                          decoration: BoxDecoration(
                            color: bezelColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.signal_cellular_alt_rounded,
                              size: 12,
                              color: chromeFg,
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.battery_full_rounded,
                              size: 13,
                              color: chromeFg,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    child,
                    const SizedBox(height: 16),
                    _homeIndicator(chromeFg),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Subtle right-side power button.
        _sideButton(rimColor, height: 38),
      ],
    );
  }

  Widget _buildFoldableCompact({
    required Color bezelColor,
    required Color rimColor,
    required Color screenBg,
    required Color chromeFg,
  }) {
    return Container(
      width: 268,
      decoration: BoxDecoration(
        color: bezelColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: rimColor, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: rimColor.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Metallic hinge spine on left edge.
          Container(
            width: 8,
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [rimColor, bezelColor, rimColor],
              ),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(28),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: ColoredBox(
                  color: screenBg,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: bezelColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 12),
                        child,
                        const SizedBox(height: 14),
                        _homeIndicator(chromeFg, width: 76),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoldableExpanded({
    required Color bezelColor,
    required Color rimColor,
    required Color screenBg,
    required Color chromeFg,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top hinge cap.
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: rimColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
        Container(
          width: 520,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: bezelColor,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: rimColor, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: rimColor.withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: ColoredBox(
              color: screenBg,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        child,
                        const SizedBox(height: 14),
                        _homeIndicator(chromeFg, width: 112),
                      ],
                    ),
                  ),
                  // Subtle center fold crease sheen.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 14,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                chromeFg.withValues(alpha: 0.0),
                                chromeFg.withValues(alpha: 0.07),
                                chromeFg.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Bottom hinge cap.
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: rimColor,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(4),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTablet({
    required Color bezelColor,
    required Color rimColor,
    required Color screenBg,
    required Color chromeFg,
  }) {
    return Container(
      width: 520,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bezelColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: rimColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: rimColor.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: rimColor.withValues(alpha: 0.75),
              shape: BoxShape.circle,
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: screenBg,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    child,
                    const SizedBox(height: 16),
                    _homeIndicator(chromeFg, width: 120),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktop({
    required BuildContext context,
    required Color bezelColor,
    required Color rimColor,
    required Color screenBg,
    required Color chromeFg,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 640,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: bezelColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: rimColor, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: rimColor.withValues(alpha: 0.26),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ColoredBox(
              color: screenBg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: chromeFg.withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: chromeFg.withValues(
                                alpha: 0.28 + (i * 0.12),
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                        const SizedBox(width: 6),
                        Text(
                          'Flawless IR Preview',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: chromeFg,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Padding(padding: const EdgeInsets.all(24), child: child),
                ],
              ),
            ),
          ),
        ),
        // Minimalist display stand neck and base.
        Container(width: 58, height: 22, color: rimColor),
        Container(
          width: 146,
          height: 8,
          decoration: BoxDecoration(
            color: bezelColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: rimColor, width: 1.0),
          ),
        ),
      ],
    );
  }

  Widget _sideButton(Color color, {required double height}) {
    return Container(
      width: 3.5,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _homeIndicator(Color color, {double width = 96}) {
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
