/// Canonical Flawless IR v1 document contract and multi-device resolver.
library;

import 'dart:convert';

import '../tokens/design_tokens.dart';
import '../tokens/layout_tokens.dart';
import 'ir_node.dart';

/// Canonical, pure-Dart intermediate representation for a Flawless screen or
/// component blueprint.
///
/// Shared across the Flawless runtime, visual Studio canvas, AI pipelines,
/// CLI propagation, and MCP tooling.
class FlawlessIrDocument {
  /// Current canonical schema version emitted by `flawless_core`.
  static const String currentSchemaVersion = '1.0.0';

  /// Semantic schema version string (must share major version `1`).
  final String schemaVersion;

  /// Stable document identifier (for example `'wallet_balance_screen'`).
  final String id;

  /// Human-readable display name.
  final String name;

  /// Optional description summarizing intent or vertical usage.
  final String? description;

  /// Product vertical category.
  final FlawlessIrCategory category;

  /// Target design-system identifier (for example `'glass'`, `'material3'`,
  /// or a custom registered design system id).
  final String designSystemId;

  /// Complete W3C DTCG-aligned typed design token bundle.
  final FlawlessDesignTokens tokens;

  /// Root node of the UI and motion tree.
  final FlawlessIrNode root;

  /// Optional per-device layout, visibility, prop, and motion overrides.
  final Map<FlawlessDeviceFormFactor, FlawlessIrDeviceOverride> deviceOverrides;

  /// Optional extensible metadata map.
  final Map<String, Object?> metadata;

  /// Creates a canonical Flawless IR document.
  const FlawlessIrDocument({
    this.schemaVersion = currentSchemaVersion,
    required this.id,
    required this.name,
    this.description,
    this.category = FlawlessIrCategory.custom,
    required this.designSystemId,
    this.tokens = FlawlessDesignTokens.standard,
    required this.root,
    this.deviceOverrides = const {},
    this.metadata = const {},
  });

  /// Returns a resolved copy of this document with [formFactor] overrides
  /// applied deterministically and [deviceOverrides] cleared.
  FlawlessIrDocument resolveForFormFactor(FlawlessDeviceFormFactor formFactor) {
    final override = deviceOverrides[formFactor];
    if (override == null) {
      return copyWith(deviceOverrides: const {});
    }

    final resolvedTokens = override.density == null
        ? tokens
        : tokens.copyWith(density: override.density);
    final resolvedRoot = _applyOverrides(root, override.nodeOverrides) ??
        root.copyWith(children: const []);

    return copyWith(
      tokens: resolvedTokens,
      root: resolvedRoot,
      deviceOverrides: const {},
    );
  }

  /// Returns a copy with the specified fields replaced.
  FlawlessIrDocument copyWith({
    String? schemaVersion,
    String? id,
    String? name,
    String? description,
    bool clearDescription = false,
    FlawlessIrCategory? category,
    String? designSystemId,
    FlawlessDesignTokens? tokens,
    FlawlessIrNode? root,
    Map<FlawlessDeviceFormFactor, FlawlessIrDeviceOverride>? deviceOverrides,
    Map<String, Object?>? metadata,
  }) {
    return FlawlessIrDocument(
      schemaVersion: schemaVersion ?? this.schemaVersion,
      id: id ?? this.id,
      name: name ?? this.name,
      description: clearDescription ? null : (description ?? this.description),
      category: category ?? this.category,
      designSystemId: designSystemId ?? this.designSystemId,
      tokens: tokens ?? this.tokens,
      root: root ?? this.root,
      deviceOverrides: deviceOverrides ?? this.deviceOverrides,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Serializes this document to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'id': id,
        'name': name,
        if (description != null) 'description': description,
        'category': category.name,
        'designSystemId': designSystemId,
        'tokens': tokens.toJson(),
        'root': root.toJson(),
        if (deviceOverrides.isNotEmpty)
          'deviceOverrides': deviceOverrides.map(
            (formFactor, override) =>
                MapEntry(formFactor.name, override.toJson()),
          ),
        if (metadata.isNotEmpty) 'metadata': _deepCopyMetaMap(metadata),
      };

  /// Encodes this document as a deterministic JSON string.
  String toJsonString({bool pretty = true}) {
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(toJson());
    }
    return jsonEncode(toJson());
  }

  /// Deserializes a [FlawlessIrDocument] from a JSON map.
  factory FlawlessIrDocument.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'custom';
    final category = FlawlessIrCategory.values.firstWhere(
      (entry) => entry.name == categoryName,
      orElse: () => FlawlessIrCategory.custom,
    );

    final rawOverrides = json['deviceOverrides'];
    final parsedOverrides =
        <FlawlessDeviceFormFactor, FlawlessIrDeviceOverride>{};
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        final keyName = entry.key.toString();
        final formFactor = FlawlessDeviceFormFactor.values.firstWhere(
          (factor) => factor.name == keyName,
          orElse: () => throw FormatException(
            'Unknown FlawlessDeviceFormFactor "$keyName".',
          ),
        );
        parsedOverrides[formFactor] = FlawlessIrDeviceOverride.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    final rawMetadata = json['metadata'];
    final metadata = rawMetadata is Map
        ? _deepCopyMetaMap(rawMetadata)
        : const <String, Object?>{};

    final tokensJson = json['tokens'] as Map<String, dynamic>?;
    return FlawlessIrDocument(
      schemaVersion: json['schemaVersion'] as String? ?? currentSchemaVersion,
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      category: category,
      designSystemId: json['designSystemId'] as String,
      tokens: tokensJson != null
          ? FlawlessDesignTokens.fromJson(tokensJson)
          : FlawlessDesignTokens.standard,
      root: FlawlessIrNode.fromJson(json['root'] as Map<String, dynamic>),
      deviceOverrides:
          Map<FlawlessDeviceFormFactor, FlawlessIrDeviceOverride>.unmodifiable(
        parsedOverrides,
      ),
      metadata: Map<String, Object?>.unmodifiable(metadata),
    );
  }

  /// Decodes a [FlawlessIrDocument] from a JSON string.
  factory FlawlessIrDocument.fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object for Flawless IR.');
    }
    return FlawlessIrDocument.fromJson(decoded);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessIrDocument &&
          schemaVersion == other.schemaVersion &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          category == other.category &&
          designSystemId == other.designSystemId &&
          tokens == other.tokens &&
          root == other.root &&
          irDeepEquals(deviceOverrides, other.deviceOverrides) &&
          irDeepEquals(metadata, other.metadata);

  @override
  int get hashCode => Object.hash(
        schemaVersion,
        id,
        name,
        description,
        category,
        designSystemId,
        tokens,
        root,
        irDeepHash(deviceOverrides),
        irDeepHash(metadata),
      );
}

FlawlessIrNode? _applyOverrides(
  FlawlessIrNode node,
  Map<String, FlawlessIrNodeOverride> overrides,
) {
  final nodeOverride = overrides[node.id];
  if (nodeOverride?.visible == false) {
    return null;
  }

  final mergedProps = nodeOverride == null || nodeOverride.props.isEmpty
      ? node.props
      : Map<String, Object?>.unmodifiable({
          ...node.props,
          ...nodeOverride.props,
        });

  final resolvedChildren = <FlawlessIrNode>[];
  for (final child in node.children) {
    final resolvedChild = _applyOverrides(child, overrides);
    if (resolvedChild != null) {
      resolvedChildren.add(resolvedChild);
    }
  }

  return node.copyWith(
    props: mergedProps,
    motion: nodeOverride?.motion ?? node.motion,
    children: List<FlawlessIrNode>.unmodifiable(resolvedChildren),
  );
}

Map<String, Object?> _deepCopyMetaMap(Map<Object?, Object?> input) {
  return input.map(
    (key, value) => MapEntry(key.toString(), _deepCopyMetaValue(value)),
  );
}

Object? _deepCopyMetaValue(Object? value) {
  if (value is Map) {
    return _deepCopyMetaMap(value);
  }
  if (value is List) {
    return value.map(_deepCopyMetaValue).toList();
  }
  return value;
}
