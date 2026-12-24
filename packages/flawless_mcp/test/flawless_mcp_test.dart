import 'dart:async';
import 'dart:convert';

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_mcp/flawless_mcp.dart';
import 'package:test/test.dart';

void main() {
  const catalog = FlawlessMcpCatalog();
  const validator = FlawlessIrValidator();
  const server = FlawlessMcpServer();

  group('FlawlessMcpCatalog starter presets', () {
    test('every preset passes validation cleanly with zero warnings', () {
      expect(catalog.presets.length, 4);
      for (final preset in catalog.presets) {
        final result = validator.validate(preset);
        expect(
          result.isValid,
          isTrue,
          reason: 'Preset ${preset.id} failed validation: ${result.errors}',
        );
        expect(
          result.warnings,
          isEmpty,
          reason: 'Preset ${preset.id} had warnings: ${result.warnings}',
        );
      }
    });

    test('motion presets expose calibrated damping ratios', () {
      final byName = {
        for (final preset in catalog.motionPresets) preset.name: preset,
      };
      expect(byName['stiff']!.dampingRatio, closeTo(1.0, 0.02));
      expect(byName['snappy']!.dampingRatio, closeTo(0.75, 0.02));
      expect(byName['bouncy']!.dampingRatio, closeTo(0.41, 0.02));
      expect(byName['standard']!.dampingRatio, closeTo(0.94, 0.02));
      expect(byName['gentle']!.dampingRatio, closeTo(0.93, 0.02));
    });
  });

  group('FlawlessMcpServer protocol lifecycle', () {
    test('handles initialize, initialized notification, and ping', () async {
      final init = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
      });
      expect(init!['id'], 1);
      final result = init['result'] as Map<String, Object?>;
      expect(result['protocolVersion'], FlawlessMcpServer.protocolVersion);
      final info = result['serverInfo'] as Map<String, Object?>;
      expect(info['name'], 'flawless_mcp');

      final notif = await server.handleMessage({
        'jsonrpc': '2.0',
        'method': 'notifications/initialized',
      });
      expect(notif, isNull);

      final ping = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'ping',
      });
      expect(ping!['result'], isEmpty);
    });

    test('negotiates 2025-03-26 protocol version and falls back safely',
        () async {
      final modern = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'initialize',
        'params': {'protocolVersion': '2025-03-26'},
      });
      expect(
        (modern!['result'] as Map<String, Object?>)['protocolVersion'],
        '2025-03-26',
      );

      final fallback = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'initialize',
        'params': {'protocolVersion': '1999-01-01'},
      });
      expect(
        (fallback!['result'] as Map<String, Object?>)['protocolVersion'],
        '2024-11-05',
      );
    });

    test('returns MCP isError responses for unknown domain targets', () async {
      for (final call in [
        ('render_to_dart', {'presetId': 'nonexistent_preset'}),
        ('get_design_system', {'id': 'nonexistent_ds'}),
        ('get_component_schema', {'name': 'nonexistent_widget'}),
      ]) {
        final response = await server.handleMessage({
          'jsonrpc': '2.0',
          'id': 20,
          'method': 'tools/call',
          'params': {'name': call.$1, 'arguments': call.$2},
        });
        final result = response!['result'] as Map<String, Object?>;
        expect(result['isError'], isTrue);
        expect(
          (result['structuredContent'] as Map<String, Object?>)['error'],
          isNotEmpty,
        );
      }
    });

    test('apply_theme_tokens patches opacity, inner glow, and corner radii',
        () async {
      final patched = await _callTool(server, 'apply_theme_tokens', {
        'document': catalog.findPreset('fintech_wallet_hero')!.toJson(),
        'fillTopOpacity': 0.44,
        'fillBottomOpacity': 0.22,
        'innerGlowOpacity': 0.3,
        'radiusMd': 16,
        'radiusLg': 26,
      });
      final updated = FlawlessIrDocument.fromJson(
        patched['document'] as Map<String, dynamic>,
      );
      expect(updated.tokens.surface.fillTopOpacity, closeTo(0.44, 0.001));
      expect(updated.tokens.surface.fillBottomOpacity, closeTo(0.22, 0.001));
      expect(updated.tokens.surface.innerGlowOpacity, closeTo(0.3, 0.001));
      expect(updated.tokens.radius.md, 16);
      expect(updated.tokens.radius.lg, 26);
    });

    test('returns standard JSON-RPC errors for unknown method and bad params',
        () async {
      final unknown = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 9,
        'method': 'unknown/method',
      });
      expect((unknown!['error'] as Map<String, Object?>)['code'], -32601);

      final badTool = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 10,
        'method': 'tools/call',
        'params': {'name': 'missing_tool'},
      });
      expect((badTool!['error'] as Map<String, Object?>)['code'], -32602);
    });
  });

  group('FlawlessMcpServer tools', () {
    test('tools/list advertises all 8 universal tools with inputSchema',
        () async {
      final response = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'tools/list',
      });
      final tools =
          (response!['result'] as Map<String, Object?>)['tools'] as List;
      final names =
          tools.map((t) => (t as Map<String, Object?>)['name']).toSet();
      expect(names, {
        'list_components',
        'get_component_schema',
        'list_presets_by_category',
        'get_design_system',
        'list_motion_presets',
        'validate_ir',
        'render_to_dart',
        'apply_theme_tokens',
      });
      for (final tool in tools) {
        expect((tool as Map<String, Object?>)['inputSchema'], isA<Map>());
      }
    });

    test('executes discovery tools accurately', () async {
      final comps = await _callTool(server, 'list_components', {'group': 'ui'});
      expect(comps['count'], 15);

      final schema = await _callTool(
        server,
        'get_component_schema',
        {'name': 'button'},
      );
      expect(schema['package'], 'flawless_ui');

      final presets = await _callTool(
        server,
        'list_presets_by_category',
        {'category': 'fintech'},
      );
      expect(presets['count'], 1);

      final ds = await _callTool(server, 'get_design_system', {'id': 'glass'});
      expect(ds['surfaceVariants'], contains('frosted'));

      final motion = await _callTool(server, 'list_motion_presets', {});
      expect((motion['presets'] as List).length, 5);
    });

    test('validates IR, renders watch Dart, and applies theme token overrides',
        () async {
      final riskyDoc = FlawlessIrDocument(
        id: 'blurry',
        name: 'Blurry',
        designSystemId: 'glass',
        tokens: FlawlessDesignTokens.standard.copyWith(
          surface: FlawlessSurfaceTokens.frosted.copyWith(blurSigma: 44.0),
        ),
        root: const FlawlessIrNode(
          id: 'icon_btn',
          type: FlawlessIrNodeType.button,
          props: {'label': ''},
        ),
      );

      final validation = await _callTool(
        server,
        'validate_ir',
        {'document': riskyDoc.toJson()},
      );
      final diagCodes = (validation['diagnostics'] as List)
          .map((d) => (d as Map<String, Object?>)['code'])
          .toSet();
      expect(diagCodes, contains('GPU002_EXCESSIVE_BLUR_SIGMA'));
      expect(diagCodes, contains('A11Y002_MISSING_BUTTON_LABEL'));

      final rendered = await _callTool(server, 'render_to_dart', {
        'presetId': 'fintech_wallet_hero',
        'targetFormFactor': 'watch',
      });
      final source = rendered['source'] as String;
      expect(source, contains("label: 'Send'"));
      expect(source, isNot(contains('Withdraw')));
      expect(source, isNot(contains('LayoutBuilder')));

      final patched = await _callTool(server, 'apply_theme_tokens', {
        'document': catalog.findPreset('travel_boarding_pass')!.toJson(),
        'designSystemId': 'glass',
        'blurSigma': 16.0,
        'density': 'compact',
      });
      final updatedDoc = FlawlessIrDocument.fromJson(
        patched['document'] as Map<String, dynamic>,
      );
      expect(updatedDoc.designSystemId, 'glass');
      expect(updatedDoc.tokens.surface.blurSigma, 16.0);
      expect(updatedDoc.tokens.density, FlawlessDensity.compact);
      expect(
        (patched['validation'] as Map<String, Object?>)['isValid'],
        isTrue,
      );
    });
  });

  group('FlawlessMcpServer resources & stdio', () {
    test('lists and reads all 3 resources and errors on unknown URI', () async {
      final list = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'resources/list',
      });
      final resources =
          (list!['result'] as Map<String, Object?>)['resources'] as List;
      expect(resources.length, 3);

      for (final uri in const [
        'flawless://schema/ir-v1',
        'flawless://guidelines/craft-and-gpu',
        'flawless://tokens/w3c-dtcg',
      ]) {
        final read = await server.handleMessage({
          'jsonrpc': '2.0',
          'id': 2,
          'method': 'resources/read',
          'params': {'uri': uri},
        });
        final contents =
            (read!['result'] as Map<String, Object?>)['contents'] as List;
        expect((contents.first as Map<String, Object?>)['text'], isNotEmpty);
      }

      final unknown = await server.handleMessage({
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'resources/read',
        'params': {'uri': 'flawless://unknown'},
      });
      expect((unknown!['error'] as Map<String, Object?>)['code'], -32602);
    });

    test('serveStdio handles JSON-RPC frames, parse errors, and exits on EOF',
        () async {
      final controller = StreamController<List<int>>();
      final outBuffer = StringBuffer();
      final done = server.serveStdio(
        input: controller.stream,
        output: outBuffer,
      );

      controller.add(utf8.encode('not-valid-json\n'));
      controller.add(
        utf8.encode(
          '${jsonEncode({'jsonrpc': '2.0', 'id': 7, 'method': 'ping'})}\n',
        ),
      );
      controller.add(utf8.encode('\n'));
      await controller.close();
      await done;

      final lines = outBuffer
          .toString()
          .trim()
          .split('\n')
          .map((line) => jsonDecode(line) as Map<String, Object?>)
          .toList();
      expect(lines.length, 2);
      expect((lines[0]['error'] as Map<String, Object?>)['code'], -32700);
      expect(lines[1]['id'], 7);
      expect(lines[1]['result'], isEmpty);
    });

    test('lists all 15 core UI components and resolves dialog/toast schemas',
        () async {
      final listResult = await _callTool(server, 'list_components', {
        'group': 'ui',
      });
      final items = (listResult['components'] as List)
          .cast<Map<String, Object?>>()
          .map((entry) => entry['name'] as String)
          .toSet();
      expect(
        items,
        equals({
          'button',
          'card',
          'bottomNavBar',
          'textField',
          'toggleSwitch',
          'checkbox',
          'chip',
          'searchBar',
          'tabs',
          'progress',
          'badge',
          'avatar',
          'listTile',
          'dialog',
          'toast',
        }),
      );

      final dialogSchema = await _callTool(server, 'get_component_schema', {
        'name': 'dialog',
      });
      expect(dialogSchema['name'], 'dialog');

      final toastSchema = await _callTool(server, 'get_component_schema', {
        'name': 'toast',
      });
      expect(toastSchema['name'], 'toast');
    });
  });
}

Future<Map<String, Object?>> _callTool(
  FlawlessMcpServer server,
  String name,
  Map<String, Object?> arguments,
) async {
  final response = await server.handleMessage({
    'jsonrpc': '2.0',
    'id': 1,
    'method': 'tools/call',
    'params': {
      'name': name,
      'arguments': arguments,
    },
  });
  final result = response!['result'] as Map<String, Object?>;
  expect(result['isError'], isFalse);
  return result['structuredContent'] as Map<String, Object?>;
}
