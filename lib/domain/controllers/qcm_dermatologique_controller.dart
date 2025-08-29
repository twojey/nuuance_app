import '../entities/question.dart';
import '../entities/profil_dermatologique.dart';
import '../services/analyseur_dermatologique.dart';
import '../../data/repositories/profil_dermatologique_repository.dart';

/// Contrôleur spécifique pour le questionnaire dermatologique
/// Étend le comportement de base de QCM avec des fonctionnalités spécifiques
/// à l'analyse dermatologique
class QcmDermatologiqueController {
  final List<Question> _questions;
  final Map<String, dynamic> _reponses = {};
  final ProfilDermatologiqueRepository _repository = ProfilDermatologiqueRepository();
  int _currentQuestionIndex = 0;

  QcmDermatologiqueController(this._questions);

  /// Renvoie la question actuelle
  Question get currentQuestion => _questions[_currentQuestionIndex];

  /// Renvoie le nombre total de questions
  int get totalQuestions => _questions.length;

  /// Calcule la progression actuelle dans le questionnaire (0.0 - 1.0)
  double get progress => (_currentQuestionIndex + 1) / _questions.length;

  /// Indique si on est à la dernière question
  bool get isLastQuestion => _currentQuestionIndex >= _questions.length - 1;
  
  /// Indique si on est à la première question
  bool get isFirstQuestion => _currentQuestionIndex <= 0;

  /// Sélectionne une option et navigue à la question suivante
  void selectOption(String optionId) {
    // Sauvegarde de la réponse
    _saveAnswer(currentQuestion.id.toString(), optionId);
    
    final selectedOption = currentQuestion.options.firstWhere((option) => option.id == optionId);
    
    // Navigation à la question suivante
    if (selectedOption.nextQuestionId != null) {
      _currentQuestionIndex = _questions.indexWhere((q) => q.id == selectedOption.nextQuestionId);
    } else {
      _currentQuestionIndex++;
    }
  }

  /// Sélectionne plusieurs options pour une question à choix multiples
  void selectMultipleOptions(List<String> optionIds) {
    // Sauvegarde des réponses multiples
    _saveMultipleAnswers(currentQuestion.id.toString(), optionIds);
    
    // Passage à la question suivante (pour les choix multiples, on prend la navigation
    // de la première option ou on avance simplement d'une question)
    if (optionIds.isNotEmpty) {
      final firstOption = currentQuestion.options.firstWhere((option) => option.id == optionIds[0]);
      if (firstOption.nextQuestionId != null) {
        _currentQuestionIndex = _questions.indexWhere((q) => q.id == firstOption.nextQuestionId);
      } else {
        _currentQuestionIndex++;
      }
    } else {
      _currentQuestionIndex++;
    }
  }
  
  /// Revient à la question précédente
  void goToPreviousQuestion() {
    if (!isFirstQuestion) {
      _currentQuestionIndex--;
    }
  }

  /// Enregistre une réponse textuelle (champ libre)
  void saveTextAnswer(String answer) {
    _saveAnswer(currentQuestion.id.toString(), answer);
    _currentQuestionIndex++;
  }

  /// Enregistre une réponse numérique
  void saveNumericAnswer(num value) {
    _saveAnswer(currentQuestion.id.toString(), value);
    _currentQuestionIndex++;
  }

  /// Sauvegarde une réponse simple
  void _saveAnswer(String questionId, dynamic value) {
    _reponses[questionId] = value;
  }

  /// Sauvegarde des réponses multiples
  void _saveMultipleAnswers(String questionId, List<dynamic> values) {
    _reponses[questionId] = values;
  }

  /// Analyse les réponses et génère un profil dermatologique
  Future<ProfilDermatologique> finaliserQuestionnaire() async {
    // Utilisation de l'analyseur pour générer un profil dermatologique
    final profil = AnalyseurDermatologique.analyserReponses(_reponses);
    
    // Persistance du profil généré
    await _repository.sauvegarderProfil(profil);
    
    return profil;
  }

  /// Réinitialise le questionnaire
  void reset() {
    _currentQuestionIndex = 0;
    _reponses.clear();
  }
  
  /// Récupère le profil dermatologique sauvegardé
  Future<ProfilDermatologique?> obtenirProfilSauvegarde() {
    return _repository.obtenirProfil();
  }
}
