import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}


void main() {
  const palettes = {'light': WmColors.light, 'dark': WmColors.dark};

  palettes.forEach((name, c) {
    test('$name palette meets WCAG AA', () {
      for (final background in [c.background, c.surface]) {
        for (final text in [
          c.primary,
          c.textPrimary,
          c.textSecondary,
          c.success,
          c.warning,
          c.error,
        ]) {
          expect(contrast(text, background), greaterThanOrEqualTo(4.5));
        }
      }
      expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      expect(
        contrast(c.onPrimary, c.primaryPressed),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}