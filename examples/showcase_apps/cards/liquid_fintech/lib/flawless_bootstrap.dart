import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_glass_components/flawless_glass_components.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_material3_components/flawless_material3_components.dart';
import 'package:flawless_material3_theme/flawless_material3_theme.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';
import 'flawless_cow_screen.dart';
import 'flawless_active_theme.dart';

class FlawlessAppRoot extends StatefulWidget {
  const FlawlessAppRoot({super.key});

  @override
  State<FlawlessAppRoot> createState() => _FlawlessAppRootState();
}

class _FlawlessAppRootState extends State<FlawlessAppRoot> {
  late final FlawlessThemeController _controller;
  late final Material3DesignSystem _material3DesignSystem;
  late final GlassDesignSystem _glassDesignSystem;

  @override
  void initState() {
    super.initState();
    FlawlessGlass.register();
    FlawlessMaterial3.register();
    _controller = FlawlessThemeController(
      initialDesignSystemId: flawlessActiveTheme,
    );
    _material3DesignSystem = Material3DesignSystem();
    _glassDesignSystem = GlassDesignSystem();
  }

  FlawlessDesignSystem _resolveDesignSystem() {
    final activeId = _controller.designSystemId ?? flawlessActiveTheme;
    if (activeId == 'glass') {
      return _glassDesignSystem;
    }
    return _material3DesignSystem;
  }

  ThemeData _createTheme(Brightness brightness) {
    final activeId = _controller.designSystemId ?? flawlessActiveTheme;
    if (activeId == 'glass') {
      return createGlassTheme(
        designSystem: _glassDesignSystem,
        brightness: brightness,
      );
    }

    return createMaterial3Theme(
      designSystem: _material3DesignSystem,
      brightness: brightness,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlawlessThemeControllerProvider(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final activeSystem = _resolveDesignSystem();
          final lightTheme = _createTheme(Brightness.light);
          final darkTheme = _createTheme(Brightness.dark);
          final effectiveBrightness = switch (_controller.themeMode) {
            ThemeMode.dark => Brightness.dark,
            ThemeMode.light => Brightness.light,
            ThemeMode.system =>
              MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light,
          };
          final activeTheme = effectiveBrightness == Brightness.dark
              ? darkTheme
              : lightTheme;

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            themeMode: _controller.themeMode,
            themeAnimationDuration: Duration.zero,
            theme: lightTheme,
            darkTheme: darkTheme,
            builder: (context, child) {
              return FlawlessAnimatedTheme(
                designSystem: activeSystem,
                data: activeTheme,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const FlawlessCowScreen(),
          );
        },
      ),
    );
  }
}
