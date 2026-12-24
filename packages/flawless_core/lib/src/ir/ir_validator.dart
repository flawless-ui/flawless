/// Schema, accessibility, token-hygiene, and GPU-budget validator for
/// Flawless IR v1 documents.
library;

import '../component_enums.dart';
import '../tokens/surface_tokens.dart';
import 'ir_document.dart';
import 'ir_node.dart';

/// Diagnostic severity emitted by [FlawlessIrValidator].
enum FlawlessIrSeverity {
  /// Structural or contract violation that blocks safe code generation.
  error,

  /// Quality, accessibility, token, or GPU-performance warning.
  warning,

  /// Informational note for visual tooling or education.
  info,
}

/// A single diagnostic finding produced when validating a
/// [FlawlessIrDocument].
class FlawlessIrDiagnostic {
  /// Stable machine-readable diagnostic code (for example
  /// `'GPU001_NESTED_BLUR_STACK'`).
  final String code;

  /// Severity classification.
  final FlawlessIrSeverity severity;

  /// Human-readable description of the finding.
  final String message;

  /// Optional identifier of the offending node.
  final String? nodeId;

  /// Optional structural path within the IR document.
  final String? path;

  /// Creates a diagnostic entry.
  const FlawlessIrDiagnostic({
    required this.code,
    required this.severity,
    required this.message,
    this.nodeId,
    this.path,
  });

  /// Serializes this diagnostic to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'code': code,
        'severity': severity.name,
        'message': message,
        if (nodeId != null) 'nodeId': nodeId,
        if (path != null) 'path': path,
      };

  @override
  String toString() =>
      '[$code] (${severity.name})${nodeId != null ? ' @$nodeId' : ''}: $message';
}

/// Aggregated validation output returned by [FlawlessIrValidator.validate].
class FlawlessIrValidationResult {
  /// All diagnostics discovered during validation.
  final List<FlawlessIrDiagnostic> diagnostics;

  /// Creates a validation result.
  const FlawlessIrValidationResult(this.diagnostics);

  /// Whether validation completed with zero [FlawlessIrSeverity.error] entries.
  bool get isValid => errors.isEmpty;

  /// All error-level diagnostics.
  List<FlawlessIrDiagnostic> get errors => diagnostics
      .where((entry) => entry.severity == FlawlessIrSeverity.error)
      .toList();

  /// All warning-level diagnostics.
  List<FlawlessIrDiagnostic> get warnings => diagnostics
      .where((entry) => entry.severity == FlawlessIrSeverity.warning)
      .toList();

  /// All informational diagnostics.
  List<FlawlessIrDiagnostic> get infos => diagnostics
      .where((entry) => entry.severity == FlawlessIrSeverity.info)
      .toList();

  /// Serializes this validation result to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'isValid': isValid,
        'errorCount': errors.length,
        'warningCount': warnings.length,
        'diagnostics': diagnostics.map((entry) => entry.toJson()).toList(),
      };
}

/// Validates [FlawlessIrDocument] structure, typed props, token discipline,
/// accessibility rules, and 120fps GPU safety budgets.
class FlawlessIrValidator {
  /// Maximum recommended backdrop blur sigma before warning.
  static const double maxRecommendedBlurSigma = 32.0;

  /// Maximum nested blurred-surface depth before warning.
  static const int maxNestedBlurDepth = 2;

  static final RegExp _hexColorPattern = RegExp(
    r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$',
  );

  static final Set<String> _buttonVariants =
      FlawlessButtonVariant.values.map((e) => e.name).toSet();
  static final Set<String> _buttonSizes =
      FlawlessButtonSize.values.map((e) => e.name).toSet();
  static final Set<String> _buttonRadii =
      FlawlessButtonRadius.values.map((e) => e.name).toSet();
  static final Set<String> _cardVariants =
      FlawlessCardVariant.values.map((e) => e.name).toSet();
  static final Set<String> _cardPaddings =
      FlawlessCardPadding.values.map((e) => e.name).toSet();

  /// Creates a stateless Flawless IR validator.
  const FlawlessIrValidator();

  /// Validates [document] and returns all discovered diagnostics.
  FlawlessIrValidationResult validate(FlawlessIrDocument document) {
    final diagnostics = <FlawlessIrDiagnostic>[];

    if (!document.schemaVersion.startsWith('1.')) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'IR001_INVALID_SCHEMA',
          severity: FlawlessIrSeverity.error,
          message:
              'Unsupported schemaVersion "${document.schemaVersion}". Expected major version 1.x.',
          path: 'schemaVersion',
        ),
      );
    }

    if (document.id.trim().isEmpty) {
      diagnostics.add(
        const FlawlessIrDiagnostic(
          code: 'IR001_INVALID_SCHEMA',
          severity: FlawlessIrSeverity.error,
          message: 'Document id must not be empty.',
          path: 'id',
        ),
      );
    }

    if (document.name.trim().isEmpty) {
      diagnostics.add(
        const FlawlessIrDiagnostic(
          code: 'IR001_INVALID_SCHEMA',
          severity: FlawlessIrSeverity.error,
          message: 'Document name must not be empty.',
          path: 'name',
        ),
      );
    }

    if (document.designSystemId.trim().isEmpty) {
      diagnostics.add(
        const FlawlessIrDiagnostic(
          code: 'IR001_INVALID_SCHEMA',
          severity: FlawlessIrSeverity.error,
          message: 'Document designSystemId must not be empty.',
          path: 'designSystemId',
        ),
      );
    }

    if (document.tokens.surface.blurSigma > maxRecommendedBlurSigma) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'GPU002_EXCESSIVE_BLUR_SIGMA',
          severity: FlawlessIrSeverity.warning,
          message:
              'Surface blurSigma (${document.tokens.surface.blurSigma}) exceeds the recommended 120fps budget ($maxRecommendedBlurSigma).',
          path: 'tokens.surface.blurSigma',
        ),
      );
    }

    final nodesById = <String, FlawlessIrNode>{};
    final surfaceIsBlurred = _isBlurredTreatment(
      document.tokens.surface.treatment,
    );

    _validateNode(
      node: document.root,
      path: 'root',
      nodesById: nodesById,
      blurDepth: 0,
      surfaceIsBlurred: surfaceIsBlurred,
      diagnostics: diagnostics,
    );

    // Validate device overrides reference known nodes and valid props/motion.
    for (final entry in document.deviceOverrides.entries) {
      final formFactor = entry.key;
      final override = entry.value;
      for (final nodeEntry in override.nodeOverrides.entries) {
        final targetId = nodeEntry.key;
        final overridePath =
            'deviceOverrides.${formFactor.name}.nodeOverrides.$targetId';
        final targetNode = nodesById[targetId];
        if (targetNode == null) {
          diagnostics.add(
            FlawlessIrDiagnostic(
              code: 'IR006_UNKNOWN_OVERRIDE_NODE',
              severity: FlawlessIrSeverity.error,
              message:
                  'Override for "${formFactor.name}" targets unknown node id "$targetId".',
              nodeId: targetId,
              path: overridePath,
            ),
          );
        } else if (nodeEntry.value.props.isNotEmpty) {
          _validateProps(
            targetNode.copyWith(
              props: {...targetNode.props, ...nodeEntry.value.props},
            ),
            overridePath,
            diagnostics,
          );
        }
        final motion = nodeEntry.value.motion;
        if (motion != null) {
          _validateMotion(
            motion,
            nodeId: targetId,
            path: '$overridePath.motion',
            diagnostics: diagnostics,
          );
        }
        _checkHardcodedColors(
          nodeEntry.value.props,
          nodeId: targetId,
          path: '$overridePath.props',
          diagnostics: diagnostics,
        );
      }
    }

    return FlawlessIrValidationResult(
      List<FlawlessIrDiagnostic>.unmodifiable(diagnostics),
    );
  }

  void _validateNode({
    required FlawlessIrNode node,
    required String path,
    required Map<String, FlawlessIrNode> nodesById,
    required int blurDepth,
    required bool surfaceIsBlurred,
    required List<FlawlessIrDiagnostic> diagnostics,
  }) {
    if (node.id.trim().isEmpty) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'IR002_EMPTY_NODE_ID',
          severity: FlawlessIrSeverity.error,
          message:
              'Node of type "${node.type.name}" must define a non-empty id.',
          path: path,
        ),
      );
    } else if (nodesById.containsKey(node.id)) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'IR003_DUPLICATE_NODE_ID',
          severity: FlawlessIrSeverity.error,
          message: 'Duplicate node id "${node.id}" found in document tree.',
          nodeId: node.id,
          path: path,
        ),
      );
    } else {
      nodesById[node.id] = node;
    }

    _validateProps(node, path, diagnostics);
    _checkHardcodedColors(
      node.props,
      nodeId: node.id,
      path: '$path.props',
      diagnostics: diagnostics,
    );

    if (node.motion != null) {
      _validateMotion(
        node.motion!,
        nodeId: node.id,
        path: '$path.motion',
        diagnostics: diagnostics,
      );
    }

    final scopedBlurred = _resolveScopedBlurState(node, surfaceIsBlurred);
    final createsBlurLayer = _nodeCreatesBlurLayer(node, scopedBlurred);
    final nextBlurDepth = createsBlurLayer ? blurDepth + 1 : blurDepth;
    if (createsBlurLayer && nextBlurDepth > maxNestedBlurDepth) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'GPU001_NESTED_BLUR_STACK',
          severity: FlawlessIrSeverity.warning,
          message:
              'Nested blurred surface depth ($nextBlurDepth) may impact 120fps frame pacing. Keep stacked BackdropFilter layers at $maxNestedBlurDepth or fewer.',
          nodeId: node.id,
          path: path,
        ),
      );
    }

    for (var i = 0; i < node.children.length; i++) {
      _validateNode(
        node: node.children[i],
        path: '$path.children[$i]',
        nodesById: nodesById,
        blurDepth: nextBlurDepth,
        surfaceIsBlurred: scopedBlurred,
        diagnostics: diagnostics,
      );
    }
  }

  bool _resolveScopedBlurState(FlawlessIrNode node, bool ambientBlurred) {
    if (node.type != FlawlessIrNodeType.themeScope) return ambientBlurred;
    final scopedId = node.props['designSystemId'];
    if (scopedId == 'glass') return true;
    if (scopedId == 'material3') return false;
    return ambientBlurred;
  }

  void _validateProps(
    FlawlessIrNode node,
    String path,
    List<FlawlessIrDiagnostic> diagnostics,
  ) {
    if (node.type == FlawlessIrNodeType.button) {
      _checkEnumProp(
        node: node,
        key: 'variant',
        allowed: _buttonVariants,
        path: path,
        diagnostics: diagnostics,
      );
      _checkEnumProp(
        node: node,
        key: 'size',
        allowed: _buttonSizes,
        path: path,
        diagnostics: diagnostics,
      );
      _checkEnumProp(
        node: node,
        key: 'radius',
        allowed: _buttonRadii,
        path: path,
        diagnostics: diagnostics,
      );

      final label = (node.props['label'] as String? ?? '').trim();
      final semanticLabel =
          (node.props['semanticLabel'] as String? ?? '').trim();
      if (label.isEmpty && semanticLabel.isEmpty) {
        diagnostics.add(
          FlawlessIrDiagnostic(
            code: 'A11Y002_MISSING_BUTTON_LABEL',
            severity: FlawlessIrSeverity.warning,
            message:
                'Icon-only button "${node.id}" has no label or semanticLabel for screen readers.',
            nodeId: node.id,
            path: '$path.props.semanticLabel',
          ),
        );
      }
    }

    if (node.type == FlawlessIrNodeType.card) {
      _checkEnumProp(
        node: node,
        key: 'variant',
        allowed: _cardVariants,
        path: path,
        diagnostics: diagnostics,
      );
      _checkEnumProp(
        node: node,
        key: 'padding',
        allowed: _cardPaddings,
        path: path,
        diagnostics: diagnostics,
      );
    }
  }

  void _checkEnumProp({
    required FlawlessIrNode node,
    required String key,
    required Set<String> allowed,
    required String path,
    required List<FlawlessIrDiagnostic> diagnostics,
  }) {
    final value = node.props[key];
    if (value == null) return;
    if (value is! String || !allowed.contains(value)) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'IR004_INVALID_PROP',
          severity: FlawlessIrSeverity.error,
          message:
              'Invalid "$key" value "$value" on ${node.type.name} "${node.id}". Expected one of: ${allowed.join(', ')}.',
          nodeId: node.id,
          path: '$path.props.$key',
        ),
      );
    }
  }

  void _validateMotion(
    FlawlessIrMotionBinding motion, {
    required String nodeId,
    required String path,
    required List<FlawlessIrDiagnostic> diagnostics,
  }) {
    if (!flawlessIrSpringPresets.contains(motion.springPreset)) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'IR004_INVALID_PROP',
          severity: FlawlessIrSeverity.error,
          message:
              'Invalid springPreset "${motion.springPreset}". Expected one of: ${flawlessIrSpringPresets.join(', ')}.',
          nodeId: nodeId,
          path: '$path.springPreset',
        ),
      );
    }

    if (!flawlessIrMotionTriggers.contains(motion.trigger)) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'IR004_INVALID_PROP',
          severity: FlawlessIrSeverity.error,
          message:
              'Invalid motion trigger "${motion.trigger}". Expected one of: ${flawlessIrMotionTriggers.join(', ')}.',
          nodeId: nodeId,
          path: '$path.trigger',
        ),
      );
    }

    if (motion.springPreset == 'custom') {
      final spec = motion.customSpring;
      if (spec == null ||
          spec.mass <= 0 ||
          spec.stiffness <= 0 ||
          spec.damping <= 0) {
        diagnostics.add(
          FlawlessIrDiagnostic(
            code: 'IR004_INVALID_PROP',
            severity: FlawlessIrSeverity.error,
            message:
                'Custom springPreset requires customSpring with positive mass, stiffness, and damping.',
            nodeId: nodeId,
            path: '$path.customSpring',
          ),
        );
      }
    }

    if (!motion.respectReducedMotion) {
      diagnostics.add(
        FlawlessIrDiagnostic(
          code: 'A11Y001_REDUCED_MOTION_DISABLED',
          severity: FlawlessIrSeverity.warning,
          message:
              'Motion binding on "$nodeId" disables reduced-motion respect.',
          nodeId: nodeId,
          path: '$path.respectReducedMotion',
        ),
      );
    }
  }

  void _checkHardcodedColors(
    Map<String, Object?> props, {
    required String nodeId,
    required String path,
    required List<FlawlessIrDiagnostic> diagnostics,
  }) {
    for (final entry in props.entries) {
      final value = entry.value;
      if (value is String && _hexColorPattern.hasMatch(value.trim())) {
        diagnostics.add(
          FlawlessIrDiagnostic(
            code: 'IR005_HARDCODED_COLOR',
            severity: FlawlessIrSeverity.warning,
            message:
                'Prop "${entry.key}" on "$nodeId" uses raw hex color "$value". Prefer design-system tokens.',
            nodeId: nodeId,
            path: '$path.${entry.key}',
          ),
        );
      }
    }
  }

  bool _isBlurredTreatment(FlawlessSurfaceTreatment treatment) {
    return treatment == FlawlessSurfaceTreatment.frosted ||
        treatment == FlawlessSurfaceTreatment.liquid ||
        treatment == FlawlessSurfaceTreatment.translucent;
  }

  bool _nodeCreatesBlurLayer(FlawlessIrNode node, bool surfaceIsBlurred) {
    final explicitTreatment = node.props['surfaceTreatment'];
    if (explicitTreatment is String) {
      return explicitTreatment == 'frosted' ||
          explicitTreatment == 'liquid' ||
          explicitTreatment == 'translucent';
    }
    if (node.type == FlawlessIrNodeType.card && surfaceIsBlurred) {
      return true;
    }
    if (node.type == FlawlessIrNodeType.morphContainer &&
        node.props['blurred'] == true) {
      return true;
    }
    return false;
  }
}
