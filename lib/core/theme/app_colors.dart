import 'package:flutter/material.dart';

/// Classe regroupant les couleurs de l'application Nuuance
/// 
/// Centralise toutes les couleurs utilisées dans l'application pour
/// assurer une cohérence visuelle selon les directives de design
class AppColors {
  // Couleur Primaire (Branding & Actions)
  static const Color indigo = Color(0xFF6366F1);
  static const Color indigoLight = Color(0xFFEEF2FF);
  static const Color indigoDark = Color(0xFF4F52C2);
  
  // Alias pour faciliter l'utilisation des couleurs principales
  static const Color primary = indigo;
  static const Color secondary = emerald;
  
  // Couleur Secondaire (Succès & Positif - Ancien)
  static const Color emerald = Color(0xFF34D399);
  static const Color emeraldLight = Color(0xFFD1FAE5);
  static const Color emeraldVeryLight = Color(0xFFF0FAF5);
  static const Color emeraldDark = Color(0xFF065F46);

  // Couleur de Complétion (Bleu Pastel)
  static const Color completionBlue = Color(0xFFADD8E6); // Un bleu pastel moyen
  static const Color completionBlueLight = Color(0xFFE0F2F7); // Un bleu pastel très clair
  static const Color completionBlueDark = Color(0xFF87CEEB); // Un bleu pastel un peu plus foncé
  
  // Couleur Accent (Luminosité & Attention)
  static const Color yellowPale = Color(0xFFFDE68A);
  static const Color yellowLight = Color(0xFFFEF3C7);
  static const Color yellowDark = Color(0xFF92400E);
  
  // Couleurs Neutres (Fonds & Contenus)
  static const Color mainBackground = Color(0xFFE0F2F7);  // Bleu très clair
  static const Color cardBackground = Colors.white;
  static const Color graySoft = Color(0xFFF0F4F7);
  static const Color grayMedium = Color(0xFFCBD5E1);
  static const Color pastelBlue = Color(0xFFA7C7E7);
  static const Color backgroundGrey = Color(0xFFF1F5F9); // Gris clair pour les fonds
  
  // Couleurs de Texte
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textDark = textPrimary; // Alias pour la couleur principale de texte
  
  // Couleurs de Statut
  static const Color success = Color(0xFF34D399);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color successBorder = Color(0xFFA7F3D0);
  static const Color successText = Color(0xFF065F46);
  
  static const Color warning = Color(0xFFFEBD5A);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningBorder = Color(0xFFFDE68A);
  static const Color warningText = Color(0xFF92400E);
  
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorBorder = Color(0xFFFECACA);
  static const Color errorText = Color(0xFF991B1B);
  
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFEFF6FF);
  static const Color infoBorder = Color(0xFFBFDBFE);
  static const Color infoText = Color(0xFF1E40AF);
}
