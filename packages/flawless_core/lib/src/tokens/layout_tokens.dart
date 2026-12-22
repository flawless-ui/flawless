/// Typed responsive breakpoint, form-factor, and density tokens.
library;

/// Target device form factors supported by Flawless layouts.
enum FlawlessDeviceFormFactor {
  /// Wearable display (e.g., smartwatch).
  watch,

  /// Handheld smartphone display.
  phone,

  /// Tablet or mid-sized slate display.
  tablet,

  /// Wide desktop or web viewport.
  desktop,

  /// Compact closed foldable cover display.
  foldableCompact,

  /// Expanded dual-pane foldable display.
  foldableExpanded,
}

/// Visual spacing density preset for multi-device ergonomics.
enum FlawlessDensity {
  /// Tighter spacing for data-dense desktop tables or compact wearables.
  compact,

  /// Default balanced spacing across mobile and desktop.
  comfortable,

  /// Generous breathing room for editorial or touch-first layouts.
  spacious;

  /// Numeric multiplier applied to base spacing/padding tokens.
  double get scaleFactor {
    return switch (this) {
      FlawlessDensity.compact => 0.85,
      FlawlessDensity.comfortable => 1.0,
      FlawlessDensity.spacious => 1.15,
    };
  }
}

/// Width breakpoints used to resolve [FlawlessDeviceFormFactor].
class FlawlessBreakpointScale {
  /// Maximum viewport width treated as a wearable watch display.
  final double watchMaxWidth;

  /// Maximum viewport width treated as a phone display.
  final double phoneMaxWidth;

  /// Maximum viewport width treated as a tablet display.
  final double tabletMaxWidth;

  /// Minimum viewport width treated as a desktop display.
  final double desktopMinWidth;

  /// Creates a breakpoint scale.
  const FlawlessBreakpointScale({
    required this.watchMaxWidth,
    required this.phoneMaxWidth,
    required this.tabletMaxWidth,
    required this.desktopMinWidth,
  });

  /// Standard multi-device breakpoint scale.
  static const FlawlessBreakpointScale standard = FlawlessBreakpointScale(
    watchMaxWidth: 260,
    phoneMaxWidth: 599,
    tabletMaxWidth: 1023,
    desktopMinWidth: 1024,
  );

  /// Resolves the appropriate [FlawlessDeviceFormFactor] for [width].
  FlawlessDeviceFormFactor resolveFormFactor(double width) {
    if (width <= watchMaxWidth) return FlawlessDeviceFormFactor.watch;
    if (width <= phoneMaxWidth) return FlawlessDeviceFormFactor.phone;
    if (width <= tabletMaxWidth) return FlawlessDeviceFormFactor.tablet;
    return FlawlessDeviceFormFactor.desktop;
  }

  /// Returns a copy with the specified values replaced.
  FlawlessBreakpointScale copyWith({
    double? watchMaxWidth,
    double? phoneMaxWidth,
    double? tabletMaxWidth,
    double? desktopMinWidth,
  }) {
    return FlawlessBreakpointScale(
      watchMaxWidth: watchMaxWidth ?? this.watchMaxWidth,
      phoneMaxWidth: phoneMaxWidth ?? this.phoneMaxWidth,
      tabletMaxWidth: tabletMaxWidth ?? this.tabletMaxWidth,
      desktopMinWidth: desktopMinWidth ?? this.desktopMinWidth,
    );
  }

  /// Serializes this breakpoint scale to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'watchMaxWidth': watchMaxWidth,
        'phoneMaxWidth': phoneMaxWidth,
        'tabletMaxWidth': tabletMaxWidth,
        'desktopMinWidth': desktopMinWidth,
      };

  /// Deserializes a [FlawlessBreakpointScale] from a JSON map.
  factory FlawlessBreakpointScale.fromJson(Map<String, dynamic> json) {
    return FlawlessBreakpointScale(
      watchMaxWidth: (json['watchMaxWidth'] as num).toDouble(),
      phoneMaxWidth: (json['phoneMaxWidth'] as num).toDouble(),
      tabletMaxWidth: (json['tabletMaxWidth'] as num).toDouble(),
      desktopMinWidth: (json['desktopMinWidth'] as num).toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FlawlessBreakpointScale &&
          watchMaxWidth == other.watchMaxWidth &&
          phoneMaxWidth == other.phoneMaxWidth &&
          tabletMaxWidth == other.tabletMaxWidth &&
          desktopMinWidth == other.desktopMinWidth;

  @override
  int get hashCode => Object.hash(
        watchMaxWidth,
        phoneMaxWidth,
        tabletMaxWidth,
        desktopMinWidth,
      );
}
