import 'package:flutter/material.dart';

class AppColors {
  //========================================================
  // LIGHT MODE FLOW COLORS
  //========================================================
  //To give a hex color in Flutter, replacing the # symbol with 0xFF.
  //0x: Tells Dart that the value is a hexadecimal number.
  //FF: Represents the Alpha channel (opacity). FF means 100% fully opaque.
  // #FF635D     (CSS)
  //    ↓
  // 0xFFFF635D (Flutter)
  static const Color primaryLight = Color(0xFFff635d); // Coral Main Accent
  static const Color backgroundLight = Color(
    0xFFf7f4e9,
  ); // Premium Cream Background
  static const Color darkLight = Color(0xFF2a3a4a); // Deep Dark Navy Text
  static const Color darkVariantLight = Color(
    0xFF56627a,
  ); // Muted Soft Dark Variant Text
  static const Color whiteLight = Color(0xFFffffff); // Pure White Card Surfaces

  //========================================================
  // DARK MODE FLOW COLORS
  //========================================================
  static const Color backgroundDark = Color(
    0xFF1a253a,
  ); // Deep Obsidian Navy Background
  static const Color darkDark = Color(0xFFf0e8dd); // Soft Off-White Text
  static const Color primaryDark = Color(
    0xFFff8c88,
  ); // Glowing Secondary Accent Color
  static const Color whiteDark = Color(
    0xFF222e47,
  ); // Raised Slate Blue Container Surfaces
  static const Color darkVariantDark = Color(
    0xFFc3bcd0,
  ); // Complementary light text detail

  //========================================================
  // PRESERVED LAYOUT DEFAULTS (SHARED OR STATUS TONES)
  //========================================================
  static const Color success = Color(0xFF00c897); // Emerald Green
  static const Color danger = Color(0xFFef4444); // Soft Red
  static const Color infoDark = Color.fromARGB(
    255,
    158,
    171,
    187,
  ); // Slate Gray
  static const Color infoLight = Color.fromARGB(
    255,
    119,
    127,
    138,
  ); // Light Gray
  static const Color warning = Color(0xFFf59e0b); // Amber/Warning
  static const Color primaryVariant = Color(0xFF0f172a); // Darker Blue Variant
  static const Color primaryBlue = Color.fromARGB(
    255,
    93,
    164,
    211,
  ); // RGB Blue Accent
}
