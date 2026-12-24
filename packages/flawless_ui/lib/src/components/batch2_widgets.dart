import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';

import '../registry/component_props.dart';
import 'surface_chrome.dart';

Color _semanticAccent(FlawlessAlertVariant variant, ColorScheme cs) {
  return switch (variant) {
    FlawlessAlertVariant.error => cs.error,
    FlawlessAlertVariant.success => cs.primary,
    FlawlessAlertVariant.warning => cs.secondary,
    FlawlessAlertVariant.info => Color.lerp(cs.primary, cs.secondary, 0.45)!,
  };
}

Color _semanticOnAccent(FlawlessAlertVariant variant, ColorScheme cs) {
  return switch (variant) {
    FlawlessAlertVariant.error => cs.onError,
    FlawlessAlertVariant.success => cs.onPrimary,
    FlawlessAlertVariant.warning => cs.onSecondary,
    FlawlessAlertVariant.info => cs.onPrimary,
  };
}

IconData _semanticIcon(FlawlessAlertVariant variant) {
  return switch (variant) {
    FlawlessAlertVariant.success => Icons.check_circle_rounded,
    FlawlessAlertVariant.error => Icons.error_rounded,
    FlawlessAlertVariant.warning => Icons.warning_rounded,
    FlawlessAlertVariant.info => Icons.info_rounded,
  };
}

/// Token-driven adaptive badge supporting dots, counts (`99+`), labels, and
/// semantic tones.
class FlawlessDefaultBadge extends StatelessWidget {
  /// Rendering properties.
  final FlawlessBadgeProps props;

  /// Creates a default adaptive badge.
  const FlawlessDefaultBadge({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final tt = Theme.of(context).textTheme;

    final accent =
        props.tone != null ? _semanticAccent(props.tone!, cs) : cs.primary;
    final onAccent =
        props.tone != null ? _semanticOnAccent(props.tone!, cs) : cs.onPrimary;

    if (props.dot) {
      final diameter = switch (props.size) {
        FlawlessBadgeSize.sm => 6.0,
        FlawlessBadgeSize.md => 8.0,
        FlawlessBadgeSize.lg => 10.0,
      };
      return Semantics(
        label: props.semanticLabel ?? 'Status indicator',
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            color: accent,
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    final displayText = props.label ??
        (props.count != null
            ? (props.count! > props.maxCount
                ? '${props.maxCount}+'
                : '${props.count}')
            : '');

    final (bg, fg, border) = switch (props.variant) {
      FlawlessBadgeVariant.solid => (accent, onAccent, null),
      FlawlessBadgeVariant.soft => (
          accent.withValues(alpha: 0.14),
          accent,
          Border.all(color: accent.withValues(alpha: 0.18), width: 1),
        ),
      FlawlessBadgeVariant.outline => (
          Colors.transparent,
          accent,
          Border.all(color: accent.withValues(alpha: 0.65), width: 1.1),
        ),
    };

    final (padH, padV, fontSize, iconSize) = switch (props.size) {
      FlawlessBadgeSize.sm => (8.0, 3.0, 10.5, 12.0),
      FlawlessBadgeSize.md => (10.0, 4.0, 11.5, 13.5),
      FlawlessBadgeSize.lg => (12.0, 6.0, 12.5, 15.0),
    };

    return Semantics(
      label: props.semanticLabel ?? displayText,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          border: border,
          borderRadius: BorderRadius.circular(tokens.radius.full),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (props.leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(size: iconSize, color: fg),
                  child: props.leadingIcon!,
                ),
                if (displayText.isNotEmpty) const SizedBox(width: 4),
              ],
              if (displayText.isNotEmpty)
                Text(
                  displayText,
                  maxLines: 1,
                  style: tt.labelSmall?.copyWith(
                    color: fg,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Token-driven circular avatar supporting initials, images, icons, and an
/// optional online presence dot.
class FlawlessDefaultAvatar extends StatelessWidget {
  /// Rendering properties.
  final FlawlessAvatarProps props;

  /// Creates a default adaptive avatar.
  const FlawlessDefaultAvatar({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNeumorphic =
        tokens.surface.treatment == FlawlessSurfaceTreatment.neumorphic;

    final diameter = switch (props.size) {
      FlawlessAvatarPresetSize.xs => 24.0,
      FlawlessAvatarPresetSize.sm => 32.0,
      FlawlessAvatarPresetSize.md => 40.0,
      FlawlessAvatarPresetSize.lg => 48.0,
      FlawlessAvatarPresetSize.xl => 64.0,
    };

    final (bg, fg, border) = switch (props.variant) {
      FlawlessAvatarVariant.solid => (cs.primary, cs.onPrimary, null),
      FlawlessAvatarVariant.soft => (
          isNeumorphic ? cs.surface : cs.primary.withValues(alpha: 0.12),
          isNeumorphic ? cs.onSurface : cs.primary,
          Border.all(
            color: cs.onSurface.withValues(alpha: isNeumorphic ? 0.05 : 0.08),
            width: 1,
          ),
        ),
      FlawlessAvatarVariant.outline => (
          cs.surface,
          cs.onSurface,
          Border.all(color: cs.onSurface.withValues(alpha: 0.28), width: 1.2),
        ),
    };

    final avatarShadows = isNeumorphic && tokens.surface.shadows.isNotEmpty
        ? [
            for (final layer in tokens.surface.shadows)
              BoxShadow(
                color: parseFlawlessHex(layer.color, fallback: cs.shadow)
                    .withValues(alpha: layer.opacity * 0.8),
                blurRadius: layer.blurRadius * 0.6,
                spreadRadius: layer.spreadRadius,
                offset: Offset(layer.offsetX * 0.55, layer.offsetY * 0.55),
              ),
          ]
        : null;

    final useCeramicGradient = isNeumorphic &&
        props.variant != FlawlessAvatarVariant.solid &&
        props.image == null;

    final trimmed = (props.initials ?? '').trim().toUpperCase();
    final shortInitials =
        trimmed.length > 2 ? trimmed.substring(0, 2) : trimmed;

    Widget content;
    if (props.image != null) {
      content = ClipOval(
        child: Image(
          image: props.image!,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
        ),
      );
    } else if (props.icon != null) {
      content = IconTheme(
        data: IconThemeData(size: diameter * 0.48, color: fg),
        child: props.icon!,
      );
    } else {
      content = Text(
        shortInitials.isEmpty ? '?' : shortInitials,
        style: tt.labelLarge?.copyWith(
          color: fg,
          fontSize: diameter * 0.36,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      );
    }

    final dotSize = (diameter * 0.27).clamp(8.0, 14.0);

    return Semantics(
      label: props.semanticLabel ?? props.initials ?? 'Avatar',
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: diameter,
              height: diameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: useCeramicGradient ? null : bg,
                gradient: useCeramicGradient
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(bg, Colors.white, isDark ? 0.05 : 0.28)!,
                          Color.lerp(bg, Colors.black, isDark ? 0.16 : 0.04)!,
                        ],
                      )
                    : null,
                shape: BoxShape.circle,
                border: border,
                boxShadow: avatarShadows,
              ),
              child: content,
            ),
            if (props.showOnlineDot)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Token-driven interactive structured list row.
class FlawlessDefaultListTile extends StatelessWidget {
  /// Rendering properties.
  final FlawlessListTileProps props;

  /// Creates a default adaptive list tile.
  const FlawlessDefaultListTile({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final radius = BorderRadius.circular(tokens.radius.md);

    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: props.dense ? 12 : 16,
        vertical: props.dense ? 10 : 14,
      ),
      child: Row(
        children: [
          if (props.leading != null) ...[
            props.leading!,
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  props.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodyMedium?.copyWith(
                    fontWeight:
                        props.selected ? FontWeight.w600 : FontWeight.w500,
                    color: cs.onSurface,
                  ),
                ),
                if (props.subtitle != null && props.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    props.subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (props.trailing != null) ...[
            const SizedBox(width: 12),
            props.trailing!,
          ],
        ],
      ),
    );

    final interactive = Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: props.onTap,
        child: row,
      ),
    );

    return Semantics(
      button: props.onTap != null,
      selected: props.selected,
      child: props.showSurface
          ? FlawlessAdaptiveSurface(
              borderRadius: radius,
              enableBlur: false,
              highlighted: props.selected,
              child: interactive,
            )
          : interactive,
    );
  }
}

/// Token-driven adaptive modal dialog and bottom-sheet surface.
class FlawlessDefaultDialog extends StatelessWidget {
  /// Rendering properties.
  final FlawlessDialogProps props;

  /// Creates a default adaptive modal dialog or bottom sheet.
  const FlawlessDefaultDialog({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final isSheet = props.variant == FlawlessModalVariant.bottomSheet;
    final radius = isSheet
        ? BorderRadius.vertical(top: Radius.circular(tokens.radius.xl))
        : BorderRadius.circular(tokens.radius.xl);

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: props.title,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isSheet ? double.infinity : 420),
        child: FlawlessAdaptiveSurface(
          borderRadius: radius,
          isModalSurface: true,
          padding: EdgeInsets.fromLTRB(
            24,
            isSheet ? 12 : 24,
            24,
            isSheet ? 28 : 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                isSheet ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
            children: [
              if (isSheet) ...[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: cs.onSurface.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
              if (props.icon != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: tokens.surface.treatment ==
                          FlawlessSurfaceTreatment.neumorphic
                      ? SizedBox(
                          width: 44,
                          height: 44,
                          child: FlawlessAdaptiveSurface(
                            borderRadius:
                                BorderRadius.circular(tokens.radius.md),
                            enableBlur: false,
                            child: IconTheme(
                              data: IconThemeData(color: cs.primary, size: 22),
                              child: Center(child: props.icon!),
                            ),
                          ),
                        )
                      : Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: cs.primary.withValues(alpha: 0.12),
                            borderRadius:
                                BorderRadius.circular(tokens.radius.md),
                          ),
                          child: IconTheme(
                            data: IconThemeData(color: cs.primary, size: 22),
                            child: Center(child: props.icon!),
                          ),
                        ),
                ),
              ],
              Text(
                props.title,
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: cs.onSurface,
                ),
              ),
              if (props.description != null &&
                  props.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  props.description!,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.72),
                    height: 1.4,
                  ),
                ),
              ],
              if (props.content != null) ...[
                const SizedBox(height: 16),
                props.content!,
              ],
              if (props.actions.isNotEmpty) ...[
                const SizedBox(height: 22),
                if (props.actions.length == 2 && !isSheet)
                  Row(
                    children: [
                      Expanded(child: props.actions[0]),
                      const SizedBox(width: 10),
                      Expanded(child: props.actions[1]),
                    ],
                  )
                else
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: props.actions,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Token-driven semantic toast notification banner.
class FlawlessDefaultToast extends StatelessWidget {
  /// Rendering properties.
  final FlawlessToastProps props;

  /// Creates a default adaptive toast banner.
  const FlawlessDefaultToast({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final accent = _semanticAccent(props.variant, cs);

    return Semantics(
      liveRegion: true,
      label: props.title != null
          ? '${props.title}: ${props.message}'
          : props.message,
      child: FlawlessAdaptiveSurface(
        borderRadius: BorderRadius.circular(tokens.radius.lg),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            tokens.surface.treatment == FlawlessSurfaceTreatment.neumorphic
                ? SizedBox(
                    width: 34,
                    height: 34,
                    child: FlawlessAdaptiveSurface(
                      borderRadius: BorderRadius.circular(tokens.radius.full),
                      enableBlur: false,
                      child: Center(
                        child: Icon(
                          _semanticIcon(props.variant),
                          color: accent,
                          size: 18,
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _semanticIcon(props.variant),
                      color: accent,
                      size: 18,
                    ),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (props.title != null && props.title!.isNotEmpty) ...[
                    Text(
                      props.title!,
                      style: tt.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    props.message,
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.78),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (props.actionLabel != null && props.onAction != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: props.onAction,
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(props.actionLabel!),
              ),
            ],
            if (props.onDismiss != null) ...[
              const SizedBox(width: 4),
              IconButton(
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                tooltip: 'Dismiss notification',
                onPressed: props.onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
