import 'package:flutter/material.dart';

class AppColors {
  // Ana renkler
  static const Color primary = Color(0xFF00897B); // Teal
  static const Color primaryDark = Color(0xFF00695C);
  static const Color primaryLight = Color(0xFF4DB6AC);
  
  // İkincil renkler
  static const Color accent = Color(0xFFFFC107); // Amber
  static const Color accentDark = Color(0xFFFFA000);
  
  // Arka plan renkleri
  static const Color background = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF121212);
  
  // Metin renkleri
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFFFFFFF);
  
  // Durum renkleri
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  
  // Namaz vakitleri renkleri
  static const Color imsak = Color(0xFF1A237E); // Koyu mavi
  static const Color gunes = Color(0xFFFFC107); // Sarı
  static const Color ogle = Color(0xFFFF6F00); // Turuncu
  static const Color ikindi = Color(0xFFE65100); // Koyu turuncu
  static const Color aksam = Color(0xFF424242); // Gri
  static const Color yatsi = Color(0xFF1A237E); // Koyu mavi
  
  // Gradient renkler
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient prayerGradient = LinearGradient(
    colors: [Color(0xFF00897B), Color(0xFF004D40)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // Şeffaf renkler
  static Color get primaryTransparent => primary.withOpacity(0.1);
  static Color get whiteTransparent => Colors.white.withOpacity(0.9);
  static Color get blackTransparent => Colors.black.withOpacity(0.5);
}


