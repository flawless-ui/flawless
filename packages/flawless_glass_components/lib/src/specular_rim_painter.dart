import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Paints a luminous directional specular rim around a rounded rectangle.
///
/// Wraps a top-biased gradient stroke ([topColor] → [bottomColor]) across the
/// upper edge and rounded shoulders to simulate light catching the bevel of a
/// frosted or liquid glass surface, optionally framed by a subtle hairline
/// [outerEdgeColor] so white highlights remain crisp even on light canvases.
///
/// This painter avoids `saveLayer` allocations so it remains lightweight inside
/// scrolling lists and animated transitions.
class SpecularRimPainter extends CustomPainter {
  /// Corner radius matching the clipped glass surface.
  final double borderRadius;

  /// Stroke width of the optical rim in logical pixels.
  final double strokeWidth;

  /// Primary highlight color along the top edge and upper rounded shoulders.
  final Color topColor;

  /// Secondary refracted color along the lower edge.
  final Color bottomColor;

  /// Factor applied to the midpoint opacity blend along the side edges.
  final double midOpacityFactor;

  /// Optional hairline contour painted along the outer perimeter to sharpen
  /// bright white highlights against light studio backgrounds.
  final Color? outerEdgeColor;

  /// Creates a directional specular rim painter.
  const SpecularRimPainter({
    required this.borderRadius,
    required this.strokeWidth,
    required this.topColor,
    required this.bottomColor,
    this.midOpacityFactor = 0.72,
    this.outerEdgeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || strokeWidth <= 0) return;
    if (topColor.a == 0 &&
        bottomColor.a == 0 &&
        (outerEdgeColor == null || outerEdgeColor!.a == 0)) {
      return;
    }

    final effectiveRadius = borderRadius.clamp(0.0, size.shortestSide / 2);

    // Paint the luminous inner bevel rim first so an optional hairline outer
    // edge cleanly defines the silhouette against light backgrounds.
    final inset = strokeWidth / 2;
    final rect = Offset(inset, inset) &
        Size(
          (size.width - strokeWidth).clamp(0.0, size.width),
          (size.height - strokeWidth).clamp(0.0, size.height),
        );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular((effectiveRadius - inset).clamp(0.0, effectiveRadius)),
    );

    final shoulderColor = Color.lerp(topColor, bottomColor, 0.12)!;
    final midColor = Color.lerp(
      topColor.withValues(alpha: topColor.a * midOpacityFactor),
      bottomColor.withValues(alpha: bottomColor.a * midOpacityFactor),
      0.5,
    )!;

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: const Alignment(-0.35, -1.0),
        end: const Alignment(0.35, 1.0),
        stops: const [0.0, 0.28, 0.65, 1.0],
        colors: [topColor, shoulderColor, midColor, bottomColor],
      ).createShader(Offset.zero & size);

    canvas.drawRRect(rrect, rimPaint);

    final edgeColor = outerEdgeColor;
    if (edgeColor != null && edgeColor.a > 0) {
      const edgeStroke = 0.6;
      const edgeInset = edgeStroke / 2;
      final edgeRect = const Offset(edgeInset, edgeInset) &
          Size(
            (size.width - edgeStroke).clamp(0.0, size.width),
            (size.height - edgeStroke).clamp(0.0, size.height),
          );
      final edgeRRect = RRect.fromRectAndRadius(
        edgeRect,
        Radius.circular(
          (effectiveRadius - edgeInset).clamp(0.0, effectiveRadius),
        ),
      );
      final edgePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = edgeStroke
        ..isAntiAlias = true
        ..color = edgeColor;
      canvas.drawRRect(edgeRRect, edgePaint);
    }
  }

  @override
  bool shouldRepaint(covariant SpecularRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.midOpacityFactor != midOpacityFactor ||
        oldDelegate.outerEdgeColor != outerEdgeColor;
  }
}
