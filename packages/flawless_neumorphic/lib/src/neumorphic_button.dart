import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Soft-extruded tactile Neumorphic button with spring compression feedback.
class FlawlessNeumorphicButton extends StatefulWidget {
  /// Button text label.
  final String label;

  /// Tap callback; `null` disables the control.
  final VoidCallback? onPressed;

  /// Visual variant token.
  final FlawlessButtonVariant variant;

  /// Size token.
  final FlawlessButtonSize size;

  /// Corner radius token.
  final FlawlessButtonRadius radius;

  /// Whether a loading indicator replaces the content.
  final bool isLoading;

  /// Optional leading icon widget.
  final Widget? leadingIcon;

  /// Optional trailing icon widget.
  final Widget? trailingIcon;

  /// Creates a Neumorphic button.
  const FlawlessNeumorphicButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = FlawlessButtonVariant.primary,
    this.size = FlawlessButtonSize.md,
    this.radius = FlawlessButtonRadius.md,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  State<FlawlessNeumorphicButton> createState() =>
      _FlawlessNeumorphicButtonState();
}

class _FlawlessNeumorphicButtonState extends State<FlawlessNeumorphicButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final isEnabled = !widget.isLoading && widget.onPressed != null;
    final isIconOnly = widget.label.trim().isEmpty &&
        (widget.leadingIcon != null || widget.trailingIcon != null);

    final radiusValue = switch (widget.radius) {
      FlawlessButtonRadius.none => tokens.radius.none,
      FlawlessButtonRadius.sm => tokens.radius.sm,
      FlawlessButtonRadius.md => tokens.radius.md,
      FlawlessButtonRadius.lg => tokens.radius.lg,
      FlawlessButtonRadius.pill => tokens.radius.full,
    };
    final borderRadius = BorderRadius.circular(radiusValue);

    final padding = isIconOnly
        ? EdgeInsets.zero
        : switch (widget.size) {
            FlawlessButtonSize.sm =>
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            FlawlessButtonSize.md =>
              const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            FlawlessButtonSize.lg =>
              const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          };

    final (bg, fg) = switch (widget.variant) {
      FlawlessButtonVariant.primary => (cs.primary, cs.onPrimary),
      FlawlessButtonVariant.inverse => (cs.onSurface, cs.surface),
      FlawlessButtonVariant.destructive => (cs.error, cs.onError),
      FlawlessButtonVariant.ghost => (Colors.transparent, cs.onSurface),
      FlawlessButtonVariant.outline => (cs.surface, cs.onSurface),
      FlawlessButtonVariant.secondary => (cs.surface, cs.onSurface),
      FlawlessButtonVariant.surface => (cs.surface, cs.onSurface),
    };

    final shadows = widget.variant == FlawlessButtonVariant.ghost || _pressed
        ? const <BoxShadow>[]
        : [
            for (final layer in tokens.surface.shadows)
              BoxShadow(
                color: parseFlawlessHex(layer.color, fallback: cs.shadow)
                    .withValues(alpha: layer.opacity * 0.85),
                blurRadius: layer.blurRadius * 0.65,
                offset: Offset(layer.offsetX * 0.65, layer.offsetY * 0.65),
              ),
          ];

    final hasLabel = widget.label.trim().isNotEmpty;
    final content = widget.isLoading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: fg, size: isIconOnly ? 20 : 18),
                  child: widget.leadingIcon!,
                ),
                if (hasLabel || widget.trailingIcon != null)
                  const SizedBox(width: 8),
              ],
              if (hasLabel)
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              if (widget.trailingIcon != null) ...[
                if (hasLabel || widget.leadingIcon != null)
                  const SizedBox(width: 8),
                IconTheme(
                  data: IconThemeData(color: fg, size: isIconOnly ? 20 : 18),
                  child: widget.trailingIcon!,
                ),
              ],
            ],
          );

    return GestureDetector(
      onTapDown: isEnabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: isEnabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: isEnabled ? () => setState(() => _pressed = false) : null,
      onTap: isEnabled ? widget.onPressed : null,
      child: Opacity(
        opacity: isEnabled ? tokens.opacity.opaque : tokens.opacity.disabled,
        child: AnimatedScale(
          scale: _pressed && !reducedMotion ? 0.96 : 1.0,
          duration:
              reducedMotion ? Duration.zero : const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 140),
            padding: padding,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: borderRadius,
              border: widget.variant == FlawlessButtonVariant.outline
                  ? Border.all(color: cs.onSurface.withValues(alpha: 0.2))
                  : null,
              boxShadow: shadows,
            ),
            child: Center(
              child: isIconOnly
                  ? FittedBox(fit: BoxFit.scaleDown, child: content)
                  : content,
            ),
          ),
        ),
      ),
    );
  }
}
