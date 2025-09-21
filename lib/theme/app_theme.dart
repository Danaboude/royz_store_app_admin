import 'package:flutter/material.dart';

class AppTheme {
  // Color constants matching theme.ts
  static const Color primaryColor = Color(0xFF2C2C54); // Primary dark blue
  static const Color secondaryColor = Color(0xFFF8C291); // Light peach
  static const Color accentColor = Color(0xFFF5CD79); // Light yellow
  static const Color whiteColor = Color(0xFFFDFEFE); // Off-white
  static const Color darkColor = Color(0xFF1B1B1B); // Very dark
  static const Color errorColor = Color(0xFFE74C3C); // Error red
  static const Color successColor = Color(0xFF27AE60); // Success green
  static const Color warningColor = Color(0xFFF39C12); // Warning orange
  static const Color infoColor = Color(0xFF3498DB); // Info blue

  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: 'Tajawal',
      brightness: Brightness.light,
      scaffoldBackgroundColor: whiteColor,
      primaryColor: primaryColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: whiteColor,
        error: errorColor,
        onPrimary: whiteColor,
        onSecondary: darkColor,
        onSurface: darkColor,
        onError: whiteColor,
      ),
      cardColor: whiteColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: whiteColor,
        elevation: 0.5,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          color: primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 32, 
          fontWeight: FontWeight.bold, 
          color: darkColor
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 24, 
          fontWeight: FontWeight.bold, 
          color: darkColor
        ),
        titleLarge: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 20, 
          fontWeight: FontWeight.w600, 
          color: darkColor
        ),
        titleMedium: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 18, 
          fontWeight: FontWeight.w600, 
          color: darkColor
        ),
        titleSmall: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 16, 
          fontWeight: FontWeight.w500, 
          color: darkColor
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 16, 
          color: darkColor
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 14, 
          color: Color(0xFF666666)
        ),
        bodySmall: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 12, 
          color: Color(0xFF888888)
        ),
        labelLarge: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 14, 
          fontWeight: FontWeight.w600, 
          color: darkColor
        ),
        labelMedium: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 12, 
          fontWeight: FontWeight.w500, 
          color: darkColor
        ),
        labelSmall: TextStyle(
          fontFamily: 'Tajawal', 
          fontSize: 10, 
          fontWeight: FontWeight.w500, 
          color: Color(0xFF888888)
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: whiteColor,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFFE1E5E9), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFFE1E5E9), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: errorColor, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: errorColor, width: 2),
        ),
        hintStyle: TextStyle(
          fontFamily: 'Tajawal', 
          color: Color(0xFF9CA3AF)
        ),
        labelStyle: TextStyle(
          fontFamily: 'Tajawal', 
          color: Color(0xFF6B7280)
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12))
        ),
        textTheme: ButtonTextTheme.primary,
        minWidth: 88,
        height: 48,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: whiteColor,
          elevation: 2,
          shadowColor: primaryColor.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: whiteColor,
        elevation: 2,
        shadowColor: const Color(0xFF1B1B1B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE1E5E9),
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: primaryColor,
        size: 24,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: primaryColor,
        unselectedLabelColor: Color(0xFF9CA3AF),
        indicatorColor: primaryColor,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: whiteColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: Color(0xFF9CA3AF),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: darkColor,
        contentTextStyle: const TextStyle(
          fontFamily: 'Tajawal',
          color: whiteColor,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF3F4F6),
        selectedColor: primaryColor,
        disabledColor: const Color(0xFFE5E7EB),
        labelStyle: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return whiteColor;
          }
          return const Color(0xFFE5E7EB);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return const Color(0xFFE5E7EB);
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(whiteColor),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return const Color(0xFF9CA3AF);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: const Color(0xFFE5E7EB),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withOpacity(0.2),
        valueIndicatorColor: primaryColor,
        valueIndicatorTextStyle: const TextStyle(
          fontFamily: 'Tajawal',
          color: whiteColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: Color(0xFFE5E7EB),
        circularTrackColor: Color(0xFFE5E7EB),
      ),
    );
  }

  // Helper methods for consistent color usage
  static Color getSuccessColor() => successColor;
  static Color getErrorColor() => errorColor;
  static Color getWarningColor() => warningColor;
  static Color getInfoColor() => infoColor;
  static Color getPrimaryColor() => primaryColor;
  static Color getSecondaryColor() => secondaryColor;
  static Color getAccentColor() => accentColor;
  static Color getWhiteColor() => whiteColor;
  static Color getDarkColor() => darkColor;

  // Added missing lightSuccessColor getter
  static Color get lightSuccessColor => Color(0xFFD4EFDF);

  // Added missing lightInfoColor getter
  static Color get lightInfoColor => Color(0xFFD6EAF8);

  // Added missing lightErrorColor getter
  static Color get lightErrorColor => Color(0xFFFADBD8);
}
