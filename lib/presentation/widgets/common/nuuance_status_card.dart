import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';

/// Énumération définissant les types de statut disponibles
enum StatusType {
  /// Statut de succès (compatibilité)
  success,
  
  /// Statut d'avertissement ou neutre
  warning,
  
  /// Statut d'erreur (incompatibilité)
  error,
  
  /// Statut informatif
  info,
}

/// Carte de statut pour afficher les résultats d'analyse
///
/// Composant visuel pour communiquer clairement les statuts de compatibilité
/// ou d'autres types de résultats, avec des codes couleur appropriés
class NuuanceStatusCard extends StatelessWidget {
  final StatusType type;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? customContent;
  
  const NuuanceStatusCard({
    super.key,
    required this.type,
    required this.title,
    this.subtitle,
    this.icon,
    this.customContent,
  });
  
  @override
  Widget build(BuildContext context) {
    // Obtenir les couleurs appropriées en fonction du type de statut
    final statusColors = _getStatusColors();
    
    // Obtenir l'icône appropriée si non spécifiée
    final IconData statusIcon = icon ?? _getDefaultIcon();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: statusColors.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(
          color: statusColors.borderColor,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                statusIcon,
                color: statusColors.textColor,
                size: AppDimensions.iconL,
              ),
              const SizedBox(width: AppDimensions.paddingM),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.h3(color: statusColors.textColor),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppDimensions.paddingM),
            Padding(
              padding: const EdgeInsets.only(left: AppDimensions.iconL + AppDimensions.paddingM),
              child: Text(
                subtitle!,
                style: AppTypography.bodyMedium(color: statusColors.textColor),
              ),
            ),
          ],
          if (customContent != null) ...[
            const SizedBox(height: AppDimensions.paddingM),
            customContent!,
          ],
        ],
      ),
    );
  }
  
  /// Renvoie les couleurs appropriées en fonction du type de statut
  _StatusColors _getStatusColors() {
    switch (type) {
      case StatusType.success:
        return _StatusColors(
          backgroundColor: AppColors.successLight,
          borderColor: AppColors.successBorder,
          textColor: AppColors.successText,
        );
      case StatusType.warning:
        return _StatusColors(
          backgroundColor: AppColors.warningLight,
          borderColor: AppColors.warningBorder,
          textColor: AppColors.warningText,
        );
      case StatusType.error:
        return _StatusColors(
          backgroundColor: AppColors.errorLight,
          borderColor: AppColors.errorBorder,
          textColor: AppColors.errorText,
        );
      case StatusType.info:
        return _StatusColors(
          backgroundColor: AppColors.infoLight,
          borderColor: AppColors.infoBorder,
          textColor: AppColors.infoText,
        );
    }
  }
  
  /// Renvoie l'icône par défaut en fonction du type de statut
  IconData _getDefaultIcon() {
    switch (type) {
      case StatusType.success:
        return Icons.check_circle_outlined;
      case StatusType.warning:
        return Icons.warning_amber_outlined;
      case StatusType.error:
        return Icons.error_outline;
      case StatusType.info:
        return Icons.info_outline;
    }
  }
}

/// Classe auxiliaire pour gérer les ensembles de couleurs par type de statut
class _StatusColors {
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  
  _StatusColors({
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });
}
