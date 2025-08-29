import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';

/// Carte standard pour l'affichage de contenu dans l'application Nuuance
///
/// Composant visuel uniforme pour afficher des groupes d'information
/// avec une apparence cohérente selon les directives de design
class NuuanceCard extends StatelessWidget {
  final Widget? child;
  final String? title;
  final Widget? titleTrailing;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final VoidCallback? onTap;
  
  const NuuanceCard({
    super.key,
    this.child,
    this.title,
    this.titleTrailing,
    this.padding,
    this.elevation,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ?? const EdgeInsets.all(AppDimensions.cardPadding);
    final effectiveElevation = elevation ?? AppDimensions.elevationS;
    final effectiveBackgroundColor = backgroundColor ?? AppColors.cardBackground;
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(AppDimensions.radiusL);
    
    final cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          _buildHeader(),
          const SizedBox(height: AppDimensions.paddingM),
        ],
        if (child != null) child!,
      ],
    );
    
    return Material(
      color: effectiveBackgroundColor,
      elevation: effectiveElevation,
      shadowColor: Colors.black.withOpacity(0.08),
      borderRadius: effectiveBorderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: onTap != null ? AppColors.indigoLight : Colors.transparent,
        highlightColor: onTap != null ? AppColors.indigoLight.withOpacity(0.3) : Colors.transparent,
        child: Padding(
          padding: effectivePadding,
          child: cardContent,
        ),
      ),
    );
  }
  
  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            title!,
            style: AppTypography.h3(),
          ),
        ),
        if (titleTrailing != null) titleTrailing!,
      ],
    );
  }
}

/// Version spéciale de NuuanceCard avec une bordure colorée sur le côté gauche
class NuuanceBorderedCard extends StatelessWidget {
  final Widget? child;
  final String? title;
  final Widget? titleTrailing;
  final EdgeInsetsGeometry? padding;
  final double? elevation;
  final Color? backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final VoidCallback? onTap;
  final Color borderColor;
  final double borderWidth;
  
  const NuuanceBorderedCard({
    super.key,
    this.child,
    this.title,
    this.titleTrailing,
    this.padding,
    this.elevation,
    this.backgroundColor,
    this.borderRadius,
    this.onTap,
    required this.borderColor,
    this.borderWidth = 4.0,
  });
  
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NuuanceCard(
          child: child,
          title: title,
          titleTrailing: titleTrailing,
          padding: EdgeInsets.fromLTRB(
            ((padding as EdgeInsets?)?.left ?? AppDimensions.cardPadding) + borderWidth,
            (padding as EdgeInsets?)?.top ?? AppDimensions.cardPadding,
            (padding as EdgeInsets?)?.right ?? AppDimensions.cardPadding,
            (padding as EdgeInsets?)?.bottom ?? AppDimensions.cardPadding,
          ),
          elevation: elevation,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          onTap: onTap,
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: Container(
            width: borderWidth,
            decoration: BoxDecoration(
              color: borderColor,
              borderRadius: BorderRadius.only(
                topLeft: (borderRadius as BorderRadius? ?? BorderRadius.circular(AppDimensions.radiusL)).topLeft,
                bottomLeft: (borderRadius as BorderRadius? ?? BorderRadius.circular(AppDimensions.radiusL)).bottomLeft,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
