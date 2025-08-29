import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Classe regroupant les styles de texte de l'application Nuuance
/// 
/// Définit une hiérarchie typographique cohérente utilisant la police Inter
/// selon les directives de design
class AppTypography {
  static const String fontFamily = 'Inter';
  
  // Titres
  static TextStyle h1({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 36.0,
    fontWeight: FontWeight.w800,  // ExtraBold
    color: color ?? AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -0.5,
  );
  
  static TextStyle h2({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 24.0,
    fontWeight: FontWeight.w700,  // Bold
    color: color ?? AppColors.textPrimary,
    height: 1.3,
    letterSpacing: -0.3,
  );
  
  static TextStyle h3({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,  // SemiBold
    color: color ?? AppColors.textPrimary,
    height: 1.4,
    letterSpacing: -0.2,
  );
  
  // Corps de texte
  static TextStyle bodyLarge({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w500,  // Medium
    color: color ?? AppColors.textSecondary,
    height: 1.5,
  );
  
  static TextStyle bodyMedium({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,  // Regular
    color: color ?? AppColors.textSecondary,
    height: 1.5,
  );
  
  static TextStyle bodySmall({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,  // Regular
    color: color ?? AppColors.textTertiary,
    height: 1.4,
  );
  
  // Boutons
  static TextStyle buttonLarge({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,  // SemiBold
    color: color ?? Colors.white,
    height: 1.4,
    letterSpacing: 0.2,
  );
  
  static TextStyle buttonMedium({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,  // SemiBold
    color: color ?? Colors.white,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  // Labels
  static TextStyle labelLarge({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w500,  // Medium
    color: color ?? AppColors.textSecondary,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle labelMedium({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 13.0,
    fontWeight: FontWeight.w500,  // Medium
    color: color ?? AppColors.textSecondary,
    height: 1.4,
    letterSpacing: 0.1,
  );
  
  static TextStyle labelSmall({Color? color}) => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,  // Medium
    color: color ?? AppColors.textTertiary,
    height: 1.4,
    letterSpacing: 0.1,
  );
}
