import 'package:flutter/material.dart';

class AppColors {
  // Paleta principal basada en la imagen
  static const Color primary = Color(0xFF00BFA6);       // Turquesa medio (botón principal)
  static const Color secondary = Color(0xFF00BFA5);     // Verde azulado suave (perro)
  static const Color accent = Color(0xFFFFE082);        // Amarillo pastel (gato)
  static const Color background = Color(0xFFF1F8F9);    // Gris muy claro (fondo general)
  static const Color surface = Color(0xFFFFFFFF);       // Blanco para superficies (tarjetas, inputs)

  // Textos
  static const Color textPrimary = Color(0xFF37474F);   // Gris oscuro (texto principal)
  static const Color textSecondary = Color(0xFF455A64); // Gris medio (texto secundario)
  static const Color textOnPrimary = Color(0xFFFFFFFF); // Blanco (texto en botones)

  // Bordes y contornos
  static const Color outline = Color(0xFF263238);       // Gris oscuro (contornos)
  static const Color border = Color(0xFFB0BEC5);        // Gris claro para bordes
  static const Color borderFocused = Color(0xFF00BFA6); // Turquesa para bordes activos

  // Estados
  static const Color success = Color(0xFF00C853);       // Verde éxito
  static const Color warning = Color(0xFFFF9800);       // Naranja advertencia
  static const Color error = Color(0xFFE57373);         // Rojo error suave

  // Grises adicionales
  static const Color grey50 = Color(0xFFFAFBFC);        // Gris muy claro
  static const Color grey100 = Color(0xFFF5F6F7);       // Gris claro
  static const Color grey200 = Color(0xFFE1E8ED);       // Gris medio-claro
  static const Color grey300 = Color(0xFFCFD8DC);       // Gris medio
  static const Color grey400 = Color(0xFFB0BEC5);       // Gris medio-oscuro
  static const Color grey500 = Color(0xFF90A4AE);       // Gris oscuro
  static const Color grey600 = Color(0xFF78909C);       // Gris muy oscuro

  // Colores con transparencia
  static Color primaryWithOpacity(double opacity) => primary.withOpacity(opacity);
  static Color secondaryWithOpacity(double opacity) => secondary.withOpacity(opacity);
  static Color accentWithOpacity(double opacity) => accent.withOpacity(opacity);
  static Color textPrimaryWithOpacity(double opacity) => textPrimary.withOpacity(opacity);
  static Color textSecondaryWithOpacity(double opacity) => textSecondary.withOpacity(opacity);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [background, surface],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Sombras
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: textPrimary.withOpacity(0.08),
      blurRadius: 25,
      offset: const Offset(0, 15),
      spreadRadius: -5,
    ),
    BoxShadow(
      color: textPrimary.withOpacity(0.04),
      blurRadius: 10,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> get buttonShadow => [
    BoxShadow(
      color: primary.withOpacity(0.4),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> get logoShadow => [
    BoxShadow(
      color: primary.withOpacity(0.3),
      blurRadius: 15,
      offset: const Offset(0, 8),
      spreadRadius: 2,
    ),
  ];
}