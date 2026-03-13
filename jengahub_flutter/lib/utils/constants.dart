import 'package:flutter/material.dart';

class AppConstants {
  static const String baseUrl = 'https://jengahub-api.onrender.com/api';
  

  // App Colors
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color background = Color(0xFF020617);
  static const Color surface = Color(0xFF0F172A);
  static const Color surfaceLight = Color(0xFF1E293B);
  static const Color border = Color(0xFF334155);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  

  // Status colors
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'paid':
      case 'completed':
        return success;
      case 'pending':
      case 'planning':
        return warning;
      case 'applied':
      case 'in progress':
        return primary;
      case 'stalled':
        return error;
      default:
        return textSecondary;
    }
  }
}
