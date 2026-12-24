import 'package:flawless_core/flawless_core.dart';
import 'package:test/test.dart';

FlawlessIrDocument _sampleWalletDocument() {
  return FlawlessIrDocument(
    id: 'wallet_balance_screen',
    name: 'Wallet Balance',
    description: 'Adaptive frosted wallet hero screen.',
    category: FlawlessIrCategory.fintech,
    designSystemId: 'glass',
    tokens: FlawlessDesignTokens.standard.copyWith(
      surface: FlawlessSurfaceTokens.frosted,
    ),
    root: const FlawlessIrNode(
      id: 'screen_root',
      type: FlawlessIrNodeType.screen,
      children: [
        FlawlessIrNode(
          id: 'main_padding',
          type: FlawlessIrNodeType.padding,
          props: {'all': 20.0},
          children: [
            FlawlessIrNode(
              id: 'main_column',
              type: FlawlessIrNodeType.column,
              props: {'crossAxisAlignment': 'stretch'},
              children: [
                FlawlessIrNode(
                  id: 'balance_card',
                  type: FlawlessIrNodeType.card,
                  props: {'variant': 'elevated', 'padding': 'lg'},
                  xRayNote: 'Outer soft shadows sit outside the blur clip.',
                  children: [
                    FlawlessIrNode(
                      id: 'balance_stack',
                      type: FlawlessIrNodeType.column,
                      props: {'crossAxisAlignment': 'start'},
                      children: [
                        FlawlessIrNode(
                          id: 'balance_label',
                          type: FlawlessIrNodeType.text,
                          props: {'text': 'ACCOUNT BALANCE'},
                        ),
                        FlawlessIrNode(
                          id: 'balance_value',
                          type: FlawlessIrNodeType.animatedNumber,
                          props: {'value': 21530.86, 'prefix': r'$'},
                          motion: FlawlessIrMotionBinding(
                            springPreset: 'snappy',
                            trigger: 'stateChange',
                          ),
                        ),
                        FlawlessIrNode(
                          id: 'actions_row',
                          type: FlawlessIrNodeType.row,
                          children: [
                            FlawlessIrNode(
                              id: 'send_button',
                              type: FlawlessIrNodeType.button,
                              props: {
                                'label': 'Send',
                                'variant': 'primary',
                                'size': 'md',
                                'radius': 'pill',
                              },
                              motion: FlawlessIrMotionBinding(
                                springPreset: 'stiff',
                                trigger: 'press',
                              ),
                            ),
                            FlawlessIrNode(
                              id: 'withdraw_button',
                              type: FlawlessIrNodeType.button,
                              props: {
                                'label': 'Withdraw',
                                'variant': 'surface',
                                'size': 'md',
                                'radius': 'pill',
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                FlawlessIrNode(
                  id: 'secondary_activity',
                  type: FlawlessIrNodeType.listTile,
                  props: {
                    'title': 'Cloud Subscription',
                    'subtitle': r'-$29.00',
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    deviceOverrides: const {
      FlawlessDeviceFormFactor.watch: FlawlessIrDeviceOverride(
        density: FlawlessDensity.compact,
        nodeOverrides: {
          'secondary_activity': FlawlessIrNodeOverride(visible: false),
          'withdraw_button': FlawlessIrNodeOverride(visible: false),
          'balance_card': FlawlessIrNodeOverride(props: {'padding': 'sm'}),
        },
      ),
      FlawlessDeviceFormFactor.tablet: FlawlessIrDeviceOverride(
        density: FlawlessDensity.comfortable,
        nodeOverrides: {
          'balance_card': FlawlessIrNodeOverride(props: {'padding': 'lg'}),
        },
      ),
      FlawlessDeviceFormFactor.desktop: FlawlessIrDeviceOverride(
        density: FlawlessDensity.spacious,
        nodeOverrides: {
          'main_padding': FlawlessIrNodeOverride(props: {'all': 32.0}),
        },
      ),
    },
    metadata: const {'version': 1, 'preset': 'fintech_wallet_hero'},
  );
}

void main() {
  group('FlawlessIrDocument serialization & resolution', () {
    test('round-trips multi-device document through JSON and pretty string',
        () {
      final doc = _sampleWalletDocument();
      final jsonString = doc.toJsonString(pretty: true);
      final restored = FlawlessIrDocument.fromJsonString(jsonString);

      expect(restored, equals(doc));
      expect(restored.deviceOverrides.length, 3);
      expect(restored.root.findById('balance_value'), isNotNull);
      expect(restored.root.findById('missing_id'), isNull);
    });

    test('resolveForFormFactor applies watch density, pruning, and prop merge',
        () {
      final doc = _sampleWalletDocument();
      final watch = doc.resolveForFormFactor(FlawlessDeviceFormFactor.watch);

      expect(watch.deviceOverrides, isEmpty);
      expect(watch.tokens.density, FlawlessDensity.compact);
      expect(watch.root.findById('secondary_activity'), isNull);
      expect(watch.root.findById('withdraw_button'), isNull);
      expect(watch.root.findById('send_button'), isNotNull);
      expect(watch.root.findById('balance_card')?.props['padding'], 'sm');
      expect(watch.root.findById('balance_card')?.props['variant'], 'elevated');
    });
  });

  group('FlawlessIrValidator', () {
    const validator = FlawlessIrValidator();

    test('accepts valid multi-device wallet document with zero diagnostics',
        () {
      final result = validator.validate(_sampleWalletDocument());
      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
      expect(result.warnings, isEmpty);
    });

    test('reports schema, duplicate id, invalid props, and unknown override',
        () {
      final invalid = FlawlessIrDocument(
        schemaVersion: '2.0.0',
        id: '',
        name: 'Broken',
        designSystemId: 'glass',
        root: const FlawlessIrNode(
          id: 'dup',
          type: FlawlessIrNodeType.column,
          children: [
            FlawlessIrNode(
              id: 'dup',
              type: FlawlessIrNodeType.button,
              props: {'variant': 'neon', 'label': 'Bad'},
              motion: FlawlessIrMotionBinding(
                springPreset: 'custom',
                customSpring: FlawlessSpringSpec(
                  mass: 1.0,
                  stiffness: 0.0,
                  damping: 10.0,
                ),
                trigger: 'warp',
              ),
            ),
          ],
        ),
        deviceOverrides: const {
          FlawlessDeviceFormFactor.watch: FlawlessIrDeviceOverride(
            nodeOverrides: {
              'ghost_node': FlawlessIrNodeOverride(visible: false),
            },
          ),
        },
      );

      final result = validator.validate(invalid);
      final codes = result.diagnostics.map((d) => d.code).toSet();
      expect(result.isValid, isFalse);
      expect(codes, contains('IR001_INVALID_SCHEMA'));
      expect(codes, contains('IR003_DUPLICATE_NODE_ID'));
      expect(codes, contains('IR004_INVALID_PROP'));
      expect(codes, contains('IR006_UNKNOWN_OVERRIDE_NODE'));
    });

    test('warns on hardcoded colors, GPU blur budgets, and accessibility', () {
      final risky = FlawlessIrDocument(
        id: 'risky_glass',
        name: 'Risky Glass',
        designSystemId: 'glass',
        tokens: FlawlessDesignTokens.standard.copyWith(
          surface: FlawlessSurfaceTokens.frosted.copyWith(blurSigma: 48.0),
        ),
        root: const FlawlessIrNode(
          id: 'c1',
          type: FlawlessIrNodeType.card,
          children: [
            FlawlessIrNode(
              id: 'c2',
              type: FlawlessIrNodeType.card,
              children: [
                FlawlessIrNode(
                  id: 'c3',
                  type: FlawlessIrNodeType.card,
                  props: {'tint': '#FF00AA'},
                  children: [
                    FlawlessIrNode(
                      id: 'icon_btn',
                      type: FlawlessIrNodeType.button,
                      props: {'label': ''},
                      motion: FlawlessIrMotionBinding(
                        springPreset: 'bouncy',
                        respectReducedMotion: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      final result = validator.validate(risky);
      final codes = result.warnings.map((d) => d.code).toSet();
      expect(result.isValid, isTrue);
      expect(codes, contains('GPU001_NESTED_BLUR_STACK'));
      expect(codes, contains('GPU002_EXCESSIVE_BLUR_SIGMA'));
      expect(codes, contains('IR005_HARDCODED_COLOR'));
      expect(codes, contains('A11Y001_REDUCED_MOTION_DISABLED'));
      expect(codes, contains('A11Y002_MISSING_BUTTON_LABEL'));
    });
  });

  group('FlawlessIrDartGenerator', () {
    const generator = FlawlessIrDartGenerator();

    test('generates byte-identical responsive multi-device Flutter code', () {
      final doc = _sampleWalletDocument();
      final first = generator.generate(doc);
      final second = generator.generate(doc);

      expect(first.source, equals(second.source));
      expect(first.className, 'WalletBalanceScreen');
      expect(first.validation.isValid, isTrue);
      expect(
        first.imports,
        equals([
          'package:flawless_core/flawless_core.dart',
          'package:flawless_motion/flawless_motion.dart',
          'package:flawless_ui/flawless_ui.dart',
          'package:flutter/material.dart',
        ]),
      );
      expect(first.source, contains('LayoutBuilder('));
      expect(first.source, contains('_buildWatch(BuildContext context)'));
      expect(first.source, contains('_buildPhone(BuildContext context)'));
      expect(first.source, contains('_buildTablet(BuildContext context)'));
      expect(first.source, contains('_buildDesktop(BuildContext context)'));
      expect(first.source, contains(r"prefix: '\$'"));
      expect(first.source, contains('/* X-Ray:'));
      expect(first.source, isNot(contains('Color(0x')));
    });

    test('emits minimal imports and resolved single-device output', () {
      const simpleDoc = FlawlessIrDocument(
        id: 'minimal_hello',
        name: 'Minimal Hello',
        designSystemId: 'material3',
        root: FlawlessIrNode(
          id: 'root',
          type: FlawlessIrNodeType.screen,
          children: [
            FlawlessIrNode(
              id: 'label',
              type: FlawlessIrNodeType.text,
              props: {'text': "It's \$ready"},
            ),
          ],
        ),
      );

      final result = generator.generate(
        simpleDoc,
        options: const FlawlessDartCodegenOptions(
          className: 'HelloView',
          includeComments: false,
        ),
      );

      expect(result.className, 'HelloView');
      expect(result.imports, equals(['package:flutter/material.dart']));
      expect(result.source, contains(r"'It\'s \$ready'"));
      expect(result.source, isNot(contains('flawless_motion')));
      expect(result.source, isNot(contains('flawless_ui')));
      expect(result.source, isNot(contains('// Generated')));
    });

    test('resolves targeted watch form factor without LayoutBuilder', () {
      final result = generator.generate(
        _sampleWalletDocument(),
        options: const FlawlessDartCodegenOptions(
          targetFormFactor: FlawlessDeviceFormFactor.watch,
        ),
      );

      expect(result.source, isNot(contains('LayoutBuilder(')));
      expect(result.source, isNot(contains('Cloud Subscription')));
      expect(result.source, isNot(contains("'Withdraw'")));
      expect(result.source, contains("'Send'"));
    });

    test('emits safe themeScope, semantic icon, text style, and dynamic tabs',
        () {
      const scopedDoc = FlawlessIrDocument(
        id: 'scoped_preview',
        name: 'Scoped Preview',
        designSystemId: 'material3',
        root: FlawlessIrNode(
          id: 'col',
          type: FlawlessIrNodeType.column,
          children: [
            FlawlessIrNode(
              id: 'glass_scope',
              type: FlawlessIrNodeType.themeScope,
              props: {'designSystemId': 'glass'},
              children: [
                FlawlessIrNode(
                  id: 'txt',
                  type: FlawlessIrNodeType.text,
                  props: {'text': 'Hello', 'style': 'titleMedium'},
                ),
              ],
            ),
            FlawlessIrNode(
              id: 'm3_scope',
              type: FlawlessIrNodeType.themeScope,
              props: {'designSystemId': 'material3'},
              children: [
                FlawlessIrNode(
                  id: 'ico',
                  type: FlawlessIrNodeType.icon,
                  props: {'icon': 'flight', 'size': 24.0},
                ),
              ],
            ),
            FlawlessIrNode(
              id: 'custom_scope',
              type: FlawlessIrNodeType.themeScope,
              props: {'designSystemId': 'editorial'},
              children: [
                FlawlessIrNode(
                  id: 'tabs',
                  type: FlawlessIrNodeType.tabs,
                  props: {
                    'tabs': ['Feed', 'Saved', 'Alerts'],
                  },
                ),
              ],
            ),
          ],
        ),
      );

      final result = generator.generate(scopedDoc);
      expect(result.source, isNot(contains('throw StateError')));
      expect(result.source, contains('GlassDesignSystem()'));
      expect(result.source, contains('Material3DesignSystem()'));
      expect(result.source, contains('FlawlessAnimatedTheme('));
      expect(
        result.source,
        contains(
            "KeyedSubtree(\n        key: const ValueKey<String>('theme_scope_editorial')"),
      );
      expect(
        result.source,
        contains('Theme.of(context).textTheme.titleMedium'),
      );
      expect(result.source, contains('Icons.flight_rounded'));
      expect(
        result.source,
        contains("FlawlessTabs(tabs: const ['Feed', 'Saved', 'Alerts']"),
      );
      expect(
        result.imports,
        contains('package:flawless_glass_theme/flawless_glass_theme.dart'),
      );
      expect(
        result.imports,
        contains(
          'package:flawless_material3_theme/flawless_material3_theme.dart',
        ),
      );
    });
  });

  group('FlawlessIrValidator audit checks', () {
    const validator = FlawlessIrValidator();

    test(
        'tracks blur depth inside glass themeScope and validates override props',
        () {
      const doc = FlawlessIrDocument(
        id: 'audit_doc',
        name: 'Audit Doc',
        designSystemId: 'material3',
        root: FlawlessIrNode(
          id: 'glass_scope',
          type: FlawlessIrNodeType.themeScope,
          props: {'designSystemId': 'glass'},
          children: [
            FlawlessIrNode(
              id: 'c1',
              type: FlawlessIrNodeType.card,
              children: [
                FlawlessIrNode(
                  id: 'c2',
                  type: FlawlessIrNodeType.card,
                  children: [
                    FlawlessIrNode(
                      id: 'c3',
                      type: FlawlessIrNodeType.card,
                      children: [
                        FlawlessIrNode(
                          id: 'cta',
                          type: FlawlessIrNodeType.button,
                          props: {'label': 'Go'},
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        deviceOverrides: {
          FlawlessDeviceFormFactor.watch: FlawlessIrDeviceOverride(
            nodeOverrides: {
              'cta': FlawlessIrNodeOverride(props: {'variant': 'invalid'}),
            },
          ),
        },
      );

      final result = validator.validate(doc);
      expect(
        result.warnings.map((d) => d.code),
        contains('GPU001_NESTED_BLUR_STACK'),
      );
      expect(
        result.errors.map((d) => d.code),
        contains('IR004_INVALID_PROP'),
      );
    });

    test('deep-copies metadata so external mutations do not leak', () {
      final originalMeta = <String, Object?>{
        'nested': <String, Object?>{'tag': 'v1'},
      };
      final doc = FlawlessIrDocument(
        id: 'meta_doc',
        name: 'Meta Doc',
        designSystemId: 'glass',
        root: const FlawlessIrNode(id: 'r', type: FlawlessIrNodeType.center),
        metadata: originalMeta,
      );
      final encoded = doc.toJson();
      ((encoded['metadata'] as Map<String, Object?>)['nested']
          as Map<String, Object?>)['tag'] = 'mutated';

      expect(
        ((doc.metadata['nested'] as Map<String, Object?>)['tag']),
        'v1',
      );
    });

    test('emits Batch 2 Flawless UI facades with minimal imports', () {
      const generator = FlawlessIrDartGenerator();
      const doc = FlawlessIrDocument(
        id: 'batch2_showcase',
        name: 'Batch 2 Showcase',
        designSystemId: 'glass',
        root: FlawlessIrNode(
          id: 'col',
          type: FlawlessIrNodeType.column,
          children: [
            FlawlessIrNode(
              id: 'b1',
              type: FlawlessIrNodeType.badge,
              props: {'label': 'PRO', 'variant': 'solid', 'size': 'sm'},
            ),
            FlawlessIrNode(
              id: 'a1',
              type: FlawlessIrNodeType.avatar,
              props: {
                'initials': 'JK',
                'size': 'lg',
                'variant': 'outline',
                'showOnlineDot': true,
              },
            ),
            FlawlessIrNode(
              id: 'lt1',
              type: FlawlessIrNodeType.listTile,
              props: {
                'title': 'Studio Sync',
                'subtitle': 'Connected over MCP',
                'selected': true,
              },
            ),
            FlawlessIrNode(
              id: 'd1',
              type: FlawlessIrNodeType.dialog,
              props: {
                'title': 'Export Project',
                'description': 'Ready to ship clean Dart code.',
                'variant': 'bottomSheet',
              },
            ),
            FlawlessIrNode(
              id: 't1',
              type: FlawlessIrNodeType.toast,
              props: {
                'title': 'Saved',
                'message': 'Tokens synced to workspace.',
                'variant': 'success',
              },
            ),
          ],
        ),
      );

      final result = generator.generate(
        doc,
        options: const FlawlessDartCodegenOptions(
          targetFormFactor: FlawlessDeviceFormFactor.phone,
        ),
      );

      expect(result.validation.isValid, isTrue);
      expect(result.source, contains('FlawlessBadge('));
      expect(result.source, contains('FlawlessBadgeVariant.solid'));
      expect(result.source, contains('FlawlessAvatar('));
      expect(result.source, contains('showOnlineDot: true'));
      expect(result.source, contains('FlawlessListTile('));
      expect(result.source, contains('FlawlessDialog('));
      expect(result.source, contains('FlawlessModalVariant.bottomSheet'));
      expect(result.source, contains('FlawlessToast('));
      expect(result.source, contains('FlawlessAlertVariant.success'));
      expect(result.imports, contains('package:flawless_ui/flawless_ui.dart'));
      expect(
        result.imports,
        contains('package:flawless_core/flawless_core.dart'),
      );
      expect(result.source, isNot(contains('Color(0x')));
    });
  });
}
