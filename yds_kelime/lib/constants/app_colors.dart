import 'package:flutter/material.dart';

class AppColors {
  static const List<Color> synonymColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
  ];

  static const Color primaryBlue = Colors.blue;
  static const Color warningOrange = Colors.orange;
  static const Color successGreen = Colors.green;
  static const Color errorRed = Colors.red;
  
  static Color get lightBlue => Colors.blue.shade50;
  static Color get darkBlue => Colors.blue.shade800;
  static Color get lightOrange => Colors.orange.shade50;
  static Color get darkOrange => Colors.orange.shade700;
  static Color get lightGrey => Colors.grey.shade300;
  static Color get darkGrey => Colors.grey.shade700;
}