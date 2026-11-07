import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette (FinTech Emerald & Deep Slate)
  static const Color primary = Color(0xFF0F766E); // Deep Emerald
  static const Color primaryLight = Color(0xFF14B8A6); // Mint Teal
  static const Color primaryDark = Color(0xFF042F2E);
  static const Color accent = Color(0xFFF59E0B); // Warm Gold

  // Financial Semantics
  static const Color income = Color(0xFF10B981); // Emerald Green
  static const Color incomeLight = Color(0xFFD1FAE5);
  static const Color expense = Color(0xFFEF4444); // Crimson Red
  static const Color expenseLight = Color(0xFFFEE2E2);
  static const Color transfer = Color(0xFF3B82F6); // Royal Blue
  static const Color transferLight = Color(0xFFDBEAFE);

  // Neutral Colors (Light Theme)
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Neutral Colors (Dark Theme)
  static const Color backgroundDark = Color(0xFF0B132B);
  static const Color surfaceDark = Color(0xFF1C2541);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF334155);

  // Card Gradients
  static const List<Color> emeraldGradient = [
    Color(0xFF0F766E),
    Color(0xFF0D9488),
  ];

  static const List<Color> sapphireGradient = [
    Color(0xFF1E3A8A),
    Color(0xFF3B82F6),
  ];

  static const List<Color> goldGradient = [
    Color(0xFFB45309),
    Color(0xFFF59E0B),
  ];

  static const List<Color> purpleGradient = [
    Color(0xFF581C87),
    Color(0xFF9333EA),
  ];

  static const List<Color> darkCardGradient = [
    Color(0xFF1E293B),
    Color(0xFF0F172A),
  ];
}

