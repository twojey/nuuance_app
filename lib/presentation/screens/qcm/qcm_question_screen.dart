import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:nuuance/core/theme/app_colors.dart';
import 'package:nuuance/core/theme/app_typography.dart';
import 'package:nuuance/domain/entities/question.dart';

import 'package:nuuance/presentation/widgets/common/nuuance_button.dart';
import 'package:nuuance/presentation/widgets/option_card.dart';

class QcmQuestionScreen extends StatefulWidget {
  final Question question;
  final Function(int questionId, String answer) onAnswerSelected;
  final VoidCallback onNextQuestion;
  final VoidCallback onPreviousQuestion;
  final bool isResponseValid;
  final int totalQuestions;
  final int currentQuestionIndex;

  const QcmQuestionScreen({
    super.key,
    required this.question,
    required this.onAnswerSelected,
    required this.onNextQuestion,
    required this.onPreviousQuestion,
    required this.isResponseValid,
    required this.totalQuestions,
    required this.currentQuestionIndex,
  });

  @override
  State<QcmQuestionScreen> createState() => _QcmQuestionScreenState();
}

class _QcmQuestionScreenState extends State<QcmQuestionScreen> with TickerProviderStateMixin {
  final TextEditingController _textEditingController = TextEditingController();
  List<String> _selectedOptionIds = [];

  late AnimationController _animationController; // For option cards
  late Animation<Color?> _colorAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _borderColorAnimation;

  late AnimationController _progressBarAnimationController; // For progress bar
  late Animation<double> _progressBarAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _colorAnimation = ColorTween(
      begin: AppColors.cardBackground,
      end: AppColors.indigoLight,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.01, curve: Curves.linear),
      ),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );
    _borderColorAnimation = ColorTween(
      begin: AppColors.grayMedium,
      end: AppColors.indigo,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.01, curve: Curves.linear),
      ),
    );

    _progressBarAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300), // Durée de l'animation de la barre de progression
    );
    _progressBarAnimation = Tween<double>(
      begin: 0.0, // Toujours commencer à 0 pour voir la partie vide
      end: _calculateProgressValue(),
    ).animate(_progressBarAnimationController);

    _textEditingController.addListener(() {
      setState(() {});
    });
  }

  @override
  void didUpdateWidget(covariant QcmQuestionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.question.id != oldWidget.question.id) {
      _textEditingController.clear();
      _selectedOptionIds = [];
      _animationController.reset();

      // Animate progress bar
      final newProgressValue = _calculateProgressValue();
      _progressBarAnimation = Tween<double>(
        begin: _progressBarAnimation.value,
        end: newProgressValue,
      ).animate(_progressBarAnimationController);
      _progressBarAnimationController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _animationController.dispose();
    _progressBarAnimationController.dispose(); // Dispose progress bar controller
    super.dispose();
  }

  int _calculateQuestionNumber() {
    return widget.currentQuestionIndex + 1;
  }

  int _calculateTotalQuestions() {
    return widget.totalQuestions;
  }

  double _calculateProgressValue() {
    if (widget.totalQuestions == 0) return 0.0;
    return (_calculateQuestionNumber() - 1) / (widget.totalQuestions - 1);
  }

  Widget _buildQuestionContent() {
    switch (widget.question.type) {
      case QuestionType.singleChoice:
      case QuestionType.multipleChoice:
        return Column(
          children: [
            ...widget.question.options
                .map((option) => OptionCard(
                      option: option,
                      isSelected: _selectedOptionIds.contains(option.id),
                      animationColor: _selectedOptionIds.contains(option.id) && widget.question.type == QuestionType.singleChoice ? _colorAnimation : null,
                      animationScale: _selectedOptionIds.contains(option.id) && widget.question.type == QuestionType.singleChoice ? _scaleAnimation : null,
                      animationBorderColor: _selectedOptionIds.contains(option.id) && widget.question.type == QuestionType.singleChoice ? _borderColorAnimation : null,
                      onTap: () {
                        setState(() {
                          if (widget.question.type == QuestionType.multipleChoice) {
                            if (_selectedOptionIds.contains(option.id)) {
                              _selectedOptionIds.remove(option.id);
                            } else {
                              _selectedOptionIds.add(option.id);
                            }
                          } else {
                            _selectedOptionIds = [option.id]; // Pour singleChoice, on remplace
                          }
                        });
                        // L'appel à onAnswerSelected sera fait par le bouton 'Suivant' pour les choix multiples
                        // ou immédiatement pour les choix uniques.
                        if (widget.question.type == QuestionType.singleChoice) {
                          widget.onAnswerSelected(widget.question.id, option.id.toString());
                          // Auto-progression for single choice with animation
                          _animationController.reset(); // Réinitialiser l'animation
                          _animationController.forward(from: 0.0).then((_) {
                            debugPrint('Animation terminée, passage à la question suivante.');
                            widget.onNextQuestion();
                          });
                        } else if (widget.question.type == QuestionType.multipleChoice) {
                          // Pour les choix multiples, onAnswerSelected est appelé lors du clic sur le bouton 'Suivant'
                          // On met à jour la réponse dans AppModel ici pour que isResponseValid soit correct
                          widget.onAnswerSelected(widget.question.id, _selectedOptionIds.join(','));
                        }
                      },
                    ))
                .toList(),
            const SizedBox(height: 24.0), // Marge après la dernière OptionCard
          ],
        );
      case QuestionType.text:
        return Column(
          children: [
            TextField(
              controller: _textEditingController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                labelText: 'Votre réponse',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // No need to set _textAnswer here, it's handled by the controller
              },
            ),
            const SizedBox(height: 24.0), // Marge après le TextField
          ],
        );
      case QuestionType.number:
        return Column(
          children: [
            TextField(
              controller: _textEditingController,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
              decoration: const InputDecoration(
                labelText: 'Votre réponse numérique',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // No need to set _textAnswer here, it's handled by the controller
              },
            ),
            const SizedBox(height: 24.0), // Marge après le TextField
          ],
        );

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.graySoft,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (widget.currentQuestionIndex > 0) {
              widget.onPreviousQuestion();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.indigo.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_calculateQuestionNumber()} / ${_calculateTotalQuestions()}',
            style: AppTypography.bodyMedium().copyWith(
              color: AppColors.indigo,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 12.0, // Rendre la barre plus large
              child: Stack(
                children: [
                  // La partie noire de fond qui occupe toute la largeur
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.grayMedium, // Couleur de la partie vide (gris moyen)
                      borderRadius: BorderRadius.circular(6.0), // Bords arrondis
                    ),
                  ),
                  // La partie colorée qui grandit par-dessus
                  AnimatedBuilder(
                    animation: _progressBarAnimation,
                    builder: (context, child) {
                      return FractionallySizedBox(
                        widthFactor: _progressBarAnimation.value,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6.0), // Bords arrondis
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.indigoDark,
                                AppColors.indigo,
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.question.title,
              style: AppTypography.h2(),
            ),
            if (widget.question.subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.question.subtitle!,
                style: AppTypography.bodyMedium().copyWith(color: AppColors.textSecondary),
              ),
            ],
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: _buildQuestionContent(),
              ),
            ),
            if (widget.question.type == QuestionType.text || widget.question.type == QuestionType.number || widget.question.type == QuestionType.multipleChoice)
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0), // Ajout de la marge en bas
                child: NuuanceButton.primary(
                  label: 'Suivant',
                  onPressed: widget.isResponseValid
                      ? () {
                          if (widget.question.type == QuestionType.text || widget.question.type == QuestionType.number) {
                            widget.onAnswerSelected(widget.question.id, _textEditingController.text);
                          } else if (widget.question.type == QuestionType.multipleChoice) {
                            widget.onAnswerSelected(widget.question.id, _selectedOptionIds.join(','));
                          }
                          widget.onNextQuestion();
                        }
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
