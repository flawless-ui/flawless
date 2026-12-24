/// Structured, pure-Dart component, design-system, motion, and multi-device
/// preset catalog exposed by `flawless_mcp`.
library;

import 'dart:math' as math;

import 'package:flawless_core/flawless_core.dart';

/// Describes a Flawless component or motion primitive exposed over MCP.
class FlawlessMcpComponentEntry {
  /// Canonical component name matching [FlawlessIrNodeType.name].
  final String name;

  /// High-level group (`'ui'`, `'motion'`, `'theme'`).
  final String group;

  /// Owning Dart package name.
  final String packageName;

  /// Concise description of the component's role.
  final String description;

  /// JSON-Schema-like description of supported props.
  final Map<String, Object?> propSchema;

  /// Creates a component catalog entry.
  const FlawlessMcpComponentEntry({
    required this.name,
    required this.group,
    required this.packageName,
    required this.description,
    required this.propSchema,
  });

  /// Serializes this entry to a JSON-compatible map.
  Map<String, Object?> toJson() => {
        'name': name,
        'group': group,
        'package': packageName,
        'description': description,
        'propSchema': propSchema,
      };
}

/// Describes a built-in design-system token pack exposed over MCP.
class FlawlessMcpDesignSystemEntry {
  /// Stable identifier (`'glass'`, `'material3'`, `'neumorphic'`).
  final String id;

  /// Human-readable name.
  final String name;

  /// Concise description of visual craft and surface philosophy.
  final String description;

  /// Supported surface variants for this design system.
  final List<String> surfaceVariants;

  /// Typed W3C DTCG-aligned token bundle.
  final FlawlessDesignTokens tokens;

  /// Creates a design-system catalog entry.
  const FlawlessMcpDesignSystemEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.surfaceVariants,
    required this.tokens,
  });

  /// Serializes this entry to a JSON-compatible map.
  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'surfaceVariants': surfaceVariants,
        'tokens': tokens.toJson(),
      };
}

/// Describes a calibrated spring physics preset exposed over MCP.
class FlawlessMcpMotionPreset {
  /// Preset identifier (`'stiff'`, `'snappy'`, `'bouncy'`, `'standard'`,
  /// `'gentle'`).
  final String name;

  /// Underlying pure-Dart spring physics specification.
  final FlawlessSpringSpec spec;

  /// Concise description of real-world feel and recommended usage.
  final String description;

  /// Creates a motion preset entry.
  const FlawlessMcpMotionPreset({
    required this.name,
    required this.spec,
    required this.description,
  });

  /// Computes the damping ratio ($\zeta = c / (2\sqrt{km})$).
  double get dampingRatio {
    final denominator = 2.0 * math.sqrt(spec.stiffness * spec.mass);
    if (denominator == 0.0) return 0.0;
    return spec.damping / denominator;
  }

  /// Serializes this motion preset to a JSON-compatible map.
  Map<String, Object?> toJson() => {
        'name': name,
        'mass': spec.mass,
        'stiffness': spec.stiffness,
        'damping': spec.damping,
        'dampingRatio': double.parse(dampingRatio.toStringAsFixed(3)),
        'description': description,
      };
}

/// Default immutable catalog powering [FlawlessMcpServer].
class FlawlessMcpCatalog {
  /// Creates a Flawless MCP catalog.
  const FlawlessMcpCatalog();

  /// Supported component and motion primitive definitions.
  List<FlawlessMcpComponentEntry> get components => const [
        FlawlessMcpComponentEntry(
          name: 'button',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Design-system-aware interactive button dispatched via FlawlessRendererRegistry.',
          propSchema: {
            'type': 'object',
            'properties': {
              'label': {'type': 'string'},
              'semanticLabel': {'type': 'string'},
              'variant': {
                'type': 'string',
                'enum': [
                  'primary',
                  'secondary',
                  'surface',
                  'ghost',
                  'outline',
                  'destructive',
                  'inverse',
                ],
              },
              'size': {
                'type': 'string',
                'enum': ['sm', 'md', 'lg'],
              },
              'radius': {
                'type': 'string',
                'enum': ['none', 'sm', 'md', 'lg', 'pill'],
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'card',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Token-driven surface container supporting solid, frosted, and elevated packs.',
          propSchema: {
            'type': 'object',
            'properties': {
              'variant': {
                'type': 'string',
                'enum': ['elevated', 'outline', 'filled'],
              },
              'padding': {
                'type': 'string',
                'enum': ['none', 'sm', 'md', 'lg'],
              },
              'surfaceTreatment': {
                'type': 'string',
                'enum': [
                  'solid',
                  'frosted',
                  'translucent',
                  'liquid',
                  'neumorphic',
                ],
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'bottomNavBar',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Adaptive bottom navigation bar dispatched through the active design system.',
          propSchema: {
            'type': 'object',
            'properties': {
              'currentIndex': {'type': 'integer', 'minimum': 0},
              'items': {
                'type': 'array',
                'items': {
                  'type': 'object',
                  'properties': {
                    'label': {'type': 'string'},
                    'iconCodePoint': {'type': 'integer'},
                  },
                },
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'textField',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Token-driven adaptive text field with error and helper captions.',
          propSchema: {
            'type': 'object',
            'properties': {
              'label': {'type': 'string'},
              'hintText': {'type': 'string'},
              'variant': {
                'type': 'string',
                'enum': ['outlined', 'filled', 'underlined'],
              },
              'obscureText': {'type': 'boolean'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'toggleSwitch',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Spring-driven binary toggle switch respecting reduced-motion preferences.',
          propSchema: {
            'type': 'object',
            'properties': {
              'value': {'type': 'boolean'},
              'label': {'type': 'string'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'checkbox',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Spring-animated checkbox control with accessible semantics.',
          propSchema: {
            'type': 'object',
            'properties': {
              'value': {'type': 'boolean'},
              'label': {'type': 'string'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'chip',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Selectable and optional dismissible pill chip adapting to surface tokens.',
          propSchema: {
            'type': 'object',
            'properties': {
              'label': {'type': 'string'},
              'selected': {'type': 'boolean'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'searchBar',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Clearable pill search input bar adapting to active surface tokens.',
          propSchema: {
            'type': 'object',
            'properties': {
              'hint': {'type': 'string'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'tabs',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Segmented pill tabs with a sliding spring active indicator.',
          propSchema: {
            'type': 'object',
            'properties': {
              'tabs': {
                'type': 'array',
                'items': {'type': 'string'},
              },
              'selectedIndex': {'type': 'integer', 'minimum': 0},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'progress',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Token-driven linear bar, circular ring, or shimmer skeleton indicator.',
          propSchema: {
            'type': 'object',
            'properties': {
              'value': {'type': 'number'},
              'variant': {
                'type': 'string',
                'enum': ['linear', 'circular', 'skeleton'],
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'badge',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Token-driven status badge supporting compact dots, counts (99+), labels, and semantic tones.',
          propSchema: {
            'type': 'object',
            'properties': {
              'label': {'type': 'string'},
              'count': {'type': 'integer'},
              'dot': {'type': 'boolean'},
              'variant': {
                'type': 'string',
                'enum': ['soft', 'solid', 'outline'],
              },
              'size': {
                'type': 'string',
                'enum': ['sm', 'md', 'lg'],
              },
              'tone': {
                'type': 'string',
                'enum': ['success', 'error', 'info', 'warning'],
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'avatar',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Circular user or entity avatar with initials, image, or icon plus optional online presence dot.',
          propSchema: {
            'type': 'object',
            'properties': {
              'initials': {'type': 'string'},
              'size': {
                'type': 'string',
                'enum': ['xs', 'sm', 'md', 'lg', 'xl'],
              },
              'variant': {
                'type': 'string',
                'enum': ['solid', 'soft', 'outline'],
              },
              'showOnlineDot': {'type': 'boolean'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'listTile',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Structured interactive list row with optional leading/trailing slots and surface chrome.',
          propSchema: {
            'type': 'object',
            'properties': {
              'title': {'type': 'string'},
              'subtitle': {'type': 'string'},
              'selected': {'type': 'boolean'},
              'dense': {'type': 'boolean'},
              'showSurface': {'type': 'boolean'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'dialog',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Adaptive modal dialog or bottom sheet surface respecting reduced-motion transitions.',
          propSchema: {
            'type': 'object',
            'properties': {
              'title': {'type': 'string'},
              'description': {'type': 'string'},
              'variant': {
                'type': 'string',
                'enum': ['dialog', 'bottomSheet', 'fullScreen'],
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'toast',
          group: 'ui',
          packageName: 'flawless_ui',
          description:
              'Transient semantic toast banner with optional title, action button, and dismiss control.',
          propSchema: {
            'type': 'object',
            'properties': {
              'title': {'type': 'string'},
              'message': {'type': 'string'},
              'variant': {
                'type': 'string',
                'enum': ['success', 'error', 'info', 'warning'],
              },
              'actionLabel': {'type': 'string'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'animatedNumber',
          group: 'motion',
          packageName: 'flawless_motion',
          description:
              'Spring-interpolated financial or KPI metric display with grouping support.',
          propSchema: {
            'type': 'object',
            'properties': {
              'value': {'type': 'number'},
              'prefix': {'type': 'string'},
              'suffix': {'type': 'string'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'morphContainer',
          group: 'motion',
          packageName: 'flawless_motion',
          description:
              'Overflow-safe spring morphing surface interpolating width, height, radius, and padding.',
          propSchema: {
            'type': 'object',
            'properties': {
              'width': {'type': 'number'},
              'height': {'type': 'number'},
              'borderRadius': {'type': 'number'},
              'blurred': {'type': 'boolean'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'tactilePress',
          group: 'motion',
          packageName: 'flawless_motion',
          description:
              'Physical spring press scale, hover cursor, and haptic feedback wrapper.',
          propSchema: {
            'type': 'object',
            'properties': {
              'pressedScale': {'type': 'number'},
              'haptic': {
                'type': 'string',
                'enum': ['none', 'selection', 'light', 'medium', 'heavy'],
              },
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'entrance',
          group: 'motion',
          packageName: 'flawless_motion',
          description:
              'Mount/reveal choreography combining offset, scale, and opacity inside RepaintBoundary.',
          propSchema: {
            'type': 'object',
            'properties': {
              'delayMs': {'type': 'integer', 'minimum': 0},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'staggeredColumn',
          group: 'motion',
          packageName: 'flawless_motion',
          description:
              'Vertical column automatically staggering child entrance transitions.',
          propSchema: {
            'type': 'object',
            'properties': {
              'spacing': {'type': 'number'},
            },
          },
        ),
        FlawlessMcpComponentEntry(
          name: 'themeScope',
          group: 'theme',
          packageName: 'flawless_theme',
          description:
              'Nested animated design-system override scope enabling mixed themes on one screen.',
          propSchema: {
            'type': 'object',
            'required': ['designSystemId'],
            'properties': {
              'designSystemId': {'type': 'string'},
            },
          },
        ),
      ];

  /// Supported built-in design systems with typed W3C DTCG token bundles.
  List<FlawlessMcpDesignSystemEntry> get designSystems => [
        FlawlessMcpDesignSystemEntry(
          id: 'glass',
          name: 'Glass',
          description:
              'Optical frosted Glassmorphism with directional specular rims and soft layered elevation.',
          surfaceVariants: const ['frosted', 'translucent', 'liquid'],
          tokens: FlawlessDesignTokens.standard.copyWith(
            surface: FlawlessSurfaceTokens.frosted,
          ),
        ),
        const FlawlessMcpDesignSystemEntry(
          id: 'material3',
          name: 'Material 3',
          description:
              'Crisp solid elevated baseline aligned with Material 3 ergonomics and tokens.',
          surfaceVariants: ['solid'],
          tokens: FlawlessDesignTokens.standard,
        ),
        FlawlessMcpDesignSystemEntry(
          id: 'neumorphic',
          name: 'Neumorphic / Soft UI',
          description:
              'Soft extruded tactile surfaces using paired ambient and contact shadows.',
          surfaceVariants: const ['neumorphic'],
          tokens: FlawlessDesignTokens.standard.copyWith(
            surface: FlawlessSurfaceTokens.solid.copyWith(
              treatment: FlawlessSurfaceTreatment.neumorphic,
              blurSigma: 0.0,
              shadows: const [
                FlawlessShadowLayer(
                  color: '#FFFFFF',
                  opacity: 0.85,
                  blurRadius: 16,
                  offsetX: -6,
                  offsetY: -6,
                ),
                FlawlessShadowLayer(
                  color: '#0F172A',
                  opacity: 0.08,
                  blurRadius: 18,
                  offsetX: 6,
                  offsetY: 6,
                ),
              ],
            ),
          ),
        ),
      ];

  /// Calibrated Newtonian spring presets exposed by `flawless_core`.
  List<FlawlessMcpMotionPreset> get motionPresets => const [
        FlawlessMcpMotionPreset(
          name: 'stiff',
          spec: FlawlessSpringSpec.stiff,
          description:
              'Critically damped instant micro-snap (~105ms to 90%, zero overshoot).',
        ),
        FlawlessMcpMotionPreset(
          name: 'snappy',
          spec: FlawlessSpringSpec.snappy,
          description:
              'Crisp responsive controls (~122ms to 90%, subtle 3% overshoot).',
        ),
        FlawlessMcpMotionPreset(
          name: 'bouncy',
          spec: FlawlessSpringSpec.bouncy,
          description:
              'Expressive playful spring (~107ms to 90%, ~25% overshoot).',
        ),
        FlawlessMcpMotionPreset(
          name: 'standard',
          spec: FlawlessSpringSpec.standard,
          description:
              'Balanced general-purpose transition (~244ms to 90%, monotonic).',
        ),
        FlawlessMcpMotionPreset(
          name: 'gentle',
          spec: FlawlessSpringSpec.gentle,
          description:
              'Unhurried calm motion for sheets and large surfaces (~440ms to 90%).',
        ),
      ];

  /// Categorized, multi-device starter presets authored as canonical
  /// [FlawlessIrDocument]s with zero validation errors or warnings.
  List<FlawlessIrDocument> get presets => [
        _fintechWalletHero(),
        _travelBoardingPass(),
        _ecommerceProductCard(),
        _healthActivityGlance(),
      ];

  /// Finds a component entry by [name], or `null` if unknown.
  FlawlessMcpComponentEntry? findComponent(String name) {
    for (final entry in components) {
      if (entry.name == name) return entry;
    }
    return null;
  }

  /// Finds a design system by [id], or `null` if unknown.
  FlawlessMcpDesignSystemEntry? findDesignSystem(String id) {
    for (final entry in designSystems) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  /// Finds a starter preset by [id], or `null` if unknown.
  FlawlessIrDocument? findPreset(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  FlawlessIrDocument _fintechWalletHero() {
    return FlawlessIrDocument(
      id: 'fintech_wallet_hero',
      name: 'Fintech Wallet Hero',
      description:
          'Frosted glass account balance card with spring-animated metric and adaptive actions.',
      category: FlawlessIrCategory.fintech,
      designSystemId: 'glass',
      tokens: FlawlessDesignTokens.standard.copyWith(
        surface: FlawlessSurfaceTokens.frosted,
      ),
      root: const FlawlessIrNode(
        id: 'wallet_screen',
        type: FlawlessIrNodeType.screen,
        children: [
          FlawlessIrNode(
            id: 'wallet_padding',
            type: FlawlessIrNodeType.padding,
            props: {'all': 20.0},
            children: [
              FlawlessIrNode(
                id: 'wallet_column',
                type: FlawlessIrNodeType.column,
                props: {'crossAxisAlignment': 'stretch'},
                children: [
                  FlawlessIrNode(
                    id: 'balance_card',
                    type: FlawlessIrNodeType.card,
                    props: {'variant': 'elevated', 'padding': 'lg'},
                    xRayNote:
                        'Layered ambient shadows sit outside the blur clip for crisp depth.',
                    children: [
                      FlawlessIrNode(
                        id: 'balance_inner',
                        type: FlawlessIrNodeType.column,
                        props: {'crossAxisAlignment': 'start'},
                        children: [
                          FlawlessIrNode(
                            id: 'balance_heading',
                            type: FlawlessIrNodeType.text,
                            props: {
                              'text': 'ACCOUNT BALANCE',
                              'style': 'labelMedium',
                            },
                          ),
                          FlawlessIrNode(
                            id: 'balance_counter',
                            type: FlawlessIrNodeType.animatedNumber,
                            props: {'value': 21530.86, 'prefix': r'$'},
                            motion: FlawlessIrMotionBinding(
                              springPreset: 'snappy',
                              trigger: 'stateChange',
                            ),
                          ),
                          FlawlessIrNode(
                            id: 'wallet_actions',
                            type: FlawlessIrNodeType.row,
                            children: [
                              FlawlessIrNode(
                                id: 'send_cta',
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
                                id: 'withdraw_cta',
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
                    id: 'wallet_recent',
                    type: FlawlessIrNodeType.listTile,
                    props: {
                      'title': 'Studio Subscription',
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
            'withdraw_cta': FlawlessIrNodeOverride(visible: false),
            'wallet_recent': FlawlessIrNodeOverride(visible: false),
            'balance_card': FlawlessIrNodeOverride(props: {'padding': 'sm'}),
          },
        ),
        FlawlessDeviceFormFactor.tablet: FlawlessIrDeviceOverride(
          density: FlawlessDensity.comfortable,
          nodeOverrides: {
            'wallet_padding': FlawlessIrNodeOverride(props: {'all': 28.0}),
          },
        ),
        FlawlessDeviceFormFactor.desktop: FlawlessIrDeviceOverride(
          density: FlawlessDensity.spacious,
          nodeOverrides: {
            'wallet_padding': FlawlessIrNodeOverride(props: {'all': 36.0}),
          },
        ),
      },
    );
  }

  FlawlessIrDocument _travelBoardingPass() {
    return const FlawlessIrDocument(
      id: 'travel_boarding_pass',
      name: 'Travel Boarding Pass',
      description:
          'High-contrast route pass with gate metadata strip and wrist-ready watch adaptation.',
      category: FlawlessIrCategory.travel,
      designSystemId: 'material3',
      root: FlawlessIrNode(
        id: 'pass_screen',
        type: FlawlessIrNodeType.screen,
        children: [
          FlawlessIrNode(
            id: 'pass_padding',
            type: FlawlessIrNodeType.padding,
            props: {'all': 20.0},
            children: [
              FlawlessIrNode(
                id: 'pass_card',
                type: FlawlessIrNodeType.card,
                props: {'variant': 'elevated', 'padding': 'lg'},
                children: [
                  FlawlessIrNode(
                    id: 'pass_column',
                    type: FlawlessIrNodeType.column,
                    props: {'crossAxisAlignment': 'start'},
                    children: [
                      FlawlessIrNode(
                        id: 'pass_route_row',
                        type: FlawlessIrNodeType.row,
                        props: {'mainAxisAlignment': 'spaceBetween'},
                        children: [
                          FlawlessIrNode(
                            id: 'origin_code',
                            type: FlawlessIrNodeType.text,
                            props: {'text': 'CDG', 'style': 'displaySmall'},
                          ),
                          FlawlessIrNode(
                            id: 'flight_icon',
                            type: FlawlessIrNodeType.icon,
                            props: {'icon': 'flight', 'size': 22.0},
                          ),
                          FlawlessIrNode(
                            id: 'dest_code',
                            type: FlawlessIrNodeType.text,
                            props: {'text': 'FLR', 'style': 'displaySmall'},
                          ),
                        ],
                      ),
                      FlawlessIrNode(
                        id: 'pass_divider',
                        type: FlawlessIrNodeType.divider,
                      ),
                      FlawlessIrNode(
                        id: 'gate_info',
                        type: FlawlessIrNodeType.text,
                        props: {
                          'text': 'Gate C21 · Seat 15C · Boarding 09:00',
                          'style': 'bodyMedium',
                        },
                      ),
                      FlawlessIrNode(
                        id: 'pass_details',
                        type: FlawlessIrNodeType.text,
                        props: {
                          'text': 'Flight AF1234 · Terminal 2E',
                          'style': 'labelMedium',
                        },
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
          density: FlawlessDensity.compact,
          nodeOverrides: {
            'pass_details': FlawlessIrNodeOverride(visible: false),
            'pass_card': FlawlessIrNodeOverride(props: {'padding': 'sm'}),
          },
        ),
        FlawlessDeviceFormFactor.desktop: FlawlessIrDeviceOverride(
          density: FlawlessDensity.spacious,
          nodeOverrides: {
            'pass_padding': FlawlessIrNodeOverride(props: {'all': 36.0}),
          },
        ),
      },
    );
  }

  FlawlessIrDocument _ecommerceProductCard() {
    return FlawlessIrDocument(
      id: 'ecommerce_product_card',
      name: 'E-Commerce Product Showcase',
      description:
          'Frosted product detail card with pricing counter, category chip, and purchase action.',
      category: FlawlessIrCategory.ecommerce,
      designSystemId: 'glass',
      tokens: FlawlessDesignTokens.standard.copyWith(
        surface: FlawlessSurfaceTokens.frosted,
      ),
      root: const FlawlessIrNode(
        id: 'product_screen',
        type: FlawlessIrNodeType.screen,
        children: [
          FlawlessIrNode(
            id: 'product_padding',
            type: FlawlessIrNodeType.padding,
            props: {'all': 20.0},
            children: [
              FlawlessIrNode(
                id: 'product_card',
                type: FlawlessIrNodeType.card,
                props: {'variant': 'elevated', 'padding': 'lg'},
                children: [
                  FlawlessIrNode(
                    id: 'product_col',
                    type: FlawlessIrNodeType.column,
                    props: {'crossAxisAlignment': 'start'},
                    children: [
                      FlawlessIrNode(
                        id: 'product_chip',
                        type: FlawlessIrNodeType.chip,
                        props: {'label': 'Limited Drop'},
                      ),
                      FlawlessIrNode(
                        id: 'product_title',
                        type: FlawlessIrNodeType.text,
                        props: {
                          'text': 'Minimal Ceramic Watch',
                          'style': 'titleLarge',
                        },
                      ),
                      FlawlessIrNode(
                        id: 'product_price',
                        type: FlawlessIrNodeType.animatedNumber,
                        props: {'value': 249.00, 'prefix': r'$'},
                      ),
                      FlawlessIrNode(
                        id: 'buy_cta',
                        type: FlawlessIrNodeType.button,
                        props: {
                          'label': 'Add to Bag',
                          'variant': 'primary',
                          'size': 'md',
                          'radius': 'pill',
                        },
                        motion: FlawlessIrMotionBinding(
                          springPreset: 'snappy',
                          trigger: 'press',
                        ),
                      ),
                    ],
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
            'product_chip': FlawlessIrNodeOverride(visible: false),
            'product_card': FlawlessIrNodeOverride(props: {'padding': 'sm'}),
          },
        ),
        FlawlessDeviceFormFactor.tablet: FlawlessIrDeviceOverride(
          density: FlawlessDensity.comfortable,
          nodeOverrides: {
            'product_padding': FlawlessIrNodeOverride(props: {'all': 28.0}),
          },
        ),
      },
    );
  }

  FlawlessIrDocument _healthActivityGlance() {
    return const FlawlessIrDocument(
      id: 'health_activity_glance',
      name: 'Health Activity Glance',
      description:
          'Glanceable daily movement metric designed for Phone and Watch form factors.',
      category: FlawlessIrCategory.health,
      designSystemId: 'material3',
      root: FlawlessIrNode(
        id: 'health_screen',
        type: FlawlessIrNodeType.screen,
        children: [
          FlawlessIrNode(
            id: 'health_padding',
            type: FlawlessIrNodeType.padding,
            props: {'all': 16.0},
            children: [
              FlawlessIrNode(
                id: 'health_card',
                type: FlawlessIrNodeType.card,
                props: {'variant': 'elevated', 'padding': 'md'},
                children: [
                  FlawlessIrNode(
                    id: 'health_col',
                    type: FlawlessIrNodeType.column,
                    props: {'crossAxisAlignment': 'start'},
                    children: [
                      FlawlessIrNode(
                        id: 'health_label',
                        type: FlawlessIrNodeType.text,
                        props: {'text': 'DAILY STEPS', 'style': 'labelMedium'},
                      ),
                      FlawlessIrNode(
                        id: 'steps_counter',
                        type: FlawlessIrNodeType.animatedNumber,
                        props: {'value': 8420.0, 'prefix': '', 'suffix': ''},
                        motion: FlawlessIrMotionBinding(
                          springPreset: 'gentle',
                          trigger: 'mount',
                        ),
                      ),
                      FlawlessIrNode(
                        id: 'steps_progress',
                        type: FlawlessIrNodeType.progress,
                      ),
                      FlawlessIrNode(
                        id: 'start_workout_btn',
                        type: FlawlessIrNodeType.button,
                        props: {
                          'label': 'Start Session',
                          'variant': 'primary',
                          'size': 'sm',
                          'radius': 'pill',
                        },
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
          density: FlawlessDensity.compact,
          nodeOverrides: {
            'health_padding': FlawlessIrNodeOverride(props: {'all': 8.0}),
            'health_card': FlawlessIrNodeOverride(props: {'padding': 'sm'}),
          },
        ),
      },
    );
  }
}
