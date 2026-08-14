import 'package:flutter/material.dart';

class NeoColors {
  static const Color background = Color(0xFFF4F0EA); // Cream background
  static const Color primary = Color(0xFFCCFF00); // Lime/Yellow accent
  static const Color secondary = Color(0xFF2B4BEE); // Vibrant Blue
  static const Color black = Color(0xFF121212);
  static const Color white = Colors.white;
  static const Color cardBg = Color(0xFFEBE6DF);
}

class NeoBoxDecoration extends BoxDecoration {
  NeoBoxDecoration({
    Color color = NeoColors.white,
    double borderRadius = 8.0,
    Color borderColor = NeoColors.black,
    double borderWidth = 2.5,
    Offset shadowOffset = const Offset(4, 4),
    Color shadowColor = NeoColors.black,
  }) : super(
          color: color,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: shadowOffset,
              blurRadius: 0, // Hard shadow khas Neo-Brutalism
            ),
          ],
        );
}