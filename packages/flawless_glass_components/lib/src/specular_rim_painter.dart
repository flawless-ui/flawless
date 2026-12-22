import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Paints a directional optical specular rim around a rounded rectangle.
///
/// Draws a diagonal gradient stroke from [Alignment.topLeft] to
/// [Alignment.bottomRight] to simulate light catching the upper bevel of a
/// frosted or liquid glass surface while gently tapering through the mid-edge.
///
/// This painter avoids `saveLayer` allocations so it remains lightweight inside
/// scrolling lists and animated transitions.
class SpecularRimPainter extends CustomPainter {
  /// Corner radius matching the clipped glass surface.
  final double borderRadius;

  /// Stroke width of the optical rim in logical pixels.
  final double strokeWidth;

  /// Primary highlight color along the top-left catchlight edge.
  final Color topColor;

  /// Secondary refracted color along the bottom-right edge.
  final Color bottomColor;

  /// Creates a directional specular rim painter.
  const SpecularRimPainter({
    required this.borderRadius,
    required this.strokeWidth,
    required this.topColor,
    required this.bottomColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || strokeWidth <= 0) return;
    if (topColor.a == 0 && bottomColor.a == 0) return;

    final inset = strokeWidth / 2;
    final rect = Offset(inset, inset) &
        Size(
          (size.width - strokeWidth).clamp(0.0, size.width),
          (size.height - strokeWidth).clamp(0.0, size.height),
        );
    final effectiveRadius = borderRadius.clamp(0.0, size.shortestSide / 2);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular((effectiveRadius - inset).clamp(0.0, effectiveRadius)),
    );

    final midColor = Color.lerp(
      topColor.withValues(alpha: topColor.a * 0.18),
      bottomColor.withValues(alpha: bottomColor.a * 0.18),
      0.5,
    )!;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.46, 1.0],
        colors: [topColor, midColor, bottomColor],
      ).createShader(Offset.zero & size);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant SpecularRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor;
  }
}
