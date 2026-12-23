# flawless_mcp

Universal, vendor-neutral **Model Context Protocol (MCP)** server for **Flawless** — enabling any MCP-compatible IDE, coding assistant, or AI app builder to discover design systems, compose validated **Flawless IR v1** trees, verify 120fps GPU and accessibility budgets, and emit deterministic Flutter Dart code.

Pure Dart (`dart:convert` + `dart:io` for stdio transport only) with zero Flutter runtime dependency.

## Tools

| Tool | Purpose |
| :--- | :--- |
| `list_components` | List available Flawless UI, layout, and motion component metadata |
| `get_component_schema` | Return the typed prop schema for a specific component |
| `list_presets_by_category` | Discover multi-device starter presets (optionally filtered by category) |
| `get_design_system` | Return W3C DTCG-aligned tokens for `glass`, `material3`, or `neumorphic` |
| `list_motion_presets` | Return calibrated Newtonian spring specs with damping ratios ($\zeta$) |
| `validate_ir` | Validate a `FlawlessIrDocument` for schema, GPU blur, token, and accessibility rules |
| `render_to_dart` | Emit deterministic Flutter code from an IR document or starter `presetId` |
| `apply_theme_tokens` | Patch design system id or token overrides onto an IR document and re-validate |

## Resources

- `flawless://schema/ir-v1` — Canonical Flawless IR v1 schema summary
- `flawless://guidelines/craft-and-gpu` — Optical craft, accessibility, and 120fps GPU budget rules
- `flawless://tokens/w3c-dtcg` — W3C DTCG-aligned token category reference

## Running via Stdio

```sh
dart run flawless_mcp
```

### Generic MCP Client Configuration (Cursor, Claude Desktop, VS Code, etc.)

```json
{
  "mcpServers": {
    "flawless": {
      "command": "dart",
      "args": ["run", "flawless_mcp"]
    }
  }
}
```

Or embed `FlawlessMcpServer` directly in Dart:

```dart
import 'package:flawless_mcp/flawless_mcp.dart';

Future<void> main() async {
  final server = FlawlessMcpServer();
  final response = await server.handleMessage({
    'jsonrpc': '2.0',
    'id': 1,
    'method': 'tools/list',
  });
  print(response);
}
```
