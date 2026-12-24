import 'dart:convert';

import 'package:flawless_mcp/flawless_mcp.dart';

Future<void> main() async {
  final server = FlawlessMcpServer();

  final toolsResponse = await server.handleMessage({
    'jsonrpc': '2.0',
    'id': 1,
    'method': 'tools/list',
  });
  print(const JsonEncoder.withIndent('  ').convert(toolsResponse));

  final renderResponse = await server.handleMessage({
    'jsonrpc': '2.0',
    'id': 2,
    'method': 'tools/call',
    'params': {
      'name': 'render_to_dart',
      'arguments': {
        'presetId': 'fintech_wallet_hero',
        'targetFormFactor': 'watch',
      },
    },
  });
  print(const JsonEncoder.withIndent('  ').convert(renderResponse));
}
