import 'package:material_ui/material_ui.dart';

/// Color palette derived from the Book Distribution circular logo.
/// Light mode only — never use dark backgrounds or pure black.
abstract final class AppColors {
  static const Color creamBackground = Color(0xFFFFF3E3);
  static const Color parchmentCard = Color(0xFFFFFAF2);
  static const Color gold = Color(0xFFE4A11B);
  static const Color saffronBrown = Color(0xFFA85A16);
  static const Color roseAccent = Color(0xFFC2185B);
  static const Color blush = Color(0xFFF5C6D3);
  static const Color woodBrownText = Color(0xFF3F2415);
  static const Color secondaryText = Color(0xFF7A5C48);
  static const Color brassBorder = Color(0xFFC9A45C);
  static const Color tulsiGreen = Color(0xFF4F7A34);
  static const Color error = Color(0xFFB3261E);

  /// Soft warm shadow for parchment cards and elevated surfaces.
  static const Color warmShadow = Color(0x1A6B4423);

  /// Subtle warm highlight for pressed/selected states.
  static const Color warmHighlight = Color(0x1AE4A11B);
}

