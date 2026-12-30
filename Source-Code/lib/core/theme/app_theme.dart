import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.royalBlue,
      onPrimary: AppColors.surfaceWhite,
      primaryContainer: AppColors.iceBlue,
      onPrimaryContainer: AppColors.deepNavy,
      secondary: AppColors.skyBlue,
      onSecondary: AppColors.surfaceWhite,
      secondaryContainer: AppColors.frostBlue,
      onSecondaryContainer: AppColors.inkNavy,
      tertiary: AppColors.success,
      onTertiary: AppColors.surfaceWhite,
      tertiaryContainer: AppColors.successSoft,
      onTertiaryContainer: AppColors.inkNavy,
      error: AppColors.danger,
      onError: AppColors.surfaceWhite,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.inkNavy,
      surface: AppColors.surfaceWhite,
      onSurface: AppColors.inkNavy,
      onSurfaceVariant: AppColors.inkMuted,
      outline: AppColors.borderBlue,
      outlineVariant: AppColors.borderLight,
      surfaceContainerLowest: AppColors.surfaceWhite,
      surfaceContainerLow: AppColors.canvasWhite,
      surfaceContainer: AppColors.surfaceSubtle,
      surfaceContainerHigh: AppColors.iceBlue,
      surfaceContainerHighest: AppColors.frostBlue,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.canvasWhite,
      appBarSurface: AppColors.surfaceWhite,
      cardBorder: AppColors.borderBlue,
      primaryAccent: AppColors.royalBlue,
      mutedText: AppColors.inkMuted,
      bodyText: AppColors.inkNavy,
      navSurface: AppColors.surfaceWhite,
      navIndicator: AppColors.iceBlue,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkCanvas,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkInk,
      secondary: Color(0xFF84CAFF),
      onSecondary: AppColors.darkCanvas,
      secondaryContainer: Color(0xFF17355E),
      onSecondaryContainer: AppColors.darkInk,
      tertiary: Color(0xFF47CD89),
      onTertiary: Color(0xFF062617),
      tertiaryContainer: Color(0xFF0D3B26),
      onTertiaryContainer: AppColors.darkInk,
      error: Color(0xFFF97066),
      onError: Color(0xFF330C0A),
      errorContainer: Color(0xFF4A1815),
      onErrorContainer: AppColors.darkInk,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkInk,
      onSurfaceVariant: AppColors.darkInkMuted,
      outline: AppColors.darkHairline,
      outlineVariant: Color(0xFF1C2942),
      surfaceContainerLowest: AppColors.darkCanvas,
      surfaceContainerLow: AppColors.darkCanvas,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: Color(0xFF1F3150),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.darkCanvas,
      appBarSurface: AppColors.darkSurface,
      cardBorder: AppColors.darkHairline,
      primaryAccent: AppColors.darkPrimary,
      mutedText: AppColors.darkInkMuted,
      bodyText: AppColors.darkInk,
      navSurface: AppColors.darkSurface,
      navIndicator: AppColors.darkPrimaryContainer,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color appBarSurface,
    required Color cardBorder,
    required Color primaryAccent,
    required Color mutedText,
    required Color bodyText,
    required Color navSurface,
    required Color navIndicator,
  }) {
    final textTheme = TextTheme(
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        color: bodyText,
      ),
      headlineSmall: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: bodyText,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: bodyText,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: bodyText,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: bodyText,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.5,
        color: bodyText,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.45,
        color: bodyText,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.4,
        color: mutedText,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryAccent,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: bodyText,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: mutedText,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarSurface,
        foregroundColor: bodyText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
          color: bodyText,
        ),
        shape: Border(bottom: BorderSide(color: cardBorder, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(color: cardBorder, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: cardBorder, width: 1.2),
          backgroundColor: colorScheme.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryAccent,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        hintStyle: TextStyle(color: mutedText, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: cardBorder),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: bodyText,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: primaryAccent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: navIndicator,
        height: 70,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? primaryAccent : mutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? primaryAccent : mutedText,
            size: 23,
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: cardBorder, thickness: 1, space: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.brightness == Brightness.dark
            ? AppColors.darkSurfaceHigh
            : AppColors.inkNavy,
        contentTextStyle: const TextStyle(
          color: AppColors.surfaceWhite,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
