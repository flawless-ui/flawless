import 'dart:async';

import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/material.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware transient toast notification facade widget.
class FlawlessToast extends StatelessWidget {
  /// Primary message displayed inside the toast.
  final String message;

  /// Optional bold title displayed above [message].
  final String? title;

  /// Semantic status variant (`success`, `error`, `info`, or `warning`).
  final FlawlessAlertVariant variant;

  /// Optional inline action button label.
  final String? actionLabel;

  /// Callback invoked when the action button is tapped.
  final VoidCallback? onAction;

  /// Optional callback invoked when the dismiss button is tapped.
  final VoidCallback? onDismiss;

  /// Creates a design-system-aware toast notification banner.
  const FlawlessToast({
    super.key,
    required this.message,
    this.title,
    this.variant = FlawlessAlertVariant.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildToast(
      context,
      FlawlessToastProps(
        message: message,
        title: title,
        variant: variant,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: onDismiss,
      ),
    );
  }
}

/// Shows an animated floating [FlawlessToast] overlay that automatically
/// dismisses after [duration] and respects reduced-motion preferences.
///
/// Returns a callback that can be invoked to dismiss the toast immediately.
VoidCallback showFlawlessToast(
  BuildContext context, {
  required String message,
  String? title,
  FlawlessAlertVariant variant = FlawlessAlertVariant.info,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  late final OverlayEntry entry;
  var removed = false;

  void removeEntry() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (_) => _FlawlessToastOverlay(
      message: message,
      title: title,
      variant: variant,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      reducedMotion: reducedMotion,
      onRemove: removeEntry,
    ),
  );

  overlay.insert(entry);
  return removeEntry;
}

class _FlawlessToastOverlay extends StatefulWidget {
  final String message;
  final String? title;
  final FlawlessAlertVariant variant;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final bool reducedMotion;
  final VoidCallback onRemove;

  const _FlawlessToastOverlay({
    required this.message,
    required this.title,
    required this.variant,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.reducedMotion,
    required this.onRemove,
  });

  @override
  State<_FlawlessToastOverlay> createState() => _FlawlessToastOverlayState();
}

class _FlawlessToastOverlayState extends State<_FlawlessToastOverlay> {
  bool _visible = false;
  Timer? _enterTimer;
  Timer? _dismissTimer;
  Timer? _removeTimer;

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      _visible = true;
    } else {
      _enterTimer = Timer(const Duration(milliseconds: 16), () {
        if (mounted) setState(() => _visible = true);
      });
    }
    _dismissTimer = Timer(widget.duration, _dismiss);
  }

  void _dismiss() {
    _dismissTimer?.cancel();
    if (!mounted) {
      widget.onRemove();
      return;
    }
    if (widget.reducedMotion) {
      widget.onRemove();
      return;
    }
    setState(() => _visible = false);
    _removeTimer?.cancel();
    _removeTimer = Timer(const Duration(milliseconds: 220), widget.onRemove);
  }

  @override
  void dispose() {
    _enterTimer?.cancel();
    _dismissTimer?.cancel();
    _removeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final motionDuration = widget.reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Positioned(
      top: topInset + 14,
      left: 16,
      right: 16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AnimatedSlide(
            duration: motionDuration,
            curve: Curves.easeOutCubic,
            offset: _visible ? Offset.zero : const Offset(0, -0.35),
            child: AnimatedOpacity(
              duration: motionDuration,
              opacity: _visible ? 1.0 : 0.0,
              child: Material(
                type: MaterialType.transparency,
                child: FlawlessToast(
                  message: widget.message,
                  title: widget.title,
                  variant: widget.variant,
                  actionLabel: widget.actionLabel,
                  onAction: widget.onAction != null
                      ? () {
                          widget.onAction!();
                          _dismiss();
                        }
                      : null,
                  onDismiss: _dismiss,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
