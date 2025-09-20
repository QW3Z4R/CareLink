import 'package:flutter/material.dart';

class AppColors {
  // Main color palette from the design
  static const Color teal = Color(0xFF8CB4B3);      // Primary teal
  static const Color sage = Color(0xFFB9CFB7);      // Sage green
  static const Color blue = Color(0xFF94AEC4);      // Soft blue
  static const Color mint = Color(0xFF91B5A8);      // Mint green
  static const Color lavender = Color(0xFFA1A2D2);  // Light lavender
  static const Color purple = Color(0xFFA3A5D2);    // Soft purple

  // Feature card colors
  static const Color moodJournalColor = blue;       // Soft blue for mood
  static const Color habitTrackerColor = sage;      // Sage for habits
  static const Color meditationColor = mint;        // Mint for meditation
  static const Color assessmentColor = mint;        // Mint for assessment
  static const Color communityColor = lavender;     // Lavender for community
  static const Color analyticsColor = purple;       // Purple for analytics

  // Background gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF0F2FF), // Very light lavender
      Color(0xFFE8F4F3), // Very light teal
    ],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFF8FAFA),
    ],
  );

  // Text colors
  static const Color primaryText = Color(0xFF2D3748);
  static const Color secondaryText = Color(0xFF718096);
  static const Color lightText = Color(0xFFFFFFFF);

  // Utility colors
  static const Color success = Color(0xFF48BB78);
  static const Color warning = Color(0xFFED8936);
  static const Color error = Color(0xFFF56565);
  static const Color info = Color(0xFF4299E1);
}