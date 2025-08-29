/// Moment d'application d'un produit dans une routine
enum ApplicationMoment {
  morning,
  evening,
  both,
}

/// Entité représentant un élément dans une routine de soins
class RoutineItem {
  final String id;
  final String productName;
  final String category; // Ex: "Nettoyant", "Sérum", "Crème hydratante"
  final ApplicationMoment moment;
  final int order; // Position dans la routine
  final String? instructions;
  final List<int> daysOfWeek;
  
  const RoutineItem({
    required this.id,
    required this.productName,
    required this.category, // Ex: "Nettoyant", "Sérum", "Crème hydratante"
    required this.moment,
    required this.order, // Position dans la routine
    this.instructions,
    required this.daysOfWeek,
  });
  
  /// Retourne une représentation texte du moment d'application
  String get momentLabel {
    switch (moment) {
      case ApplicationMoment.morning:
        return 'Matin';
      case ApplicationMoment.evening:
        return 'Soir';
      case ApplicationMoment.both:
        return 'Matin et Soir';
    }
  }
}
