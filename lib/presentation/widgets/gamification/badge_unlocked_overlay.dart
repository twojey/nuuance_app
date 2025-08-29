import 'package:flutter/material.dart';
import 'package:nuuance/core/theme/theme.dart';
import 'package:nuuance/core/models/gamification_models.dart' as gm;

class BadgeUnlockedOverlay extends StatefulWidget {
  final gm.Badge badge;
  final VoidCallback onDismissed;

  const BadgeUnlockedOverlay({
    super.key,
    required this.badge,
    required this.onDismissed,
  });

  @override
  State<BadgeUnlockedOverlay> createState() => _BadgeUnlockedOverlayState();
}

class _BadgeUnlockedOverlayState extends State<BadgeUnlockedOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0), // Commence au-dessus de l'écran
      end: Offset.zero, // Glisse jusqu'à sa position finale
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();

    // Disparaît après 3 secondes
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _controller.reverse().then((_) => widget.onDismissed());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + AppDimensions.paddingM, // Marge en haut (safe area + petite marge)
      left: AppDimensions.paddingM, // Marge à gauche
      right: AppDimensions.paddingM, // Marge à droite
      child: SlideTransition(
        position: _offsetAnimation,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            decoration: BoxDecoration(
              color: Colors.black, // Couleur de fond du badge (noir)
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppDimensions.radiusL)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.white, size: 40),
                  const SizedBox(width: AppDimensions.paddingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Badge débloqué !',
                          style: AppTypography.bodyLarge(color: Colors.white),
                        ),
                        Text(
                          widget.badge.name,
                          style: AppTypography.h3(color: Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
