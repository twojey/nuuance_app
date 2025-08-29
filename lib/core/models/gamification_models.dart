import 'package:flutter/foundation.dart'; // Pour debugPrint

// Modèle pour un badge
class Badge {
  final String id;
  final String name;
  final String description;
  final String category;
  final String criteria;
  final String visualDescription;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.criteria,
    required this.visualDescription,
  });

  // Factory constructor pour créer un Badge à partir d'un JSON (si on stocke les badges dans un fichier ou une base de données)
  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      criteria: json['criteria'],
      visualDescription: json['visualDescription'],
    );
  }

  // Méthode pour convertir un Badge en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'criteria': criteria,
      'visualDescription': visualDescription,
    };
  }
}

// Modèle pour un niveau
class Level {
  final int levelNumber;
  final String name;
  final int requiredXp;
  final String? unlockDescription;

  Level({
    required this.levelNumber,
    required this.name,
    required this.requiredXp,
    this.unlockDescription,
  });

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      levelNumber: json['levelNumber'],
      name: json['name'],
      requiredXp: json['requiredXp'],
      unlockDescription: json['unlockDescription'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'levelNumber': levelNumber,
      'name': name,
      'requiredXp': requiredXp,
      'unlockDescription': unlockDescription,
    };
  }
}

// Modèle pour une étape de quête
class QuestStep {
  final String id;
  final String description;
  final int xpReward; // Ajout du champ xpReward
  final bool isCompleted; // Ajout de la propriété pour suivre la complétion de l'étape

  QuestStep({
    required this.id,
    required this.description,
    required this.xpReward, // xpReward est maintenant requis
    this.isCompleted = false,
  });



  QuestStep copyWith({
    String? id,
    String? description,
    int? xpReward,
    bool? isCompleted,
  }) {
    debugPrint('GAMIFICATION LOG: QuestStep copyWith called for ID: ${id ?? this.id}, isCompleted: ${isCompleted ?? this.isCompleted}');
    return QuestStep(
      id: id ?? this.id,
      description: description ?? this.description,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory QuestStep.fromJson(Map<String, dynamic> json) {
    return QuestStep(
      id: json['id'],
      description: json['description'],
      xpReward: json['xpReward'], // Ajout de xpReward dans le constructeur
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'xpReward': xpReward, // Ajout de xpReward dans toJson
      'isCompleted': isCompleted,
    };
  }
}

// Modèle pour une quête
class Quest {
  final String id;
  final String name;
  final String description; // Description générale de la quête
  final String objective; // Objectif principal de la quête (pour l'affichage UI)
  final String category;
  final List<QuestStep> steps;
  final int rewardXp; // Ajout de la récompense en XP
  final String rewardBadgeId; // Ajout de l'ID du badge de récompense
  final String successMessage;
  final String unlockCriteria;

  Quest({
    required this.id,
    required this.name,
    required this.description,
    required this.objective,
    required this.category,
    required this.steps,
    required this.rewardXp,
    required this.rewardBadgeId,
    required this.successMessage,
    required this.unlockCriteria,
  });

  Quest copyWith({
    String? id,
    String? name,
    String? description,
    String? objective,
    String? category,
    List<QuestStep>? steps,
    int? rewardXp,
    String? rewardBadgeId,
    String? successMessage,
    String? unlockCriteria,
  }) {
    return Quest(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      objective: objective ?? this.objective,
      category: category ?? this.category,
      steps: steps ?? this.steps,
      rewardXp: rewardXp ?? this.rewardXp,
      rewardBadgeId: rewardBadgeId ?? this.rewardBadgeId,
      successMessage: successMessage ?? this.successMessage,
      unlockCriteria: unlockCriteria ?? this.unlockCriteria,
    );
  }

  factory Quest.fromJson(Map<String, dynamic> json) {
    return Quest(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      objective: json['objective'],
      category: json['category'],
      steps: (json['steps'] as List).map((i) => QuestStep.fromJson(i)).toList(),
      rewardXp: json['rewardXp'],
      rewardBadgeId: json['rewardBadgeId'],
      successMessage: json['successMessage'],
      unlockCriteria: json['unlockCriteria'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'objective': objective,
      'category': category,
      'steps': steps.map((s) => s.toJson()).toList(),
      'rewardXp': rewardXp,
      'rewardBadgeId': rewardBadgeId,
      'successMessage': successMessage,
      'unlockCriteria': unlockCriteria,
    };
  }
}

// Modèle pour l'état de gamification de l'utilisateur
class GamificationState {
  int currentXp;
  int currentLevel;
  final List<String> unlockedBadgeIds;
  final List<Quest> activeQuests;
  final List<Quest> completedQuests;

  GamificationState({
    this.currentXp = 0,
    this.currentLevel = 1,
    List<String>? unlockedBadgeIds,
    List<Quest>? activeQuests,
    List<Quest>? completedQuests,
  })  : unlockedBadgeIds = unlockedBadgeIds ?? [],
        activeQuests = activeQuests ?? [],
        completedQuests = completedQuests ?? [] {
    debugPrint('GAMIFICATION LOG: GamificationState CONSTRUCTOR called. unlockedBadgeIds: ${this.unlockedBadgeIds.length}');
  }

  factory GamificationState.fromJson(Map<String, dynamic> json) {
    return GamificationState(
      currentXp: json['currentXp'] ?? 0,
      currentLevel: json['currentLevel'] ?? 1,
      unlockedBadgeIds: List<String>.from(json['unlockedBadgeIds'] ?? []),
      activeQuests: (json['activeQuests'] as List?)
              ?.map((i) => Quest.fromJson(i))
              .toList() ??
          [],
      completedQuests: (json['completedQuests'] as List?)
              ?.map((i) => Quest.fromJson(i))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'currentXp': currentXp,
        'currentLevel': currentLevel,
        'unlockedBadgeIds': unlockedBadgeIds,
        'activeQuests': activeQuests.map((q) => q.toJson()).toList(),
        'completedQuests': completedQuests.map((q) => q.toJson()).toList(),
      };

  GamificationState copyWith({
    int? currentXp,
    int? currentLevel,
    List<String>? unlockedBadgeIds,
    List<Quest>? activeQuests,
    List<Quest>? completedQuests,
  }) {
    return GamificationState(
      currentXp: currentXp ?? this.currentXp,
      currentLevel: currentLevel ?? this.currentLevel,
      unlockedBadgeIds: unlockedBadgeIds ?? this.unlockedBadgeIds,
      activeQuests: activeQuests ?? this.activeQuests,
      completedQuests: completedQuests ?? this.completedQuests,
    );
  }

  void addXp(int xp) {
    currentXp += xp;
    _checkLevelUp();
  }

  void _checkLevelUp() {
    for (var level in allLevels) {
      if (currentXp >= level.requiredXp && currentLevel < level.levelNumber) {
        currentLevel = level.levelNumber;
        debugPrint('GAMIFICATION: Nouveau niveau atteint: Level $currentLevel - ${level.name}');
        // TODO: Afficher une notification ou animation pour le niveau atteint
      }
    }
  }

  // Getter pour calculer les XP nécessaires pour le prochain niveau
  void completeQuest(Quest quest) {
    if (!completedQuests.any((q) => q.id == quest.id)) {
      completedQuests.add(quest);
      activeQuests.removeWhere((q) => q.id == quest.id);
      addXp(quest.rewardXp);
      if (!unlockedBadgeIds.contains(quest.rewardBadgeId)) {
        unlockedBadgeIds.add(quest.rewardBadgeId);
        debugPrint('GAMIFICATION: Badge débloqué: ${quest.rewardBadgeId}');
      }
      debugPrint('GAMIFICATION: Quête complétée: ${quest.name}. XP gagnés: ${quest.rewardXp}');
    }
  }

  int get xpToNextLevel {
    // Trouver le prochain niveau supérieur à l'XP actuel
    // Initialiser nextLevelObj à null pour indiquer qu'aucun niveau supérieur n'a encore été trouvé
    Level? nextLevelObj;

    // Parcourir tous les niveaux pour trouver le premier niveau dont le requiredXp est supérieur à currentXp
    for (var level in allLevels) {
      if (level.requiredXp > currentXp) {
        // Si c'est le premier niveau trouvé ou si ce niveau a un requiredXp plus petit que le nextLevelObj actuel
        // (ce qui signifie qu'il est plus proche du niveau actuel),
        // alors ce niveau devient le nextLevelObj.
        if (nextLevelObj == null || level.requiredXp < nextLevelObj.requiredXp) {
          nextLevelObj = level;
        }
      }
    }

    // Si un prochain niveau a été trouvé, calculer la différence d'XP.
    if (nextLevelObj != null) {
      return nextLevelObj.requiredXp - currentXp;
    } else {
      // Si aucun prochain niveau n'a été trouvé (c'est-à-dire que le joueur a atteint le niveau maximum),
      // retourner 0 pour indiquer qu'il n'y a plus d'XP à gagner pour un nouveau niveau.
      return 0;
    }
  }
}

// ... Reste du code inchangé ...
// Données statiques pour les niveaux (à terme, pourrait être chargé depuis une source externe)
final List<Level> allLevels = [
  Level(levelNumber: 1, name: 'Novice Nuuance', requiredXp: 0),
  Level(levelNumber: 2, name: 'Novice Nuuance', requiredXp: 200),
  Level(levelNumber: 3, name: 'Novice Nuuance', requiredXp: 400),
  Level(levelNumber: 4, name: 'Novice Nuuance', requiredXp: 700),
  Level(levelNumber: 5, name: 'Exploratrice Skincare', requiredXp: 1000),
  Level(levelNumber: 6, name: 'Exploratrice Skincare', requiredXp: 1500),
  Level(levelNumber: 7, name: 'Exploratrice Skincare', requiredXp: 2000),
  Level(levelNumber: 8, name: 'Exploratrice Skincare', requiredXp: 2500),
  Level(levelNumber: 9, name: 'Exploratrice Skincare', requiredXp: 2800),
  Level(levelNumber: 10, name: 'Maître de Peau', requiredXp: 3000),
  Level(levelNumber: 11, name: 'Maître de Peau', requiredXp: 3500),
  Level(levelNumber: 12, name: 'Maître de Peau', requiredXp: 4000),
  Level(levelNumber: 13, name: 'Maître de Peau', requiredXp: 4500),
  Level(levelNumber: 14, name: 'Maître de Peau', requiredXp: 5000),
  Level(levelNumber: 15, name: 'Maître de Peau', requiredXp: 5500),
  Level(levelNumber: 16, name: 'Maître de Peau', requiredXp: 6000),
  Level(levelNumber: 17, name: 'Maître de Peau', requiredXp: 6500),
  Level(levelNumber: 18, name: 'Maître de Peau', requiredXp: 7000),
  Level(levelNumber: 19, name: 'Maître de Peau', requiredXp: 7500),
  Level(levelNumber: 20, name: 'Alchimiste Cutanée', requiredXp: 8000),
  Level(levelNumber: 21, name: 'Alchimiste Cutanée', requiredXp: 9000),
  Level(levelNumber: 22, name: 'Alchimiste Cutanée', requiredXp: 10000),
  Level(levelNumber: 23, name: 'Alchimiste Cutanée', requiredXp: 11000),
  Level(levelNumber: 24, name: 'Alchimiste Cutanée', requiredXp: 12000),
  Level(levelNumber: 25, name: 'Alchimiste Cutanée', requiredXp: 13000),
  Level(levelNumber: 26, name: 'Alchimiste Cutanée', requiredXp: 14000),
  Level(levelNumber: 27, name: 'Alchimiste Cutanée', requiredXp: 14500),
  Level(levelNumber: 28, name: 'Alchimiste Cutanée', requiredXp: 14800),
  Level(levelNumber: 29, name: 'Alchimiste Cutanée', requiredXp: 14900),
  Level(levelNumber: 30, name: 'Sage Nuuance', requiredXp: 15000, unlockDescription: 'Accès à des contenus exclusifs, masterclasses virtuelles.'),
  Level(levelNumber: 31, name: 'Sage Nuuance', requiredXp: 16000),
  Level(levelNumber: 32, name: 'Sage Nuuance', requiredXp: 17000),
  Level(levelNumber: 33, name: 'Sage Nuuance', requiredXp: 18000),
  Level(levelNumber: 34, name: 'Sage Nuuance', requiredXp: 19000),
  Level(levelNumber: 35, name: 'Sage Nuuance', requiredXp: 20000),
  Level(levelNumber: 36, name: 'Sage Nuuance', requiredXp: 21000),
  Level(levelNumber: 37, name: 'Sage Nuuance', requiredXp: 22000),
  Level(levelNumber: 38, name: 'Sage Nuuance', requiredXp: 23000),
  Level(levelNumber: 39, name: 'Sage Nuuance', requiredXp: 24000),
  Level(levelNumber: 40, name: 'Sage Nuuance', requiredXp: 25000),
  Level(levelNumber: 41, name: 'Sage Nuuance', requiredXp: 26000),
  Level(levelNumber: 42, name: 'Sage Nuuance', requiredXp: 27000),
  Level(levelNumber: 43, name: 'Sage Nuuance', requiredXp: 28000),
  Level(levelNumber: 44, name: 'Sage Nuuance', requiredXp: 29000),
  Level(levelNumber: 45, name: 'Sage Nuuance', requiredXp: 29500),
  Level(levelNumber: 46, name: 'Sage Nuuance', requiredXp: 29700),
  Level(levelNumber: 47, name: 'Sage Nuuance', requiredXp: 29800),
  Level(levelNumber: 48, name: 'Sage Nuuance', requiredXp: 29900),
  Level(levelNumber: 49, name: 'Sage Nuuance', requiredXp: 29950),
  Level(levelNumber: 50, name: 'Légende Nuuance', requiredXp: 30000, unlockDescription: 'Reconnaissance spéciale, accès anticipé aux nouvelles fonctionnalités.'),
];

// Données statiques pour les badges
final List<Badge> allBadges = [
  Badge(
    id: 'nuuance_initiee',
    name: 'Nuuance Initiée',
    description: 'Vous avez fait vos premiers pas vers une peau plus saine et une routine plus claire. Bienvenue dans l\'univers Nuuance !',
    category: 'Clarté & Connaissance',
    criteria: 'Compléter le QCM initial et le premier scan facial.',
    visualDescription: 'Une goutte stylisée avec une petite étoile brillante, couleurs Indigo et Émeraude.',
  ),
  Badge(
    id: 'detective_inci',
    name: 'Détective INCI',
    description: 'Vous êtes devenue une experte du décryptage d\'ingrédients. Plus aucun secret pour vous !',
    category: 'Clarté & Connaissance',
    criteria: 'Scanner 10 listes d\'ingrédients uniques et identifier au moins 5 ingrédients bénéfiques/problématiques.',
    visualDescription: 'Une loupe stylisée sur une liste d\'ingrédients, couleurs Indigo et Jaune pâle.',
  ),
  Badge(
    id: 'bibliotheque_vivante',
    name: 'Bibliothèque Vivante',
    description: 'Votre soif de savoir est insatiable ! Vous maîtrisez les fondamentaux de la science de la peau.',
    category: 'Clarté & Connaissance',
    criteria: 'Lire 20 articles éducatifs complets dans l\'application.',
    visualDescription: 'Un livre ouvert avec une ampoule lumineuse, couleurs Bleu très clair et Indigo.',
  ),
  Badge(
    id: 'discipline_nuuance',
    name: 'Discipline Nuuance',
    description: 'Félicitations pour votre régularité ! La clé d\'une peau saine est la constance.',
    category: 'Routine & Consistance',
    criteria: 'Compléter sa routine Matin et Soir pendant 7 jours consécutifs.',
    visualDescription: 'Un calendrier avec une coche verte, couleurs Émeraude et Indigo.',
  ),
  Badge(
    id: 'maitre_consistance',
    name: 'Maître de la Consistance',
    description: 'Un mois de routine sans faille ! Votre peau vous remercie pour cette fidélité.',
    category: 'Routine & Consistance',
    criteria: 'Compléter sa routine Matin et Soir pendant 30 jours consécutifs.',
    visualDescription: 'Un sablier stylisé avec une peau lumineuse, couleurs Indigo et Émeraude.',
  ),
  Badge(
    id: 'routine_optimisee',
    name: 'Routine Optimisée',
    description: 'Vous avez su adapter et optimiser votre routine pour des résultats durables.',
    category: 'Routine & Consistance',
    criteria: 'Avoir au moins 5 produits validés par Nuuance dans sa routine et l\'avoir suivie pendant 60 jours.',
    visualDescription: 'Un engrenage stylisé avec une goutte au centre, couleurs Indigo et Blanc pur.',
  ),
  Badge(
    id: 'exploratrice_textures',
    name: 'Exploratrice des Textures',
    description: 'Vous n\'avez pas peur d\'explorer de nouvelles sensations pour votre peau !',
    category: 'Découverte & Exploration',
    criteria: 'Scanner et analyser 5 produits de catégories de textures différentes (ex: gel, crème, huile, baume, sérum).',
    visualDescription: 'Des formes fluides et variées, couleurs Bleu très clair et Indigo.',
  ),
  Badge(
    id: 'chasseuse_produits',
    name: 'Chasseuse de Produits',
    description: 'Votre curiosité vous pousse à découvrir les meilleurs alliés pour votre peau.',
    category: 'Découverte & Exploration',
    criteria: 'Scanner 25 produits uniques (nouveaux pour l\'utilisateur).',
    visualDescription: 'Un caddie stylisé avec une goutte, couleurs Jaune pâle et Émeraude.',
  ),
  Badge(
    id: 'pionniere_nuuance',
    name: 'Pionnière Nuuance',
    description: 'Vous êtes à l\'avant-garde des soins personnalisés, toujours prête à innover !',
    category: 'Découverte & Exploration',
    criteria: 'Être parmi les premiers 1000 utilisateurs à avoir scanné 100 produits.',
    visualDescription: 'Une boussole stylisée avec une étoile, couleurs Indigo et Jaune pâle.',
  ),
  Badge(
    id: 'detective_produit',
    name: 'Détective Produit',
    description: 'Vous avez démystifié vos premiers produits ! Continuez à explorer pour une routine sans surprise.',
    category: 'Découverte & Exploration',
    criteria: 'Compléter la quête "Mon Premier Diagnostic Produit".',
    visualDescription: 'Une loupe sur un produit, couleurs Jaune pâle et Émeraude.',
  ),
  Badge(
    id: 'peau_sereine',
    name: 'Peau Sereine',
    description: 'Vous avez appris à apaiser votre peau et à réduire ses sensibilités. Respirez !',
    category: 'Transformation & Bien-être',
    criteria: 'Réduire visiblement les rougeurs ou irritations (confirmé par scan facial IA) après avoir suivi une quête "Apaisement".',
    visualDescription: 'Une feuille de plante avec un halo apaisant, couleurs Émeraude et Bleu très clair.',
  ),
  Badge(
    id: 'objectif_teint_uniforme',
    name: 'Objectif Teint Uniforme',
    description: 'Votre persévérance a porté ses fruits : votre teint est plus homogène et lumineux.',
    category: 'Transformation & Bien-être',
    criteria: 'Atteindre l\'objectif de réduction des taches ou d\'uniformisation du teint (confirmé par scan facial IA).',
    visualDescription: 'Un visage stylisé avec des points lumineux uniformes, couleurs Indigo et Jaune pâle.',
  ),
  Badge(
    id: 'routine_completee',
    name: 'Routine Complétée',
    description: 'Vous avez validé tous les produits d\'une routine (matin ou soir) !',
    category: 'Routine',
    criteria: 'Valider tous les produits d\'une routine (matin ou soir).',
    visualDescription: 'Icône représentant une routine terminée.',
  ),
];

// Données statiques pour les quêtes
final List<Quest> allQuests = [
  Quest(
    id: 'premier_scan',
    name: 'Premier Scan',
    description: 'Scannez votre premier produit pour commencer votre aventure Nuuance !',
    objective: 'Scanner un produit',
    category: 'Découverte',
    steps: [
      QuestStep(
        id: 'scan_produit_unique',
        description: 'Scanner un produit unique',
        xpReward: 50,
      ),
    ],
    rewardXp: 100,
    rewardBadgeId: 'nuuance_initiee', // Utilise un badge existant ou en crée un nouveau
    successMessage: 'Félicitations ! Vous avez scanné votre premier produit !',
    unlockCriteria: 'Aucun',
  ),
  Quest(
    id: 'premier_diagnostic_produit',
    name: 'Mon Premier Diagnostic Produit',
    description: 'Scannez et analysez vos premiers produits pour découvrir leurs secrets.',
    objective: 'Scanner 3 produits différents.',
    category: 'Découverte',
    steps: [
      QuestStep(id: 'scan_produit_1', description: 'Scanner un premier produit.', xpReward: 100),
      QuestStep(id: 'scan_produit_2', description: 'Scanner un deuxième produit.', xpReward: 50),
      QuestStep(id: 'scan_produit_3', description: 'Scanner un troisième produit.', xpReward: 75),
      QuestStep(id: 'analyse_produit_1', description: 'Analyser les ingrédients du premier produit.', xpReward: 100),
      QuestStep(id: 'analyse_produit_2', description: 'Analyser les ingrédients du deuxième produit.', xpReward: 50),
      QuestStep(id: 'analyse_produit_3', description: 'Analyser les ingrédients du troisième produit.', xpReward: 75),
      QuestStep(id: 'partage_decouverte', description: 'Partager une découverte intéressante sur un produit.', xpReward: 150),
    ],
    rewardXp: 200,
    rewardBadgeId: 'detective_produit',
    successMessage: 'Félicitations ! Vous avez complété votre premier diagnostic produit et débloqué le badge Détective Produit !',
    unlockCriteria: 'Démarrer l\'application et accéder à l\'écran de scan.',
  ),
  Quest(
    id: 'routine_matin_complete',
    name: 'Routine Matin Complète',
    description: 'Complétez votre routine beauté du matin 7 jours de suite.',
    objective: 'Compléter la routine matin 7 fois',
    category: 'Habitude',
    steps: [
      QuestStep(id: 'day_1', description: 'Jour 1', xpReward: 20),
      QuestStep(id: 'day_2', description: 'Jour 2', xpReward: 20),
      QuestStep(id: 'day_3', description: 'Jour 3', xpReward: 20),
      QuestStep(id: 'day_4', description: 'Jour 4', xpReward: 20),
      QuestStep(id: 'day_5', description: 'Jour 5', xpReward: 20),
      QuestStep(id: 'day_6', description: 'Jour 6', xpReward: 20),
      QuestStep(id: 'day_7', description: 'Jour 7', xpReward: 30), // Récompense supplémentaire pour le dernier jour
    ],
    rewardXp: 150,
    rewardBadgeId: 'matinale_assidue',
    successMessage: 'Bravo ! Vous avez une routine matinale exemplaire et avez débloqué le badge Matinale Assidue !',
    unlockCriteria: 'Avoir complété la routine matin 1 fois',
  ),
  Quest(
    id: 'routine_7_jours_nuuance',
    name: 'La Routine 7 Jours Nuuance',
    description: 'Instaurer une routine de soins régulière et constater les premiers effets.',
    objective: 'Instaurer une routine de soins régulière et constater les premiers effets.',
    category: 'Routine & Consistance',
    steps: [
      QuestStep(id: 'q1_step9', description: 'Partager son expérience Nuuance sur les réseaux sociaux.', xpReward: 200),
      QuestStep(id: 'q1_step8', description: 'Réaliser un second diagnostic de peau après 30 jours d\'utilisation des produits recommandés.', xpReward: 150),
      QuestStep(id: 'q3_step2', description: 'Cocher la complétion de sa routine Matin pendant 7 jours consécutifs.', xpReward: 100),
      QuestStep(id: 'q1_step4', description: 'Regarder la vidéo "Les Bases de la Routine de Soin".', xpReward: 50),
      QuestStep(id: 'q3_step3', description: 'Cocher la complétion de sa routine Soir pendant 7 jours consécutifs.', xpReward: 100),
      QuestStep(id: 'q3_step4', description: 'Réaliser un scan facial au Jour 7 pour un bilan initial.', xpReward: 150),
    ],
    rewardXp: 250,
    rewardBadgeId: 'discipline_nuuance',
    successMessage: 'Votre persévérance porte déjà ses fruits ! Une peau saine est une peau chouchoutée avec constance.',
    unlockCriteria: 'Démarrage de l\'application',
  ),
  Quest(
    id: 'apaiser_peau_sensible',
    name: 'Apaiser sa Peau Sensible',
    description: 'Réduire les irritations et les rougeurs pour une peau plus sereine.',
    objective: 'Réduire les irritations et les rougeurs pour une peau plus sereine.',
    category: 'Transformation & Bien-être',
    steps: [
      QuestStep(
        id: 'q4_step1',
        description: 'Identifier et retirer 2 ingrédients potentiellement irritants de sa routine via l\'analyse Nuuance.',
        xpReward: 80,
      ),
      QuestStep(
        id: 'q4_step2',
        description: 'Scanner 3 produits apaisants recommandés par Nuuance.',
        xpReward: 80,
      ),
      QuestStep(
        id: 'q4_step3',
        description: 'Intégrer au moins 1 produit apaisant compatible dans sa routine.',
        xpReward: 100,
      ),
      QuestStep(
        id: 'q4_step4',
        description: 'Suivre la routine modifiée pendant 15 jours.',
        xpReward: 80,
      ),
      QuestStep(
        id: 'q4_step5',
        description: 'Réaliser un scan facial au Jour 15 pour évaluer la réduction des rougeurs.',
        xpReward: 150, // Récompense plus importante pour l'étape finale
      ),
    ],
    rewardXp: 400,
    rewardBadgeId: 'peau_sereine',
    successMessage: 'Votre peau respire enfin ! Vous avez appris à l\'écouter et à lui offrir la douceur qu\'elle mérite.',
    unlockCriteria: 'Profil de peau "sensible" ou "réactive" identifié par le QCM/scan IA.',
  ),
  Quest(
    id: 'premiere_routine_complete',
    name: 'Première Routine Complète',
    description: 'Validez tous les produits de votre routine du matin ou du soir pour la première fois.',
    objective: 'Compléter une routine (matin ou soir) en validant tous les produits.',
    category: 'Routine',
    steps: [
      QuestStep(
        id: 'complete_routine',
        description: 'Valider tous les produits de la routine sélectionnée.',
        xpReward: 0, // XP attribué par la quête elle-même
      ),
    ],
    rewardXp: 200,
    rewardBadgeId: 'routine_completee',
    successMessage: 'Félicitations, vous avez complété votre première routine !',
    unlockCriteria: 'level:1',
  ),
];
