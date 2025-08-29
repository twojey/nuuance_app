import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';

/// Écran d'accueil / splash screen de l'application Nuuance
///
/// Premier écran affiché lors du lancement de l'application,
/// présentant le logo, la tagline et un bouton d'action principal
class SplashScreen extends StatelessWidget {
  final VoidCallback onStart;
  
  const SplashScreen({
    super.key,
    required this.onStart,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // Logo et tagline centrés
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animation du logo qui apparaît progressivement
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Text(
                          'Nuuance',
                          style: AppTypography.h1(color: AppColors.indigo).copyWith(
                            fontSize: 48.0,
                            letterSpacing: -1.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.paddingM),
                        // Tagline qui apparaît avec un léger délai
                        // Animation avec délai géré manuellement
                        FutureBuilder<void>(
                          future: Future.delayed(const Duration(milliseconds: 400)),
                          builder: (context, snapshot) {
                            return TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.0, end: snapshot.connectionState == ConnectionState.done ? 1.0 : 0.0),
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: child,
                                );
                              },
                              child: Text(
                                'La Clarté pour une Peau Unique',
                                style: AppTypography.bodyLarge(color: AppColors.textSecondary),
                                textAlign: TextAlign.center,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Bouton positionné en bas de l'écran
            Positioned(
              left: AppDimensions.screenPadding,
              right: AppDimensions.screenPadding,
              bottom: MediaQuery.of(context).padding.bottom + AppDimensions.paddingXL,
              child: FutureBuilder<void>(
                future: Future.delayed(const Duration(milliseconds: 800)),
                builder: (context, snapshot) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: snapshot.connectionState == ConnectionState.done ? 1.0 : 0.0),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 40 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: ElevatedButton(
                      onPressed: onStart,
                      child: Text('Démarrer l\'Expérience'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
