import 'package:flawless_core/flawless_core.dart';
import 'package:flawless_glass_theme/flawless_glass_theme.dart';
import 'package:flawless_theme/flawless_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'createGlassTheme adds FlawlessThemeExtension with the provided design system',
      () {
    final designSystem = GlassDesignSystem();

    final theme = createGlassTheme(designSystem: designSystem);

    final ext =
        theme.extensions[FlawlessThemeExtension] as FlawlessThemeExtension?;
    expect(ext, isNotNull);
    expect(identical(ext!.designSystem, designSystem), true);
  });

  test(
      'createGlassTheme uses the design system background as scaffoldBackgroundColor',
      () {
    final designSystem = GlassDesignSystem();

    final theme = createGlassTheme(designSystem: designSystem);

    final hex = designSystem.colorScheme.background.replaceFirst('#', '');
    final intColor = int.parse('FF$hex', radix: 16);
    expect(theme.scaffoldBackgroundColor, Color(intColor));
  });

  test(
      'GlassCardComponentProperties provides optical surface and shadow tokens',
      () {
    final props = GlassCardComponentProperties().properties;

    expect(props['tintTopOpacity'], inInclusiveRange(0.0, 1.0));
    expect(props['tintBottomOpacity'], inInclusiveRange(0.0, 1.0));
    expect(props['specularTopOpacity'], inInclusiveRange(0.0, 1.0));
    expect(props['specularBottomOpacity'], inInclusiveRange(0.0, 1.0));
    expect(props['ambientShadowOpacity'], inInclusiveRange(0.0, 1.0));
    expect(props['contactShadowOpacity'], inInclusiveRange(0.0, 1.0));
    expect(props['pressScale'], inInclusiveRange(0.8, 1.0));
    expect(props['glassBlurSigma'], greaterThan(0));
  });

  test(
      'GlassButtonComponentProperties provides bounded blur and tactile tokens',
      () {
    final props = GlassButtonComponentProperties().properties;

    expect(props['glassBlurSigma'], lessThanOrEqualTo(24.0));
    expect(props['pressScale'], inInclusiveRange(0.8, 1.0));
    expect(props['pressDurationMs'], greaterThan(0));
    expect(props['releaseDurationMs'], greaterThan(0));
    expect(props['variantSpecularTopOpacity'], isA<Map<String, dynamic>>());
    expect(props['variantContactShadowOpacity'], isA<Map<String, dynamic>>());
    expect(props['iconOnlyPadding'], isA<Map<String, dynamic>>());
    expect(props['iconOnlySize'], isA<Map<String, dynamic>>());
  });

  test('GlassDesignSystem exposes stable id and serializable frosted tokens',
      () {
    final ds = GlassDesignSystem();

    expect(ds.id, 'glass');
    expect(ds.tokens.surface.treatment, FlawlessSurfaceTreatment.frosted);
    expect(
      FlawlessDesignTokens.fromJson(ds.tokens.toJson()),
      equals(ds.tokens),
    );
  });

  test('GlassDesignSystem supports frosted, translucent, and liquid presets',
      () {
    const frosted = GlassDesignSystem.frosted();
    const translucent = GlassDesignSystem.translucent();
    const liquid = GlassDesignSystem.liquid();

    expect(frosted.tokens.surface.treatment, FlawlessSurfaceTreatment.frosted);
    expect(
      translucent.tokens.surface.treatment,
      FlawlessSurfaceTreatment.translucent,
    );
    expect(liquid.tokens.surface.treatment, FlawlessSurfaceTreatment.liquid);
    expect(
      translucent.tokens.surface.blurSigma,
      lessThan(frosted.tokens.surface.blurSigma),
    );
    expect(
      frosted.tokens.surface.blurSigma,
      lessThan(liquid.tokens.surface.blurSigma),
    );
  });

  test('GlassDesignSystem dark mode exposes dark color and surface tokens', () {
    const darkFrosted = GlassDesignSystem.frosted(brightness: Brightness.dark);
    const darkLiquid = GlassDesignSystem.liquid(brightness: Brightness.dark);

    expect(darkFrosted.colorScheme.background, '#0E1117');
    expect(darkFrosted.colorScheme.surface, '#1A202C');
    expect(darkFrosted.colorScheme.primary, '#F8FAFC');
    expect(
      darkFrosted.componentProperties['card']?.properties['tintColor'],
      '#1E2534',
    );
    expect(darkFrosted.tokens.surface.fillColor, '#1E2534');
    expect(darkLiquid.tokens.surface.blurSigma, 28.0);
    expect(
      darkLiquid.tokens.surface.specularRim!.topOpacity,
      greaterThan(darkFrosted.tokens.surface.specularRim!.topOpacity),
    );
    expect(
      FlawlessDesignTokens.fromJson(darkFrosted.tokens.toJson()),
      equals(darkFrosted.tokens),
    );
  });
}
