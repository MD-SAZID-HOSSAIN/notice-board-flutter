import 'package:material_ui/material_ui.dart';

/// Colour roles for light and dark mode.
///
/// The brief's palette is `#0891B2 #E6F6FA #0F2530 #E5484D`. White on
/// `#0891B2` is only about 3.7:1 and white on `#E5484D` about 3.9:1, which fails
/// the 4.5:1 rule for text. So `primary` and `error` use darker shades of the
/// same hues for text and filled controls, while `#E6F6FA` and `#0F2530` are used
/// as given. `test/app/theme/app_theme_contrast_test.dart` checks every pair.
abstract final class AppColors {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0E7490),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE6F6FA),
    onPrimaryContainer: Color(0xFF0B4F63),
    secondary: Color(0xFF355A68),
    onSecondary: Color(0xFFFFFFFF),
    error: Color(0xFFC42B31),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE5E3),
    onErrorContainer: Color(0xFF7A1519),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F2530),
    onSurfaceVariant: Color(0xFF4A5D68),
    surfaceContainer: Color(0xFFF3F8FA),
    surfaceContainerHighest: Color(0xFFE3E8EF),
    outline: Color(0xFF6B7F8A),
    outlineVariant: Color(0xFFD5E1E6),
    inverseSurface: Color(0xFF0F2530),
    onInverseSurface: Color(0xFFE6F6FA),
    inversePrimary: Color(0xFF6FD3E8),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF5CCBE3),
    onPrimary: Color(0xFF0F2530),
    primaryContainer: Color(0xFF12495A),
    onPrimaryContainer: Color(0xFFE6F6FA),
    secondary: Color(0xFF9FCAD8),
    onSecondary: Color(0xFF0F2530),
    error: Color(0xFFFF8B8F),
    onError: Color(0xFF3D0A0C),
    errorContainer: Color(0xFF5A1F22),
    onErrorContainer: Color(0xFFFFDAD9),
    surface: Color(0xFF0F2530),
    onSurface: Color(0xFFE6F6FA),
    onSurfaceVariant: Color(0xFFA9C2CC),
    surfaceContainer: Color(0xFF173441),
    surfaceContainerHighest: Color(0xFF244555),
    outline: Color(0xFF7C97A3),
    outlineVariant: Color(0xFF2C4655),
    inverseSurface: Color(0xFFE6F6FA),
    onInverseSurface: Color(0xFF0F2530),
    inversePrimary: Color(0xFF0B6B84),
  );
}
