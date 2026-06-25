import 'package:flutter/material.dart';
import 'package:sba_crm/constants/color_constant.dart';
import 'package:sba_crm/constants/size_constant.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ColorConstant.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: ColorConstant.primary,
        onPrimary: Colors.white,
        secondary: ColorConstant.primary,
        onSecondary: Colors.white,
        error: ColorConstant.error,
        onError: Colors.white,
        surface: ColorConstant.surface,
        onSurface: ColorConstant.textPrimary,
        surfaceContainer: ColorConstant.surfaceVariant,
        outline: ColorConstant.border,
      ),

      // Typography & Texts
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        headlineLarge: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        titleSmall: TextStyle(
          color: ColorConstant.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: ColorConstant.textPrimary),
        bodyMedium: TextStyle(color: ColorConstant.textSecondary),
        bodySmall: TextStyle(color: ColorConstant.textDisabled),
      ),

      // App Bar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: ColorConstant.background,
        elevation: 0,
        iconTheme: IconThemeData(color: ColorConstant.primary),
        titleTextStyle: TextStyle(
          color: ColorConstant.textPrimary,
          fontSize: SizeConstants.textLargeMedium,
          fontWeight: FontWeight.bold,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: ColorConstant.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: ColorConstant.border, width: 1),
        ),
        shadowColor: Colors.black.withAlpha(13), // ~5% opacity
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstant.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorConstant.primary,
          side: const BorderSide(color: ColorConstant.primary),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ColorConstant.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // Input Decoration Theme (Text Fields)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColorConstant.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColorConstant.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColorConstant.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColorConstant.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColorConstant.error),
        ),
        labelStyle: const TextStyle(color: ColorConstant.textSecondary),
        hintStyle: const TextStyle(color: ColorConstant.textDisabled),
      ),

      // Navigation Bar Theme
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ColorConstant.surface,
        elevation: 0,
        indicatorColor: ColorConstant.primary.withAlpha(26), // Light green tint
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: ColorConstant.primary);
          }
          return const IconThemeData(color: ColorConstant.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: ColorConstant.primary,
              fontWeight: FontWeight.w600,
              fontSize: SizeConstants.textVVSmall,
            );
          }
          return const TextStyle(
            color: ColorConstant.textSecondary,
            fontSize: SizeConstants.textVVSmall,
          );
        }),
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: ColorConstant.divider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
