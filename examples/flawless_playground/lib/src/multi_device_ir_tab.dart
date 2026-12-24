import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_motion/flawless_motion.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/material.dart';

import 'device_frame_shell.dart';

/// Interactive Multi-Device IR Studio previewing Watch, Phone, Tablet, and
/// Desktop variations alongside live `FlawlessIrDartGenerator` output.
class MultiDeviceIrTab extends StatefulWidget {
  /// Creates the Multi-Device IR Studio tab.
  const MultiDeviceIrTab({super.key});

  @override
  State<MultiDeviceIrTab> createState() => _MultiDeviceIrTabState();
}

class _MultiDeviceIrTabState extends State<MultiDeviceIrTab> {
  FlawlessDeviceFormFactor _device = FlawlessDeviceFormFactor.phone;
  int _presetIndex = 0;

  static const _generator = FlawlessIrDartGenerator();

  static const _presetTitles = [
    'Wallet',
    'Boarding',
    'Shop',
    'Health',
  ];

  String _deviceLabel(FlawlessDeviceFormFactor factor) {
    return switch (factor) {
      FlawlessDeviceFormFactor.watch => 'Watch',
      FlawlessDeviceFormFactor.phone => 'Phone',
      FlawlessDeviceFormFactor.foldableCompact => 'Fold Cover',
      FlawlessDeviceFormFactor.foldableExpanded => 'Fold Open',
      FlawlessDeviceFormFactor.tablet => 'Tablet',
      FlawlessDeviceFormFactor.desktop => 'Desktop',
    };
  }

  FlawlessIrDocument _currentDocument() {
    return switch (_presetIndex) {
      0 => _walletIr(),
      1 => _passIr(),
      2 => _commerceIr(),
      _ => _healthIr(),
    };
  }

  void _showGeneratedDart(BuildContext context, FlawlessIrDocument doc) {
    final result = _generator.generate(
      doc,
      options: FlawlessDartCodegenOptions(targetFormFactor: _device),
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final tt = Theme.of(ctx).textTheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Generated Dart (${_device.name.toUpperCase()})',
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${result.imports.length} minimal imports · Valid: ${result.validation.isValid}',
                    style: tt.bodySmall?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.onSurface.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: SelectableText(
                          result.source,
                          style: tt.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            height: 1.45,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final doc = _currentDocument();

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
                    child: Text(
                      'MULTI-DEVICE IR STUDIO',
                      style: tt.labelSmall?.copyWith(
                        letterSpacing: 0.7,
                        color: cs.onSurface.withValues(alpha: 0.56),
                      ),
                    ),
                  ),
                  FlawlessButton(
                    label: 'View Dart',
                    size: FlawlessButtonSize.sm,
                    variant: FlawlessButtonVariant.surface,
                    radius: FlawlessButtonRadius.pill,
                    leadingIcon: const Icon(Icons.code_rounded, size: 16),
                    onPressed: () => _showGeneratedDart(context, doc),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FlawlessTabs(
                tabs: _presetTitles,
                selectedIndex: _presetIndex,
                onChanged: (i) => setState(() => _presetIndex = i),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final factor in FlawlessDeviceFormFactor.values)
                    FlawlessChip(
                      label: _deviceLabel(factor),
                      selected: _device == factor,
                      onPressed: () => setState(() => _device = factor),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.sizeOf(context).width - 48,
            ),
            child: Center(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: DeviceFrameShell(
                    key: ValueKey(_device),
                    formFactor: _device,
                    child: _buildPreviewContent(context, cs, tt),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewContent(
    BuildContext context,
    ColorScheme cs,
    TextTheme tt,
  ) {
    final isWatch = _device == FlawlessDeviceFormFactor.watch;
    return switch (_presetIndex) {
      0 => FlawlessCard(
          padding: isWatch ? FlawlessCardPadding.sm : FlawlessCardPadding.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BALANCE',
                style: tt.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
              ),
              const SizedBox(height: 6),
              FlawlessAnimatedNumber(
                value: 21530.86,
                prefix: r'$',
                style: tt.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
                fractionStyle: tt.headlineSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FlawlessButton(
                      label: 'Send',
                      size: isWatch
                          ? FlawlessButtonSize.sm
                          : FlawlessButtonSize.md,
                      radius: FlawlessButtonRadius.pill,
                      onPressed: () {},
                    ),
                  ),
                  if (!isWatch) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: FlawlessButton(
                        label: 'Withdraw',
                        variant: FlawlessButtonVariant.surface,
                        radius: FlawlessButtonRadius.pill,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      1 => FlawlessCard(
          padding: isWatch ? FlawlessCardPadding.sm : FlawlessCardPadding.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CDG',
                    style: tt.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  Icon(Icons.flight_rounded, color: cs.primary, size: 20),
                  Text(
                    'FLR',
                    style: tt.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: cs.onSurface.withValues(alpha: 0.14)),
              const SizedBox(height: 8),
              Text(
                isWatch
                    ? 'Gate C21 · 09:00'
                    : 'Gate C21 · Seat 15C · Boarding 09:00',
                style: tt.bodySmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.72),
                ),
              ),
              if (!isWatch) ...[
                const SizedBox(height: 6),
                Text(
                  'Flight AF1234 · Terminal 2E',
                  style: tt.labelSmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.56),
                  ),
                ),
              ],
            ],
          ),
        ),
      2 => FlawlessCard(
          padding: isWatch ? FlawlessCardPadding.sm : FlawlessCardPadding.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isWatch) ...[
                FlawlessChip(
                  label: 'Limited Drop',
                  selected: true,
                  onPressed: () {},
                ),
                const SizedBox(height: 10),
              ],
              Text(
                'Ceramic Watch',
                style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              FlawlessAnimatedNumber(
                value: 249.00,
                prefix: r'$',
                style: tt.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              FlawlessButton(
                label: isWatch ? 'Buy' : 'Add to Bag',
                size: isWatch ? FlawlessButtonSize.sm : FlawlessButtonSize.md,
                radius: FlawlessButtonRadius.pill,
                onPressed: () {},
              ),
            ],
          ),
        ),
      _ => FlawlessCard(
          padding: isWatch ? FlawlessCardPadding.sm : FlawlessCardPadding.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DAILY STEPS',
                style: tt.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.56),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const FlawlessProgress(
                    variant: FlawlessProgressVariant.circular,
                    value: 0.84,
                    size: 44,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: FlawlessAnimatedNumber(
                      value: 8420,
                      decimalDigits: 0,
                      style: tt.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const FlawlessProgress(value: 0.84),
            ],
          ),
        ),
    };
  }

  FlawlessIrDocument _walletIr() => const FlawlessIrDocument(
        id: 'fintech_wallet_hero',
        name: 'Fintech Wallet Hero',
        category: FlawlessIrCategory.fintech,
        designSystemId: 'glass',
        root: FlawlessIrNode(
          id: 'root',
          type: FlawlessIrNodeType.card,
          props: {'padding': 'lg'},
          children: [
            FlawlessIrNode(
              id: 'col',
              type: FlawlessIrNodeType.column,
              children: [
                FlawlessIrNode(
                  id: 'bal',
                  type: FlawlessIrNodeType.animatedNumber,
                  props: {'value': 21530.86, 'prefix': r'$'},
                ),
                FlawlessIrNode(
                  id: 'send',
                  type: FlawlessIrNodeType.button,
                  props: {'label': 'Send', 'radius': 'pill'},
                ),
                FlawlessIrNode(
                  id: 'withdraw',
                  type: FlawlessIrNodeType.button,
                  props: {
                    'label': 'Withdraw',
                    'variant': 'surface',
                    'radius': 'pill',
                  },
                ),
              ],
            ),
          ],
        ),
        deviceOverrides: {
          FlawlessDeviceFormFactor.watch: FlawlessIrDeviceOverride(
            density: FlawlessDensity.compact,
            nodeOverrides: {'withdraw': FlawlessIrNodeOverride(visible: false)},
          ),
        },
      );

  FlawlessIrDocument _passIr() => const FlawlessIrDocument(
        id: 'travel_boarding_pass',
        name: 'Travel Boarding Pass',
        category: FlawlessIrCategory.travel,
        designSystemId: 'material3',
        root: FlawlessIrNode(
          id: 'pass',
          type: FlawlessIrNodeType.card,
          children: [
            FlawlessIrNode(
              id: 'route',
              type: FlawlessIrNodeType.row,
              children: [
                FlawlessIrNode(
                  id: 'o',
                  type: FlawlessIrNodeType.text,
                  props: {'text': 'CDG', 'style': 'displaySmall'},
                ),
                FlawlessIrNode(
                  id: 'i',
                  type: FlawlessIrNodeType.icon,
                  props: {'icon': 'flight'},
                ),
                FlawlessIrNode(
                  id: 'd',
                  type: FlawlessIrNodeType.text,
                  props: {'text': 'FLR', 'style': 'displaySmall'},
                ),
              ],
            ),
          ],
        ),
      );

  FlawlessIrDocument _commerceIr() => const FlawlessIrDocument(
        id: 'ecommerce_product_card',
        name: 'E-Commerce Product',
        category: FlawlessIrCategory.ecommerce,
        designSystemId: 'glass',
        root: FlawlessIrNode(
          id: 'card',
          type: FlawlessIrNodeType.card,
          children: [
            FlawlessIrNode(
              id: 'col',
              type: FlawlessIrNodeType.column,
              children: [
                FlawlessIrNode(
                  id: 'chip',
                  type: FlawlessIrNodeType.chip,
                  props: {'label': 'Limited Drop', 'selected': true},
                ),
                FlawlessIrNode(
                  id: 'price',
                  type: FlawlessIrNodeType.animatedNumber,
                  props: {'value': 249.0, 'prefix': r'$'},
                ),
                FlawlessIrNode(
                  id: 'buy',
                  type: FlawlessIrNodeType.button,
                  props: {'label': 'Add to Bag', 'radius': 'pill'},
                ),
              ],
            ),
          ],
        ),
      );

  FlawlessIrDocument _healthIr() => const FlawlessIrDocument(
        id: 'health_activity_glance',
        name: 'Health Activity Glance',
        category: FlawlessIrCategory.health,
        designSystemId: 'material3',
        root: FlawlessIrNode(
          id: 'card',
          type: FlawlessIrNodeType.card,
          children: [
            FlawlessIrNode(
              id: 'col',
              type: FlawlessIrNodeType.column,
              children: [
                FlawlessIrNode(
                  id: 'steps',
                  type: FlawlessIrNodeType.animatedNumber,
                  props: {'value': 8420.0},
                ),
                FlawlessIrNode(
                  id: 'ring',
                  type: FlawlessIrNodeType.progress,
                  props: {'variant': 'circular', 'value': 0.84},
                ),
              ],
            ),
          ],
        ),
      );
}
