// Định nghĩa gradient màu tím
import 'package:flutter/material.dart';

class GradientColors {
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA78BFA), Color(0xFF8B5CF6)],
  );

  static const LinearGradient lightPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDE9FE), Color(0xFFDDD6FE)],
  );

  static const LinearGradient darkPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
  );

  static const gradientColors = const [
    Color(0xFF98C1D9), // Xanh biển nhạt
    Color(0xFFB5B0D8), // Màu trung gian
    Color(0xFFCBB8E0), // Tím nhạt
  ];
}
