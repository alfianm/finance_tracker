import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF14B8A6),
      brightness: Brightness.light,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF7F8F7),
      surfaceColor: Colors.white,
      inputFillColor: const Color(0xFFF3F4F6),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF14B8A6),
      brightness: Brightness.dark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0B1110),
      surfaceColor: const Color(0xFF141B19),
      inputFillColor: const Color(0xFF1B2421),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color surfaceColor,
    required Color inputFillColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      cardColor: surfaceColor,
      canvasColor: scaffoldBackgroundColor,
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        modalBackgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.onSurface,
          foregroundColor: colorScheme.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

extension FinanceThemeColors on BuildContext {
  ThemeData get financeTheme => Theme.of(this);

  ColorScheme get financeColors => financeTheme.colorScheme;

  bool get isDarkMode => financeTheme.brightness == Brightness.dark;

  Color get appBackgroundColor => financeTheme.scaffoldBackgroundColor;

  Color get appSurfaceColor =>
      isDarkMode ? const Color(0xFF141B19) : Colors.white;

  Color get appElevatedSurfaceColor =>
      isDarkMode ? const Color(0xFF1B2421) : Colors.white;

  Color get appControlColor =>
      isDarkMode ? const Color(0xFF202A27) : const Color(0xFFF3F4F6);

  Color get appBorderColor =>
      isDarkMode ? const Color(0xFF2D3A36) : const Color(0xFFE5E7EB);

  Color get appPrimaryTextColor => financeColors.onSurface;

  Color get appSecondaryTextColor => financeColors.onSurfaceVariant;

  Color get appMutedTextColor =>
      isDarkMode ? const Color(0xFF87938F) : const Color(0xFF6B7280);

  Color get appHintTextColor =>
      isDarkMode ? const Color(0xFF6F7B77) : const Color(0xFF9CA3AF);

  Color get appActionColor =>
      isDarkMode ? const Color(0xFF5EEAD4) : const Color(0xFF111827);

  Color get appOnActionColor =>
      isDarkMode ? const Color(0xFF06211D) : Colors.white;

  Color get appHandleColor =>
      isDarkMode ? const Color(0xFF35423E) : const Color(0xFFD1D5DB);

  Color get appGridLineColor =>
      isDarkMode ? const Color(0xFF25302D) : const Color(0xFFF3F4F6);

  Color get appDangerSurfaceColor =>
      isDarkMode ? const Color(0xFF3A1618) : const Color(0xFFFFEBEE);

  List<BoxShadow> get appSoftShadow => isDarkMode
      ? const []
      : [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ];
}
