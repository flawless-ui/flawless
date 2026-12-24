import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_material3_theme/flawless_material3_theme.dart';
import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

/// Supported playground design-system choices.
enum PlaygroundSystemChoice {
  glassFrosted('Glass · Frosted', 'glass'),
  glassTranslucent('Glass · Translucent', 'glass'),
  glassLiquid('Glass · Liquid', 'glass'),
  material3('Material 3', 'material3'),
  neumorphic('Neumorphic', 'neumorphic');

  final String label;
  final String designSystemId;
  const PlaygroundSystemChoice(this.label, this.designSystemId);
}

/// Interactive Systems & Blocks showcase featuring live design-system morphing,
/// W3C DTCG token sliders, all 10 Batch 1 components, and subtree override.
class StudioCatalogTab extends StatefulWidget {
  /// Currently active design-system choice.
  final PlaygroundSystemChoice activeChoice;

  /// Callback when a new design system is chosen.
  final ValueChanged<PlaygroundSystemChoice> onChoiceChanged;

  /// Current brightness mode.
  final Brightness brightness;

  /// Toggle callback between light and dark modes.
  final VoidCallback onToggleBrightness;

  /// Live blur sigma slider override.
  final double blurSigma;

  /// Callback when blur sigma changes.
  final ValueChanged<double> onBlurSigmaChanged;

  /// Live corner radius override.
  final double cornerRadius;

  /// Callback when corner radius changes.
  final ValueChanged<double> onCornerRadiusChanged;

  /// Live frost opacity override.
  final double frostOpacity;

  /// Callback when frost opacity changes.
  final ValueChanged<double> onFrostOpacityChanged;

  /// Creates the Systems & Blocks tab.
  const StudioCatalogTab({
    super.key,
    required this.activeChoice,
    required this.onChoiceChanged,
    required this.brightness,
    required this.onToggleBrightness,
    required this.blurSigma,
    required this.onBlurSigmaChanged,
    required this.cornerRadius,
    required this.onCornerRadiusChanged,
    required this.frostOpacity,
    required this.onFrostOpacityChanged,
  });

  @override
  State<StudioCatalogTab> createState() => _StudioCatalogTabState();
}

class _StudioCatalogTabState extends State<StudioCatalogTab> {
  bool _notifications = true;
  bool _autoSync = true;
  bool _accepted = true;
  int _segmentIndex = 0;
  int _selectedChip = 0;
  bool _subtreeGlass = true;
  String _searchQuery = '';
  int _selectedTile = 0;

  static const _chipLabels = ['Fintech', 'E-Commerce', 'Travel', 'Watch'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = widget.brightness == Brightness.dark;

    final subtreeSystem = _subtreeGlass
        ? GlassDesignSystem.frosted(brightness: widget.brightness)
        : (widget.activeChoice == PlaygroundSystemChoice.neumorphic
            ? Material3DesignSystem(brightness: widget.brightness)
                as FlawlessDesignSystem
            : NeumorphicDesignSystem(brightness: widget.brightness));

    final subtreeTheme = _subtreeGlass
        ? createGlassTheme(
            designSystem: GlassDesignSystem.frosted(
              brightness: widget.brightness,
            ),
            brightness: widget.brightness,
          )
        : (widget.activeChoice == PlaygroundSystemChoice.neumorphic
            ? createMaterial3Theme(
                designSystem: Material3DesignSystem(
                  brightness: widget.brightness,
                ),
                brightness: widget.brightness,
              )
            : createNeumorphicTheme(brightness: widget.brightness));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        FlawlessCard(
          padding: FlawlessCardPadding.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DESIGN SYSTEM',
                          style: tt.labelSmall?.copyWith(
                            letterSpacing: 0.7,
                            color: cs.onSurface.withValues(alpha: 0.56),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.activeChoice.label,
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: FlawlessButton(
                      label: '',
                      variant: FlawlessButtonVariant.surface,
                      radius: FlawlessButtonRadius.pill,
                      leadingIcon: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                      onPressed: widget.onToggleBrightness,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final choice in PlaygroundSystemChoice.values)
                    FlawlessChip(
                      label: choice.label,
                      selected: widget.activeChoice == choice,
                      onPressed: () => widget.onChoiceChanged(choice),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FlawlessCard(
          padding: FlawlessCardPadding.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LIVE W3C DTCG TOKEN SLIDERS',
                style: tt.labelSmall?.copyWith(
                  letterSpacing: 0.7,
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
              ),
              const SizedBox(height: 12),
              _tokenSlider(
                context,
                label: 'Blur Sigma',
                valueLabel: widget.blurSigma.toStringAsFixed(0),
                value: widget.blurSigma,
                min: 0,
                max: 28,
                onChanged: widget.onBlurSigmaChanged,
              ),
              _tokenSlider(
                context,
                label: 'Corner Radius',
                valueLabel: '${widget.cornerRadius.toStringAsFixed(0)}px',
                value: widget.cornerRadius,
                min: 4,
                max: 32,
                onChanged: widget.onCornerRadiusChanged,
              ),
              _tokenSlider(
                context,
                label: 'Frost Opacity',
                valueLabel: widget.frostOpacity.toStringAsFixed(2),
                value: widget.frostOpacity,
                min: 0.18,
                max: 0.92,
                onChanged: widget.onFrostOpacityChanged,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FlawlessCard(
          padding: FlawlessCardPadding.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CORE COMPONENT SUITE (15 BLOCKS)',
                style: tt.labelSmall?.copyWith(
                  letterSpacing: 0.7,
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
              ),
              const SizedBox(height: 14),
              FlawlessSearchBar(
                hintText: 'Search components, tokens, presets…',
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
              if (_searchQuery.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Filtering for "$_searchQuery"',
                  style: tt.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.56),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const FlawlessTextField(
                label: 'Project Name',
                hintText: 'e.g. Horizon Wallet',
                prefixIcon: Icon(Icons.layers_outlined, size: 18),
              ),
              const SizedBox(height: 14),
              FlawlessTabs(
                tabs: const ['Overview', 'Tokens', 'Motion'],
                selectedIndex: _segmentIndex,
                onChanged: (i) => setState(() => _segmentIndex = i),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _chipLabels.length; i++)
                    FlawlessChip(
                      label: _chipLabels[i],
                      selected: _selectedChip == i,
                      onPressed: () => setState(() => _selectedChip = i),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 20,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FlawlessSwitch(
                    value: _notifications,
                    label: 'Haptics',
                    onChanged: (v) => setState(() => _notifications = v),
                  ),
                  FlawlessSwitch(
                    value: _autoSync,
                    label: 'Cloud Sync',
                    onChanged: (v) => setState(() => _autoSync = v),
                  ),
                  FlawlessCheckbox(
                    value: _accepted,
                    label: '120fps Budget',
                    onChanged: (v) => setState(() => _accepted = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FlawlessButton(
                      label: 'Primary Action',
                      variant: FlawlessButtonVariant.primary,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FlawlessButton(
                      label: 'Surface',
                      variant: FlawlessButtonVariant.surface,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FlawlessProgress(value: 0.72),
                        SizedBox(height: 10),
                        FlawlessProgress(
                          variant: FlawlessProgressVariant.skeleton,
                          width: double.infinity,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  const FlawlessProgress(
                    variant: FlawlessProgressVariant.circular,
                    value: 0.78,
                    size: 46,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FlawlessCard(
          padding: FlawlessCardPadding.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'OVERLAYS, AVATARS & LISTS',
                style: tt.labelSmall?.copyWith(
                  letterSpacing: 0.7,
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FlawlessAvatar(
                    initials: 'FL',
                    size: FlawlessAvatarPresetSize.sm,
                    variant: FlawlessAvatarVariant.solid,
                  ),
                  FlawlessAvatar(
                    initials: 'JK',
                    size: FlawlessAvatarPresetSize.md,
                    showOnlineDot: true,
                  ),
                  FlawlessAvatar(
                    icon: Icon(Icons.auto_awesome_rounded),
                    size: FlawlessAvatarPresetSize.lg,
                    variant: FlawlessAvatarVariant.outline,
                  ),
                  FlawlessBadge(
                    label: 'PRO',
                    variant: FlawlessBadgeVariant.solid,
                    size: FlawlessBadgeSize.sm,
                  ),
                  FlawlessBadge(count: 12),
                  FlawlessBadge(
                    label: '120fps',
                    variant: FlawlessBadgeVariant.outline,
                  ),
                  FlawlessBadge(dot: true),
                ],
              ),
              const SizedBox(height: 14),
              FlawlessListTile(
                title: 'Design Token Sync',
                subtitle: 'W3C DTCG JSON verified',
                selected: _selectedTile == 0,
                leading: const FlawlessAvatar(
                  initials: 'DS',
                  size: FlawlessAvatarPresetSize.sm,
                ),
                trailing: const FlawlessBadge(label: 'Live'),
                onTap: () => setState(() => _selectedTile = 0),
              ),
              const SizedBox(height: 10),
              FlawlessListTile(
                title: 'Multi-Device IR Export',
                subtitle: 'Watch, Phone, Fold, Tablet, Desktop',
                selected: _selectedTile == 1,
                leading: const FlawlessAvatar(
                  icon: Icon(Icons.devices_rounded),
                  size: FlawlessAvatarPresetSize.sm,
                  variant: FlawlessAvatarVariant.outline,
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
                onTap: () => setState(() => _selectedTile = 1),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FlawlessButton(
                      label: 'Dialog',
                      size: FlawlessButtonSize.sm,
                      variant: FlawlessButtonVariant.surface,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () => showFlawlessDialog<void>(
                        context: context,
                        icon: const Icon(Icons.layers_rounded),
                        title: 'Export Screen',
                        description:
                            'Generate clean, zero-lock-in Flutter Dart from your active Flawless IR.',
                        actions: [
                          FlawlessButton(
                            label: 'Cancel',
                            size: FlawlessButtonSize.sm,
                            variant: FlawlessButtonVariant.surface,
                            radius: FlawlessButtonRadius.pill,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          FlawlessButton(
                            label: 'Confirm',
                            size: FlawlessButtonSize.sm,
                            radius: FlawlessButtonRadius.pill,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FlawlessButton(
                      label: 'Sheet',
                      size: FlawlessButtonSize.sm,
                      variant: FlawlessButtonVariant.surface,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () => showFlawlessBottomSheet<void>(
                        context: context,
                        title: 'Surface Treatment',
                        description:
                            'Switch optical blur, specular rim, and elevation across every component.',
                        actions: [
                          FlawlessButton(
                            label: 'Done',
                            radius: FlawlessButtonRadius.pill,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FlawlessButton(
                      label: 'Toast',
                      size: FlawlessButtonSize.sm,
                      variant: FlawlessButtonVariant.primary,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () => showFlawlessToast(
                        context,
                        title: 'Tokens Synced',
                        message: 'All 15 components updated seamlessly.',
                        variant: FlawlessAlertVariant.success,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FlawlessCard(
          padding: FlawlessCardPadding.lg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'SUBTREE THEME OVERRIDE',
                      style: tt.labelSmall?.copyWith(
                        letterSpacing: 0.7,
                        color: cs.onSurface.withValues(alpha: 0.56),
                      ),
                    ),
                  ),
                  FlawlessButton(
                    label: 'Swap Card',
                    size: FlawlessButtonSize.sm,
                    variant: FlawlessButtonVariant.surface,
                    radius: FlawlessButtonRadius.pill,
                    onPressed: () =>
                        setState(() => _subtreeGlass = !_subtreeGlass),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FlawlessAnimatedTheme(
                designSystem: subtreeSystem,
                data: subtreeTheme,
                child: FlawlessThemeMorphTransition(
                  child: Builder(
                    builder: (subContext) {
                      final scs = Theme.of(subContext).colorScheme;
                      final stt = Theme.of(subContext).textTheme;
                      return FlawlessCard(
                        padding: FlawlessCardPadding.md,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _subtreeGlass
                                        ? 'Isolated Glass Scope'
                                        : 'Isolated Contrast Scope',
                                    style: stt.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: scs.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Mix multiple design systems on one screen with zero leaks.',
                                    style: stt.bodySmall?.copyWith(
                                      color: scs.onSurface.withValues(
                                        alpha: 0.62,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            FlawlessButton(
                              label: 'Mix',
                              size: FlawlessButtonSize.sm,
                              radius: FlawlessButtonRadius.pill,
                              onPressed: () => setState(
                                () => _subtreeGlass = !_subtreeGlass,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tokenSlider(
    BuildContext context, {
    required String label,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: tt.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: cs.onSurface.withValues(alpha: 0.78),
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              valueLabel,
              textAlign: TextAlign.end,
              style: tt.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
