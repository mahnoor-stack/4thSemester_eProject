import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  //========================================================
  // LIGHT THEME DATA
  //========================================================
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundLight,
      //Elevation means Shadow.
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.darkLight),
    ),
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryLight,
      onPrimary: Colors.white,
      secondary: AppColors.darkVariantLight,
      onSecondary: Colors.white,
      error: AppColors.danger,
      onError: Colors.white,
      surface: AppColors.whiteLight,
      onSurface: AppColors.darkLight,
      onSurfaceVariant: AppColors.infoLight,
    ),
  );

  //========================================================
  // DARK THEME DATA
  //========================================================
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundDark,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.darkDark),
    ),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryDark,
      onPrimary: AppColors.backgroundDark,
      secondary: AppColors.darkVariantDark,
      onSecondary: AppColors.backgroundDark,
      error: AppColors.danger,
      onError: Colors.white,
      surface: AppColors.whiteDark,
      onSurface: AppColors.darkDark,
      onSurfaceVariant: AppColors.infoDark,
    ),
  );

  //========================================================
  // DYNAMIC CONTAINER UTILITIES (Borders & Shadows)
  //========================================================
  // Custom box border styles
  static Border boxBorder(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Border.all(
      color: isDark
          ? AppColors.primaryDark.withOpacity(0.15)
          : AppColors.darkLight.withOpacity(0.07),
      width: 1,
    );
  }

  // Custom box shadows
  static List<BoxShadow> boxShadow(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return [
        BoxShadow(
          color: const Color(0xFF010A1B).withOpacity(0.55),
          blurRadius: 30,
          offset: Offset(0, 10),
        ),

        BoxShadow(
          color: AppColors.primaryDark.withOpacity(0.08),
          blurRadius: 20,
          offset: Offset(0, 0),
        ),
      ];
    }

    return [
      BoxShadow(
        color: AppColors.darkLight.withOpacity(0.05),
        blurRadius: 30,
        offset: Offset(0, 15),
      ),

      BoxShadow(
        color: Colors.black.withOpacity(0.02),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ];
  }
}
