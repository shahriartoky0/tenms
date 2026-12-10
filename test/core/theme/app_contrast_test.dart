import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenms/core/theme/app_palette.dart';
import 'package:tenms/core/theme/app_theme.dart';

/// WCAG 2.x contrast ratio.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final MapEntry(key: mode, value: theme) in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    final scheme = theme.colorScheme;
    final palette = theme.extension<AppPalette>()!;

    group('$mode: small text meets WCAG AA (4.5:1)', () {
      test('primary text on the surface ("New", "Mark all read")', () {
        expect(
          _contrast(palette.primaryText, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('white text on a primary fill (selected chip, Retry)', () {
        expect(
          _contrast(scheme.onPrimary, palette.primaryFill),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('body and secondary text on the surface', () {
        expect(
          _contrast(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(palette.textSecondary, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
    });
  }
}
