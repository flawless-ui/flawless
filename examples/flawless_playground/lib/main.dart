import 'package:device_preview/device_preview.dart';
import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_glass_components/flawless_glass_components.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_material3_components/flawless_material3_components.dart';
import 'package:flawless_material3_theme/flawless_material3_theme.dart';
import 'package:flawless_neumorphic/flawless_neumorphic.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flawless_ui/flawless_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'src/launch_reveal.dart';
import 'src/motion_lab_tab.dart';
import 'src/multi_device_ir_tab.dart';
import 'src/onboarding_showcase_tab.dart';
import 'src/studio_catalog_tab.dart';

void main() {
  FlawlessGlass.register();
  FlawlessMaterial3.register();
  FlawlessNeumorphic.register();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const FlawlessPlaygroundApp(),
    ),
  );
}

/// Root widget for the flagship Flawless Interactive Playground.
class FlawlessPlaygroundApp extends StatefulWidget {
  /// Creates the Playground root app.
  const FlawlessPlaygroundApp({super.key});

  @override
  State<FlawlessPlaygroundApp> createState() => _FlawlessPlaygroundAppState();
}

class _FlawlessPlaygroundAppState extends State<FlawlessPlaygroundApp> {
  PlaygroundSystemChoice _choice = PlaygroundSystemChoice.glassFrosted;
  Brightness _brightness = Brightness.light;
  int _tabIndex = 0;

  double _blurSigma = 20.0;
  double _cornerRadius = 18.0;
  double _frostOpacity = 0.58;

  FlawlessDesignSystem _buildSystem(
    PlaygroundSystemChoice choice,
    Brightness brightness,
  ) {
    return switch (choice) {
      PlaygroundSystemChoice.glassFrosted =>
        GlassDesignSystem.frosted(brightness: brightness),
      PlaygroundSystemChoice.glassTranslucent =>
        GlassDesignSystem.translucent(brightness: brightness),
      PlaygroundSystemChoice.glassLiquid =>
        GlassDesignSystem.liquid(brightness: brightness),
      PlaygroundSystemChoice.material3 =>
        Material3DesignSystem(brightness: brightness),
      PlaygroundSystemChoice.neumorphic =>
        NeumorphicDesignSystem(brightness: brightness),
    };
  }

  FlawlessDesignSystem _resolveBaseSystem() =>
      _buildSystem(_choice, _brightness);

  ThemeData _resolveTheme(FlawlessDesignSystem system) {
    return switch (system) {
      GlassDesignSystem() => createGlassTheme(
          designSystem: system,
          brightness: _brightness,
        ),
      Material3DesignSystem() => createMaterial3Theme(
          designSystem: system,
          brightness: _brightness,
        ),
      NeumorphicDesignSystem() => createNeumorphicTheme(
          designSystem: system,
          brightness: _brightness,
        ),
      _ => createFlawlessThemeData(
          designSystem: system,
          brightness: _brightness,
        ),
    };
  }

  void _onChoiceChanged(PlaygroundSystemChoice choice) {
    final nextSystem = _buildSystem(choice, _brightness);
    setState(() {
      _choice = choice;
      _blurSigma = nextSystem.tokens.surface.blurSigma;
      _cornerRadius = nextSystem.tokens.radius.md;
      _frostOpacity = nextSystem.tokens.surface.fillTopOpacity;
    });
  }

  void _toggleBrightness() {
    final nextBrightness =
        _brightness == Brightness.light ? Brightness.dark : Brightness.light;
    final nextSystem = _buildSystem(_choice, nextBrightness);
    setState(() {
      _brightness = nextBrightness;
      _frostOpacity = nextSystem.tokens.surface.fillTopOpacity;
    });
  }

  @override
  Widget build(BuildContext context) {
    final baseSystem = _resolveBaseSystem();
    final themeData = _resolveTheme(baseSystem);
    final overriddenTokens = baseSystem.tokens.copyWith(
      radius: baseSystem.tokens.radius.copyWith(
        md: _cornerRadius,
        lg: (_cornerRadius + 6).clamp(8.0, 36.0),
        xl: (_cornerRadius + 10).clamp(10.0, 40.0),
      ),
      surface: baseSystem.tokens.surface.copyWith(
        blurSigma: _blurSigma,
        fillTopOpacity: _frostOpacity,
        fillBottomOpacity: (_frostOpacity - 0.16).clamp(0.10, 0.90),
      ),
    );

    final pages = [
      OnboardingShowcaseTab(onCompleted: () => setState(() => _tabIndex = 1)),
      StudioCatalogTab(
        activeChoice: _choice,
        onChoiceChanged: _onChoiceChanged,
        brightness: _brightness,
        onToggleBrightness: _toggleBrightness,
        blurSigma: _blurSigma,
        onBlurSigmaChanged: (v) => setState(() => _blurSigma = v),
        cornerRadius: _cornerRadius,
        onCornerRadiusChanged: (v) => setState(() => _cornerRadius = v),
        frostOpacity: _frostOpacity,
        onFrostOpacityChanged: (v) => setState(() => _frostOpacity = v),
      ),
      const MultiDeviceIrTab(),
      const MotionLabTab(),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flawless Playground',
      locale: DevicePreview.locale(context),
      themeAnimationDuration: Duration.zero,
      theme: themeData,
      builder: (context, child) {
        final themed = FlawlessAnimatedTheme(
          designSystem: baseSystem,
          data: themeData,
          child: Builder(
            builder: (ctx) => FlawlessTheme(
              designSystem:
                  FlawlessTheme.maybeDesignSystemOf(ctx) ?? baseSystem,
              tokens: overriddenTokens,
              morphData: FlawlessTheme.maybeMorphOf(ctx),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
        return DevicePreview.appBuilder(context, themed);
      },
      home: FlawlessLaunchReveal(
        child: _PlaygroundShell(
          tabIndex: _tabIndex,
          onTabChanged: (i) => setState(() => _tabIndex = i),
          body: pages[_tabIndex],
        ),
      ),
    );
  }
}

class _PlaygroundShell extends StatelessWidget {
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final Widget body;

  const _PlaygroundShell({
    required this.tabIndex,
    required this.onTabChanged,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bg, Color.lerp(bg, cs.onSurface, 0.03)!, bg],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.layers_rounded,
                        size: 18,
                        color: cs.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Flawless Playground',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: cs.onSurface,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FlawlessBottomNavBar(
        items: [
          FlawlessBottomNavItem(
            iconCodePoint: Icons.auto_awesome_rounded.codePoint,
            label: 'Onboard',
          ),
          FlawlessBottomNavItem(
            iconCodePoint: Icons.widgets_rounded.codePoint,
            label: 'Blocks',
          ),
          FlawlessBottomNavItem(
            iconCodePoint: Icons.devices_rounded.codePoint,
            label: 'Devices',
          ),
          FlawlessBottomNavItem(
            iconCodePoint: Icons.animation_rounded.codePoint,
            label: 'Motion',
          ),
        ],
        currentIndex: tabIndex,
        onChanged: onTabChanged,
      ),
    );
  }
}
