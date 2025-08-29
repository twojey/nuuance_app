/// Type de peau de l'utilisateur
import 'package:nuuance/domain/entities/routine_item.dart';

enum SkinType {
  normal,
  dry,
  oily,
  combination,
  sensitive,
}

/// Entité représentant le profil utilisateur
class UserProfile {
  // Méthode pour convertir un UserProfile en JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'skinType': skinType.toString().split('.').last,
        'skinConcerns': skinConcerns,
        'allergies': allergies,
        'routineCompletion': routineCompletion.map((dateKey, momentMap) => MapEntry(
            dateKey,
            momentMap.map((moment, itemSet) => MapEntry(
                  moment.toString().split('.').last,
                  itemSet.toList(),
                )),
          )),
        // Nouveaux champs du QCM
        'ageRange': ageRange,
        'gender': gender,
        'phototype': phototype,
        'skinSensitivityLevel': skinSensitivityLevel,
        'specificSensitivities': specificSensitivities,
        'dermatologicalHistory': dermatologicalHistory,
        'consultedDermatologist': consultedDermatologist,
        'currentMedicalTreatment': currentMedicalTreatment,
        'currentProducts': currentProducts,
        'dailySunscreenUse': dailySunscreenUse,
        'diet': diet,
        'waterIntake': waterIntake,
        'lifestyleFactors': lifestyleFactors,
        'stressLevel': stressLevel,
        'mainSkinGoals': mainSkinGoals,
        'urgencyLevel': urgencyLevel,
      };

  // Constructeur factory pour créer un UserProfile à partir d'un JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      photoUrl: json['photoUrl'] as String?,
      skinType: SkinType.values.firstWhere(
        (e) => e.toString().split('.').last == json['skinType'],
        orElse: () => SkinType.normal, // Valeur par défaut si non trouvée
      ),
      skinConcerns: List<String>.from(json['skinConcerns'] as List),
      allergies: List<String>.from(json['allergies'] as List),
      routineCompletion: (json['routineCompletion'] as Map<String, dynamic>? ?? {}).map(
        (dateKey, momentMapJson) => MapEntry(
          dateKey,
          (momentMapJson as Map<String, dynamic>).map(
            (momentString, itemSetJson) => MapEntry(
              ApplicationMoment.values.firstWhere(
                (e) => e.toString().split('.').last == momentString,
                orElse: () => ApplicationMoment.morning, // Default to morning if not found
              ),
              Set<String>.from(itemSetJson as List<dynamic>),
            ),
          ),
        ),
      ),
      // Nouveaux champs du QCM
      ageRange: json['ageRange'] as String?,
      gender: json['gender'] as String?,
      phototype: json['phototype'] as String?,
      skinSensitivityLevel: json['skinSensitivityLevel'] as String?,
      specificSensitivities: List<String>.from(json['specificSensitivities'] as List? ?? []),
      dermatologicalHistory: List<String>.from(json['dermatologicalHistory'] as List? ?? []),
      consultedDermatologist: json['consultedDermatologist'] as String?,
      currentMedicalTreatment: json['currentMedicalTreatment'] as String?,
      currentProducts: List<String>.from(json['currentProducts'] as List? ?? []),
      dailySunscreenUse: json['dailySunscreenUse'] as String?,
      diet: json['diet'] as String?,
      waterIntake: json['waterIntake'] as String?,
      lifestyleFactors: List<String>.from(json['lifestyleFactors'] as List? ?? []),
      stressLevel: json['stressLevel'] as String?,
      mainSkinGoals: List<String>.from(json['mainSkinGoals'] as List? ?? []),
      urgencyLevel: json['urgencyLevel'] as String?,
    );
  }
  final String id;
  final String name;
  final String? email;
  final String? photoUrl;
  final SkinType skinType;
  final List<String> skinConcerns;
  final List<String> allergies;
  final Map<String, Map<ApplicationMoment, Set<String>>> routineCompletion;

  // Nouveaux champs du QCM
  final String? ageRange;
  final String? gender;
  final String? phototype;
  final String? skinSensitivityLevel;
  final List<String> specificSensitivities;
  final List<String> dermatologicalHistory;
  final String? consultedDermatologist;
  final String? currentMedicalTreatment;
  final List<String> currentProducts;
  final String? dailySunscreenUse;
  final String? diet;
  final String? waterIntake;
  final List<String> lifestyleFactors;
  final String? stressLevel;
  final List<String> mainSkinGoals;
  final String? urgencyLevel;
  
  const UserProfile({
    required this.id,
    required this.name,
    this.email,
    this.photoUrl,
    required this.skinType,
    required this.skinConcerns,
    required this.allergies,
    this.routineCompletion = const {},
    // Nouveaux champs du QCM
    this.ageRange,
    this.gender,
    this.phototype,
    this.skinSensitivityLevel,
    this.specificSensitivities = const [],
    this.dermatologicalHistory = const [],
    this.consultedDermatologist,
    this.currentMedicalTreatment,
    this.currentProducts = const [],
    this.dailySunscreenUse,
    this.diet,
    this.waterIntake,
    this.lifestyleFactors = const [],
    this.stressLevel,
    this.mainSkinGoals = const [],
    this.urgencyLevel,
  });
  
  /// Retourne une représentation texte du type de peau
  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    SkinType? skinType,
    List<String>? skinConcerns,
    List<String>? allergies,
    Map<String, Map<ApplicationMoment, Set<String>>>? routineCompletion,
    // Nouveaux champs du QCM
    String? ageRange,
    String? gender,
    String? phototype,
    String? skinSensitivityLevel,
    List<String>? specificSensitivities,
    List<String>? dermatologicalHistory,
    String? consultedDermatologist,
    String? currentMedicalTreatment,
    List<String>? currentProducts,
    String? dailySunscreenUse,
    String? diet,
    String? waterIntake,
    List<String>? lifestyleFactors,
    String? stressLevel,
    List<String>? mainSkinGoals,
    String? urgencyLevel,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      skinType: skinType ?? this.skinType,
      skinConcerns: skinConcerns ?? this.skinConcerns,
      allergies: allergies ?? this.allergies,
      routineCompletion: routineCompletion ?? this.routineCompletion,
      // Nouveaux champs du QCM
      ageRange: ageRange ?? this.ageRange,
      gender: gender ?? this.gender,
      phototype: phototype ?? this.phototype,
      skinSensitivityLevel: skinSensitivityLevel ?? this.skinSensitivityLevel,
      specificSensitivities: specificSensitivities ?? this.specificSensitivities,
      dermatologicalHistory: dermatologicalHistory ?? this.dermatologicalHistory,
      consultedDermatologist: consultedDermatologist ?? this.consultedDermatologist,
      currentMedicalTreatment: currentMedicalTreatment ?? this.currentMedicalTreatment,
      currentProducts: currentProducts ?? this.currentProducts,
      dailySunscreenUse: dailySunscreenUse ?? this.dailySunscreenUse,
      diet: diet ?? this.diet,
      waterIntake: waterIntake ?? this.waterIntake,
      lifestyleFactors: lifestyleFactors ?? this.lifestyleFactors,
      stressLevel: stressLevel ?? this.stressLevel,
      mainSkinGoals: mainSkinGoals ?? this.mainSkinGoals,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
    );
  }

  String get skinTypeLabel {
    switch (skinType) {
      case SkinType.normal:
        return 'Normale';
      case SkinType.dry:
        return 'Sèche';
      case SkinType.oily:
        return 'Grasse';
      case SkinType.combination:
        return 'Mixte';
      case SkinType.sensitive:
        return 'Sensible';
    }
  }
}
