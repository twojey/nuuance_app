import 'package:flutter/foundation.dart';

/// Phototype de peau selon la classification de Fitzpatrick
enum Phototype {
  i, // Peau tres claire, cheveux blonds ou roux, yeux clairs, brule facilement
  ii, // Peau claire, cheveux blonds à châtains, yeux clairs, brûle souvent
  iii, // Peau claire à mate, cheveux châtains, bronze progressivement
  iv, // Peau mate, cheveux châtains à bruns, bronze bien
  v, // Peau foncée, cheveux bruns, bronze facilement
  vi, // Peau tres foncee à noire, ne brule jamais
}

/// Type de peau selon la classification dermatologique
enum TypePeau {
  normale,
  seche,
  grasse,
  mixte,
  sensible,
  reactive,
  acneique,
}

/// Niveau de sensibilite cutanee
enum NiveauSensibilite {
  faible,
  modere,
  eleve,
  tres_eleve,
}

/// Niveau d'urgence des problemes dermatologiques
enum NiveauUrgence {
  faible,
  modere,
  eleve,
  consultation,
}

/// Classe representant le profil dermatologique complet d'un utilisateur
/// base sur ses reponses au questionnaire dermatologique
class ProfilDermatologique {
  /// Informations demographiques
  final String? prenom;
  final String? nom;
  final int? age;
  final String? genre;
  
  /// Caracteristiques cutanees
  final Phototype phototype;
  final TypePeau typePeau;
  final NiveauSensibilite sensibilite;
  final List<String> problemesCutanes;
  final List<String> sensibilites;
  final List<String> allergies;
  
  /// Historique et contexte
  final List<String> antecedentsMedicaux;
  final bool aConsulte;
  final bool suitTraitement;
  final List<String> medicamentsActuels;
  
  /// Comportements et habitudes
  final List<String> routineActuelle;
  final bool utiliseProtectionSolaire;
  final List<String> facteursMode;
  final int niveauStress; // 1-5
  final int qualiteSommeil; // 1-5
  final int hydratation; // 1-5
  
  /// Objectifs et attentes
  final List<String> objectifsPrincipaux;
  final NiveauUrgence urgence;
  final String budgetMensuel;
  
  /// Analyse et recommandations
  final double scoreRisque;
  final List<String> facteursRisque;
  final List<String> recommandations;
  final List<String> routineSuggeree;

  const ProfilDermatologique({
    this.prenom,
    this.nom,
    this.age,
    this.genre,
    required this.phototype,
    required this.typePeau,
    required this.sensibilite,
    required this.problemesCutanes,
    required this.sensibilites,
    required this.allergies,
    required this.antecedentsMedicaux,
    required this.aConsulte,
    required this.suitTraitement,
    required this.medicamentsActuels,
    required this.routineActuelle,
    required this.utiliseProtectionSolaire,
    required this.facteursMode,
    required this.niveauStress,
    required this.qualiteSommeil,
    required this.hydratation,
    required this.objectifsPrincipaux,
    required this.urgence,
    required this.budgetMensuel,
    required this.scoreRisque,
    required this.facteursRisque,
    required this.recommandations,
    required this.routineSuggeree,
  });
  
  /// Methode pour convertir un ProfilDermatologique en JSON
  Map<String, dynamic> toJson() {
    return {
      'prenom': prenom,
      'nom': nom,
      'age': age,
      'genre': genre,
      'phototype': phototype.toString().split('.').last,
      'typePeau': typePeau.toString().split('.').last,
      'sensibilite': sensibilite.toString().split('.').last,
      'problemesCutanes': problemesCutanes,
      'sensibilites': sensibilites,
      'allergies': allergies,
      'antecedentsMedicaux': antecedentsMedicaux,
      'aConsulte': aConsulte,
      'suitTraitement': suitTraitement,
      'medicamentsActuels': medicamentsActuels,
      'routineActuelle': routineActuelle,
      'utiliseProtectionSolaire': utiliseProtectionSolaire,
      'facteursMode': facteursMode,
      'niveauStress': niveauStress,
      'qualiteSommeil': qualiteSommeil,
      'hydratation': hydratation,
      'objectifsPrincipaux': objectifsPrincipaux,
      'urgence': urgence.toString().split('.').last,
      'budgetMensuel': budgetMensuel,
      'scoreRisque': scoreRisque,
      'facteursRisque': facteursRisque,
      'recommandations': recommandations,
      'routineSuggeree': routineSuggeree,
    };
  }
  
  /// Constructeur factory pour creer un ProfilDermatologique à partir d'un JSON
  factory ProfilDermatologique.fromJson(Map<String, dynamic> json) {
    return ProfilDermatologique(
      prenom: json['prenom'] as String?,
      nom: json['nom'] as String?,
      age: json['age'] as int?,
      genre: json['genre'] as String?,
      phototype: Phototype.values.firstWhere(
        (e) => e.toString().split('.').last == json['phototype'],
        orElse: () => Phototype.iii,
      ),
      typePeau: TypePeau.values.firstWhere(
        (e) => e.toString().split('.').last == json['typePeau'],
        orElse: () => TypePeau.normale,
      ),
      sensibilite: NiveauSensibilite.values.firstWhere(
        (e) => e.toString().split('.').last == json['sensibilite'],
        orElse: () => NiveauSensibilite.modere,
      ),
      problemesCutanes: List<String>.from(json['problemesCutanes'] ?? []),
      sensibilites: List<String>.from(json['sensibilites'] ?? []),
      allergies: List<String>.from(json['allergies'] ?? []),
      antecedentsMedicaux: List<String>.from(json['antecedentsMedicaux'] ?? []),
      aConsulte: json['aConsulte'] as bool? ?? false,
      suitTraitement: json['suitTraitement'] as bool? ?? false,
      medicamentsActuels: List<String>.from(json['medicamentsActuels'] ?? []),
      routineActuelle: List<String>.from(json['routineActuelle'] ?? []),
      utiliseProtectionSolaire: json['utiliseProtectionSolaire'] as bool? ?? false,
      facteursMode: List<String>.from(json['facteursMode'] ?? []),
      niveauStress: json['niveauStress'] as int? ?? 3,
      qualiteSommeil: json['qualiteSommeil'] as int? ?? 3,
      hydratation: json['hydratation'] as int? ?? 3,
      objectifsPrincipaux: List<String>.from(json['objectifsPrincipaux'] ?? []),
      urgence: NiveauUrgence.values.firstWhere(
        (e) => e.toString().split('.').last == json['urgence'],
        orElse: () => NiveauUrgence.modere,
      ),
      budgetMensuel: json['budgetMensuel'] as String? ?? 'modere',
      scoreRisque: json['scoreRisque'] as double? ?? 0.0,
      facteursRisque: List<String>.from(json['facteursRisque'] ?? []),
      recommandations: List<String>.from(json['recommandations'] ?? []),
      routineSuggeree: List<String>.from(json['routineSuggeree'] ?? []),
    );
  }
  
  /// Methode pour créer une copie du profil avec certaines propriétés modifiées
  ProfilDermatologique copyWith({
    String? prenom,
    String? nom,
    int? age,
    String? genre,
    Phototype? phototype,
    TypePeau? typePeau,
    NiveauSensibilite? sensibilite,
    List<String>? problemesCutanes,
    List<String>? sensibilites,
    List<String>? allergies,
    List<String>? antecedentsMedicaux,
    bool? aConsulte,
    bool? suitTraitement,
    List<String>? medicamentsActuels,
    List<String>? routineActuelle,
    bool? utiliseProtectionSolaire,
    List<String>? facteursMode,
    int? niveauStress,
    int? qualiteSommeil,
    int? hydratation,
    List<String>? objectifsPrincipaux,
    NiveauUrgence? urgence,
    String? budgetMensuel,
    double? scoreRisque,
    List<String>? facteursRisque,
    List<String>? recommandations,
    List<String>? routineSuggeree,
  }) {
    return ProfilDermatologique(
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      age: age ?? this.age,
      genre: genre ?? this.genre,
      phototype: phototype ?? this.phototype,
      typePeau: typePeau ?? this.typePeau,
      sensibilite: sensibilite ?? this.sensibilite,
      problemesCutanes: problemesCutanes ?? this.problemesCutanes,
      sensibilites: sensibilites ?? this.sensibilites,
      allergies: allergies ?? this.allergies,
      antecedentsMedicaux: antecedentsMedicaux ?? this.antecedentsMedicaux,
      aConsulte: aConsulte ?? this.aConsulte,
      suitTraitement: suitTraitement ?? this.suitTraitement,
      medicamentsActuels: medicamentsActuels ?? this.medicamentsActuels,
      routineActuelle: routineActuelle ?? this.routineActuelle,
      utiliseProtectionSolaire: utiliseProtectionSolaire ?? this.utiliseProtectionSolaire,
      facteursMode: facteursMode ?? this.facteursMode,
      niveauStress: niveauStress ?? this.niveauStress,
      qualiteSommeil: qualiteSommeil ?? this.qualiteSommeil,
      hydratation: hydratation ?? this.hydratation,
      objectifsPrincipaux: objectifsPrincipaux ?? this.objectifsPrincipaux,
      urgence: urgence ?? this.urgence,
      budgetMensuel: budgetMensuel ?? this.budgetMensuel,
      scoreRisque: scoreRisque ?? this.scoreRisque,
      facteursRisque: facteursRisque ?? this.facteursRisque,
      recommandations: recommandations ?? this.recommandations,
      routineSuggeree: routineSuggeree ?? this.routineSuggeree,
    );
  }
  
  /// Verification d'égalité entre deux profils
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is ProfilDermatologique &&
      other.prenom == prenom &&
      other.nom == nom &&
      other.age == age &&
      other.genre == genre &&
      other.phototype == phototype &&
      other.typePeau == typePeau &&
      other.sensibilite == sensibilite &&
      listEquals(other.problemesCutanes, problemesCutanes) &&
      listEquals(other.sensibilites, sensibilites) &&
      listEquals(other.allergies, allergies) &&
      listEquals(other.antecedentsMedicaux, antecedentsMedicaux) &&
      other.aConsulte == aConsulte &&
      other.suitTraitement == suitTraitement &&
      listEquals(other.medicamentsActuels, medicamentsActuels) &&
      listEquals(other.routineActuelle, routineActuelle) &&
      other.utiliseProtectionSolaire == utiliseProtectionSolaire &&
      listEquals(other.facteursMode, facteursMode) &&
      other.niveauStress == niveauStress &&
      other.qualiteSommeil == qualiteSommeil &&
      other.hydratation == hydratation &&
      listEquals(other.objectifsPrincipaux, objectifsPrincipaux) &&
      other.urgence == urgence &&
      other.budgetMensuel == budgetMensuel &&
      other.scoreRisque == scoreRisque &&
      listEquals(other.facteursRisque, facteursRisque) &&
      listEquals(other.recommandations, recommandations) &&
      listEquals(other.routineSuggeree, routineSuggeree);
  }
  
  @override
  int get hashCode {
    return prenom.hashCode ^
      nom.hashCode ^
      age.hashCode ^
      genre.hashCode ^
      phototype.hashCode ^
      typePeau.hashCode ^
      sensibilite.hashCode ^
      Object.hashAll(problemesCutanes) ^
      Object.hashAll(sensibilites) ^
      Object.hashAll(allergies) ^
      Object.hashAll(antecedentsMedicaux) ^
      aConsulte.hashCode ^
      suitTraitement.hashCode ^
      Object.hashAll(medicamentsActuels) ^
      Object.hashAll(routineActuelle) ^
      utiliseProtectionSolaire.hashCode ^
      Object.hashAll(facteursMode) ^
      niveauStress.hashCode ^
      qualiteSommeil.hashCode ^
      hydratation.hashCode ^
      Object.hashAll(objectifsPrincipaux) ^
      urgence.hashCode ^
      budgetMensuel.hashCode ^
      scoreRisque.hashCode ^
      Object.hashAll(facteursRisque) ^
      Object.hashAll(recommandations) ^
      Object.hashAll(routineSuggeree);
  }
  
  /// Representation textuelle pour le débogage
  @override
  String toString() {
    return 'ProfilDermatologique(prenom: $prenom, nom: $nom, age: $age, phototype: $phototype, typePeau: $typePeau)';
  }
}
