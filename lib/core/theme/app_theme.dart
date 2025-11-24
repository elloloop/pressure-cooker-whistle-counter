import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF1A1F2E);
  static const Color cardBackground = Color(0xFF20262E); // Opacity handled in UI
  static const Color primary = Color(0xFF37D5D6);
  static const Color primaryBright = Color(0xFF5EE8E9);
  static const Color textPrimary = Color(0xFFF0FFFE);
  static const Color textMuted = Color(0xFF8BA8B3);
  static const Color surface = Color(0xFF252B35);
  static const Color border = Color(0xFF37D5D6); // Opacity handled in UI
}

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, Color(0xFF2E9C9D)],
  );

  static const LinearGradient glow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromRGBO(55, 213, 214, 0.2),
      Color.fromRGBO(94, 232, 233, 0.1),
    ],
  );

  static const LinearGradient text = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryBright, AppColors.primary],
  );

  static const RadialGradient background = RadialGradient(
    center: Alignment(-0.5, -0.5),
    radius: 1.5,
    colors: [
      Color.fromRGBO(55, 213, 214, 0.1),
      Colors.transparent,
    ],
  );
}

class AppTextStyles {
  static TextStyle get display => GoogleFonts.orbitron(
        fontSize: 60,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get counter => GoogleFonts.orbitron(
        fontSize: 96,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get title => GoogleFonts.orbitron(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      );

  static TextStyle get subtitle => GoogleFonts.inter(
        fontSize: 18,
        color: AppColors.textMuted,
      );

  static TextStyle get label => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textMuted,
      );

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 14,
        color: AppColors.textPrimary,
      );

  static TextStyle get button => GoogleFonts.orbitron(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.background,
      );
}
