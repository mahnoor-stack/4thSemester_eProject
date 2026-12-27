import 'package:bookstore/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppTextStyles {
  // Splash Screen Heading Style
  static TextStyle splashBrand(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 2.5,
      // color: Theme.of(context).brightness == Brightness.dark
      //     ? AppColors.darkVariantDark.withOpacity(0.6)
      //     : AppColors.darkVariantLight.withOpacity(0.6),
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  // Splash Screen subheading Style
  static TextStyle splashTagline(BuildContext context) {
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.8,
      // color: Theme.of(context).brightness == Brightness.dark
      //     ? AppColors.darkVariantDark.withOpacity(0.8)
      //     : AppColors.darkVariantLight.withOpacity(0.8),
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  // Main Heading Styles (Titles, Dashboard Headers)
  static TextStyle heading1(BuildContext context) {
    return TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      // color: Theme.of(context).brightness == Brightness.dark
      //     ? AppColors.darkDark
      //     : AppColors.darkLight,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  // Subheaders (e.g., Section Headers, Book Details title)
  static TextStyle heading2(BuildContext context) {
    return TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      // color: Theme.of(context).brightness == Brightness.dark
      //     ? AppColors.darkDark
      //     : AppColors.darkLight,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  // Standard Body Text (Card Contents, Field Data)
  static TextStyle bodyMain(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      // color: Theme.of(context).brightness == Brightness.dark
      //     ? AppColors.darkDark
      //     : AppColors.darkLight,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  // Muted Label Text (Author names, timestamps, subtitles -> matches your --clr-dark-variant)
  static TextStyle bodyMuted(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      // color: Theme.of(context).brightness == Brightness.dark
      //     ? AppColors.darkVariantDark
      //     : AppColors.darkVariantLight,
      color: Theme.of(context).colorScheme.secondary,
    );
  }

  // Small Caption / Meta Label Text
  static TextStyle caption(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  // Small Notification Numbers
  static TextStyle notification(BuildContext context) {
    return TextStyle(
      color: AppColors.whiteLight,
      fontSize: 8,
      fontWeight: FontWeight.bold,
    );
  }
}
