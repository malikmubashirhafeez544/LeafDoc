import 'package:material_ui/material_ui.dart';

/// Colour palette from the Assignment 1 style guide (section 4.3).
class AppColors {
  AppColors._();

  static const Color primary =
      Color(0xFF2E7D32); // app bars, main buttons, active tab
  static const Color accent =
      Color(0xFFF9A825); // Scan button, highlights, advice border
  static const Color background = Color(0xFFF6F8F2); // background and cards
  static const Color text = Color(0xFF1B2A1B); // text
  static const Color error =
      Color(0xFFC62828); // errors and delete actions only

  // Supporting tints (derived from the palette).
  static const Color onPrimary = Colors.white;
  static const Color outline =
      Color(0xFFC8E6C9); // 1 dp light-green card outline
  static const Color photoBackground = Color(0xFFE3EBDD); // photo placeholders
  static const Color muted = Color(0xFF506050); // secondary text
}
