import 'package:flawless_mcp/flawless_mcp.dart';

/// Stdio entrypoint for the universal `flawless_mcp` server.
Future<void> main() async {
  const server = FlawlessMcpServer();
  await server.serveStdio();
}
