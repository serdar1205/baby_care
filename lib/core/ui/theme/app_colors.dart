import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // =========================
  // Brand
  // =========================
  static const Color primary = Color(0xFF2E6DAE); // темно-синий из лого
  static const Color primaryLight = Color(0xFF6A9DB4); // мягкий голубой
  static const Color primaryDark = Color(0xFF194673); // затемнённый вариант

  static const Color accentPink = Color(0xFFEC5B54); // малыш
  static const Color accentOrange = Color(0xFFF39C4A); // 0-1 год
  static const Color accentGreen = Color(0xFF6BCF8A); // 1-3 года
  static const Color accentBlue = Color(0xFF6EC1E4); // новорожденный

  // =========================
  // Backgrounds
  // =========================
  static const Color background = Color(0xFFF5F7F8);
  static const Color card = Colors.white;
  static const Color bannerBackground = Color(0xCCF0F0F0);

  // =========================
  // Text
  // =========================
  static const Color textPrimary = Color(0xFF533C36);
  static const Color textSecondary = Color(0xFF7A6A65);
  static const Color textHint = Color(0xFFB0A5A1);
  static const Color textOnPrimary = Colors.white;

  // =========================
  // Borders & Dividers
  // =========================
  static const Color border = Color(0xFFE7E3E1);
  static const Color divider = Color(0xFFF0F0F0);

  // =========================
  // Buttons
  // =========================
  static const Color buttonPrimary = primary;
  static const Color buttonSecondary = accentPink;
  static const Color buttonDisabled = Color(0xFFBDBDBD);

  // =========================
  // Status
  // =========================
  static const Color success = accentGreen;
  static const Color warning = accentOrange;
  static const Color error = accentPink;

  // =========================
  // Subscription / Premium
  // =========================
  static const Color premium = Color(0xFFF6C56F);
  static const Color premiumDark = Color(0xFFE3A73F);

  // =========================
  // Transparent overlays
  // =========================
  static const Color overlayLight = Color(0x33000000);
  static const Color overlayDark = Color(0x66000000);
}
