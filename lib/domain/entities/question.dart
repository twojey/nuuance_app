/// Types de questions possibles
enum QuestionType {
  text,          // Réponse texte libre
  number,        // Réponse numérique
  singleChoice,  // Choix unique parmi plusieurs options
  multipleChoice // Choix multiples parmi plusieurs options
}

/// Entité représentant une question du QCM
class Question {
  final int id;
  final String title;
  final String? subtitle;
  final QuestionType type;
  final List<QuestionOption> options;
  final int? nextQuestionId; // Ajout de nextQuestionId à la question elle-même
  
  const Question({
    required this.id,
    required this.title,
    this.subtitle,
    required this.type,
    this.options = const [],
    this.nextQuestionId,
  });
}

/// Entité représentant une option de réponse
class QuestionOption {
  final String id;
  final String text;
  final int? nextQuestionId; // Nouvelle propriété pour la navigation conditionnelle
  
  const QuestionOption({
    required this.id,
    required this.text,
    this.nextQuestionId,
  });
}
