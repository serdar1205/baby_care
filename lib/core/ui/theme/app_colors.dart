import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // =========================
  // Brand
  // =========================
  static const Color primary = Color(0xFF4A90E2);       // основной синий
  static const Color primaryLight = Color(0xFF6FB1F5);
  static const Color primaryDark = Color(0xFF2F6FB2);

  static const Color accentPink = Color(0xFFF36C8D);    // розовый акцент
  static const Color accentOrange = Color(0xFFFFA726);  // оранжевый
  static const Color accentGreen = Color(0xFF66BB6A);   // зелёный
  static const Color accentBlue = Color(0xFF42A5F5);    // голубой

  // =========================
  // Backgrounds
  // =========================
  static const Color background = Color(0xFFF6F8FB);    // общий фон
  static const Color card = Colors.white;
  static const Color bannerBackground = Color(0xFFEAF4FF);

  // =========================
  // Text
  // =========================
  static const Color textPrimary = Color(0xFF2D2D2D);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Colors.white;

  // =========================
  // Borders & Dividers
  // =========================
  static const Color border = Color(0xFFE5E7EB);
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
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFF44336);

  // =========================
  // Subscription / Premium
  // =========================
  static const Color premium = Color(0xFFFFD54F);
  static const Color premiumDark = Color(0xFFFFB300);

  // =========================
  // Transparent overlays
  // =========================
  static const Color overlayLight = Color(0x33000000);
  static const Color overlayDark = Color(0x66000000);
}
