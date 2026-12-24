import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../registry/component_props.dart';
import 'surface_chrome.dart';

bool _isReducedMotion(BuildContext context) {
  return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

SpringSimulation _springSim(FlawlessSpringSpec spec, double start, double end) {
  return SpringSimulation(
    SpringDescription(
      mass: spec.mass,
      stiffness: spec.stiffness,
      damping: spec.damping,
    ),
    start,
    end,
    0.0,
    tolerance: const Tolerance(distance: 0.001, velocity: 0.001),
  );
}

/// Token-driven adaptive text input field.
class FlawlessDefaultTextField extends StatelessWidget {
  /// Rendering properties.
  final FlawlessTextFieldProps props;

  /// Creates a default adaptive text field.
  const FlawlessDefaultTextField({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final textTheme = Theme.of(context).textTheme;
    final hasError = props.errorText != null && props.errorText!.isNotEmpty;
    final radius = BorderRadius.circular(tokens.radius.md);

    final field = TextField(
      controller: props.controller,
      obscureText: props.obscureText,
      enabled: props.enabled,
      onChanged: props.onChanged,
      onSubmitted: props.onSubmitted,
      style: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
      decoration: InputDecoration(
        labelText: props.label,
        hintText: props.hintText,
        prefixIcon: props.prefixIcon,
        suffixIcon: props.suffixIcon,
        border: props.variant == FlawlessTextFieldVariant.underlined
            ? UnderlineInputBorder(
                borderSide: BorderSide(
                  color: hasError
                      ? cs.error
                      : cs.onSurface.withValues(alpha: 0.22),
                ),
              )
            : InputBorder.none,
        contentPadding: EdgeInsets.symmetric(
          horizontal: props.variant == FlawlessTextFieldVariant.underlined
              ? 4
              : tokens.radius.md + 2,
          vertical: tokens.radius.md + 2,
        ),
      ),
    );

    final surface = props.variant == FlawlessTextFieldVariant.underlined
        ? field
        : FlawlessAdaptiveSurface(
            borderRadius: radius,
            highlighted: hasError,
            child: field,
          );

    final caption = hasError ? props.errorText : props.helperText;
    if (caption == null || caption.isEmpty) return surface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        surface,
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            caption,
            style: textTheme.bodySmall?.copyWith(
              color: hasError ? cs.error : cs.onSurface.withValues(alpha: 0.62),
            ),
          ),
        ),
      ],
    );
  }
}

/// Spring-driven adaptive binary switch respecting reduced motion.
class FlawlessDefaultSwitch extends StatefulWidget {
  /// Rendering properties.
  final FlawlessSwitchProps props;

  /// Creates a default adaptive switch.
  const FlawlessDefaultSwitch({super.key, required this.props});

  @override
  State<FlawlessDefaultSwitch> createState() => _FlawlessDefaultSwitchState();
}

class _FlawlessDefaultSwitchState extends State<FlawlessDefaultSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.props.value ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant FlawlessDefaultSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.props.value != oldWidget.props.value) {
      final target = widget.props.value ? 1.0 : 0.0;
      if (_isReducedMotion(context)) {
        _controller.stop();
        _controller.value = target;
      } else {
        final spec = FlawlessTheme.tokensOf(context).motion.springSnappy;
        _controller.animateWith(_springSim(spec, _controller.value, target));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final enabled = widget.props.onChanged != null;

    final track = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final clamped = t.clamp(0.0, 1.0);
          final trackColor = Color.lerp(
            cs.onSurface.withValues(alpha: 0.14),
            cs.primary,
            clamped,
          )!;
          final thumbColor = Color.lerp(
            cs.surface,
            cs.onPrimary,
            clamped,
          )!;

          return Container(
            width: 52,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: trackColor,
              borderRadius: BorderRadius.circular(tokens.radius.full),
              border: Border.all(
                color:
                    cs.onSurface.withValues(alpha: clamped > 0.5 ? 0.0 : 0.1),
              ),
            ),
            child: Align(
              alignment: Alignment(-1.0 + 2.0 * clamped, 0.0),
              child: Transform.translate(
                offset: Offset((t - clamped) * 14.0, 0),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: thumbColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: cs.shadow.withValues(alpha: 0.14),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    final control = Semantics(
      toggled: widget.props.value,
      enabled: enabled,
      label: widget.props.semanticLabel ?? widget.props.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap:
            enabled ? () => widget.props.onChanged!(!widget.props.value) : null,
        child: Opacity(
          opacity: enabled ? tokens.opacity.opaque : tokens.opacity.disabled,
          child: widget.props.label == null
              ? track
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    track,
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.props.label!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: cs.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );

    return control;
  }
}

/// Spring-driven adaptive checkbox respecting reduced motion.
class FlawlessDefaultCheckbox extends StatefulWidget {
  /// Rendering properties.
  final FlawlessCheckboxProps props;

  /// Creates a default adaptive checkbox.
  const FlawlessDefaultCheckbox({super.key, required this.props});

  @override
  State<FlawlessDefaultCheckbox> createState() =>
      _FlawlessDefaultCheckboxState();
}

class _FlawlessDefaultCheckboxState extends State<FlawlessDefaultCheckbox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.props.value ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant FlawlessDefaultCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.props.value != oldWidget.props.value) {
      final target = widget.props.value ? 1.0 : 0.0;
      if (_isReducedMotion(context)) {
        _controller.stop();
        _controller.value = target;
      } else {
        final spec = FlawlessTheme.tokensOf(context).motion.springBouncy;
        _controller.animateWith(_springSim(spec, _controller.value, target));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final enabled = widget.props.onChanged != null;

    final box = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final clamped = t.clamp(0.0, 1.0);
          return Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Color.lerp(cs.surface, cs.primary, clamped),
              borderRadius: BorderRadius.circular(
                (tokens.radius.xs + 3).clamp(4.0, 10.0),
              ),
              border: Border.all(
                color: Color.lerp(
                  cs.onSurface.withValues(alpha: 0.28),
                  cs.primary,
                  clamped,
                )!,
                width: 1.5,
              ),
            ),
            child: Center(
              child: Transform.scale(
                scale: t.clamp(0.0, 1.25),
                child: Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: cs.onPrimary.withValues(alpha: clamped),
                ),
              ),
            ),
          );
        },
      ),
    );

    return Semantics(
      checked: widget.props.value,
      enabled: enabled,
      label: widget.props.semanticLabel ?? widget.props.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap:
            enabled ? () => widget.props.onChanged!(!widget.props.value) : null,
        child: Opacity(
          opacity: enabled ? tokens.opacity.opaque : tokens.opacity.disabled,
          child: widget.props.label == null
              ? box
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    box,
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.props.label!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: cs.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Token-driven selectable and dismissible pill chip.
class FlawlessDefaultChip extends StatelessWidget {
  /// Rendering properties.
  final FlawlessChipProps props;

  /// Creates a default adaptive chip.
  const FlawlessDefaultChip({super.key, required this.props});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final selected = props.selected;
    final fg = selected ? cs.onPrimary : cs.onSurface;
    final radius = BorderRadius.circular(tokens.radius.full);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (props.leadingIcon != null) ...[
          IconTheme(
            data: IconThemeData(size: 16, color: fg),
            child: props.leadingIcon!,
          ),
          const SizedBox(width: 6),
        ],
        Text(
          props.label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
        ),
        if (props.onDeleted != null) ...[
          const SizedBox(width: 6),
          GestureDetector(
            onTap: props.onDeleted,
            child: Icon(Icons.close_rounded, size: 15, color: fg),
          ),
        ],
      ],
    );

    final chipBody = selected
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: content,
            ),
          )
        : FlawlessAdaptiveSurface(
            borderRadius: radius,
            enableBlur: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: content,
          );

    return Semantics(
      selected: selected,
      button: props.onPressed != null,
      label: props.label,
      child: GestureDetector(
        onTap: props.onPressed,
        child: chipBody,
      ),
    );
  }
}

/// Token-driven clearable search pill bar.
class FlawlessDefaultSearchBar extends StatefulWidget {
  /// Rendering properties.
  final FlawlessSearchBarProps props;

  /// Creates a default adaptive search bar.
  const FlawlessDefaultSearchBar({super.key, required this.props});

  @override
  State<FlawlessDefaultSearchBar> createState() =>
      _FlawlessDefaultSearchBarState();
}

class _FlawlessDefaultSearchBarState extends State<FlawlessDefaultSearchBar> {
  late TextEditingController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.props.controller != null) {
      _controller = widget.props.controller!;
    } else {
      _controller = TextEditingController();
      _ownsController = true;
    }
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final hasText = _controller.text.isNotEmpty;

    return FlawlessAdaptiveSurface(
      borderRadius: BorderRadius.circular(tokens.radius.full),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 20,
            color: cs.onSurface.withValues(alpha: 0.56),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.props.onChanged,
              onSubmitted: widget.props.onSubmitted,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface,
                  ),
              decoration: InputDecoration(
                hintText: widget.props.hintText,
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          if (hasText)
            IconButton(
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              tooltip: 'Clear search',
              onPressed: () {
                _controller.clear();
                widget.props.onChanged?.call('');
                widget.props.onClear?.call();
              },
              icon: Icon(
                Icons.close_rounded,
                color: cs.onSurface.withValues(alpha: 0.65),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sliding spring-indicator segmented pill tabs.
class FlawlessDefaultTabs extends StatefulWidget {
  /// Rendering properties.
  final FlawlessTabsProps props;

  /// Creates default adaptive segmented tabs.
  const FlawlessDefaultTabs({super.key, required this.props});

  @override
  State<FlawlessDefaultTabs> createState() => _FlawlessDefaultTabsState();
}

class _FlawlessDefaultTabsState extends State<FlawlessDefaultTabs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(
      vsync: this,
      value: widget.props.selectedIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant FlawlessDefaultTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.props.selectedIndex != oldWidget.props.selectedIndex) {
      final target = widget.props.selectedIndex.toDouble();
      if (_isReducedMotion(context)) {
        _controller.stop();
        _controller.value = target;
      } else {
        final spec = FlawlessTheme.tokensOf(context).motion.springSnappy;
        _controller.animateWith(_springSim(spec, _controller.value, target));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.props.tabs;
    if (tabs.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final outerRadius = BorderRadius.circular(tokens.radius.full);

    return FlawlessAdaptiveSurface(
      borderRadius: outerRadius,
      enableBlur: false,
      padding: const EdgeInsets.all(4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const minSegmentWidth = 84.0;
          final needsScroll =
              constraints.maxWidth / tabs.length < minSegmentWidth;
          final segmentWidth = needsScroll
              ? minSegmentWidth
              : constraints.maxWidth / tabs.length;
          final totalWidth = segmentWidth * tabs.length;

          final content = SizedBox(
            width: totalWidth,
            height: 38,
            child: Stack(
              children: [
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final maxOffset =
                          (tabs.length - 1).clamp(0, tabs.length).toDouble();
                      final indexPos = _controller.value.clamp(0.0, maxOffset);
                      return Transform.translate(
                        offset: Offset(indexPos * segmentWidth, 0),
                        child: Container(
                          width: segmentWidth,
                          height: 38,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: outerRadius,
                            boxShadow: [
                              BoxShadow(
                                color: cs.shadow.withValues(alpha: 0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      SizedBox(
                        width: segmentWidth,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.props.onChanged(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Center(
                              child: Text(
                                tabs[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      fontWeight:
                                          i == widget.props.selectedIndex
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                      color: i == widget.props.selectedIndex
                                          ? cs.onPrimary
                                          : cs.onSurface.withValues(
                                              alpha: 0.68,
                                            ),
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );

          if (!needsScroll) return content;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: content,
          );
        },
      ),
    );
  }
}

/// Token-driven linear progress bar, circular ring, and shimmer skeleton.
class FlawlessDefaultProgress extends StatefulWidget {
  /// Rendering properties.
  final FlawlessProgressProps props;

  /// Creates a default adaptive progress indicator.
  const FlawlessDefaultProgress({super.key, required this.props});

  @override
  State<FlawlessDefaultProgress> createState() =>
      _FlawlessDefaultProgressState();
}

class _FlawlessDefaultProgressState extends State<FlawlessDefaultProgress>
    with SingleTickerProviderStateMixin {
  AnimationController? _shimmerController;

  @override
  void initState() {
    super.initState();
    if (widget.props.variant == FlawlessProgressVariant.skeleton) {
      _shimmerController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = _shimmerController;
    if (controller != null) {
      if (_isReducedMotion(context)) {
        controller.stop();
        controller.value = 0.5;
      } else if (!controller.isAnimating) {
        controller.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _shimmerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = FlawlessTheme.tokensOf(context);
    final label = widget.props.semanticLabel;

    final widgetBody = switch (widget.props.variant) {
      FlawlessProgressVariant.linear => ClipRRect(
          borderRadius: BorderRadius.circular(tokens.radius.full),
          child: SizedBox(
            height: 8,
            child: LinearProgressIndicator(
              value: widget.props.value,
              backgroundColor: cs.onSurface.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
            ),
          ),
        ),
      FlawlessProgressVariant.circular => SizedBox(
          width: widget.props.size ?? 44,
          height: widget.props.size ?? 44,
          child: CircularProgressIndicator(
            value: widget.props.value,
            strokeWidth: 4.5,
            strokeCap: StrokeCap.round,
            backgroundColor: cs.onSurface.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
          ),
        ),
      FlawlessProgressVariant.skeleton => _buildSkeleton(cs, tokens),
    };

    if (label == null || label.isEmpty) return widgetBody;
    return Semantics(label: label, child: widgetBody);
  }

  Widget _buildSkeleton(ColorScheme cs, FlawlessDesignTokens tokens) {
    final height = widget.props.size ?? 16.0;
    final width = widget.props.width;
    final radius = BorderRadius.circular(tokens.radius.sm);
    final controller = _shimmerController;

    if (controller == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: cs.onSurface.withValues(alpha: 0.09),
          borderRadius: radius,
        ),
      );
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final alpha = 0.06 + (0.09 * controller.value);
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: cs.onSurface.withValues(alpha: alpha),
              borderRadius: radius,
            ),
          );
        },
      ),
    );
  }
}
