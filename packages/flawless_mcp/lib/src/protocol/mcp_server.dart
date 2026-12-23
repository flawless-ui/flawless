/// Pure-Dart JSON-RPC 2.0 Model Context Protocol (MCP) server for Flawless.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flawless_core/flawless_core.dart';

import '../catalog/mcp_catalog.dart';

/// Universal, vendor-neutral MCP server exposing Flawless IR v1, typed W3C
/// DTCG tokens, spring motion presets, validation diagnostics, and
/// deterministic Flutter code generation over JSON-RPC 2.0.
class FlawlessMcpServer {
  /// MCP protocol revision implemented by this server.
  static const String protocolVersion = '2024-11-05';

  /// All MCP protocol revisions supported during `initialize` negotiation.
  static const Set<String> supportedProtocolVersions = {
    '2024-11-05',
    '2025-03-26',
  };

  /// Canonical MCP server identifier.
  static const String serverName = 'flawless_mcp';

  /// Current server package version.
  static const String serverVersion = '0.1.0-alpha.7';

  /// Catalog backing tool and resource queries.
  final FlawlessMcpCatalog catalog;

  /// Validator used by `validate_ir`, `render_to_dart`, and
  /// `apply_theme_tokens`.
  final FlawlessIrValidator validator;

  /// Deterministic Dart generator used by `render_to_dart`.
  final FlawlessIrDartGenerator generator;

  /// Creates a Flawless MCP server instance.
  const FlawlessMcpServer({
    this.catalog = const FlawlessMcpCatalog(),
    this.validator = const FlawlessIrValidator(),
    this.generator = const FlawlessIrDartGenerator(),
  });

  /// Handles a single decoded JSON-RPC 2.0 message.
  ///
  /// Returns `null` for notifications (messages without an `id`).
  Future<Map<String, Object?>?> handleMessage(
    Map<String, Object?> request,
  ) async {
    final hasId = request.containsKey('id');
    final id = request['id'];
    final method = request['method'];

    if (request['jsonrpc'] != '2.0' || method is! String) {
      return _errorResponse(id, -32600, 'Invalid JSON-RPC 2.0 request.');
    }

    if (method == 'notifications/initialized' || !hasId) {
      return null;
    }

    final rawParams = request['params'];
    final params = rawParams is Map
        ? rawParams.map((k, v) => MapEntry(k.toString(), v))
        : const <String, Object?>{};

    try {
      final result = switch (method) {
        'initialize' => _handleInitialize(params),
        'ping' => const <String, Object?>{},
        'tools/list' => _handleToolsList(),
        'tools/call' => _handleToolsCall(params),
        'resources/list' => _handleResourcesList(),
        'resources/read' => _handleResourcesRead(params),
        _ => throw _McpRpcException(-32601, 'Method not found: $method'),
      };
      return {
        'jsonrpc': '2.0',
        'id': id,
        'result': result,
      };
    } on _McpRpcException catch (error) {
      return _errorResponse(id, error.code, error.message);
    } on FormatException catch (error) {
      return _errorResponse(id, -32602, error.message);
    } catch (error) {
      return _errorResponse(id, -32603, 'Internal error: $error');
    }
  }

  /// Serves newline-delimited JSON-RPC 2.0 frames over stdio until EOF.
  ///
  /// Defaults to [stdin] and [stdout] when streams are omitted.
  Future<void> serveStdio({
    Stream<List<int>>? input,
    StringSink? output,
  }) async {
    final source = input ?? stdin;
    final sink = output ?? stdout;

    final lines =
        source.transform(utf8.decoder).transform(const LineSplitter());
    await for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      Map<String, Object?>? response;
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is! Map<String, dynamic>) {
          response = _errorResponse(
            null,
            -32600,
            'Expected a JSON-RPC request object.',
          );
        } else {
          response = await handleMessage(decoded);
        }
      } on FormatException catch (error) {
        response =
            _errorResponse(null, -32700, 'Parse error: ${error.message}');
      }

      if (response != null) {
        sink.writeln(jsonEncode(response));
        if (identical(sink, stdout)) {
          await stdout.flush();
        }
      }
    }
  }

  Map<String, Object?> _handleInitialize(Map<String, Object?> params) {
    final requested = params['protocolVersion'];
    final negotiated =
        requested is String && supportedProtocolVersions.contains(requested)
            ? requested
            : protocolVersion;
    return {
      'protocolVersion': negotiated,
      'capabilities': {
        'tools': const <String, Object?>{},
        'resources': const <String, Object?>{},
      },
      'serverInfo': {
        'name': serverName,
        'version': serverVersion,
      },
    };
  }

  Map<String, Object?> _handleToolsList() => {
        'tools': [
          {
            'name': 'list_components',
            'description':
                'List Flawless UI, motion, and theme-scope components.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'group': {
                  'type': 'string',
                  'enum': ['ui', 'motion', 'theme'],
                },
              },
            },
          },
          {
            'name': 'get_component_schema',
            'description':
                'Return the prop schema and package metadata for one component.',
            'inputSchema': {
              'type': 'object',
              'required': ['name'],
              'properties': {
                'name': {'type': 'string'},
              },
            },
          },
          {
            'name': 'list_presets_by_category',
            'description':
                'List multi-device Flawless IR starter presets, optionally filtered by category.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'category': {
                  'type': 'string',
                  'enum': FlawlessIrCategory.values.map((e) => e.name).toList(),
                },
              },
            },
          },
          {
            'name': 'get_design_system',
            'description':
                'Return W3C DTCG-aligned tokens for a built-in design system.',
            'inputSchema': {
              'type': 'object',
              'required': ['id'],
              'properties': {
                'id': {'type': 'string'},
              },
            },
          },
          {
            'name': 'list_motion_presets',
            'description':
                'List calibrated Newtonian spring presets with damping ratios.',
            'inputSchema': {
              'type': 'object',
              'properties': const <String, Object?>{},
            },
          },
          {
            'name': 'validate_ir',
            'description':
                'Validate a Flawless IR v1 document for schema, token, GPU blur, and accessibility rules.',
            'inputSchema': {
              'type': 'object',
              'required': ['document'],
              'properties': {
                'document': {'type': 'object'},
              },
            },
          },
          {
            'name': 'render_to_dart',
            'description':
                'Generate deterministic Flutter Dart code from a Flawless IR document or starter presetId.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'document': {'type': 'object'},
                'presetId': {'type': 'string'},
                'className': {'type': 'string'},
                'targetFormFactor': {
                  'type': 'string',
                  'enum': FlawlessDeviceFormFactor.values
                      .map((e) => e.name)
                      .toList(),
                },
                'includeComments': {'type': 'boolean'},
              },
            },
          },
          {
            'name': 'apply_theme_tokens',
            'description':
                'Apply design-system and partial W3C DTCG token overrides to an IR document and re-validate.',
            'inputSchema': {
              'type': 'object',
              'required': ['document'],
              'properties': {
                'document': {'type': 'object'},
                'designSystemId': {'type': 'string'},
                'blurSigma': {'type': 'number'},
                'fillTopOpacity': {'type': 'number'},
                'fillBottomOpacity': {'type': 'number'},
                'innerGlowOpacity': {'type': 'number'},
                'radiusMd': {'type': 'number'},
                'radiusLg': {'type': 'number'},
                'density': {
                  'type': 'string',
                  'enum': FlawlessDensity.values.map((e) => e.name).toList(),
                },
                'surfaceTreatment': {
                  'type': 'string',
                  'enum': FlawlessSurfaceTreatment.values
                      .map((e) => e.name)
                      .toList(),
                },
              },
            },
          },
        ],
      };

  Map<String, Object?> _handleToolsCall(Map<String, Object?> params) {
    final name = params['name'];
    if (name is! String) {
      throw const _McpRpcException(-32602, 'Tool call requires string "name".');
    }
    final rawArgs = params['arguments'];
    final args = rawArgs is Map
        ? rawArgs.map((k, v) => MapEntry(k.toString(), v))
        : const <String, Object?>{};

    try {
      final payload = switch (name) {
        'list_components' => _toolListComponents(args),
        'get_component_schema' => _toolGetComponentSchema(args),
        'list_presets_by_category' => _toolListPresets(args),
        'get_design_system' => _toolGetDesignSystem(args),
        'list_motion_presets' => {
            'presets': catalog.motionPresets.map((p) => p.toJson()).toList(),
          },
        'validate_ir' => _toolValidateIr(args),
        'render_to_dart' => _toolRenderToDart(args),
        'apply_theme_tokens' => _toolApplyThemeTokens(args),
        _ => throw _McpRpcException(-32602, 'Unknown tool: $name'),
      };

      return {
        'content': [
          {
            'type': 'text',
            'text': const JsonEncoder.withIndent('  ').convert(payload),
          },
        ],
        'structuredContent': payload,
        'isError': false,
      };
    } on _McpToolException catch (error) {
      return {
        'content': [
          {
            'type': 'text',
            'text': error.message,
          },
        ],
        'structuredContent': {'error': error.message},
        'isError': true,
      };
    }
  }

  Map<String, Object?> _toolListComponents(Map<String, Object?> args) {
    final group = args['group'] as String?;
    final entries = catalog.components.where((entry) {
      if (group == null || group.isEmpty) return true;
      return entry.group == group;
    }).toList();
    return {
      'count': entries.length,
      'components': entries.map((e) => e.toJson()).toList(),
    };
  }

  Map<String, Object?> _toolGetComponentSchema(Map<String, Object?> args) {
    final name = args['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const _McpRpcException(-32602, 'Argument "name" is required.');
    }
    final entry = catalog.findComponent(name);
    if (entry == null) {
      throw _McpToolException('Unknown component: $name');
    }
    return entry.toJson();
  }

  Map<String, Object?> _toolListPresets(Map<String, Object?> args) {
    final category = args['category'] as String?;
    final entries = catalog.presets.where((preset) {
      if (category == null || category.isEmpty) return true;
      return preset.category.name == category;
    }).toList();
    return {
      'count': entries.length,
      'presets': entries
          .map(
            (preset) => {
              'id': preset.id,
              'name': preset.name,
              'description': preset.description,
              'category': preset.category.name,
              'designSystemId': preset.designSystemId,
              'formFactors':
                  preset.deviceOverrides.keys.map((e) => e.name).toList(),
              'document': preset.toJson(),
            },
          )
          .toList(),
    };
  }

  Map<String, Object?> _toolGetDesignSystem(Map<String, Object?> args) {
    final id = args['id'];
    if (id is! String || id.trim().isEmpty) {
      throw const _McpRpcException(-32602, 'Argument "id" is required.');
    }
    final entry = catalog.findDesignSystem(id);
    if (entry == null) {
      throw _McpToolException('Unknown design system: $id');
    }
    return entry.toJson();
  }

  Map<String, Object?> _toolValidateIr(Map<String, Object?> args) {
    final document = _parseDocumentArg(args['document']);
    return validator.validate(document).toJson();
  }

  Map<String, Object?> _toolRenderToDart(Map<String, Object?> args) {
    final FlawlessIrDocument document;
    final rawDoc = args['document'];
    final presetId = args['presetId'];

    if (rawDoc != null) {
      document = _parseDocumentArg(rawDoc);
    } else if (presetId is String && presetId.trim().isNotEmpty) {
      final preset = catalog.findPreset(presetId);
      if (preset == null) {
        throw _McpToolException('Unknown presetId: $presetId');
      }
      document = preset;
    } else {
      throw const _McpRpcException(
        -32602,
        'Provide either "document" or "presetId".',
      );
    }

    FlawlessDeviceFormFactor? targetFormFactor;
    final rawFactor = args['targetFormFactor'];
    if (rawFactor is String && rawFactor.trim().isNotEmpty) {
      targetFormFactor = FlawlessDeviceFormFactor.values.firstWhere(
        (entry) => entry.name == rawFactor,
        orElse: () => throw _McpRpcException(
          -32602,
          'Unknown targetFormFactor: $rawFactor',
        ),
      );
    }

    final result = generator.generate(
      document,
      options: FlawlessDartCodegenOptions(
        className: args['className'] as String?,
        targetFormFactor: targetFormFactor,
        includeComments: args['includeComments'] as bool? ?? true,
      ),
    );

    return {
      'className': result.className,
      'imports': result.imports,
      'source': result.source,
      'validation': result.validation.toJson(),
    };
  }

  Map<String, Object?> _toolApplyThemeTokens(Map<String, Object?> args) {
    final document = _parseDocumentArg(args['document']);
    final nextDsId = args['designSystemId'] as String?;
    var tokens = document.tokens;
    var designSystemId = document.designSystemId;

    if (nextDsId != null && nextDsId.trim().isNotEmpty) {
      designSystemId = nextDsId;
      final ds = catalog.findDesignSystem(nextDsId);
      if (ds != null) {
        tokens = ds.tokens;
      }
    }

    final rawBlur = args['blurSigma'];
    if (rawBlur is num) {
      tokens = tokens.copyWith(
        surface: tokens.surface.copyWith(blurSigma: rawBlur.toDouble()),
      );
    }

    final rawFillTop = args['fillTopOpacity'];
    if (rawFillTop is num) {
      tokens = tokens.copyWith(
        surface: tokens.surface.copyWith(
          fillTopOpacity: rawFillTop.toDouble().clamp(0.0, 1.0),
        ),
      );
    }

    final rawFillBottom = args['fillBottomOpacity'];
    if (rawFillBottom is num) {
      tokens = tokens.copyWith(
        surface: tokens.surface.copyWith(
          fillBottomOpacity: rawFillBottom.toDouble().clamp(0.0, 1.0),
        ),
      );
    }

    final rawInnerGlow = args['innerGlowOpacity'];
    if (rawInnerGlow is num) {
      tokens = tokens.copyWith(
        surface: tokens.surface.copyWith(
          innerGlowOpacity: rawInnerGlow.toDouble().clamp(0.0, 1.0),
        ),
      );
    }

    final rawRadiusMd = args['radiusMd'];
    final rawRadiusLg = args['radiusLg'];
    if (rawRadiusMd is num || rawRadiusLg is num) {
      tokens = tokens.copyWith(
        radius: tokens.radius.copyWith(
          md: rawRadiusMd is num ? rawRadiusMd.toDouble() : null,
          lg: rawRadiusLg is num ? rawRadiusLg.toDouble() : null,
        ),
      );
    }

    final rawTreatment = args['surfaceTreatment'];
    if (rawTreatment is String && rawTreatment.isNotEmpty) {
      final treatment = FlawlessSurfaceTreatment.values.firstWhere(
        (entry) => entry.name == rawTreatment,
        orElse: () => throw _McpRpcException(
          -32602,
          'Unknown surfaceTreatment: $rawTreatment',
        ),
      );
      tokens = tokens.copyWith(
        surface: tokens.surface.copyWith(treatment: treatment),
      );
    }

    final rawDensity = args['density'];
    if (rawDensity is String && rawDensity.isNotEmpty) {
      final density = FlawlessDensity.values.firstWhere(
        (entry) => entry.name == rawDensity,
        orElse: () => throw _McpRpcException(
          -32602,
          'Unknown density: $rawDensity',
        ),
      );
      tokens = tokens.copyWith(density: density);
    }

    final updated = document.copyWith(
      designSystemId: designSystemId,
      tokens: tokens,
    );
    return {
      'document': updated.toJson(),
      'validation': validator.validate(updated).toJson(),
    };
  }

  FlawlessIrDocument _parseDocumentArg(Object? raw) {
    if (raw is! Map) {
      throw const _McpRpcException(
        -32602,
        'Argument "document" must be a JSON object.',
      );
    }
    return FlawlessIrDocument.fromJson(
      raw.map((k, v) => MapEntry(k.toString(), v)),
    );
  }

  Map<String, Object?> _handleResourcesList() => {
        'resources': [
          {
            'uri': 'flawless://schema/ir-v1',
            'name': 'Flawless IR v1 Schema Summary',
            'mimeType': 'application/json',
          },
          {
            'uri': 'flawless://guidelines/craft-and-gpu',
            'name': 'Optical Craft, Accessibility & 120fps GPU Guidelines',
            'mimeType': 'text/markdown',
          },
          {
            'uri': 'flawless://tokens/w3c-dtcg',
            'name': 'W3C DTCG Token Categories',
            'mimeType': 'application/json',
          },
        ],
      };

  Map<String, Object?> _handleResourcesRead(Map<String, Object?> params) {
    final uri = params['uri'];
    if (uri is! String) {
      throw const _McpRpcException(-32602, 'Resource read requires "uri".');
    }

    return switch (uri) {
      'flawless://schema/ir-v1' => {
          'contents': [
            {
              'uri': uri,
              'mimeType': 'application/json',
              'text': const JsonEncoder.withIndent('  ').convert({
                'schemaVersion': FlawlessIrDocument.currentSchemaVersion,
                'categories':
                    FlawlessIrCategory.values.map((e) => e.name).toList(),
                'nodeTypes':
                    FlawlessIrNodeType.values.map((e) => e.name).toList(),
                'formFactors':
                    FlawlessDeviceFormFactor.values.map((e) => e.name).toList(),
                'springPresets': flawlessIrSpringPresets.toList(),
                'motionTriggers': flawlessIrMotionTriggers.toList(),
              }),
            },
          ],
        },
      'flawless://guidelines/craft-and-gpu' => {
          'contents': [
            {
              'uri': uri,
              'mimeType': 'text/markdown',
              'text': '''# Flawless Craft, Accessibility & 120fps GPU Rules

- Keep all colors, radii, spacing, blurs, and springs token-driven (no hardcoded hex values in widget props).
- Keep stacked BackdropFilter surfaces at depth ${FlawlessIrValidator.maxNestedBlurDepth} or fewer.
- Keep surface `blurSigma` at ${FlawlessIrValidator.maxRecommendedBlurSigma} or below.
- Respect reduced-motion preferences (`respectReducedMotion: true`) on all motion bindings.
- Provide `semanticLabel` on every icon-only button.
''',
            },
          ],
        },
      'flawless://tokens/w3c-dtcg' => {
          'contents': [
            {
              'uri': uri,
              'mimeType': 'application/json',
              'text': const JsonEncoder.withIndent('  ').convert({
                'categories': [
                  'color',
                  'typography',
                  'spacing',
                  'radius',
                  'elevation',
                  'surface',
                  'blur',
                  'border',
                  'motion',
                  'spring',
                  'duration',
                  'easing',
                  'opacity',
                  'breakpoint',
                  'density',
                ],
                'example': FlawlessDesignTokens.standard.toJson(),
              }),
            },
          ],
        },
      _ => throw _McpRpcException(-32602, 'Unknown resource URI: $uri'),
    };
  }

  Map<String, Object?> _errorResponse(Object? id, int code, String message) => {
        'jsonrpc': '2.0',
        'id': id,
        'error': {
          'code': code,
          'message': message,
        },
      };
}

class _McpRpcException implements Exception {
  final int code;
  final String message;

  const _McpRpcException(this.code, this.message);
}

class _McpToolException implements Exception {
  final String message;

  const _McpToolException(this.message);
}
