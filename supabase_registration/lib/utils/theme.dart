import 'package:flutter/material.dart';

class AppColors {
  static const indigo = Color(0xFF4F46E5);
  static const violet = Color(0xFF7C3AED);
  static const pink = Color(0xFFEC4899);
  static const ink = Color(0xFF1F2937);
  static const muted = Color(0xFF6B7280);
  static const page = Color(0xFFF5F3FF);
  static const field = Color(0xFFF3F2FF);
  static const green = Color(0xFF16A34A);
  static const orange = Color(0xFFF59E0B);
  static const red = Color(0xFFDC2626);
}

const kBrandGradient = LinearGradient(
  colors: [AppColors.indigo, AppColors.violet, AppColors.pink],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
