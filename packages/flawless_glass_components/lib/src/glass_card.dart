import 'dart:ui';

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';

import 'specular_rim_painter.dart';

export 'package:flawless_core/flawless_core.dart'
    show FlawlessCardVariant, FlawlessCardPadding;

/// A frosted glass surface card driven by [GlassDesignSystem] tokens.
///
/// Renders layered, unclipped elevation shadows (ambient and contact), a
/// GPU-isolated `BackdropFilter` blur, a multi-stop frosted fill gradient, a
/// soft top inner luminescence sheen, and a directional [SpecularRimPainter]
/// edge highlight. When [onTap] is provided, the card responds with subtle
/// tactile scale feedback while respecting `MediaQuery.disableAnimations`.
class FlawlessGlassCard extends StatefulWidget {
  /// The primary content displayed inside the card.
  final Widget child;

  /// Optional header content displayed above [child].
  final Widget? header;

  /// Optional footer content displayed below [child].
  final Widget? footer;

  /// Optional media content displayed flush at the top of the card.
  final Widget? media;

  /// External margin around the card container.
  final EdgeInsetsGeometry? margin;

  /// Padding preset resolved from the active design system's `padding` map.
  final FlawlessCardPadding padding;

  /// Optional tap callback. When non-null, enables tactile press feedback.
  final VoidCallback? onTap;

  /// Creates a frosted glass card.
  const FlawlessGlassCard({
    super.key,
    required this.child,
    this.header,
    this.footer,
    this.media,
    this.margin,
    this.padding = FlawlessCardPadding.md,
    this.onTap,
  });

  @override
  State<FlawlessGlassCard> createState() => _FlawlessGlassCardState();
}

class _FlawlessGlassCardState extends State<FlawlessGlassCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final designSystem = FlawlessTheme.designSystemOf(
      context,
      fallback: GlassDesignSystem(),
    );

    final colors = designSystem.colorScheme;
    final defaultCardComponent =
        GlassDesignSystem().componentProperties['card']!;
    final activeCardComponent = designSystem.componentProperties['card'];
    final props = FlawlessComponentPropertiesReader.fromComponentProperties(
      defaults: defaultCardComponent,
      active: activeCardComponent,
    );

    final paddingMap = props.mapValue('padding');
    final radius = props.doubleValue('borderRadius');
    final borderWidth = props.doubleValue('borderWidth');
    final blurSigma = props.doubleValue('glassBlurSigma');
    final glassOpacity = props.doubleValue('glassOpacity');

    final tintTopOpacity = _optDouble(
      props,
      'tintTopOpacity',
      (glassOpacity * 1.15).clamp(0.0, 1.0),
    );
    final tintBottomOpacity = _optDouble(
      props,
      'tintBottomOpacity',
      (glassOpacity * 0.78).clamp(0.0, 1.0),
    );

    final tintBase = _tokenColor(
      props.value('tintColor'),
      fallback: _hex(colors.surface),
    );
    final highlightBase = _tokenColor(
      props.value('highlightColor'),
      fallback: _hex(colors.surface),
    );
    final innerGlowOpacity = _optDouble(
      props,
      'innerGlowOpacity',
      props.doubleValue('highlightOpacity'),
    );

    final specularTopBase = _tokenColor(
      props.value('specularTopColor'),
      fallback: _tokenColor(
        props.value('borderColor'),
        fallback: _hex(colors.surface),
      ),
    );
    final specularTopOpacity = _optDouble(
      props,
      'specularTopOpacity',
      props.doubleValue('borderOpacity'),
    );
    final specularBottomBase = _tokenColor(
      props.value('specularBottomColor'),
      fallback: _hex(colors.onSurface),
    );
    final specularBottomOpacity = _optDouble(
      props,
      'specularBottomOpacity',
      (props.doubleValue('borderOpacity') * 0.4).clamp(0.0, 1.0),
    );
    final specularWidth = _optDouble(props, 'specularWidth', borderWidth);
    final outerEdgeOpacity = _optDouble(props, 'outerEdgeOpacity', 0.04);

    final legacyShadowOpacity = props.doubleValue('shadowOpacity');
    final ambientShadowColor = _tokenColor(
      props.value('ambientShadowColor'),
      fallback: _hex(colors.onSurface),
    );
    final ambientShadowOpacity = _optDouble(
      props,
      'ambientShadowOpacity',
      legacyShadowOpacity,
    );
    final ambientShadowBlur = _optDouble(props, 'ambientShadowBlur', 34.0);
    final ambientShadowOffsetY =
        _optDouble(props, 'ambientShadowOffsetY', 16.0);

    final contactShadowColor = _tokenColor(
      props.value('contactShadowColor'),
      fallback: _hex(colors.onSurface),
    );
    final contactShadowOpacity = _optDouble(
      props,
      'contactShadowOpacity',
      (legacyShadowOpacity * 0.6).clamp(0.0, 1.0),
    );
    final contactShadowBlur = _optDouble(props, 'contactShadowBlur', 10.0);
    final contactShadowOffsetY = _optDouble(props, 'contactShadowOffsetY', 3.0);

    final pressScale = _optDouble(props, 'pressScale', 0.985);
    final pressDurationMs = _optInt(props, 'pressDurationMs', 120);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final borderRadius = BorderRadius.circular(radius);
    final contentPadding = _paddingFor(widget.padding, paddingMap);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.media != null) widget.media!,
        if (widget.header != null)
          Padding(
            padding: contentPadding,
            child: widget.header!,
          ),
        Padding(
          padding: contentPadding,
          child: widget.child,
        ),
        if (widget.footer != null)
          Padding(
            padding: contentPadding,
            child: widget.footer!,
          ),
      ],
    );

    final glassLayers = Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tintBase.withValues(alpha: tintTopOpacity.clamp(0.0, 1.0)),
                  tintBase.withValues(alpha: tintBottomOpacity.clamp(0.0, 1.0)),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.36, 1.0],
                  colors: [
                    highlightBase.withValues(
                      alpha: innerGlowOpacity.clamp(0.0, 1.0),
                    ),
                    highlightBase.withValues(alpha: 0.0),
                    highlightBase.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        content,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: SpecularRimPainter(
                borderRadius: radius,
                strokeWidth: specularWidth,
                topColor: specularTopBase.withValues(
                  alpha: specularTopOpacity.clamp(0.0, 1.0),
                ),
                bottomColor: specularBottomBase.withValues(
                  alpha: specularBottomOpacity.clamp(0.0, 1.0),
                ),
                outerEdgeColor: _hex(colors.onSurface).withValues(
                  alpha: outerEdgeOpacity.clamp(0.0, 1.0),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final blurredBody = blurSigma > 0
        ? RepaintBoundary(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: glassLayers,
            ),
          )
        : glassLayers;

    // Elevation shadows stay outside ClipRRect so they are never clipped.
    final card = Container(
      margin: widget.margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          if (ambientShadowOpacity > 0)
            BoxShadow(
              color: ambientShadowColor.withValues(
                alpha: ambientShadowOpacity.clamp(0.0, 1.0),
              ),
              blurRadius: ambientShadowBlur,
              spreadRadius: 0,
              offset: Offset(0, ambientShadowOffsetY),
            ),
          if (contactShadowOpacity > 0)
            BoxShadow(
              color: contactShadowColor.withValues(
                alpha: contactShadowOpacity.clamp(0.0, 1.0),
              ),
              blurRadius: contactShadowBlur,
              spreadRadius: 0,
              offset: Offset(0, contactShadowOffsetY),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: blurredBody,
      ),
    );

    if (widget.onTap == null) return card;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed && !disableAnimations ? pressScale : 1.0,
          duration: disableAnimations
              ? Duration.zero
              : Duration(milliseconds: pressDurationMs),
          curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
          child: card,
        ),
      ),
    );
  }

  EdgeInsets _paddingFor(
    FlawlessCardPadding padding,
    Map<String, dynamic> paddingMap,
  ) {
    final key = switch (padding) {
      FlawlessCardPadding.none => 'none',
      FlawlessCardPadding.sm => 'sm',
      FlawlessCardPadding.md => 'md',
      FlawlessCardPadding.lg => 'lg',
    };

    final entry = paddingMap[key];
    if (entry is Map) {
      final m = entry.cast<String, dynamic>();
      final h = (m['h'] as num?)?.toDouble();
      final v = (m['v'] as num?)?.toDouble();
      if (h != null && v != null) {
        return EdgeInsets.symmetric(horizontal: h, vertical: v);
      }
    }

    return EdgeInsets.zero;
  }

  double _optDouble(
    FlawlessComponentPropertiesReader props,
    String key,
    double fallback,
  ) {
    final value = props.value(key);
    return value is num ? value.toDouble() : fallback;
  }

  int _optInt(
    FlawlessComponentPropertiesReader props,
    String key,
    int fallback,
  ) {
    final value = props.value(key);
    return value is int ? value : fallback;
  }

  Color _tokenColor(Object? token, {required Color fallback}) {
    if (token is String) {
      if (token == 'transparent') return Colors.transparent;
      if (token.startsWith('#')) return _hex(token);
    }
    return fallback;
  }

  Color _hex(String hex) {
    var normalized = hex.replaceFirst('#', '');
    if (normalized.length == 6) normalized = 'FF$normalized';
    return Color(int.parse(normalized, radix: 16));
  }
}
