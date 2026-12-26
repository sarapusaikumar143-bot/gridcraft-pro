import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light Mode Surfaces
  static const Color lightBackground = Color(0xFFF9FAFB);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Dark Mode Surfaces
  static const Color darkBackground = Color(0xFF0F1115);
  static const Color darkCard = Color(0xFF1A1D24);
  static const Color darkSurfaceVariant = Color(0xFF242833);
  static const Color darkBorder = Color(0xFF2D323F);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Brand & Primary Accents
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color cyanAccent = Color(0xFF06B6D4);
  static const Color coralRed = Color(0xFFEF4444);
  static const Color coralLight = Color(0xFFF97316);
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color amberLight = Color(0xFFFBBF24);
  static const Color proPink = Color(0xFFEC4899);
  static const Color proPurple = Color(0xFF8B5CF6);
  static const Color emerald = Color(0xFF10B981);

  // Gradients
  static const LinearGradient logoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyanAccent, electricBlue, proPurple],
  );

  static const LinearGradient proGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [proPink, proPurple],
  );

  static const LinearGradient collageCtaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [coralRed, coralLight],
  );

  static const LinearGradient editCtaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warmAmber, amberLight],
  );

  static const LinearGradient heroBannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF6D28D9)],
  );
}
