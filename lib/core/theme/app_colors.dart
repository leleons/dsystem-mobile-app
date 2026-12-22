import 'package:material_ui/material_ui.dart';

/// Visual identity: dark navy, white, blue accents.
abstract final class AppColors {
  static const Color navy = Color(0xFF0B1D36);
  static const Color navyDeep = Color(0xFF071525);
  static const Color navyMid = Color(0xFF122844);
  static const Color navyCard = Color(0xFF163050);
  static const Color navyBorder = Color(0xFF2A4A73);

  static const Color accent = Color(0xFF3D8BFF);
  static const Color accentSoft = Color(0xFF6BA7FF);
  static const Color accentMuted = Color(0xFF1E4E8C);

  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF4F7FB);
  static const Color muted = Color(0xFF9BB0C9);
  static const Color mutedDark = Color(0xFF6E849E);

  static const Color success = Color(0xFF2ECC8A);
  static const Color warning = Color(0xFFF5B942);
  static const Color danger = Color(0xFFE85D5D);
  static const Color info = Color(0xFF4CC3F0);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1D36), Color(0xFF12345C), Color(0xFF0B1D36)],
  );
}
