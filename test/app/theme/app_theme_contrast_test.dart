import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme/app_colors.dart';
import 'package:notice_board/app/theme/app_spacing.dart';
import 'package:notice_board/app/theme/app_theme.dart';

/// WCAG 2.x relative luminance of an sRGB colour.
double _luminance(Color color) {
  double linear(double channel) => channel <= 0.03928
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(color.r) +
      0.7152 * linear(color.g) +
      0.0722 * linear(color.b);
}

/// WCAG 2.x contrast ratio, from 1 (identical) to 21 (black on white).
double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

typedef _Pair = ({
  String name,
  Color Function(ColorScheme) foreground,
  Color Function(ColorScheme) background,
});

_Pair _pair(
  String name,
  Color Function(ColorScheme) foreground,
  Color Function(ColorScheme) background,
) => (name: name, foreground: foreground, background: background);

/// Every text/background pair the app uses. Text needs 4.5:1.
final List<_Pair> _textPairs = <_Pair>[
  _pair('onSurface on surface', (s) => s.onSurface, (s) => s.surface),
  _pair(
    'onSurfaceVariant on surface',
    (s) => s.onSurfaceVariant,
    (s) => s.surface,
  ),
  _pair(
    'onSurface on surfaceContainer (card)',
    (s) => s.onSurface,
    (s) => s.surfaceContainer,
  ),
  _pair(
    'onSurfaceVariant on surfaceContainer (card)',
    (s) => s.onSurfaceVariant,
    (s) => s.surfaceContainer,
  ),
  _pair('primary on surface', (s) => s.primary, (s) => s.surface),
  _pair(
    'primary on surfaceContainer',
    (s) => s.primary,
    (s) => s.surfaceContainer,
  ),
  _pair('onPrimary on primary', (s) => s.onPrimary, (s) => s.primary),
  _pair(
    'onPrimaryContainer on primaryContainer',
    (s) => s.onPrimaryContainer,
    (s) => s.primaryContainer,
  ),
  _pair(
    'primary on primaryContainer',
    (s) => s.primary,
    (s) => s.primaryContainer,
  ),
  _pair('onSecondary on secondary', (s) => s.onSecondary, (s) => s.secondary),
  _pair('secondary on surface', (s) => s.secondary, (s) => s.surface),
  _pair('error on surface', (s) => s.error, (s) => s.surface),
  _pair('onError on error', (s) => s.onError, (s) => s.error),
  _pair(
    'onErrorContainer on errorContainer',
    (s) => s.onErrorContainer,
    (s) => s.errorContainer,
  ),
  _pair(
    'onInverseSurface on inverseSurface (snackbar text)',
    (s) => s.onInverseSurface,
    (s) => s.inverseSurface,
  ),
  _pair(
    'inversePrimary on inverseSurface (snackbar Retry)',
    (s) => s.inversePrimary,
    (s) => s.inverseSurface,
  ),
];

/// Borders and other graphics that carry meaning need 3:1.
final List<_Pair> _graphicPairs = <_Pair>[
  _pair('outline on surface', (s) => s.outline, (s) => s.surface),
  _pair(
    'onSurfaceVariant on surfaceContainerHighest (read card icon tile)',
    (s) => s.onSurfaceVariant,
    (s) => s.surfaceContainerHighest,
  ),
  _pair(
    'primary border on primaryContainer (unread card)',
    (s) => s.primary,
    (s) => s.primaryContainer,
  ),
  _pair(
    'outline on surfaceContainer',
    (s) => s.outline,
    (s) => s.surfaceContainer,
  ),
];

void main() {
  final schemes = <String, ColorScheme>{
    'light': AppColors.light,
    'dark': AppColors.dark,
  };

  group('contrastRatio', () {
    test('black on white is 21:1', () {
      expect(
        contrastRatio(const Color(0xFF000000), const Color(0xFFFFFFFF)),
        closeTo(21, 0.001),
      );
    });

    test('a colour on itself is 1:1', () {
      expect(
        contrastRatio(const Color(0xFF0891B2), const Color(0xFF0891B2)),
        closeTo(1, 0.001),
      );
    });

    test(
      'the raw brief primary fails for white text, so a darker one is used',
      () {
        // This is why AppColors.light.primary is not #0891B2.
        expect(
          contrastRatio(const Color(0xFFFFFFFF), const Color(0xFF0891B2)),
          lessThan(4.5),
        );
      },
    );
  });

  for (final entry in schemes.entries) {
    group('${entry.key} theme contrast', () {
      final scheme = entry.value;

      for (final pair in _textPairs) {
        test('${pair.name} is at least 4.5:1', () {
          final ratio = contrastRatio(
            pair.foreground(scheme),
            pair.background(scheme),
          );
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason: '${pair.name}: $ratio',
          );
        });
      }

      for (final pair in _graphicPairs) {
        test('${pair.name} is at least 3:1', () {
          final ratio = contrastRatio(
            pair.foreground(scheme),
            pair.background(scheme),
          );
          expect(
            ratio,
            greaterThanOrEqualTo(3.0),
            reason: '${pair.name}: $ratio',
          );
        });
      }
    });
  }

  group('AppTheme', () {
    test('light and dark use their own colour scheme', () {
      expect(AppTheme.light().colorScheme.brightness, Brightness.light);
      expect(AppTheme.light().colorScheme.primary, AppColors.light.primary);
      expect(AppTheme.dark().colorScheme.brightness, Brightness.dark);
      expect(AppTheme.dark().colorScheme.primary, AppColors.dark.primary);
    });

    test('both themes carry the spacing scale', () {
      expect(AppTheme.light().extension<AppSpacing>(), AppSpacing.standard);
      expect(AppTheme.dark().extension<AppSpacing>(), AppSpacing.standard);
    });

    test('the snackbar Retry colour comes from the theme and is readable', () {
      for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
        final snackBar = theme.snackBarTheme;
        expect(snackBar.actionTextColor, theme.colorScheme.inversePrimary);
        expect(
          contrastRatio(snackBar.actionTextColor!, snackBar.backgroundColor!),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });

  group('AppSpacing', () {
    test('the scale grows step by step', () {
      const s = AppSpacing.standard;
      final steps = <double>[s.xs, s.sm, s.md, s.lg, s.xl, s.xxl];
      for (var i = 1; i < steps.length; i++) {
        expect(steps[i], greaterThan(steps[i - 1]));
      }
    });

    test('lerp halfway between two scales', () {
      const a = AppSpacing.standard;
      final b = a.copyWith(sm: 16);
      expect(a.lerp(b, 0.5).sm, closeTo(12, 0.001));
    });
  });
}
