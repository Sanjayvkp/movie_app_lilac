import 'package:flutter/material.dart';

const String omdbApiKey = '9b0d7f44';

class AppColors {
  static const Color backgroundDark = Color(0xFF0E0E10);
  static const Color primaryRed = Color(0xFFE50914);
  static const Color white = Colors.white;
  static const Color grey = Colors.grey;
  static const Color ticketBackground = Color(0xFF1E1E2A);
  static const Color primaryPurple = Color(0xFF6F35A5);
}

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );
  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
  );
  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    color: AppColors.grey,
  );
  static const TextStyle body = TextStyle(fontSize: 14, color: AppColors.white);
}
