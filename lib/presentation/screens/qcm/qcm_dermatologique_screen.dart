import 'package:flutter/material.dart';
import '../../../domain/entities/question.dart';
import '../../../domain/controllers/qcm_dermatologique_controller.dart';
import '../../../data/qcm_dermatologique_data.dart';
import '../../widgets/common/nuuance_app_bar.dart';
import '../../widgets/common/nuuance_button.dart';
import '../profile/profil_dermatologique_screen.dart';
import '../../../core/theme/theme.dart';

class QcmDermatologiqueScreen extends StatefulWidget {
  static const routeName = '/qcm-dermatologique';

  const QcmDermatologiqueScreen({super.key});

  @override
  State<QcmDermatologiqueScreen> createState() => _QcmDermatologiqueScreenState();
}

class _QcmDermatologiqueScreenState extends State<QcmDermatologiqueScreen> {
  late final QcmDermatologiqueController _controller;
  final TextEditingController _textEditingController = TextEditingController();
  final List<String> _selectedOptions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = QcmDermatologiqueController(questionnaireDeramtologique);
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  // Gestion des réponses selon le type de question
  void _handleResponse() {
    final question = _controller.currentQuestion;

    setState(() {
      _isLoading = true;
    });

    switch (question.type) {
      case QuestionType.singleChoice:
        if (_selectedOptions.isNotEmpty) {
          _controller.selectOption(_selectedOptions.first);
        }
        break;
      case QuestionType.multipleChoice:
        _controller.selectMultipleOptions(_selectedOptions);
        break;
      case QuestionType.text:
        if (_textEditingController.text.isNotEmpty) {
          _controller.saveTextAnswer(_textEditingController.text);
        }
        break;
      case QuestionType.number:
        final numValue = int.tryParse(_textEditingController.text);
        if (numValue != null) {
          _controller.saveNumericAnswer(numValue);
        }
        break;
    }

    // Réinitialisation des champs
    _selectedOptions.clear();
    _textEditingController.clear();

    // Si c'est la dernière question, générer le profil
    if (_controller.isLastQuestion) {
      _finalizeQuestionnaire();
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Finalisation du questionnaire et génération du profil
  Future<void> _finalizeQuestionnaire() async {
    try {
      final profil = await _controller.finaliserQuestionnaire();
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // Navigation vers l'écran du profil dermatologique
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ProfilDermatologiqueScreen(profil: profil),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la génération du profil: $e')),
        );
      }
    }
  }

  // Gestion du bouton précédent
  void _handlePrevious() {
    _selectedOptions.clear();
    _textEditingController.clear();
    setState(() {
      _controller.goToPreviousQuestion();
    });
  }

  // Gestion de la sélection d'une option (choix unique)
  void _handleOptionSelection(String optionId) {
    setState(() {
      _selectedOptions
        ..clear()
        ..add(optionId);
    });
  }

  // Gestion de la sélection d'options multiples
  void _handleMultipleOptionSelection(String optionId) {
    setState(() {
      if (_selectedOptions.contains(optionId)) {
        _selectedOptions.remove(optionId);
      } else {
        _selectedOptions.add(optionId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final question = _controller.currentQuestion;
    final progress = _controller.progress;

    return Scaffold(
      appBar: NuuanceAppBar(
        title: 'Questionnaire Dermatologique',
        showBackButton: true,
        onBackPressed: () {
          Navigator.of(context).pop();
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Barre de progression
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.backgroundGrey,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 10,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Question ${_controller.totalQuestions > 0 ? (_controller.currentQuestion.id) : 0}/${_controller.totalQuestions}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question
                      Text(
                        question.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24.0),

                      // Contenu selon le type de question
                      _buildQuestionContent(question),

                      const SizedBox(height: 24.0),
                    ],
                  ),
                ),
              ),
            ),

            // Boutons de navigation
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Bouton précédent
                  if (!_controller.isFirstQuestion)
                    NuuanceButton.secondary(
                      label: 'Précédent',
                      onPressed: _handlePrevious,
                    )
                  else
                    const SizedBox(width: 100),

                  // Bouton suivant ou finaliser
                  NuuanceButton.primary(
                    label: _controller.isLastQuestion ? 'Finaliser' : 'Suivant',
                    onPressed: _isResponseValid() ? _handleResponse : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Construction du contenu selon le type de question
  Widget _buildQuestionContent(Question question) {
    switch (question.type) {
      case QuestionType.singleChoice:
        return _buildSingleChoiceQuestion(question);
      case QuestionType.multipleChoice:
        return _buildMultipleChoiceQuestion(question);
      case QuestionType.text:
        return _buildTextQuestion();
      case QuestionType.number:
        return _buildNumberQuestion();
    }
  }

  // Construction d'une question à choix unique
  Widget _buildSingleChoiceQuestion(Question question) {
    return Column(
      children: question.options.map((option) {
        final isSelected = _selectedOptions.contains(option.id);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          elevation: isSelected ? 4 : 1,
          child: InkWell(
            onTap: () => _handleOptionSelection(option.id),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Radio<String>(
                    value: option.id,
                    groupValue: _selectedOptions.isNotEmpty ? _selectedOptions.first : null,
                    onChanged: (value) {
                      if (value != null) {
                        _handleOptionSelection(value);
                      }
                    },
                    activeColor: AppColors.primary,
                  ),
                  Expanded(child: Text(option.text)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Construction d'une question à choix multiples
  Widget _buildMultipleChoiceQuestion(Question question) {
    return Column(
      children: question.options.map((option) {
        final isSelected = _selectedOptions.contains(option.id);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          elevation: isSelected ? 4 : 1,
          child: InkWell(
            onTap: () => _handleMultipleOptionSelection(option.id),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    onChanged: (selected) {
                      if (selected != null) {
                        _handleMultipleOptionSelection(option.id);
                      }
                    },
                    activeColor: AppColors.primary,
                  ),
                  Expanded(child: Text(option.text)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Construction d'une question textuelle
  Widget _buildTextQuestion() {
    return TextField(
      controller: _textEditingController,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Votre réponse...',
      ),
      maxLines: 3,
    );
  }

  // Construction d'une question numérique
  Widget _buildNumberQuestion() {
    return TextField(
      controller: _textEditingController,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Entrez un nombre',
      ),
      keyboardType: TextInputType.number,
    );
  }

  // Validation de la réponse actuelle
  bool _isResponseValid() {
    final question = _controller.currentQuestion;
    
    switch (question.type) {
      case QuestionType.singleChoice:
        return _selectedOptions.isNotEmpty;
      case QuestionType.multipleChoice:
        return true; // Possibilité de ne rien sélectionner pour les questions à choix multiples
      case QuestionType.text:
        return _textEditingController.text.isNotEmpty;
      case QuestionType.number:
        // Vérifie si le texte est un nombre valide et non vide
        if (_textEditingController.text.isEmpty) return false;
        return double.tryParse(_textEditingController.text) != null;
    }
  }
}
