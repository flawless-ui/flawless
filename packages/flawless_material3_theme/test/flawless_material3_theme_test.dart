import 'package:flawless_core/flawless_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flawless_material3_theme/flawless_material3_theme.dart';
import 'package:flawless_theme/flawless_theme.dart';

void main() {
  group('Material3DesignSystem', () {
    final designSystem = Material3DesignSystem();

    test('primary color is correct', () {
      expect(designSystem.colorScheme.primary, '#0B0F1A');
    });

    test('button border radius is correct', () {
      expect(
          designSystem
              .componentProperties['button']?.properties['borderRadius'],
          12.0);
    });

    test('exposes stable id and serializable solid tokens', () {
      expect(designSystem.id, 'material3');
      expect(
        designSystem.tokens.surface.treatment,
        FlawlessSurfaceTreatment.solid,
      );
      expect(
        FlawlessDesignTokens.fromJson(designSystem.tokens.toJson()),
        equals(designSystem.tokens),
      );
    });

    test('dark mode exposes dark color, button, and surface tokens', () {
      const dark = Material3DesignSystem(brightness: Brightness.dark);

      expect(dark.colorScheme.background, '#111318');
      expect(dark.colorScheme.surface, '#1B1F27');
      expect(dark.colorScheme.primary, '#F1F5F9');
      expect(dark.tokens.surface.fillColor, '#1B1F27');
      final buttonColors =
          dark.componentProperties['button']?.properties['colors'] as Map;
      final primary = buttonColors['primary'] as Map;
      expect(primary['background'], '#F1F5F9');
      expect(primary['foreground'], '#0F172A');
      expect(
        FlawlessDesignTokens.fromJson(dark.tokens.toJson()),
        equals(dark.tokens),
      );
    });
  });

  group('FlawlessThemeExtension', () {
    final ext1 = FlawlessThemeExtension(designSystem: Material3DesignSystem());
    final ext2 = FlawlessThemeExtension(designSystem: Material3DesignSystem());

    test('copyWith returns new instance', () {
      final ext3 = ext1.copyWith();
      expect(ext3, isA<FlawlessThemeExtension>());
    });

    test('lerp returns correct instance', () {
      expect(ext1.lerp(ext2, 0.0), ext1);
      expect(ext1.lerp(ext2, 1.0), ext2);
    });
  });
}
