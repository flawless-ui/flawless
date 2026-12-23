import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'motion_scope.dart';
import 'spring_builder.dart';

/// Platform haptic feedback triggered on tactile interaction.
enum FlawlessHapticType {
  /// Do not emit haptic feedback.
  none,

  /// Subtle selection click feedback.
  selection,

  /// Light impact feedback.
  light,

  /// Medium impact feedback.
  medium,

  /// Heavy impact feedback.
  heavy,
}

/// Adds physical spring press feedback, hover cursor, and optional haptics to
/// any widget.
///
/// Uses [FlawlessSpringBuilder] for velocity-preserving compression and release
/// and automatically disables scale motion under reduced-motion settings.
class FlawlessTactilePress extends StatefulWidget {
  /// Child widget rendered inside the interactive wrapper.
  final Widget child;

  /// Tap callback. When `null`, interaction is disabled.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  /// Target scale factor while pressed.
  ///
  /// Defaults to the active design system's `motion.pressScale`.
  final double? pressedScale;

  /// Optional opacity factor while pressed (`1.0` keeps full opacity).
  final double pressedOpacity;

  /// Optional spring override used on press and release.
  ///
  /// Defaults to the active design system's `motion.springSnappy`.
  final FlawlessSpringSpec? spring;

  /// Haptic feedback style emitted on press down.
  final FlawlessHapticType haptic;

  /// Optional hit-test behavior forwarded to [GestureDetector].
  final HitTestBehavior behavior;

  /// Creates a tactile spring press wrapper.
  const FlawlessTactilePress({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale,
    this.pressedOpacity = 1.0,
    this.spring,
    this.haptic = FlawlessHapticType.none,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<FlawlessTactilePress> createState() => _FlawlessTactilePressState();
}

class _FlawlessTactilePressState extends State<FlawlessTactilePress> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onTap != null || widget.onLongPress != null;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _emitHaptic() {
    switch (widget.haptic) {
      case FlawlessHapticType.none:
        return;
      case FlawlessHapticType.selection:
        HapticFeedback.selectionClick();
      case FlawlessHapticType.light:
        HapticFeedback.lightImpact();
      case FlawlessHapticType.medium:
        HapticFeedback.mediumImpact();
      case FlawlessHapticType.heavy:
        HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = FlawlessMotionResolver.tokensOf(context);
    final reducedMotion = FlawlessMotionResolver.isReducedMotion(context);
    final scaleTarget = _isEnabled && _isPressed && !reducedMotion
        ? (widget.pressedScale ?? motion.pressScale)
        : 1.0;
    final springSpec = widget.spring ?? motion.springSnappy;
    final opacityTarget =
        _isEnabled && _isPressed ? widget.pressedOpacity : 1.0;

    final animatedChild = FlawlessSpringBuilder(
      target: scaleTarget,
      spring: springSpec,
      child: widget.child,
      builder: (context, scale, child) {
        final scaled = Transform.scale(
          scale: scale,
          child: child,
        );
        if (widget.pressedOpacity >= 1.0) return scaled;
        return AnimatedOpacity(
          duration: FlawlessMotionResolver.isReducedMotion(context)
              ? Duration.zero
              : motion.pressDuration,
          opacity: opacityTarget,
          child: scaled,
        );
      },
    );

    return MouseRegion(
      cursor: _isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: _isEnabled
            ? (_) {
                _emitHaptic();
                _setPressed(true);
              }
            : null,
        onTapUp: _isEnabled ? (_) => _setPressed(false) : null,
        onTapCancel: _isEnabled ? () => _setPressed(false) : null,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: animatedChild,
      ),
    );
  }
}
