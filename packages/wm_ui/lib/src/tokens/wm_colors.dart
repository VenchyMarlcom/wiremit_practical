import 'package:material_ui/material_ui.dart';

@immutable
class WmColors extends  ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
  });


  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;

  static const light = WmColors(
    primary: Color(0xFF0F6B66),
    primaryPressed: Color(0xFF0A4F4B),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF7F9F8),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF14201F),
    textSecondary: Color(0xFF52605E),
    border: Color(0xFFD3DBD9),
    success: Color(0xFF3A7412),
    warning: Color(0xFF8A5300),
    error: Color(0xFFB3261E),
  );

  static const dark = WmColors(
    primary: Color(0xFF5CC8BF),
    primaryPressed: Color(0xFF3FAAA1),
    onPrimary: Color(0xFF0B1514),
    background: Color(0xFF0E1615),
    surface: Color(0xFF182322),
    textPrimary: Color(0xFFEDF3F2),
    textSecondary: Color(0xFFA6B5B2),
    border: Color(0xFF33423F),
    success: Color(0xFF9BD36A),
    warning: Color(0xFFF2B84B),
    error: Color(0xFFFF9C92),
  );

  // this method is for me to overide some properties of WmColors if there is need
  @override
  WmColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return WmColors(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }


  // This method is for my smooth transitions between Light and Dartk theme
  @override
  WmColors lerp(WmColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return WmColors(
      primary: mix(primary, other.primary),
      primaryPressed: mix(primaryPressed, other.primaryPressed),
      onPrimary: mix(onPrimary, other.onPrimary),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      border: mix(border, other.border),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
    );
  }
}