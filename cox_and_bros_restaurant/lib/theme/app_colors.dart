import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // ---- Nouvelle palette Premium ----
  static const background = Color(0xFF100D0C);
  static const backgroundSecondary = Color(0xFF1C1715);
  static const darkCard = Color(0xFF1C1715);
  static const surface = Color(0xFF292220);
  static const surfaceLight = Color(0xFF382C27);

  static const primary = Color(0xFFF16B3F);
  static const primaryDark = Color(0xFFB9472B);
  static const champagne = Color(0xFFF5C27A);

  static const white = Color(0xFFF8F4F0);
  static const textSecondary = Color(0xFFB8AEAA);

  static const success = Color(0xFF65C995);
  static const error = Color(0xFFFF6464);

  static const border = Color(0xFF493B35);

  // ---- Alias de compatibilité (pour vos anciens écrans) ----
  static const Color bg = background;
  static const Color cream = white;
  static const Color gold = champagne;
  static const Color accent = primary;

  /// Filtre photo équilibré (utilisé sur l'accueil)
  static const ColorFilter saturationFilter = ColorFilter.matrix(<double>[
    0.94,
    0.00,
    0.00,
    0,
    -6,
    0.00,
    0.93,
    0.00,
    0,
    -5,
    0.00,
    0.00,
    1.00,
    0,
    -2,
    0.00,
    0.00,
    0.00,
    1,
    0,
  ]);
}
