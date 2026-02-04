import 'package:flutter/material.dart';

/// Temanmu Design System Colors from Figma
class TemanmuColors {
  // Primary Colors
  static const Color primary = Color(0xFF51A2FF); // blue/400
  static const Color white = Color(0xFFFFFFFF);
  
  // Gray Scale
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray400 = Color(0xFF99A1AF);
  static const Color gray500 = Color(0xFF6A7282);
  static const Color gray600 = Color(0xFF4A5565);
  static const Color gray900 = Color(0xFF101828);
  
  // Slate
  static const Color slate600 = Color(0xFF45556C);
  
  // Blue
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue400 = Color(0xFF51A2FF);
  static const Color blue900 = Color(0xFF1C398E);
  
  // Green
  static const Color green300 = Color(0xFF7BF1A8);
  
  // Orange
  static const Color orange100 = Color(0xFFFFEDD4);
  static const Color orange200 = Color(0xFFFFD6A8);
  static const Color orange400 = Color(0xFFFF8904);
  
  // Red
  static const Color red200 = Color(0xFFFFC9C9);
  static const Color red400 = Color(0xFFFF6467);
  
  // Background
  static const Color pageBackground = Color(0xFFF5F7FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardBackgroundTransparent = Color(0xCCFFFFFF); // 80% opacity
}

/// Temanmu Typography System
class TemanmuTypography {
  static const String fontFamily = 'Poppins';
  
  // Text Styles
  static const TextStyle textSemiBold14 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.0,
  );
  
  static const TextStyle captionRegular12 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.0,
  );
  
  static const TextStyle captionSemiBold12 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.0,
  );
  
  static const TextStyle microcopyRegular10 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: 1.0,
  );
  
  static const TextStyle microcopySemiBold10 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.0,
  );
  
  static const TextStyle button14 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.0,
  );
}
