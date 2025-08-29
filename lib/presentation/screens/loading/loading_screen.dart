import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/theme.dart';


import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:provider/provider.dart';

class LoadingScreen extends StatefulWidget {
  final VoidCallback onLoadingComplete;

  const LoadingScreen({super.key, required this.onLoadingComplete});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> with TickerProviderStateMixin {
  bool _badgeAnimationInProgress = false;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;
  late AnimationController _textController;
  late Animation<double> _textFadeAnimation;
  
  final List<String> _loadingTexts = [
    'Analyse de votre type de peau...',
    'Préparation de votre routine personnalisée...',
    'Vérification des ingrédients...',
    'Presque terminé...',
  ];
  
  int _currentTextIndex = 0;
  String get _currentText => _loadingTexts[_currentTextIndex];
  late Timer _timer;
  
  @override
  void initState() {
    super.initState();
    
    // Configure le callback pour les badges débloqués
    final appModel = Provider.of<AppModel>(context, listen: false);
    final previousCallback = appModel.onBadgeUnlocked;
    
    // Remplace temporairement le callback pour capturer l'animation de badge
    appModel.setOnBadgeUnlockedCallback(() {
      // Vérifier si le widget est toujours monté avant d'appeler setState
      if (mounted) {
        setState(() {
          _badgeAnimationInProgress = true;
        });
      }
      
      // Attendre que l'animation soit terminée (si elle est gérée ailleurs)
      // et rétablir le callback précédent
      Future.delayed(const Duration(seconds: 3), () {
        // Vérifier si le widget est toujours monté avant d'appeler setState
        if (mounted) {
          setState(() {
            _badgeAnimationInProgress = false;
          });
        }
        
        // Rétablit le callback original de manière sécurisée
        appModel.setOnBadgeUnlockedCallback(() {
          // Appelle le callback précédent s'il existe
          if (previousCallback != null) {
            previousCallback();
          }
        });
        
        // Si l'animation était en cours, appelle l'original aussi
        if (previousCallback != null) {
          previousCallback();
        }
      });
    });
    
    // Contrôleur pour la barre de progression
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    
    // Animation de la progression de 0 à 100%
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));
    
    // Contrôleur pour l'animation du texte
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _textFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeInOut,
    ));
    
    // Démarrer l'animation de progression
    _progressController.forward();
    
    // Démarrer l'animation du texte
    _animateText();
    
    // Changer de texte toutes les 1.5 secondes
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_progressController.status == AnimationStatus.completed && !_badgeAnimationInProgress) {
        timer.cancel();
        widget.onLoadingComplete();
      } else {
        _animateText();
      }
    });
    
    // Quand l'animation est terminée
    _progressController.addStatusListener((status) {
      if (!mounted) return;
      if (status == AnimationStatus.completed && !_badgeAnimationInProgress) {
        widget.onLoadingComplete();
      }
    });
  }
  
  void _animateText() {
    if (!mounted) return;
    setState(() {
      _currentTextIndex = (_currentTextIndex + 1) % _loadingTexts.length;
    });
    
    _textController.reset();
    _textController.forward();
  }

  @override
  void dispose() {
    _timer.cancel();
    _progressController.removeStatusListener((status) {});
    _progressController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.graySoft, // Fond de base de l'application
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Titre sur 2 lignes (sans animation de fondu)
              Column(
                children: [
                  Text(
                    'Préparation',
                    style: AppTypography.h1(
                      color: AppColors.indigo,
                    ).copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.paddingS),
                  Text(
                    'de votre routine',
                    style: AppTypography.h1(
                      color: AppColors.indigo,
                    ).copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              
              const SizedBox(height: AppDimensions.paddingXL * 2),
              
              // Cercle de progression
              SizedBox(
                width: 120,
                height: 120,
                child: AnimatedBuilder(
                  animation: _progressController,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Cercle de fond
                        Container(
                          width: 120,
                          height: 120,
                          padding: const EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            value: _progressAnimation.value,
                            strokeWidth: 8,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.indigo),
                            backgroundColor: AppColors.grayMedium,
                          ),
                        ),
                        // Pourcentage
                        Text(
                          '${(_progressAnimation.value * 100).toInt()}%',
                          style: AppTypography.h2(
                            color: AppColors.indigo,
                          ).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    );
                  },
                ),
              ),
              
              const SizedBox(height: AppDimensions.paddingXL * 2),
              
              // Texte animé
              FadeTransition(
                opacity: _textFadeAnimation,
                child: Text(
                  _currentText,
                  style: AppTypography.bodyLarge(
                    color: AppColors.indigo,
                  ).copyWith(fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
