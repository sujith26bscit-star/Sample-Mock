import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.slateTeal,
      onPrimary: AppColors.surfaceWhite,
      primaryContainer: AppColors.mintMist,
      onPrimaryContainer: AppColors.inkDark,
      secondary: AppColors.copper,
      onSecondary: AppColors.surfaceWhite,
      secondaryContainer: AppColors.copperSoft,
      onSecondaryContainer: AppColors.inkDark,
      tertiary: AppColors.success,
      onTertiary: AppColors.surfaceWhite,
      tertiaryContainer: AppColors.successSoft,
      onTertiaryContainer: AppColors.inkDark,
      error: AppColors.danger,
      onError: AppColors.surfaceWhite,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.inkDark,
      surface: AppColors.surfaceWhite,
      onSurface: AppColors.inkDark,
      onSurfaceVariant: AppColors.inkMuted,
      outline: AppColors.hairline,
      outlineVariant: Color(0xFFEAEDE8),
      surfaceContainerLowest: AppColors.surfaceWhite,
      surfaceContainerLow: AppColors.warmCanvas,
      surfaceContainer: AppColors.surfaceSubtle,
      surfaceContainerHigh: Color(0xFFE6EAE4),
      surfaceContainerHighest: AppColors.mintMist,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.warmCanvas,
      cardBorder: AppColors.hairline,
      primaryAccent: AppColors.slateTeal,
      mutedText: AppColors.inkMuted,
      bodyText: AppColors.inkDark,
      navSurface: AppColors.surfaceWhite,
      navIndicator: AppColors.mintMist,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF5FB8B3),
      onPrimary: Color(0xFF0C2321),
      primaryContainer: Color(0xFF1E4442),
      onPrimaryContainer: AppColors.darkInk,
      secondary: Color(0xFFE69454),
      onSecondary: Color(0xFF2B1505),
      secondaryContainer: Color(0xFF422713),
      onSecondaryContainer: AppColors.darkInk,
      tertiary: Color(0xFF66B98E),
      onTertiary: Color(0xFF0D2619),
      tertiaryContainer: Color(0xFF1D3E2D),
      onTertiaryContainer: AppColors.darkInk,
      error: Color(0xFFE87E74),
      onError: Color(0xFF330F0C),
      errorContainer: Color(0xFF4B1E1A),
      onErrorContainer: AppColors.darkInk,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkInk,
      onSurfaceVariant: AppColors.darkInkMuted,
      outline: AppColors.darkHairline,
      outlineVariant: Color(0xFF253230),
      surfaceContainerLowest: AppColors.darkCanvas,
      surfaceContainerLow: AppColors.darkCanvas,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: Color(0xFF2A3937),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.darkCanvas,
      cardBorder: AppColors.darkHairline,
      primaryAccent: const Color(0xFF5FB8B3),
      mutedText: AppColors.darkInkMuted,
      bodyText: AppColors.darkInk,
      navSurface: AppColors.darkSurface,
      navIndicator: const Color(0xFF1E4442),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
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
        letterSpacing: -0.5,
        color: bodyText,
      ),
      headlineSmall: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: bodyText,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: bodyText,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: bodyText,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: bodyText,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.48,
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
        color: mutedText,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: bodyText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: bodyText,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary, width: 1.2),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: cardBorder),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: bodyText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navSurface,
        indicatorColor: navIndicator,
        elevation: 1,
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    );
  }
}
