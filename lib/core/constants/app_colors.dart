import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors
  static const amber = Color(0xFFF59E0B);
  static const amberLight = Color(0xFFFCD34D);
  static const amberDark = Color(0xFFD97706);
  static const rose = Color(0xFFF43F5E);
  static const roseLight = Color(0xFFFB7185);
  
  // Dark theme
  static const darkBg = Color(0xFF09090B);
  static const darkSurface = Color(0xFF18181B);
  static const darkCard = Color(0xFF27272A);
  static const darkBorder = Color(0xFF3F3F46);
  static const darkMuted = Color(0xFF71717A);
  static const darkText = Color(0xFFFAFAFA);
  static const darkTextMuted = Color(0xFFA1A1AA);
  
  // Light theme  
  static const lightBg = Color(0xFFF4F4F5);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF4F4F5);
  static const lightBorder = Color(0xFFE4E4E7);
  static const lightText = Color(0xFF09090B);
  static const lightTextMuted = Color(0xFF71717A);
  
  // Mood colors
  static const moodAdrenalin = Color(0xFFF97316);
  static const moodMikir = Color(0xFF3B82F6);
  static const moodHaru = Color(0xFFEC4899);
  static const moodSantai = Color(0xFF10B981);
  static const moodKetawa = Color(0xFFEAB308);
  static const moodHoror = Color(0xFF8B5CF6);
  
  // Status colors
  static const statusNowShowing = Color(0xFF10B981);
  static const statusWatchlist = Color(0xFF3B82F6);
  static const statusWatched = Color(0xFF6B7280);
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [amber, rose],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
