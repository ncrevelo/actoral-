import 'package:flutter/material.dart';

/// Paleta de colores de la aplicación con tema cinematográfico

class AppColors {
  AppColors._();

  // Colores primarios - Tema dramático/cinematográfico
  static const Color primary = Color(0xFF1A1A2E); // Azul oscuro profundo
  static const Color primaryLight = Color(0xFF16213E); // Azul marino
  static const Color primaryDark = Color(0xFF0F0F1E); // Casi negro azulado

  // Colores de acento - Dorado elegante (como premios Oscar)
  static const Color accent = Color(0xFFD4AF37); // Dorado
  static const Color accentLight = Color(0xFFE8C547); // Dorado claro
  static const Color accentDark = Color(0xFFB8941F); // Dorado oscuro

  // Colores secundarios
  static const Color secondary = Color(0xFFE94560); // Rojo dramático
  static const Color secondaryLight = Color(0xFFFF6B85); // Rosa coral
  static const Color secondaryDark = Color(0xFFC62E48); // Rojo oscuro

  // Backgrounds
  static const Color background = Color(0xFF0F0F1E);
  static const Color surface = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFF252540);

  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF808080);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE94560);
  static const Color info = Color(0xFF2196F3);

  // Feature colors
  static const Color scriptColor = Color(0xFF9B59B6); // Púrpura para guiones
  static const Color characterColor = Color(0xFF3498DB); // Azul para personajes
  static const Color rehearsalColor = Color(0xFFE74C3C); // Rojo para ensayos
  static const Color calendarColor = Color(0xFF2ECC71); // Verde para calendario

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dramaticGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
