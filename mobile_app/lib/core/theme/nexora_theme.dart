import 'package:flutter/material.dart';
import 'nexora_colors.dart';
import 'nexora_typography.dart';

class NexoraTheme {
  NexoraTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: NexoraColors.primaryBackground,
      colorScheme: const ColorScheme.dark(
        primary: NexoraColors.primaryAccent,
        onPrimary: NexoraColors.primaryBackground,
        secondary: NexoraColors.secondaryAccent,
        onSecondary: NexoraColors.primaryText,
        surface: NexoraColors.secondaryBackground,
        onSurface: NexoraColors.primaryText,
        error: NexoraColors.error,
        onError: NexoraColors.primaryText,
        outline: NexoraColors.border,
      ),
      textTheme: NexoraTypography.buildTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: NexoraColors.primaryBackground,
        foregroundColor: NexoraColors.primaryText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: NexoraTypography.headingMedium(),
      ),
      cardTheme: CardThemeData(
        color: NexoraColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: NexoraColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NexoraColors.secondaryBackground,
        hintStyle: NexoraTypography.bodyMuted(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NexoraColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NexoraColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NexoraColors.primaryAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NexoraColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NexoraColors.primaryAccent,
          foregroundColor: NexoraColors.primaryBackground,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: NexoraTypography.titleSmall(color: NexoraColors.primaryBackground),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: NexoraColors.primaryText,
          side: const BorderSide(color: NexoraColors.border),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: NexoraColors.secondaryBackground,
        selectedItemColor: NexoraColors.primaryAccent,
        unselectedItemColor: NexoraColors.secondaryText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: NexoraColors.border,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NexoraColors.cardBackground,
        contentTextStyle: NexoraTypography.bodyMedium(),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: NexoraColors.border),
        ),
      ),
    );
  }
}
