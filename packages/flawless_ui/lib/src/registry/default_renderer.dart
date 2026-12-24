import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';

import '../components/batch1_widgets.dart';
import '../components/batch2_widgets.dart';
import 'component_props.dart';
import 'component_renderer.dart';

/// Standalone fallback renderer used when no concrete design-system renderer
/// has been registered for the active `FlawlessDesignSystem.id`.
///
/// Resolves colors, radii, spacing, and opacity from the active
/// `FlawlessDesignSystem` when present, falling back gracefully to Flutter's
/// ambient `Theme.of(context).colorScheme` with zero hardcoded hex colors.
class FlawlessDefaultRenderer implements FlawlessComponentRenderer {
  /// Creates the default fallback renderer.
  const FlawlessDefaultRenderer();

  @override
  String get designSystemId => 'default';

  @override
  Widget buildButton(BuildContext context, FlawlessButtonProps props) {
    final designSystem = FlawlessTheme.maybeDesignSystemOf(context);
    final cs = Theme.of(context).colorScheme;
    final tokens = designSystem?.tokens ?? FlawlessDesignTokens.standard;
    final isEnabled = !props.isLoading && props.onPressed != null;

    final radius = switch (props.radius) {
      FlawlessButtonRadius.none => tokens.radius.none,
      FlawlessButtonRadius.sm => tokens.radius.sm,
      FlawlessButtonRadius.md => tokens.radius.md,
      FlawlessButtonRadius.lg => tokens.radius.lg,
      FlawlessButtonRadius.pill => tokens.radius.full,
    };

    final padding = switch (props.size) {
      FlawlessButtonSize.sm => EdgeInsets.symmetric(
          horizontal: tokens.radius.md,
          vertical: tokens.radius.sm,
        ),
      FlawlessButtonSize.md => EdgeInsets.symmetric(
          horizontal: tokens.radius.lg,
          vertical: tokens.radius.md,
        ),
      FlawlessButtonSize.lg => EdgeInsets.symmetric(
          horizontal: tokens.radius.xl,
          vertical: tokens.radius.md + 2,
        ),
    };

    final (background, foreground, border) = switch (props.variant) {
      FlawlessButtonVariant.primary => (cs.primary, cs.onPrimary, null),
      FlawlessButtonVariant.secondary => (cs.secondary, cs.onSecondary, null),
      FlawlessButtonVariant.surface => (cs.surface, cs.onSurface, null),
      FlawlessButtonVariant.outline => (
          Colors.transparent,
          cs.primary,
          Border.all(color: cs.primary),
        ),
      FlawlessButtonVariant.ghost => (Colors.transparent, cs.primary, null),
      FlawlessButtonVariant.destructive => (cs.error, cs.onError, null),
      FlawlessButtonVariant.inverse => (cs.onSurface, cs.surface, null),
    };

    final hasLabel = props.label.trim().isNotEmpty;
    final content = props.isLoading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (props.leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: foreground, size: 18),
                  child: props.leadingIcon!,
                ),
                if (hasLabel || props.trailingIcon != null)
                  SizedBox(width: tokens.radius.sm),
              ],
              if (hasLabel)
                Flexible(
                  child: Text(
                    props.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: foreground),
                  ),
                ),
              if (props.trailingIcon != null) ...[
                if (hasLabel || props.leadingIcon != null)
                  SizedBox(width: tokens.radius.sm),
                IconTheme(
                  data: IconThemeData(color: foreground, size: 18),
                  child: props.trailingIcon!,
                ),
              ],
            ],
          );

    return Opacity(
      opacity: isEnabled ? tokens.opacity.opaque : tokens.opacity.disabled,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: isEnabled ? props.onPressed : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              border: border,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Padding(
              padding: padding,
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildCard(BuildContext context, FlawlessCardProps props) {
    final designSystem = FlawlessTheme.maybeDesignSystemOf(context);
    final cs = Theme.of(context).colorScheme;
    final tokens = designSystem?.tokens ?? FlawlessDesignTokens.standard;
    final spacing = designSystem?.spacing;

    final padding = switch (props.padding) {
      FlawlessCardPadding.none => EdgeInsets.zero,
      FlawlessCardPadding.sm => EdgeInsets.all(spacing?.sm ?? tokens.radius.md),
      FlawlessCardPadding.md => EdgeInsets.all(spacing?.md ?? tokens.radius.lg),
      FlawlessCardPadding.lg => EdgeInsets.all(spacing?.lg ?? tokens.radius.xl),
    };

    final radius = BorderRadius.circular(tokens.radius.lg);
    final card = Container(
      margin: props.margin,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: radius,
        border: props.variant == FlawlessCardVariant.outline
            ? Border.all(
                color: cs.outlineVariant,
              )
            : null,
        boxShadow: props.variant == FlawlessCardVariant.elevated
            ? [
                for (final shadow in tokens.elevation.sm)
                  BoxShadow(
                    color: _parseHex(shadow.color, fallback: cs.shadow)
                        .withValues(alpha: shadow.opacity),
                    blurRadius: shadow.blurRadius,
                    spreadRadius: shadow.spreadRadius,
                    offset: Offset(shadow.offsetX, shadow.offsetY),
                  ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (props.media != null) props.media!,
            if (props.header != null)
              Padding(padding: padding, child: props.header!),
            Padding(padding: padding, child: props.child),
            if (props.footer != null)
              Padding(padding: padding, child: props.footer!),
          ],
        ),
      ),
    );

    if (props.onTap == null) return card;
    return GestureDetector(onTap: props.onTap, child: card);
  }

  @override
  Widget buildBottomNavBar(
    BuildContext context,
    FlawlessBottomNavBarProps props,
  ) {
    final cs = Theme.of(context).colorScheme;
    return BottomNavigationBar(
      currentIndex: props.currentIndex,
      onTap: props.onChanged,
      selectedItemColor: cs.primary,
      unselectedItemColor: cs.onSurface.withValues(alpha: 0.6),
      items: [
        for (final item in props.items)
          BottomNavigationBarItem(
            icon: Icon(
              // ignore: non_const_argument_for_const_parameter
              IconData(item.iconCodePoint, fontFamily: 'MaterialIcons'),
            ),
            label: item.label,
          ),
      ],
    );
  }

  Color _parseHex(String hex, {required Color fallback}) {
    var normalized = hex.replaceFirst('#', '');
    if (normalized.length == 6) normalized = 'FF$normalized';
    final parsed = int.tryParse(normalized, radix: 16);
    return parsed != null ? Color(parsed) : fallback;
  }

  @override
  Widget buildTextField(BuildContext context, FlawlessTextFieldProps props) {
    return FlawlessDefaultTextField(props: props);
  }

  @override
  Widget buildSwitch(BuildContext context, FlawlessSwitchProps props) {
    return FlawlessDefaultSwitch(props: props);
  }

  @override
  Widget buildCheckbox(BuildContext context, FlawlessCheckboxProps props) {
    return FlawlessDefaultCheckbox(props: props);
  }

  @override
  Widget buildChip(BuildContext context, FlawlessChipProps props) {
    return FlawlessDefaultChip(props: props);
  }

  @override
  Widget buildSearchBar(BuildContext context, FlawlessSearchBarProps props) {
    return FlawlessDefaultSearchBar(props: props);
  }

  @override
  Widget buildTabs(BuildContext context, FlawlessTabsProps props) {
    return FlawlessDefaultTabs(props: props);
  }

  @override
  Widget buildProgress(BuildContext context, FlawlessProgressProps props) {
    return FlawlessDefaultProgress(props: props);
  }

  @override
  Widget buildBadge(BuildContext context, FlawlessBadgeProps props) {
    return FlawlessDefaultBadge(props: props);
  }

  @override
  Widget buildAvatar(BuildContext context, FlawlessAvatarProps props) {
    return FlawlessDefaultAvatar(props: props);
  }

  @override
  Widget buildListTile(BuildContext context, FlawlessListTileProps props) {
    return FlawlessDefaultListTile(props: props);
  }

  @override
  Widget buildDialog(BuildContext context, FlawlessDialogProps props) {
    return FlawlessDefaultDialog(props: props);
  }

  @override
  Widget buildToast(BuildContext context, FlawlessToastProps props) {
    return FlawlessDefaultToast(props: props);
  }
}
