import 'dart:ui';

import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';

import 'specular_rim_painter.dart';

export 'package:flawless_core/flawless_core.dart'
    show FlawlessButtonVariant, FlawlessButtonSize, FlawlessButtonRadius;

/// A frosted glass button driven by [GlassDesignSystem] tokens.
///
/// Supports per-variant surface gradients, directional [SpecularRimPainter]
/// highlights, unclipped layered ambient and contact shadows, GPU-isolated
/// `BackdropFilter` blur, desktop hover cursors, and tactile spring-press scale
/// feedback that automatically respects `MediaQuery.disableAnimations`.
class FlawlessGlassButton extends StatefulWidget {
  /// The text label rendered inside the button.
  ///
  /// Pass an empty string (`''`) for icon-only buttons.
  final String label;

  /// Callback invoked when the button is tapped.
  ///
  /// When `null` (or when [isLoading] is `true`), the button is disabled.
  final VoidCallback? onPressed;

  /// Visual style variant resolved from button theme tokens.
  final FlawlessButtonVariant variant;

  /// Size preset controlling padding and font size.
  final FlawlessButtonSize size;

  /// Corner radius preset resolved from the theme's `radii` map.
  final FlawlessButtonRadius radius;

  /// When `true`, renders a progress indicator and disables taps.
  final bool isLoading;

  /// Optional leading icon rendered before [label].
  final Widget? leadingIcon;

  /// Optional trailing icon rendered after [label].
  final Widget? trailingIcon;

  /// Creates a frosted glass button.
  const FlawlessGlassButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = FlawlessButtonVariant.primary,
    this.size = FlawlessButtonSize.md,
    this.radius = FlawlessButtonRadius.md,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  State<FlawlessGlassButton> createState() => _FlawlessGlassButtonState();
}

class _FlawlessGlassButtonState extends State<FlawlessGlassButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _setHovered(bool value) {
    if (_isHovered == value) return;
    setState(() => _isHovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final designSystem = FlawlessTheme.designSystemOf(
      context,
      fallback: GlassDesignSystem(),
    );

    final colors = designSystem.colorScheme;
    final motion = designSystem.motion;
    final textStyleToken = designSystem.typography.bodyLarge;

    final defaultButtonComponent =
        GlassDesignSystem().componentProperties['button']!;
    final activeButtonComponent = designSystem.componentProperties['button'];
    final props = FlawlessComponentPropertiesReader.fromComponentProperties(
      defaults: defaultButtonComponent,
      active: activeButtonComponent,
    );

    final borderRadius = props.doubleValue('borderRadius');
    final disabledOpacity = props.doubleValue('disabledOpacity');
    final outlineBorderWidth = props.doubleValue('outlineBorderWidth');
    final paddingMap = props.mapValue('padding');
    final iconOnlyPaddingMap = _optMap(props, 'iconOnlyPadding');
    final iconOnlySizeMap = _optMap(props, 'iconOnlySize');
    final radiiMap = props.mapValue('radii');
    final iconGap = props.doubleValue('iconGap');
    final loaderStrokeWidth = props.doubleValue('loaderStrokeWidth');
    final blurSigma = props.doubleValue('glassBlurSigma');
    final glassOpacity = props.doubleValue('glassOpacity');
    final variantFillOpacityMap = props.mapValue('variantFillOpacity');
    final borderOpacity = props.doubleValue('borderOpacity');
    final variantBorderOpacityMap = props.mapValue('variantBorderOpacity');
    final highlightOpacity = props.doubleValue('highlightOpacity');
    final shadowOpacity = props.doubleValue('shadowOpacity');
    final variantShadowOpacityMap = props.mapValue('variantShadowOpacity');

    final variantSpecularTopMap = _optMap(props, 'variantSpecularTopOpacity');
    final variantSpecularBottomMap =
        _optMap(props, 'variantSpecularBottomOpacity');
    final variantContactShadowMap =
        _optMap(props, 'variantContactShadowOpacity');

    final specularTopBase = _tokenColor(
      props.value('specularTopColor'),
      fallback: _hexToColor(colors.surface),
    );
    final specularBottomBase = _tokenColor(
      props.value('specularBottomColor'),
      fallback: _hexToColor(colors.onSurface),
    );
    final specularWidth = _optDouble(props, 'specularWidth', 1.1);
    final outerEdgeOpacity = _optDouble(props, 'outerEdgeOpacity', 0.035);

    final ambientShadowColor = _tokenColor(
      props.value('ambientShadowColor'),
      fallback: _hexToColor(colors.onSurface),
    );
    final ambientShadowBlur = _optDouble(props, 'ambientShadowBlur', 20.0);
    final ambientShadowOffsetY = _optDouble(props, 'ambientShadowOffsetY', 8.0);
    final contactShadowColor = _tokenColor(
      props.value('contactShadowColor'),
      fallback: _hexToColor(colors.onSurface),
    );
    final contactShadowBlur = _optDouble(props, 'contactShadowBlur', 6.0);
    final contactShadowOffsetY = _optDouble(props, 'contactShadowOffsetY', 2.0);

    final pressScale = _optDouble(props, 'pressScale', 0.965);
    final pressDurationMs = _optInt(props, 'pressDurationMs', 110);
    final releaseDurationMs = _optInt(props, 'releaseDurationMs', 240);
    final pressHighlightBoost = _optDouble(props, 'pressHighlightBoost', 0.08);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final baseTextStyle = TextStyle(
      fontFamily: textStyleToken.fontFamily,
      fontSize: _fontSizeForSize(textStyleToken.fontSize, widget.size),
      fontWeight: FontWeight.w400,
    );

    final colorsByVariant = props.mergedMap('colors');
    final resolved = _resolveColors(
      widget.variant,
      colors,
      colorsByVariant: colorsByVariant,
      outlineBorderWidth: outlineBorderWidth,
    );

    final variantKey = _variantKey(widget.variant);
    final effectiveFillOpacity =
        _mapOpacity(variantFillOpacityMap, variantKey, glassOpacity);
    final effectiveShadowOpacity =
        _mapOpacity(variantShadowOpacityMap, variantKey, shadowOpacity);
    final effectiveContactShadowOpacity = _mapOpacity(
      variantContactShadowMap,
      variantKey,
      (effectiveShadowOpacity * 0.55).clamp(0.0, 1.0),
    );
    final effectiveBorderOpacity =
        _mapOpacity(variantBorderOpacityMap, variantKey, borderOpacity);
    final effectiveSpecularTopOpacity = _mapOpacity(
      variantSpecularTopMap,
      variantKey,
      effectiveBorderOpacity,
    );
    final effectiveSpecularBottomOpacity = _mapOpacity(
      variantSpecularBottomMap,
      variantKey,
      (effectiveBorderOpacity * 0.35).clamp(0.0, 1.0),
    );

    final resolvedRadius = _radiusForToken(
      widget.radius,
      radiiMap,
      fallback: borderRadius,
    );
    final borderRadiusGeometry = BorderRadius.circular(resolvedRadius);

    final hasLabel = widget.label.trim().isNotEmpty;
    final isIconOnly = !hasLabel &&
        (widget.leadingIcon != null || widget.trailingIcon != null);

    final padding = isIconOnly
        ? _iconOnlyPaddingForSize(widget.size, iconOnlyPaddingMap)
        : _paddingForSize(widget.size, paddingMap);
    final resolvedIconSize = isIconOnly
        ? _iconOnlySizeForSize(widget.size, iconOnlySizeMap)
        : baseTextStyle.fontSize!;
    final effectiveOnPressed = widget.isLoading ? null : widget.onPressed;
    final isEnabled = effectiveOnPressed != null;

    final child = _buildContent(
      baseTextStyle,
      foreground: resolved.foreground,
      iconGap: iconGap,
      loaderStrokeWidth: loaderStrokeWidth,
      iconSize: resolvedIconSize,
      isIconOnly: isIconOnly,
    );

    final isTransparentFill = effectiveFillOpacity <= 0;
    final topFill = isTransparentFill
        ? Colors.transparent
        : resolved.backgroundTop.withValues(
            alpha: (effectiveFillOpacity * 1.04).clamp(0.0, 1.0),
          );
    final bottomFill = isTransparentFill
        ? Colors.transparent
        : resolved.backgroundBottom.withValues(
            alpha: (effectiveFillOpacity * 0.94).clamp(0.0, 1.0),
          );

    final interactionSheen = isEnabled
        ? (_isPressed
            ? pressHighlightBoost
            : _isHovered
                ? pressHighlightBoost * 0.5
                : 0.0)
        : 0.0;

    final rimTopColor = widget.variant == FlawlessButtonVariant.outline
        ? resolved.border.withValues(
            alpha: effectiveSpecularTopOpacity.clamp(0.0, 1.0),
          )
        : specularTopBase.withValues(
            alpha: effectiveSpecularTopOpacity.clamp(0.0, 1.0),
          );
    final rimBottomColor = widget.variant == FlawlessButtonVariant.outline
        ? resolved.border.withValues(
            alpha: effectiveSpecularBottomOpacity.clamp(0.0, 1.0),
          )
        : specularBottomBase.withValues(
            alpha: effectiveSpecularBottomOpacity.clamp(0.0, 1.0),
          );

    final layers = Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadiusGeometry,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [topFill, bottomFill],
              ),
            ),
          ),
        ),
        if (!isTransparentFill)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadiusGeometry,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.5, 1.0],
                    colors: [
                      specularTopBase.withValues(
                        alpha: (highlightOpacity + interactionSheen)
                            .clamp(0.0, 1.0),
                      ),
                      specularTopBase.withValues(
                        alpha: interactionSheen.clamp(0.0, 1.0),
                      ),
                      specularTopBase.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: SpecularRimPainter(
                borderRadius: resolvedRadius,
                strokeWidth: specularWidth,
                topColor: rimTopColor,
                bottomColor: rimBottomColor,
                outerEdgeColor:
                    widget.variant == FlawlessButtonVariant.outline ||
                            widget.variant == FlawlessButtonVariant.primary
                        ? null
                        : _hexToColor(colors.onSurface).withValues(
                            alpha: outerEdgeOpacity.clamp(0.0, 1.0),
                          ),
              ),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: baseTextStyle.copyWith(color: resolved.foreground),
            child: IconTheme(
              data: IconThemeData(
                color: resolved.foreground,
                size: resolvedIconSize,
              ),
              child: Center(child: child),
            ),
          ),
        ),
      ],
    );

    final clippedSurface = ClipRRect(
      borderRadius: borderRadiusGeometry,
      child: blurSigma > 0 && widget.variant != FlawlessButtonVariant.primary
          ? RepaintBoundary(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: layers,
              ),
            )
          : layers,
    );

    // Elevation shadows stay outside ClipRRect so they render cleanly.
    final buttonBody = AnimatedOpacity(
      duration: disableAnimations ? Duration.zero : motion.fast,
      opacity: isEnabled ? 1.0 : disabledOpacity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadiusGeometry,
          boxShadow: [
            if (effectiveShadowOpacity > 0)
              BoxShadow(
                color: ambientShadowColor.withValues(
                  alpha: effectiveShadowOpacity.clamp(0.0, 1.0),
                ),
                blurRadius: ambientShadowBlur,
                spreadRadius: 0,
                offset: Offset(0, ambientShadowOffsetY),
              ),
            if (effectiveContactShadowOpacity > 0)
              BoxShadow(
                color: contactShadowColor.withValues(
                  alpha: effectiveContactShadowOpacity.clamp(0.0, 1.0),
                ),
                blurRadius: contactShadowBlur,
                spreadRadius: 0,
                offset: Offset(0, contactShadowOffsetY),
              ),
          ],
        ),
        child: clippedSurface,
      ),
    );

    return MouseRegion(
      cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: isEnabled ? (_) => _setPressed(true) : null,
        onTapUp: isEnabled ? (_) => _setPressed(false) : null,
        onTapCancel: isEnabled ? () => _setPressed(false) : null,
        onTap: effectiveOnPressed,
        child: AnimatedScale(
          scale:
              isEnabled && _isPressed && !disableAnimations ? pressScale : 1.0,
          duration: disableAnimations
              ? Duration.zero
              : Duration(
                  milliseconds:
                      _isPressed ? pressDurationMs : releaseDurationMs,
                ),
          curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
          child: buttonBody,
        ),
      ),
    );
  }

  Widget _buildContent(
    TextStyle textStyle, {
    required Color foreground,
    required double iconGap,
    required double loaderStrokeWidth,
    required double iconSize,
    required bool isIconOnly,
  }) {
    final hasLabel = widget.label.trim().isNotEmpty;

    if (widget.isLoading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: isIconOnly ? iconSize : textStyle.fontSize,
            height: isIconOnly ? iconSize : textStyle.fontSize,
            child: CircularProgressIndicator(
              strokeWidth: loaderStrokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          ),
          if (hasLabel) ...[
            SizedBox(width: iconGap),
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
          ],
        ],
      );
    }

    if (isIconOnly) {
      final icon = widget.leadingIcon ?? widget.trailingIcon!;
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: IconTheme(
            data: IconThemeData(size: iconSize, color: foreground),
            child: icon,
          ),
        ),
      );
    }

    final children = <Widget>[];
    if (widget.leadingIcon != null) {
      children.add(
        IconTheme(
          data: IconThemeData(size: iconSize, color: foreground),
          child: widget.leadingIcon!,
        ),
      );
      if (hasLabel || widget.trailingIcon != null) {
        children.add(SizedBox(width: iconGap));
      }
    }
    if (hasLabel) {
      children.add(
        Flexible(
          fit: FlexFit.loose,
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
      );
    }
    if (widget.trailingIcon != null) {
      if (hasLabel || widget.leadingIcon != null) {
        children.add(SizedBox(width: iconGap));
      }
      children.add(
        IconTheme(
          data: IconThemeData(size: iconSize, color: foreground),
          child: widget.trailingIcon!,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  String _variantKey(FlawlessButtonVariant variant) {
    return switch (variant) {
      FlawlessButtonVariant.primary => 'primary',
      FlawlessButtonVariant.secondary => 'secondary',
      FlawlessButtonVariant.surface => 'surface',
      FlawlessButtonVariant.ghost => 'ghost',
      FlawlessButtonVariant.outline => 'outline',
      FlawlessButtonVariant.destructive => 'destructive',
      FlawlessButtonVariant.inverse => 'inverse',
    };
  }

  double _mapOpacity(Map<String, dynamic> map, String key, double fallback) {
    final v = map[key];
    return v is num ? v.toDouble() : fallback;
  }

  Map<String, dynamic> _optMap(
    FlawlessComponentPropertiesReader props,
    String key,
  ) {
    final v = props.value(key);
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return v.cast<String, dynamic>();
    return const <String, dynamic>{};
  }

  double _optDouble(
    FlawlessComponentPropertiesReader props,
    String key,
    double fallback,
  ) {
    final v = props.value(key);
    return v is num ? v.toDouble() : fallback;
  }

  int _optInt(
    FlawlessComponentPropertiesReader props,
    String key,
    int fallback,
  ) {
    final v = props.value(key);
    return v is int ? v : fallback;
  }

  double _radiusForToken(
    FlawlessButtonRadius token,
    Map<String, dynamic> radiiMap, {
    required double fallback,
  }) {
    final key = switch (token) {
      FlawlessButtonRadius.none => 'none',
      FlawlessButtonRadius.sm => 'sm',
      FlawlessButtonRadius.md => 'md',
      FlawlessButtonRadius.lg => 'lg',
      FlawlessButtonRadius.pill => 'pill',
    };

    final entry = radiiMap[key];
    if (entry is num) return entry.toDouble();
    return fallback;
  }

  _ResolvedGlassButtonColors _resolveColors(
    FlawlessButtonVariant variant,
    FlawlessColorScheme colors, {
    required Map<String, dynamic> colorsByVariant,
    required double outlineBorderWidth,
  }) {
    final key = _variantKey(variant);
    final entry = colorsByVariant[key];
    if (entry is Map) {
      final map = entry.cast<String, dynamic>();
      final background =
          _tokenColor(map['background'], fallback: Colors.transparent);
      final backgroundTop =
          _tokenColor(map['backgroundTop'], fallback: background);
      final backgroundBottom =
          _tokenColor(map['backgroundBottom'], fallback: background);
      final foreground = _tokenColor(
        map['foreground'],
        fallback: _hexToColor(colors.onSurface),
      );
      final borderColor =
          _tokenColor(map['border'], fallback: Colors.transparent);

      return _ResolvedGlassButtonColors(
        background: background,
        backgroundTop: backgroundTop,
        backgroundBottom: backgroundBottom,
        foreground: foreground,
        border: borderColor,
        borderWidth: outlineBorderWidth,
      );
    }

    final primary = _hexToColor(colors.primary);
    final secondary = _hexToColor(colors.secondary);
    final onSurface = _hexToColor(colors.onSurface);
    final surface = _hexToColor(colors.surface);

    return switch (variant) {
      FlawlessButtonVariant.secondary => _ResolvedGlassButtonColors(
          background: secondary,
          backgroundTop: secondary,
          backgroundBottom: secondary,
          foreground: _hexToColor(colors.onSecondary),
          border: secondary,
          borderWidth: outlineBorderWidth,
        ),
      FlawlessButtonVariant.ghost => _ResolvedGlassButtonColors(
          background: Colors.transparent,
          backgroundTop: Colors.transparent,
          backgroundBottom: Colors.transparent,
          foreground: primary,
          border: Colors.transparent,
          borderWidth: outlineBorderWidth,
        ),
      FlawlessButtonVariant.outline => _ResolvedGlassButtonColors(
          background: Colors.transparent,
          backgroundTop: Colors.transparent,
          backgroundBottom: Colors.transparent,
          foreground: primary,
          border: primary,
          borderWidth: outlineBorderWidth,
        ),
      FlawlessButtonVariant.destructive => _ResolvedGlassButtonColors(
          background: _hexToColor(colors.error),
          backgroundTop: _hexToColor(colors.error),
          backgroundBottom: _hexToColor(colors.error),
          foreground: _hexToColor(colors.onError),
          border: _hexToColor(colors.error),
          borderWidth: outlineBorderWidth,
        ),
      FlawlessButtonVariant.primary => _ResolvedGlassButtonColors(
          background: primary,
          backgroundTop: primary,
          backgroundBottom: primary,
          foreground: _hexToColor(colors.onPrimary),
          border: primary,
          borderWidth: outlineBorderWidth,
        ),
      FlawlessButtonVariant.surface => _ResolvedGlassButtonColors(
          background: surface,
          backgroundTop: surface,
          backgroundBottom: surface,
          foreground: onSurface,
          border: surface,
          borderWidth: outlineBorderWidth,
        ),
      FlawlessButtonVariant.inverse => _ResolvedGlassButtonColors(
          background: onSurface,
          backgroundTop: onSurface,
          backgroundBottom: onSurface,
          foreground: surface,
          border: onSurface,
          borderWidth: outlineBorderWidth,
        ),
    };
  }

  EdgeInsetsGeometry _paddingForSize(
    FlawlessButtonSize size,
    Map<String, dynamic> paddingMap,
  ) {
    final key = switch (size) {
      FlawlessButtonSize.sm => 'sm',
      FlawlessButtonSize.md => 'md',
      FlawlessButtonSize.lg => 'lg',
    };

    final entry = paddingMap[key];
    if (entry is Map) {
      final casted = entry.cast<String, dynamic>();
      final h = casted['h'];
      final v = casted['v'];
      if (h is num && v is num) {
        return EdgeInsets.symmetric(
          horizontal: h.toDouble(),
          vertical: v.toDouble(),
        );
      }
    }

    return EdgeInsets.zero;
  }

  EdgeInsetsGeometry _iconOnlyPaddingForSize(
    FlawlessButtonSize size,
    Map<String, dynamic> iconOnlyPaddingMap,
  ) {
    final key = switch (size) {
      FlawlessButtonSize.sm => 'sm',
      FlawlessButtonSize.md => 'md',
      FlawlessButtonSize.lg => 'lg',
    };

    final fallback = switch (size) {
      FlawlessButtonSize.sm => 6.0,
      FlawlessButtonSize.md => 8.0,
      FlawlessButtonSize.lg => 10.0,
    };

    final entry = iconOnlyPaddingMap[key];
    if (entry is num) return EdgeInsets.all(entry.toDouble());
    return EdgeInsets.all(fallback);
  }

  double _iconOnlySizeForSize(
    FlawlessButtonSize size,
    Map<String, dynamic> iconOnlySizeMap,
  ) {
    final key = switch (size) {
      FlawlessButtonSize.sm => 'sm',
      FlawlessButtonSize.md => 'md',
      FlawlessButtonSize.lg => 'lg',
    };

    final fallback = switch (size) {
      FlawlessButtonSize.sm => 18.0,
      FlawlessButtonSize.md => 20.0,
      FlawlessButtonSize.lg => 22.0,
    };

    final entry = iconOnlySizeMap[key];
    if (entry is num) return entry.toDouble();
    return fallback;
  }

  double _fontSizeForSize(double baseSize, FlawlessButtonSize size) {
    return switch (size) {
      FlawlessButtonSize.sm => baseSize - 2,
      FlawlessButtonSize.lg => baseSize + 2,
      FlawlessButtonSize.md => baseSize,
    };
  }

  Color _hexToColor(String hex) {
    var normalized = hex.replaceFirst('#', '');
    if (normalized.length == 6) {
      normalized = 'FF$normalized';
    }
    return Color(int.parse(normalized, radix: 16));
  }

  Color _tokenColor(Object? token, {required Color fallback}) {
    if (token is String) {
      if (token == 'transparent') return Colors.transparent;
      if (token.startsWith('#')) return _hexToColor(token);
    }
    return fallback;
  }
}

class _ResolvedGlassButtonColors {
  final Color background;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color foreground;
  final Color border;
  final double borderWidth;

  const _ResolvedGlassButtonColors({
    required this.background,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.foreground,
    required this.border,
    required this.borderWidth,
  });
}
