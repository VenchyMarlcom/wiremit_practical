import 'package:material_ui/material_ui.dart';
import 'wm_colors.dart';
import 'wm_text.dart';

abstract final class WmTheme {
  static ThemeData get light => _build(WmColors.light, Brightness.light);
  static ThemeData get dark => _build(WmColors.dark, Brightness.dark);

  static ThemeData _build(WmColors c, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      fontFamily: 'Poppins',
      package: 'wm_ui',
      scaffoldBackgroundColor: c.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.primary,
        onSecondary: c.onPrimary,
        error: c.error,
        onError: c.background,
        surface: c.surface,
        onSurface: c.textPrimary,
      ),
      textTheme: const TextTheme(
        displaySmall: WmText.display,
        titleLarge: WmText.title,
        titleMedium: WmText.heading,
        bodyLarge: WmText.body,
        bodyMedium: WmText.body,
        bodySmall: WmText.caption,
        labelLarge: WmText.button,
      ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary),
      extensions: [c],
    );
  }
}

extension WmThemeContext on BuildContext {
  WmColors get colors => Theme.of(this).extension<WmColors>()!;
}