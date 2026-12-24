/// Canonical pure-Dart node, motion-binding, and device-override contracts
/// for Flawless IR v1.
library;

import '../tokens/layout_tokens.dart';
import '../tokens/spring_tokens.dart';

/// Product vertical categories used to organize Flawless presets and screens.
enum FlawlessIrCategory {
  /// Banking, wallets, cards, and payment flows.
  fintech,

  /// Product catalogs, carts, checkouts, and order tracking.
  ecommerce,

  /// Boarding passes, itineraries, and booking flows.
  travel,

  /// Activity rings, workout timers, and wellness metrics.
  health,

  /// Device controls, scenes, and energy dashboards.
  smartHome,

  /// Multi-pane dashboards, analytics, and team consoles.
  saas,

  /// Profiles, messaging threads, and feeds.
  social,

  /// Players, queues, and audio/video surfaces.
  media,

  /// Reusable utility screens and settings.
  utility,

  /// User-defined or uncategorized screens.
  custom,
}

/// Supported canonical node types in Flawless IR v1.
enum FlawlessIrNodeType {
  // Layout primitives
  /// Top-level screen scaffold node.
  screen,

  /// Vertical flex container.
  column,

  /// Horizontal flex container.
  row,

  /// Overlapping layered container.
  stack,

  /// Fixed-column responsive grid container.
  grid,

  /// Padding wrapper around a child node.
  padding,

  /// Centering wrapper around a child node.
  center,

  /// Empty spacing box.
  spacer,

  /// Flexible expansion wrapper inside a `column` or `row`.
  expanded,

  /// Vertical scrollable viewport wrapper.
  scrollView,

  // Flawless component facades
  /// Surface card container (`FlawlessCard`).
  card,

  /// Interactive action button (`FlawlessButton`).
  button,

  /// Bottom navigation bar (`FlawlessBottomNavBar`).
  bottomNavBar,

  /// Single-line text input field.
  textField,

  /// Binary toggle switch.
  toggleSwitch,

  /// Binary checkbox control.
  checkbox,

  /// Compact selection or filter chip.
  chip,

  /// Status badge or count pill.
  badge,

  /// Circular user or entity avatar.
  avatar,

  /// Structured row list item.
  listTile,

  /// Segmented tab bar.
  tabs,

  /// Search input bar.
  searchBar,

  /// Determinate or indeterminate progress indicator.
  progress,

  /// Modal dialog surface.
  dialog,

  /// Transient notification toast banner.
  toast,

  // Content primitives
  /// Text label node.
  text,

  /// Semantic icon node identified by icon name.
  icon,

  /// Spring-interpolated metric or currency counter (`FlawlessAnimatedNumber`).
  animatedNumber,

  /// Horizontal visual divider.
  divider,

  /// Image asset or network media placeholder.
  image,

  // Motion & theme primitives
  /// Spring-morphing surface container (`FlawlessMorphContainer`).
  morphContainer,

  /// Tactile spring-press wrapper (`FlawlessTactilePress`).
  tactilePress,

  /// Choreographed mount/reveal wrapper (`FlawlessEntrance`).
  entrance,

  /// Vertically staggered entrance container (`FlawlessStaggeredColumn`).
  staggeredColumn,

  /// Nested design-system scope override (`FlawlessTheme`).
  themeScope,
}

/// Supported named spring presets referenced by [FlawlessIrMotionBinding].
const Set<String> flawlessIrSpringPresets = {
  'stiff',
  'snappy',
  'bouncy',
  'standard',
  'gentle',
  'custom',
};

/// Supported triggers for [FlawlessIrMotionBinding].
const Set<String> flawlessIrMotionTriggers = {
  'mount',
  'press',
  'stateChange',
  'scroll',
  'morph',
};

/// Motion choreography metadata attached to an IR node.
class FlawlessIrMotionBinding {
  /// Named spring preset (`'stiff'`, `'snappy'`, `'bouncy'`, `'standard'`,
  /// `'gentle'`, or `'custom'`).
  final String springPreset;

  /// Explicit spring parameters used when [springPreset] is `'custom'`.
  final FlawlessSpringSpec? customSpring;

  /// Interaction or lifecycle trigger (`'mount'`, `'press'`, `'stateChange'`,
  /// `'scroll'`, or `'morph'`).
  final String trigger;

  /// Delay in milliseconds before the motion begins.
  final int delayMs;

  /// Whether this motion respects reduced-motion accessibility preferences.
  final bool respectReducedMotion;

  /// Creates a motion binding specification.
  const FlawlessIrMotionBinding({
    this.springPreset = 'snappy',
    this.customSpring,
    this.trigger = 'mount',
    this.delayMs = 0,
    this.respectReducedMotion = true,
  });

  /// Returns a copy with the specified fields replaced.
  FlawlessIrMotionBinding copyWith({
    String? springPreset,
    FlawlessSpringSpec? customSpring,
    bool clearCustomSpring = false,
    String? trigger,
    int? delayMs,
    bool? respectReducedMotion,
  }) {
    return FlawlessIrMotionBinding(
      springPreset: springPreset ?? this.springPreset,
      customSpring:
          clearCustomSpring ? null : (customSpring ?? this.customSpring),
      trigger: trigger ?? this.trigger,
      delayMs: delayMs ?? this.delayMs,
      respectReducedMotion: respectReducedMotion ?? this.respectReducedMotion,
    );
  }

  /// Serializes this motion binding to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'springPreset': springPreset,
        if (customSpring != null) 'customSpring': customSpring!.toJson(),
        'trigger': trigger,
        'delayMs': delayMs,
        'respectReducedMotion': respectReducedMotion,
      };

  /// Deserializes a [FlawlessIrMotionBinding] from a JSON map.
  factory FlawlessIrMotionBinding.fromJson(Map<String, dynamic> json) {
    final customJson = json['customSpring'] as Map<String, dynamic>?;
    return FlawlessIrMotionBinding(
      springPreset: json['springPreset'] as String? ?? 'snappy',
      customSpring:
          customJson != null ? FlawlessSpringSpec.fromJson(customJson) : null,
      trigger: json['trigger'] as String? ?? 'mount',
      delayMs: (json['delayMs'] as num?)?.toInt() ?? 0,
      respectReducedMotion: json['respectReducedMotion'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessIrMotionBinding &&
          springPreset == other.springPreset &&
          customSpring == other.customSpring &&
          trigger == other.trigger &&
          delayMs == other.delayMs &&
          respectReducedMotion == other.respectReducedMotion;

  @override
  int get hashCode => Object.hash(
        springPreset,
        customSpring,
        trigger,
        delayMs,
        respectReducedMotion,
      );
}

/// Canonical tree node inside a Flawless IR document.
class FlawlessIrNode {
  /// Stable unique identifier within its owning document.
  final String id;

  /// Semantic widget or layout type.
  final FlawlessIrNodeType type;

  /// Optional human-readable label for layers, inspectors, and code comments.
  final String? label;

  /// Typed or serializable node properties (JSON-compatible values).
  final Map<String, Object?> props;

  /// Optional motion binding attached to this node.
  final FlawlessIrMotionBinding? motion;

  /// Optional plain-language explanation used by visual X-Ray/learning tools.
  final String? xRayNote;

  /// Ordered child nodes.
  final List<FlawlessIrNode> children;

  /// Creates an IR node.
  const FlawlessIrNode({
    required this.id,
    required this.type,
    this.label,
    this.props = const {},
    this.motion,
    this.xRayNote,
    this.children = const [],
  });

  /// Finds a node matching [targetId] in this subtree, or `null` if absent.
  FlawlessIrNode? findById(String targetId) {
    if (id == targetId) return this;
    for (final child in children) {
      final found = child.findById(targetId);
      if (found != null) return found;
    }
    return null;
  }

  /// Returns all nodes in this subtree in pre-order depth-first sequence.
  List<FlawlessIrNode> flatten() {
    final result = <FlawlessIrNode>[this];
    for (final child in children) {
      result.addAll(child.flatten());
    }
    return result;
  }

  /// Returns a copy with the specified fields replaced.
  FlawlessIrNode copyWith({
    String? id,
    FlawlessIrNodeType? type,
    String? label,
    bool clearLabel = false,
    Map<String, Object?>? props,
    FlawlessIrMotionBinding? motion,
    bool clearMotion = false,
    String? xRayNote,
    bool clearXRayNote = false,
    List<FlawlessIrNode>? children,
  }) {
    return FlawlessIrNode(
      id: id ?? this.id,
      type: type ?? this.type,
      label: clearLabel ? null : (label ?? this.label),
      props: props ?? this.props,
      motion: clearMotion ? null : (motion ?? this.motion),
      xRayNote: clearXRayNote ? null : (xRayNote ?? this.xRayNote),
      children: children ?? this.children,
    );
  }

  /// Serializes this node recursively to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        if (label != null) 'label': label,
        if (props.isNotEmpty) 'props': _deepCopyMap(props),
        if (motion != null) 'motion': motion!.toJson(),
        if (xRayNote != null) 'xRayNote': xRayNote,
        if (children.isNotEmpty)
          'children': children.map((child) => child.toJson()).toList(),
      };

  /// Deserializes a [FlawlessIrNode] recursively from a JSON map.
  factory FlawlessIrNode.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? '';
    final type = FlawlessIrNodeType.values.firstWhere(
      (entry) => entry.name == typeName,
      orElse: () => throw FormatException(
        'Unknown FlawlessIrNodeType "$typeName".',
      ),
    );
    final rawProps = json['props'];
    final props = rawProps is Map
        ? rawProps.map(
            (key, value) => MapEntry(key.toString(), _deepCopyValue(value)),
          )
        : const <String, Object?>{};
    final motionJson = json['motion'] as Map<String, dynamic>?;
    final rawChildren = json['children'] as List<dynamic>? ?? const [];

    return FlawlessIrNode(
      id: json['id'] as String,
      type: type,
      label: json['label'] as String?,
      props: Map<String, Object?>.unmodifiable(props),
      motion: motionJson != null
          ? FlawlessIrMotionBinding.fromJson(motionJson)
          : null,
      xRayNote: json['xRayNote'] as String?,
      children: List<FlawlessIrNode>.unmodifiable(
        rawChildren.map(
          (entry) => FlawlessIrNode.fromJson(entry as Map<String, dynamic>),
        ),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessIrNode &&
          id == other.id &&
          type == other.type &&
          label == other.label &&
          irDeepEquals(props, other.props) &&
          motion == other.motion &&
          xRayNote == other.xRayNote &&
          irListEquals(children, other.children);

  @override
  int get hashCode => Object.hash(
        id,
        type,
        label,
        irDeepHash(props),
        motion,
        xRayNote,
        Object.hashAll(children),
      );
}

/// Per-node overrides applied when targeting a specific device form factor.
class FlawlessIrNodeOverride {
  /// Optional visibility override (`false` prunes the node for that device).
  final bool? visible;

  /// Partial properties merged over the base node's [FlawlessIrNode.props].
  final Map<String, Object?> props;

  /// Optional motion binding replacement for this form factor.
  final FlawlessIrMotionBinding? motion;

  /// Creates a per-node device override.
  const FlawlessIrNodeOverride({
    this.visible,
    this.props = const {},
    this.motion,
  });

  /// Serializes this node override to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        if (visible != null) 'visible': visible,
        if (props.isNotEmpty) 'props': _deepCopyMap(props),
        if (motion != null) 'motion': motion!.toJson(),
      };

  /// Deserializes a [FlawlessIrNodeOverride] from a JSON map.
  factory FlawlessIrNodeOverride.fromJson(Map<String, dynamic> json) {
    final rawProps = json['props'];
    final props = rawProps is Map
        ? rawProps.map(
            (key, value) => MapEntry(key.toString(), _deepCopyValue(value)),
          )
        : const <String, Object?>{};
    final motionJson = json['motion'] as Map<String, dynamic>?;
    return FlawlessIrNodeOverride(
      visible: json['visible'] as bool?,
      props: Map<String, Object?>.unmodifiable(props),
      motion: motionJson != null
          ? FlawlessIrMotionBinding.fromJson(motionJson)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessIrNodeOverride &&
          visible == other.visible &&
          irDeepEquals(props, other.props) &&
          motion == other.motion;

  @override
  int get hashCode => Object.hash(visible, irDeepHash(props), motion);
}

/// Device-specific override bundle targeting a [FlawlessDeviceFormFactor].
class FlawlessIrDeviceOverride {
  /// Optional density override applied when resolving for this device.
  final FlawlessDensity? density;

  /// Node overrides keyed by [FlawlessIrNode.id].
  final Map<String, FlawlessIrNodeOverride> nodeOverrides;

  /// Creates a device-level override bundle.
  const FlawlessIrDeviceOverride({
    this.density,
    this.nodeOverrides = const {},
  });

  /// Serializes this device override to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        if (density != null) 'density': density!.name,
        if (nodeOverrides.isNotEmpty)
          'nodeOverrides': nodeOverrides.map(
            (nodeId, override) => MapEntry(nodeId, override.toJson()),
          ),
      };

  /// Deserializes a [FlawlessIrDeviceOverride] from a JSON map.
  factory FlawlessIrDeviceOverride.fromJson(Map<String, dynamic> json) {
    final densityName = json['density'] as String?;
    final density = densityName == null
        ? null
        : FlawlessDensity.values.firstWhere(
            (entry) => entry.name == densityName,
            orElse: () => FlawlessDensity.comfortable,
          );
    final rawOverrides = json['nodeOverrides'];
    final parsed = <String, FlawlessIrNodeOverride>{};
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        parsed[entry.key.toString()] = FlawlessIrNodeOverride.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    return FlawlessIrDeviceOverride(
      density: density,
      nodeOverrides: Map<String, FlawlessIrNodeOverride>.unmodifiable(parsed),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessIrDeviceOverride &&
          density == other.density &&
          irDeepEquals(nodeOverrides, other.nodeOverrides);

  @override
  int get hashCode => Object.hash(density, irDeepHash(nodeOverrides));
}

Map<String, Object?> _deepCopyMap(Map<Object?, Object?> input) {
  return input.map(
    (key, value) => MapEntry(key.toString(), _deepCopyValue(value)),
  );
}

Object? _deepCopyValue(Object? value) {
  if (value is Map) {
    return _deepCopyMap(value);
  }
  if (value is List) {
    return value.map(_deepCopyValue).toList();
  }
  return value;
}

/// Deep equality helper for JSON-compatible IR maps and lists.
bool irDeepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is List && b is List) {
    return irListEquals(a, b);
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key)) return false;
      if (!irDeepEquals(entry.value, b[entry.key])) return false;
    }
    return true;
  }
  return a == b;
}

/// Shallow/deep equality helper for ordered lists.
bool irListEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!irDeepEquals(a[i], b[i])) return false;
  }
  return true;
}

/// Order-independent deep hash helper for JSON-compatible IR values.
int irDeepHash(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return Object.hashAll(
      keys.map((k) => Object.hash(k, irDeepHash(value[k]))),
    );
  }
  if (value is List) {
    return Object.hashAll(value.map(irDeepHash));
  }
  return value.hashCode;
}
