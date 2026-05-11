import 'package:flutter/material.dart';

class AppColors {
  // Primary Brand Colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);

  // Secondary Colors
  static const Color secondary = Color(0xFF8B5CF6); // Purple
  static const Color accent = Color(0xFF06B6D4); // Cyan

  // Status Colors (9 Status System)
  static const Color interested = Color(0xFF10B981); // Green
  static const Color notInterested = Color(0xFFEF4444); // Red
  static const Color noAnswer = Color(0xFFF59E0B); // Amber
  static const Color callbackRequested = Color(0xFF3B82F6); // Blue
  static const Color wrongNumber = Color(0xFF6B7280); // Gray
  static const Color rejected = Color(0xFFF43F5E); // Rose
  static const Color lineBusy = Color(0xFFF97316); // Orange
  static const Color notReachable = Color(0xFF64748B); // Slate
  static const Color followUp = Color(0xFFA855F7); // Purple

  // Loan Type Colors
  static const Color homeLoan = Color(0xFFEF4444); // Red
  static const Color personalLoan = Color(0xFF3B82F6); // Blue
  static const Color businessLoan = Color(0xFF8B5CF6); // Purple
  static const Color educationLoan = Color(0xFF10B981); // Green
  static const Color vehicleLoan = Color(0xFFF59E0B); // Amber
  static const Color goldLoan = Color(0xFFEAB308); // Yellow
  static const Color agricultureLoan = Color(0xFF22C55E); // Lime

  // Background Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E293B);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);
  static const Color textDark = Color(0xFFFFFFFF);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Utility Colors
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Border & Divider
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFF334155);
  static const Color divider = Color(0xFFE2E8F0);

  // Shadow Colors
  static const Color shadow = Color(0x1A000000);
  static const Color shadowDark = Color(0x40000000);
}