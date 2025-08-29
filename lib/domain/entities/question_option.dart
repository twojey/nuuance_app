/// Classe représentant une option de réponse à une question
///
/// Cette classe est utilisée principalement dans les questionnaires
/// à choix unique ou multiple pour définir les options disponibles.
class QuestionOption {
  /// Identifiant unique de l'option
  final String id;
  
  /// Texte affiché pour l'option
  final String text;
  
  /// ID de la question suivante à afficher si cette option est sélectionnée
  /// Null si le questionnaire doit suivre l'ordre normal
  final int? nextQuestionId;

  /// Constructeur de QuestionOption
  const QuestionOption({
    required this.id,
    required this.text,
    this.nextQuestionId,
  });

  /// Crée une copie de l'option avec les propriétés éventuellement modifiées
  QuestionOption copyWith({
    String? id,
    String? text,
    int? nextQuestionId,
  }) {
    return QuestionOption(
      id: id ?? this.id,
      text: text ?? this.text,
      nextQuestionId: nextQuestionId ?? this.nextQuestionId,
    );
  }

  /// Conversion de l'instance en Map pour la sérialisation
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'nextQuestionId': nextQuestionId,
    };
  }

  /// Création d'une instance à partir d'une Map (désérialisation)
  factory QuestionOption.fromMap(Map<String, dynamic> map) {
    return QuestionOption(
      id: map['id'] ?? '',
      text: map['text'] ?? '',
      nextQuestionId: map['nextQuestionId'],
    );
  }
}
