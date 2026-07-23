/// App Color Constants
/// Defines the complete color palette for the Smart Hospital Management System.
/// Uses Material Design 3 color tokens with a Blue + Teal combination.
library;

import 'package:flutter/material.dart';

class AppColors {
  // ─── Private constructor — pure constants class ───────────────────────────
  AppColors._();

  // ─── Primary Palette (Blue) ───────────────────────────────────────────────
  static const Color primary = Color(0xFF1565C0);          // Blue 800
  static const Color primaryLight = Color(0xFF1E88E5);     // Blue 600
  static const Color primaryLighter = Color(0xFF42A5F5);   // Blue 400
  static const Color primaryDark = Color(0xFF0D47A1);      // Blue 900
  static const Color primaryContainer = Color(0xFFBBDEFB); // Blue 100

  // ─── Secondary Palette (Teal) ─────────────────────────────────────────────
  static const Color secondary = Color(0xFF00796B);         // Teal 700
  static const Color secondaryLight = Color(0xFF26A69A);    // Teal 400
  static const Color secondaryLighter = Color(0xFF80CBC4);  // Teal 200
  static const Color secondaryDark = Color(0xFF004D40);     // Teal 900
  static const Color secondaryContainer = Color(0xFFB2DFDB);// Teal 100

  // ─── Background & Surface ─────────────────────────────────────────────────
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F4FF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE8ECF4);

  // ─── Text Colors ──────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1F36);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);
  static const Color textLink = Color(0xFF1565C0);

  // ─── Status Colors ────────────────────────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFF57F17);
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF0277BD);
  static const Color infoLight = Color(0xFFE1F5FE);

  // ─── Appointment Status Colors ────────────────────────────────────────────
  static const Color statusUpcoming = Color(0xFF1565C0);
  static const Color statusUpcomingBg = Color(0xFFE3F2FD);
  static const Color statusCompleted = Color(0xFF2E7D32);
  static const Color statusCompletedBg = Color(0xFFE8F5E9);
  static const Color statusCancelled = Color(0xFFD32F2F);
  static const Color statusCancelledBg = Color(0xFFFFEBEE);
  static const Color statusPending = Color(0xFFF57F17);
  static const Color statusPendingBg = Color(0xFFFFF8E1);

  // ─── Gradient Definitions ─────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1565C0), Color(0xFF0D47A1), Color(0xFF004D40)],
    stops: [0.0, 0.6, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E88E5), Color(0xFF00796B)],
  );

  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00796B), Color(0xFF004D40)],
  );

  // ─── Shadow ───────────────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF1565C0).withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 4),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 2),
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
          spreadRadius: 0,
        ),
      ];

  // ─── Dark Mode Colors ─────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F1923);
  static const Color darkSurface = Color(0xFF1A2332);
  static const Color darkCard = Color(0xFF1E2C3D);
  static const Color darkDivider = Color(0xFF2A3A4D);
  static const Color darkTextPrimary = Color(0xFFE8ECF4);
  static const Color darkTextSecondary = Color(0xFF8FA3B1);
}
