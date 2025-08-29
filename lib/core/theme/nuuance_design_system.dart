import 'package:flutter/material.dart';
import 'package:nuuance/core/theme/app_colors.dart';
import 'package:nuuance/core/theme/app_dimensions.dart';
import 'package:nuuance/core/theme/app_typography.dart';

/// # Nuuance Design System
///
/// Ce document synthétise les principes de branding de Nuuance et les traduit
/// en règles d'UI/UX concrètes pour assurer une cohérence visuelle et
/// une expérience utilisateur qui reflète l'identité de la marque : Intelligente,
/// Empatique, Fiable, Claire, Bienveillante, Moderne.
///
/// Basé sur le document de branding fourni, ce guide spécifie l'apparence
/// et le comportement des composants UI pour une customisation optimale.

class NuuanceDesignSystem {
  // --- 1. Principes Généraux ---
  // L'interface de Nuuance sera minimaliste mais chaleureuse, scientifique mais accessible,
  // et épurée mais riche en feedback. Elle doit respirer la sérénité, la précision,
  // et l'authenticité, en offrant un sentiment de lumière et de modernité.

  // --- 2. Couleurs (Réaffirmation et Usage Contextuel) ---
  // Voir `app_colors.dart` pour les définitions exactes.
  // Utilisation :
  // - `AppColors.indigo`: Éléments d'action principaux, titres importants, branding.
  // - `AppColors.emerald`: Indicateurs de succès, validations positives, icônes de confirmation.
  // - `AppColors.yellowPale`: Accents très parcimonieux pour l'attention.
  // - `AppColors.mainBackground`: Fond principal des écrans.
  // - `AppColors.cardBackground`: Fond des cartes et zones de contenu importantes.
  // - `AppColors.graySoft`, `AppColors.grayMedium`: Textes secondaires, séparateurs, états désactivés.
  // - `AppColors.textPrimary`: Texte principal (noir).
  // - `AppColors.textSecondary`: Textes secondaires (gris foncé).

  // --- 3. Typographie (Inter) ---
  // Voir `app_typography.dart` pour les styles exacts.
  // Utilisation :
  // - `AppTypography.h1`, `h2`, `h3`: Titres et appels à l'action principaux.
  // - `AppTypography.bodyLarge`, `bodyMedium`, `bodySmall`: Corps de texte, labels, informations détaillées.
  // - `AppTypography.buttonLarge`, `buttonMedium`: Styles pour les textes des boutons.
  // - `AppTypography.labelLarge`, `labelMedium`: Labels de formulaires, navigation.

  // --- 4. Formes et Radii ---
  // Tous les composants interactifs et conteneurs de contenu utiliseront des rayons de bordure généreux.
  // Ombres subtiles et dégradées pour créer une légère profondeur.

  static BorderRadius borderRadiusXL = BorderRadius.circular(AppDimensions.radiusXL); // rounded-xl
  static BorderRadius borderRadiusL = BorderRadius.circular(AppDimensions.radiusL);   // rounded-lg
  static BorderRadius borderRadiusM = BorderRadius.circular(AppDimensions.radiusM);   // rounded-md
  static BorderRadius borderRadiusS = BorderRadius.circular(AppDimensions.radiusS);   // rounded-sm

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      spreadRadius: 1,
      blurRadius: 5,
      offset: const Offset(0, 3),
    ),
  ];

  // --- 5. Composants Spécifiques ---

  /// ## 5.1 Boutons
  /// Styles pour les boutons principaux et secondaires.
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: AppColors.indigo, // Fond Indigo
    foregroundColor: Colors.white,     // Texte blanc
    shape: RoundedRectangleBorder(borderRadius: borderRadiusXL), // rounded-xl
    elevation: AppDimensions.elevationM, // Ombre douce
    textStyle: AppTypography.buttonLarge(),
    padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM, horizontal: AppDimensions.paddingL),
  );

  static ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: AppColors.indigo, // Texte Indigo
    side: const BorderSide(color: AppColors.indigo, width: 1.5), // Bordure Indigo
    shape: RoundedRectangleBorder(borderRadius: borderRadiusXL), // rounded-xl
    textStyle: AppTypography.buttonLarge(),
    padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM, horizontal: AppDimensions.paddingL),
  );

  /// ## 5.2 Cartes
  /// Utilisées pour structurer le contenu (résultats, fiches produit).
  static BoxDecoration cardDecoration = BoxDecoration(
    color: AppColors.cardBackground, // Fond blanc pur
    borderRadius: borderRadiusL, // rounded-lg
    boxShadow: softShadow,
  );

  /// ## 5.3 Champs de Saisie
  /// Bords arrondis, bordure fine par défaut, focus en Indigo.
  static InputDecorationTheme inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.graySoft, // Fond gris doux
    border: OutlineInputBorder(
      borderRadius: borderRadiusL, // rounded-lg
      borderSide: BorderSide.none, // Pas de bordure par défaut
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: borderRadiusL,
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: borderRadiusL,
      borderSide: const BorderSide(color: AppColors.indigo, width: 1.5), // Bordure Indigo au focus
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: borderRadiusL,
      borderSide: const BorderSide(color: AppColors.error, width: 1.5), // Bordure rouge en cas d'erreur
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: borderRadiusL,
      borderSide: const BorderSide(color: AppColors.error, width: 2.0), // Bordure rouge plus épaisse en cas d'erreur et focus
    ),
    labelStyle: AppTypography.bodyMedium(color: AppColors.textSecondary),
    hintStyle: AppTypography.bodyMedium(color: AppColors.textTertiary),
    contentPadding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM, horizontal: AppDimensions.paddingL),
  );

  /// ## 5.4 BottomNavigationBar
  /// Styles pour la barre de navigation inférieure.
  static BottomNavigationBarThemeData bottomNavigationBarTheme = BottomNavigationBarThemeData(
    backgroundColor: AppColors.cardBackground, // Fond blanc pur
    selectedItemColor: AppColors.indigo, // Indigo pour l'élément sélectionné
    unselectedItemColor: AppColors.textSecondary, // Gris doux pour les éléments non sélectionnés
    selectedLabelStyle: AppTypography.labelMedium(color: AppColors.indigo),
    unselectedLabelStyle: AppTypography.labelMedium(color: AppColors.textSecondary),
    type: BottomNavigationBarType.fixed, // Assure que tous les labels sont visibles
    elevation: AppDimensions.elevationM, // Ombre douce
  );

  // --- 6. Iconographie ---
  // Style linéaire, minimaliste et moderne. Couleurs: Indigo pour les actions, Émeraude/Rouge pour les statuts.

  // --- 7. Animations et Micro-interactions ---
  // Fluides, rapides et intentionnelles. Transitions douces, feedback visuel immédiat.
}
