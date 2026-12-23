/// Pure-Dart interpolation helpers shared by typed Flawless design tokens.
library;

/// Linearly interpolates between [a] and [b] using factor [t].
double lerpDoubleValue(double a, double b, double t) => a + (b - a) * t;

/// Linearly interpolates between two hex color strings (`#RRGGBB` or
/// `#AARRGGBB`).
///
/// Falls back to stepping at `t < 0.5` if either string cannot be parsed as a
/// valid 6- or 8-digit hex color.
String lerpHexColor(String a, String b, double t) {
  final parsedA = _parseHexColor(a);
  final parsedB = _parseHexColor(b);
  if (parsedA == null || parsedB == null) {
    return t < 0.5 ? a : b;
  }

  final clamped = t.clamp(0.0, 1.0);
  final includeAlpha = parsedA.hasAlpha || parsedB.hasAlpha;
  final alpha = _lerpChannel(parsedA.a, parsedB.a, clamped);
  final red = _lerpChannel(parsedA.r, parsedB.r, clamped);
  final green = _lerpChannel(parsedA.g, parsedB.g, clamped);
  final blue = _lerpChannel(parsedA.b, parsedB.b, clamped);

  if (includeAlpha) {
    return '#${_toHex(alpha)}${_toHex(red)}${_toHex(green)}${_toHex(blue)}';
  }
  return '#${_toHex(red)}${_toHex(green)}${_toHex(blue)}';
}

int _lerpChannel(int a, int b, double t) {
  return (a + (b - a) * t).round().clamp(0, 255);
}

String _toHex(int channel) {
  return channel.toRadixString(16).padLeft(2, '0').toUpperCase();
}

_ParsedColor? _parseHexColor(String raw) {
  final trimmed = raw.trim();
  if (!trimmed.startsWith('#')) return null;
  final hex = trimmed.substring(1);
  if (hex.length == 6) {
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return null;
    return _ParsedColor(
      a: 255,
      r: (value >> 16) & 0xFF,
      g: (value >> 8) & 0xFF,
      b: value & 0xFF,
      hasAlpha: false,
    );
  }
  if (hex.length == 8) {
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return null;
    return _ParsedColor(
      a: (value >> 24) & 0xFF,
      r: (value >> 16) & 0xFF,
      g: (value >> 8) & 0xFF,
      b: value & 0xFF,
      hasAlpha: true,
    );
  }
  return null;
}

class _ParsedColor {
  final int a;
  final int r;
  final int g;
  final int b;
  final bool hasAlpha;

  const _ParsedColor({
    required this.a,
    required this.r,
    required this.g,
    required this.b,
    required this.hasAlpha,
  });
}
