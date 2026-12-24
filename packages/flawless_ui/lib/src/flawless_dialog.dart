import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/material.dart';

import 'registry/component_props.dart';
import 'registry/renderer_registry.dart';

/// Design-system-aware modal dialog or bottom-sheet facade widget.
class FlawlessDialog extends StatelessWidget {
  /// Primary heading text displayed at the top of the modal.
  final String title;

  /// Optional supporting body text displayed below [title].
  final String? description;

  /// Optional custom body content rendered beneath [description].
  final Widget? content;

  /// Optional action widgets arranged along the modal footer.
  final List<Widget> actions;

  /// Optional decorative or semantic icon rendered above [title].
  final Widget? icon;

  /// Modal presentation variant (`dialog`, `bottomSheet`, or `fullScreen`).
  final FlawlessModalVariant variant;

  /// Creates a design-system-aware modal dialog or bottom sheet surface.
  const FlawlessDialog({
    super.key,
    required this.title,
    this.description,
    this.content,
    this.actions = const [],
    this.icon,
    this.variant = FlawlessModalVariant.dialog,
  });

  @override
  Widget build(BuildContext context) {
    final renderer = FlawlessRendererRegistry.resolveFor(context);
    return renderer.buildDialog(
      context,
      FlawlessDialogProps(
        title: title,
        description: description,
        content: content,
        actions: actions,
        icon: icon,
        variant: variant,
      ),
    );
  }
}

/// Presents a [FlawlessDialog] centered over a translucent scrim with smooth
/// scale-and-fade motion that automatically respects reduced-motion settings.
Future<T?> showFlawlessDialog<T>({
  required BuildContext context,
  required String title,
  String? description,
  Widget? content,
  List<Widget> actions = const [],
  Widget? icon,
  bool barrierDismissible = true,
}) {
  final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Dismiss dialog',
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.36),
    transitionDuration:
        reducedMotion ? Duration.zero : const Duration(milliseconds: 240),
    pageBuilder: (dialogContext, _, __) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Material(
            type: MaterialType.transparency,
            child: FlawlessDialog(
              title: title,
              description: description,
              content: content,
              actions: actions,
              icon: icon,
            ),
          ),
        ),
      );
    },
    transitionBuilder: (dialogContext, animation, _, child) {
      if (reducedMotion) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Presents a bottom sheet styled with [FlawlessDialog] and
/// [FlawlessModalVariant.bottomSheet].
Future<T?> showFlawlessBottomSheet<T>({
  required BuildContext context,
  required String title,
  String? description,
  Widget? content,
  List<Widget> actions = const [],
  Widget? icon,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: FlawlessDialog(
          title: title,
          description: description,
          content: content,
          actions: actions,
          icon: icon,
          variant: FlawlessModalVariant.bottomSheet,
        ),
      );
    },
  );
}
