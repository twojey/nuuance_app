import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';

/// Énumération définissant les variantes de boutons disponibles
enum NuuanceButtonVariant {
  /// Bouton primaire (fond Indigo)
  primary,
  
  /// Bouton secondaire (bordure Indigo)
  secondary,
  
  /// Bouton tertiaire (texte seulement)
  text,
}

/// Composant bouton standardisé pour l'application Nuuance
///
/// Implémente les variantes de boutons selon les directives de design,
/// avec gestion des états d'interaction et des animations
class NuuanceButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final NuuanceButtonVariant variant;
  final bool isFullWidth;
  final bool isLoading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  
  const NuuanceButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = NuuanceButtonVariant.primary,
    this.isFullWidth = true,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
  });
  
  /// Méthode factory pour créer un bouton avec la variante primaire
  factory NuuanceButton.primary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool isFullWidth = true,
    bool isLoading = false,
    IconData? leadingIcon,
    IconData? trailingIcon,
  }) {
    return NuuanceButton(
      key: key,
      text: label,
      onPressed: onPressed,
      variant: NuuanceButtonVariant.primary,
      isFullWidth: isFullWidth,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
    );
  }

  /// Méthode factory pour créer un bouton avec la variante secondaire
  factory NuuanceButton.secondary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool isFullWidth = true,
    bool isLoading = false,
    IconData? leadingIcon,
    IconData? trailingIcon,
  }) {
    return NuuanceButton(
      key: key,
      text: label,
      onPressed: onPressed,
      variant: NuuanceButtonVariant.secondary,
      isFullWidth: isFullWidth,
      isLoading: isLoading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
    );
  }
  
  @override
  State<NuuanceButton> createState() => _NuuanceButtonState();
}

class _NuuanceButtonState extends State<NuuanceButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    
    // Configuration de l'animation de pression
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    // Détermine si le bouton est actif
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;
    
    // Construit le bouton en fonction de sa variante
    Widget buttonContent = _buildButtonContent();
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPressed ? _scaleAnimation.value : 1.0,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: isEnabled ? (_) {
          setState(() => _isPressed = true);
          _animationController.forward();
        } : null,
        onTapUp: isEnabled ? (_) {
          setState(() => _isPressed = false);
          _animationController.reverse();
        } : null,
        onTapCancel: isEnabled ? () {
          setState(() => _isPressed = false);
          _animationController.reverse();
        } : null,
        child: buttonContent,
      ),
    );
  }
  
  Widget _buildButtonContent() {
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;
    
    switch (widget.variant) {
      case NuuanceButtonVariant.primary:
        return _buildPrimaryButton(isEnabled);
      case NuuanceButtonVariant.secondary:
        return _buildSecondaryButton(isEnabled);
      case NuuanceButtonVariant.text:
        return _buildTextButton(isEnabled);
    }
  }
  
  Widget _buildPrimaryButton(bool isEnabled) {
    return InkWell(
      onTap: isEnabled ? widget.onPressed : null,
      borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      child: Container(
        height: AppDimensions.buttonHeight,
        width: widget.isFullWidth ? double.infinity : null,
        decoration: BoxDecoration(
          color: isEnabled 
            ? _isPressed ? AppColors.indigoDark : AppColors.indigo
            : AppColors.grayMedium,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          boxShadow: isEnabled && !_isPressed
            ? [
                BoxShadow(
                  color: AppColors.indigo.withOpacity(0.2),
                  offset: const Offset(0, 2),
                  blurRadius: 8,
                  spreadRadius: 0,
                ),
              ]
            : null,
        ),
        child: _buildButtonLabel(Colors.white),
      ),
    );
  }
  
  Widget _buildSecondaryButton(bool isEnabled) {
    final Color borderColor = isEnabled ? AppColors.indigo : AppColors.grayMedium;
    final Color textColor = isEnabled ? AppColors.indigo : AppColors.textTertiary;
    
    return InkWell(
      onTap: isEnabled ? widget.onPressed : null,
      borderRadius: BorderRadius.circular(AppDimensions.radiusL),
      child: Container(
        height: AppDimensions.buttonHeight,
        width: widget.isFullWidth ? double.infinity : null,
        decoration: BoxDecoration(
          color: _isPressed && isEnabled ? AppColors.indigoLight : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
        ),
        child: _buildButtonLabel(textColor),
      ),
    );
  }
  
  Widget _buildTextButton(bool isEnabled) {
    final Color textColor = isEnabled ? AppColors.indigo : AppColors.textTertiary;
    
    return InkWell(
      onTap: isEnabled ? widget.onPressed : null,
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      child: Container(
        height: AppDimensions.buttonHeight - 16,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
        decoration: BoxDecoration(
          color: _isPressed && isEnabled ? AppColors.indigoLight : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
        child: _buildButtonLabel(textColor),
      ),
    );
  }
  
  Widget _buildButtonLabel(Color textColor) {
    if (widget.isLoading) {
      return const Center(
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );
    }
    
    return Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leadingIcon != null) ...[
          Icon(widget.leadingIcon, color: textColor, size: 20),
          const SizedBox(width: AppDimensions.paddingS),
        ],
        Text(
          widget.text,
          style: AppTypography.buttonLarge(color: textColor),
          textAlign: TextAlign.center,
        ),
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: AppDimensions.paddingS),
          Icon(widget.trailingIcon, color: textColor, size: 20),
        ],
      ],
    );
  }
}
