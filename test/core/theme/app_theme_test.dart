import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/theme/app_palette.dart';
import 'package:tenms/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    test('both modes register AppPalette', () {
      expect(light.extension<AppPalette>(), AppPalette.light);
      expect(dark.extension<AppPalette>(), AppPalette.dark);
    });

    test('brand primary follows the brief in both modes', () {
      expect(light.colorScheme.primary, const Color(0xFF0891B2));
      expect(dark.colorScheme.primary, const Color(0xFF0891B2));
    });

    test('scaffold backgrounds match Figma', () {
      expect(light.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
      expect(dark.scaffoldBackgroundColor, const Color(0xFF0F1416));
    });

    test('screen title is Lexend 700 28 with Figma ink', () {
      final title = light.textTheme.headlineMedium!;
      expect(title.fontFamily, 'Lexend');
      expect(title.fontSize, 28);
      expect(title.fontWeight, FontWeight.w700);
      expect(title.color, const Color(0xFF0F2530));
      expect(title.fontFamilyFallback, contains('NotoSansBengali'));
    });

    test('card meta is Inter 400 13', () {
      final meta = dark.textTheme.bodySmall!;
      expect(meta.fontFamily, 'Inter');
      expect(meta.fontSize, 13);
      expect(meta.fontWeight, FontWeight.w400);
    });
  });
}
