import '../entities/profil_dermatologique.dart';

/// Service d'analyse des reponses du questionnaire dermatologique
/// pour generer un profil dermatologique complet
class AnalyseurDermatologique {
  /// Analyse les reponses au questionnaire et genère un profil dermatologique
  /// 
  /// [reponses] est un Map où la cle est l'ID de la question et la valeur est l'ID de l'option choisie
  /// Pour les questions à choix multiples, la valeur est une List<String> contenant les IDs des options selectionnees
  static ProfilDermatologique analyserReponses(Map<String, dynamic> reponses) {
    // Extraction des donnees personnelles
    final String? prenom = _extraireReponseTexte(reponses, '1');
    final String? nom = _extraireReponseTexte(reponses, '2');
    final int? age = _extraireReponseNumerique(reponses, '3');
    final String? genre = _extraireReponseTexte(reponses, '4');
    
    // Analyse des caracteristiques cutanees
    final phototype = _determinerPhototype(reponses);
    final typePeau = _determinerTypePeau(reponses);
    final sensibilite = _determinerSensibilite(reponses);
    final problemesCutanes = _extraireProblemesCutanes(reponses);
    final sensibilites = _extraireSensibilites(reponses);
    final allergies = _extraireAllergies(reponses);
    
    // Extraction de l'historique et du contexte
    final antecedentsMedicaux = _extraireAntecedentsMedicaux(reponses);
    final aConsulte = _aConsulteDermatologue(reponses);
    final suitTraitement = _suitTraitement(reponses);
    final medicamentsActuels = _extraireMedicaments(reponses);
    
    // Analyse des comportements
    final routineActuelle = _extraireRoutineActuelle(reponses);
    final utiliseProtectionSolaire = _utiliseProtectionSolaire(reponses);
    final facteursMode = _extraireFacteursMode(reponses);
    final niveauStress = _evaluerNiveauStress(reponses);
    final qualiteSommeil = _evaluerQualiteSommeil(reponses);
    final hydratation = _evaluerHydratation(reponses);
    
    // Analyse des objectifs
    final objectifsPrincipaux = _extraireObjectifs(reponses);
    final urgence = _evaluerUrgence(reponses, problemesCutanes);
    final budgetMensuel = _determinerBudget(reponses);
    
    // Calcul des recommandations et scores
    final scoreRisque = _calculerScoreRisque(
      age: age, 
      phototype: phototype, 
      typePeau: typePeau, 
      sensibilite: sensibilite,
      problemes: problemesCutanes,
      protectionSolaire: utiliseProtectionSolaire,
      stress: niveauStress,
      sommeil: qualiteSommeil,
      hydratation: hydratation
    );
    
    final facteursRisque = _identifierFacteursRisque(
      reponses, 
      phototype,
      typePeau,
      problemesCutanes
    );
    
    final recommandations = _genererRecommandations(
      age: age,
      phototype: phototype,
      typePeau: typePeau,
      sensibilite: sensibilite,
      problemes: problemesCutanes,
      objectifs: objectifsPrincipaux,
      facteurs: facteursRisque
    );
    
    final routineSuggeree = _suggererRoutine(
      typePeau: typePeau,
      problemes: problemesCutanes,
      objectifs: objectifsPrincipaux,
      budget: budgetMensuel
    );
    
    // Creation du profil complet
    return ProfilDermatologique(
      prenom: prenom,
      nom: nom,
      age: age,
      genre: genre,
      phototype: phototype,
      typePeau: typePeau,
      sensibilite: sensibilite,
      problemesCutanes: problemesCutanes,
      sensibilites: sensibilites,
      allergies: allergies,
      antecedentsMedicaux: antecedentsMedicaux,
      aConsulte: aConsulte,
      suitTraitement: suitTraitement,
      medicamentsActuels: medicamentsActuels,
      routineActuelle: routineActuelle,
      utiliseProtectionSolaire: utiliseProtectionSolaire,
      facteursMode: facteursMode,
      niveauStress: niveauStress,
      qualiteSommeil: qualiteSommeil,
      hydratation: hydratation,
      objectifsPrincipaux: objectifsPrincipaux,
      urgence: urgence,
      budgetMensuel: budgetMensuel,
      scoreRisque: scoreRisque,
      facteursRisque: facteursRisque,
      recommandations: recommandations,
      routineSuggeree: routineSuggeree,
    );
  }
  
  // --- Methodes d'extraction des reponses --- //
  
  /// Extrait une reponse de type texte
  static String? _extraireReponseTexte(Map<String, dynamic> reponses, String questionId) {
    final reponse = reponses[questionId];
    if (reponse is String && reponse.isNotEmpty) {
      return reponse;
    }
    return null;
  }
  
  /// Extrait une reponse numerique
  static int? _extraireReponseNumerique(Map<String, dynamic> reponses, String questionId) {
    final reponse = reponses[questionId];
    if (reponse is String && reponse.isNotEmpty) {
      return int.tryParse(reponse);
    } else if (reponse is int) {
      return reponse;
    }
    return null;
  }
  
  /// Extrait une liste de reponses
  static List<String> _extraireListeReponses(Map<String, dynamic> reponses, String questionId) {
    final reponse = reponses[questionId];
    if (reponse is List) {
      return reponse.map((item) => item.toString()).toList();
    } else if (reponse is String && reponse.isNotEmpty) {
      return [reponse];
    }
    return [];
  }
  
  /// Determine le phototype selon les reponses à la question 5
  static Phototype _determinerPhototype(Map<String, dynamic> reponses) {
    final reponse = reponses['5'];
    if (reponse is String) {
      switch (reponse) {
        case '5a': return Phototype.i;
        case '5b': return Phototype.ii;
        case '5c': return Phototype.iii;
        case '5d': return Phototype.iv;
        case '5e': return Phototype.v;
        case '5f': return Phototype.vi;
      }
    }
    return Phototype.iii; // Valeur par defaut
  }
  
  /// Determine le type de peau selon les reponses à la question 6
  static TypePeau _determinerTypePeau(Map<String, dynamic> reponses) {
    final reponse = reponses['6'];
    if (reponse is String) {
      switch (reponse) {
        case '6a': return TypePeau.normale;
        case '6b': return TypePeau.seche;
        case '6c': return TypePeau.grasse;
        case '6d': return TypePeau.mixte;
        case '6e': return TypePeau.sensible;
        case '6f': return TypePeau.reactive;
        case '6g': return TypePeau.acneique;
      }
    }
    return TypePeau.normale; // Valeur par defaut
  }
  
  /// Determine le niveau de sensibilite cutanee
  static NiveauSensibilite _determinerSensibilite(Map<String, dynamic> reponses) {
    final typePeau = _determinerTypePeau(reponses);
    final sensibilites = _extraireSensibilites(reponses);
    
    // Si la peau est declaree comme sensible ou reactive
    if (typePeau == TypePeau.sensible || typePeau == TypePeau.reactive) {
      // Avec beaucoup de sensibilites declarees = très elevee
      if (sensibilites.length >= 3) {
        return NiveauSensibilite.tres_eleve;
      }
      // Avec quelques sensibilites declarees = elevee
      else if (sensibilites.isNotEmpty) {
        return NiveauSensibilite.eleve;
      }
      return NiveauSensibilite.modere;
    }
    
    // Pour les autres types de peaux, on se base sur le nombre de sensibilites
    if (sensibilites.length >= 3) {
      return NiveauSensibilite.eleve;
    } else if (sensibilites.isNotEmpty) {
      return NiveauSensibilite.modere;
    }
    
    return NiveauSensibilite.faible;
  }
  
  /// Extrait les problèmes cutanes depuis la question 7
  static List<String> _extraireProblemesCutanes(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '7');
  }
  
  /// Extrait les sensibilites depuis la question 8
  static List<String> _extraireSensibilites(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '8');
  }
  
  /// Extrait les allergies depuis la question 9
  static List<String> _extraireAllergies(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '9');
  }
  
  /// Extrait les antecedents medicaux
  static List<String> _extraireAntecedentsMedicaux(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '10');
  }
  
  /// Determine si l'utilisateur a dejà consulte un dermatologue
  static bool _aConsulteDermatologue(Map<String, dynamic> reponses) {
    final reponse = reponses['11'];
    return reponse == '11a';
  }
  
  /// Determine si l'utilisateur suit actuellement un traitement
  static bool _suitTraitement(Map<String, dynamic> reponses) {
    final reponse = reponses['12'];
    return reponse == '12a';
  }
  
  /// Extrait les medicaments actuels
  static List<String> _extraireMedicaments(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '13');
  }
  
  /// Extrait les elements de la routine actuelle
  static List<String> _extraireRoutineActuelle(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '14');
  }
  
  /// Determine si l'utilisateur utilise une protection solaire
  static bool _utiliseProtectionSolaire(Map<String, dynamic> reponses) {
    final reponse = reponses['15'];
    return reponse == '15a' || reponse == '15b'; // Toujours ou souvent
  }
  
  /// Extrait les facteurs lies au mode de vie
  static List<String> _extraireFacteursMode(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '16');
  }
  
  /// Évalue le niveau de stress (1-5)
  static int _evaluerNiveauStress(Map<String, dynamic> reponses) {
    final reponse = reponses['16a'];
    if (reponse is String) {
      switch (reponse) {
        case '16a1': return 1; // Très faible
        case '16a2': return 2; // Faible
        case '16a3': return 3; // Modere
        case '16a4': return 4; // Éleve
        case '16a5': return 5; // Très eleve
      }
    }
    return 3; // Niveau modere par defaut
  }
  
  /// Évalue la qualite du sommeil (1-5)
  static int _evaluerQualiteSommeil(Map<String, dynamic> reponses) {
    final reponse = reponses['16b'];
    if (reponse is String) {
      switch (reponse) {
        case '16b1': return 1; // Très mauvaise
        case '16b2': return 2; // Mauvaise
        case '16b3': return 3; // Moyenne
        case '16b4': return 4; // Bonne
        case '16b5': return 5; // Excellente
      }
    }
    return 3; // Qualite moyenne par defaut
  }
  
  /// Évalue le niveau d'hydratation (1-5)
  static int _evaluerHydratation(Map<String, dynamic> reponses) {
    final reponse = reponses['16c'];
    if (reponse is String) {
      switch (reponse) {
        case '16c1': return 1; // Très faible
        case '16c2': return 2; // Faible
        case '16c3': return 3; // Moderee
        case '16c4': return 4; // Bonne
        case '16c5': return 5; // Excellente
      }
    }
    return 3; // Niveau modere par defaut
  }
  
  /// Extrait les objectifs principaux
  static List<String> _extraireObjectifs(Map<String, dynamic> reponses) {
    return _extraireListeReponses(reponses, '17');
  }
  
  /// Évalue le niveau d'urgence des problèmes cutanes
  static NiveauUrgence _evaluerUrgence(Map<String, dynamic> reponses, List<String> problemesCutanes) {
    // Verifier les problèmes graves necessitant une consultation
    List<String> problemesGraves = [
      'Lesions suspectes', 'Melanome', 'Infection grave',
      'Éruption sevère', 'Brûlures', 'Plaies ouvertes'
    ];
    
    // Si un des problèmes cutanes est grave, consultation recommandee
    for (String probleme in problemesCutanes) {
      if (problemesGraves.any((grave) => probleme.toLowerCase().contains(grave.toLowerCase()))) {
        return NiveauUrgence.consultation;
      }
    }
    
    // Verifier l'urgence declaree par l'utilisateur
    final reponse = reponses['18'];
    if (reponse is String) {
      switch (reponse) {
        case '18a': return NiveauUrgence.faible; // Pas urgent
        case '18b': return NiveauUrgence.modere; // Un peu urgent
        case '18c': return NiveauUrgence.eleve; // Assez urgent
        case '18d': return NiveauUrgence.consultation; // Très urgent
      }
    }
    
    // Si peau sensible ou reactive + problèmes cutanes nombreux = urgence elevee
    if ((_determinerTypePeau(reponses) == TypePeau.sensible || 
         _determinerTypePeau(reponses) == TypePeau.reactive) && 
        problemesCutanes.length >= 3) {
      return NiveauUrgence.eleve;
    }
    
    return NiveauUrgence.modere; // Par defaut
  }
  
  /// Determine le budget mensuel declare
  static String _determinerBudget(Map<String, dynamic> reponses) {
    final reponse = reponses['19'];
    if (reponse is String) {
      switch (reponse) {
        case '19a': return 'limite'; // < 30€
        case '19b': return 'modere'; // 30-70€
        case '19c': return 'confortable'; // 70-150€
        case '19d': return 'premium'; // > 150€
      }
    }
    return 'modere'; // Par defaut
  }
  
  /// Calcule un score de risque base sur differents facteurs
  static double _calculerScoreRisque({
    required int? age,
    required Phototype phototype,
    required TypePeau typePeau,
    required NiveauSensibilite sensibilite,
    required List<String> problemes,
    required bool protectionSolaire,
    required int stress,
    required int sommeil,
    required int hydratation,
  }) {
    double score = 0.0;
    
    // Facteurs lies à l'âge
    if (age != null) {
      if (age < 18) score += 0.5;
      else if (age >= 40) score += 1.0;
      else if (age >= 60) score += 2.0;
    }
    
    // Facteurs lies au phototype
    if (phototype == Phototype.i || phototype == Phototype.ii) {
      score += 1.5; // Peaux très claires plus à risque
    }
    
    // Facteurs lies au type de peau
    if (typePeau == TypePeau.sensible || typePeau == TypePeau.reactive) {
      score += 1.0;
    }
    if (typePeau == TypePeau.acneique) {
      score += 0.8;
    }
    
    // Facteurs lies à la sensibilite
    switch (sensibilite) {
      case NiveauSensibilite.faible: score += 0.0; break;
      case NiveauSensibilite.modere: score += 0.5; break;
      case NiveauSensibilite.eleve: score += 1.0; break;
      case NiveauSensibilite.tres_eleve: score += 2.0; break;
    }
    
    // Protection solaire
    if (!protectionSolaire) {
      score += 2.0; // Absence de protection = risque important
    }
    
    // Problèmes cutanes existants
    score += problemes.length * 0.3; // Chaque problème augmente le risque
    
    // Facteurs lies au mode de vie
    score += (6 - stress) * 0.2; // Stress eleve augmente le risque
    score += (6 - sommeil) * 0.2; // Mauvais sommeil augmente le risque
    score += (6 - hydratation) * 0.2; // Mauvaise hydratation augmente le risque
    
    return score.clamp(0.0, 10.0); // Score entre 0 et 10
  }
  
  /// Identifie les facteurs de risque specifiques
  static List<String> _identifierFacteursRisque(
    Map<String, dynamic> reponses,
    Phototype phototype,
    TypePeau typePeau,
    List<String> problemesCutanes
  ) {
    List<String> facteurs = [];
    
    // Phototype à risque
    if (phototype == Phototype.i || phototype == Phototype.ii) {
      facteurs.add('Peau claire sensible aux UV');
    }
    
    // Type de peau à risque
    if (typePeau == TypePeau.sensible || typePeau == TypePeau.reactive) {
      facteurs.add('Peau sensible ou reactive');
    }
    if (typePeau == TypePeau.acneique) {
      facteurs.add('Tendance acneique');
    }
    
    // Protection solaire
    if (!_utiliseProtectionSolaire(reponses)) {
      facteurs.add('Protection solaire insuffisante');
    }
    
    // Problèmes specifiques
    if (problemesCutanes.any((p) => p.toLowerCase().contains('acne'))) {
      facteurs.add('Presence d\'acne active');
    }
    if (problemesCutanes.any((p) => p.toLowerCase().contains('rosacee'))) {
      facteurs.add('Presence de rosacee');
    }
    if (problemesCutanes.any((p) => p.toLowerCase().contains('hyperpigmentation'))) {
      facteurs.add('Presence d\'hyperpigmentation');
    }
    
    // Mode de vie
    if (_evaluerNiveauStress(reponses) >= 4) {
      facteurs.add('Niveau de stress eleve');
    }
    if (_evaluerQualiteSommeil(reponses) <= 2) {
      facteurs.add('Qualite de sommeil insuffisante');
    }
    if (_evaluerHydratation(reponses) <= 2) {
      facteurs.add('Hydratation insuffisante');
    }
    
    // Traitements en cours
    if (_suitTraitement(reponses) && _extraireMedicaments(reponses).isNotEmpty) {
      facteurs.add('Prise de medicaments pouvant affecter la peau');
    }
    
    return facteurs;
  }
  
  /// Genère des recommandations personnalisees
  static List<String> _genererRecommandations({
    required int? age,
    required Phototype phototype,
    required TypePeau typePeau,
    required NiveauSensibilite sensibilite,
    required List<String> problemes,
    required List<String> objectifs,
    required List<String> facteurs,
  }) {
    List<String> recommandations = [];
    
    // Recommandations de base pour tous
    recommandations.add('Utilisez quotidiennement une protection solaire adaptee');
    recommandations.add('Nettoyez votre peau matin et soir avec un produit doux');
    recommandations.add('Hydratez votre peau après chaque nettoyage');
    
    // Recommandations selon l'âge
    if (age != null) {
      if (age < 20) {
        recommandations.add('Privilegiez des produits non comedogènes');
      } else if (age >= 25 && age < 35) {
        recommandations.add('Integrez un serum antioxydant dans votre routine');
      } else if (age >= 35) {
        recommandations.add('Utilisez des produits anti-âge contenant des peptides ou du retinol');
      }
    }
    
    // Recommandations selon le type de peau
    switch (typePeau) {
      case TypePeau.seche:
        recommandations.add('Utilisez des huiles faciales ou des baumes nourrissants');
        recommandations.add('Évitez les nettoyants moussants qui assèchent la peau');
        break;
      case TypePeau.grasse:
        recommandations.add('Integrez des produits à base d\'acide salicylique pour reguler le sebum');
        recommandations.add('Utilisez des hydratants legers non comedogènes');
        break;
      case TypePeau.mixte:
        recommandations.add('Appliquez des soins differents selon les zones (T/U)');
        recommandations.add('Utilisez des produits equilibrants');
        break;
      case TypePeau.sensible:
      case TypePeau.reactive:
        recommandations.add('Choisissez des produits sans parfum et hypoallergeniques');
        recommandations.add('Testez toujours les nouveaux produits sur une petite zone');
        recommandations.add('Évitez les produits contenant de l\'alcool ou des acides forts');
        break;
      case TypePeau.acneique:
        recommandations.add('Consultez un dermatologue pour un traitement adapte');
        recommandations.add('Évitez les produits comedogènes');
        break;
      default: break;
    }
    
    // Recommandations selon le phototype
    if (phototype == Phototype.i || phototype == Phototype.ii) {
      recommandations.add('Utilisez un SPF 50+ toute l\'annee');
      recommandations.add('Limitez l\'exposition directe au soleil entre 12h et 16h');
    }
    
    // Recommandations selon les problèmes
    for (String probleme in problemes) {
      if (probleme.toLowerCase().contains('acne')) {
        recommandations.add('Utilisez des produits non comedogènes');
        if (!recommandations.contains('Consultez un dermatologue pour un traitement adapte')) {
          recommandations.add('Consultez un dermatologue pour un traitement adapte');
        }
      } else if (probleme.toLowerCase().contains('rosacee')) {
        recommandations.add('Évitez les declencheurs comme l\'alcool et les epices');
        if (!recommandations.contains('Consultez un dermatologue pour un traitement adapte')) {
          recommandations.add('Consultez un dermatologue pour un traitement adapte');
        }
      } else if (probleme.toLowerCase().contains('hyperpigmentation')) {
        recommandations.add('Utilisez des produits eclaircissants contenant de la vitamine C');
        recommandations.add('Appliquez systematiquement une protection solaire pour eviter l\'aggravation');
      } else if (probleme.toLowerCase().contains('ride') || probleme.toLowerCase().contains('âge')) {
        recommandations.add('Utilisez un soin contenant du retinol le soir');
        recommandations.add('Appliquez un serum à la vitamine C le matin');
      }
    }
    
    return recommandations;
  }
  
  /// Suggère une routine adaptee au profil
  static List<String> _suggererRoutine({
    required TypePeau typePeau,
    required List<String> problemes,
    required List<String> objectifs,
    required String budget,
  }) {
    List<String> routine = [];
    
    // Élements de base de la routine
    routine.add('Nettoyant doux adapte');
    routine.add('Crème hydratante');
    routine.add('Protection solaire');
    
    // Produits selon le type de peau
    switch (typePeau) {
      case TypePeau.seche:
        routine.add('Huile ou serum hydratant');
        routine.add('Crème riche pour la nuit');
        break;
      case TypePeau.grasse:
        routine.add('Lotion tonique purifiante');
        routine.add('Gel hydratant non comedogène');
        break;
      case TypePeau.mixte:
        routine.add('Lotion tonique equilibrante');
        routine.add('Hydratant matifiant pour zone T');
        break;
      case TypePeau.sensible:
      case TypePeau.reactive:
        routine.add('Serum apaisant');
        routine.add('Crème anti-rougeurs');
        break;
      case TypePeau.acneique:
        routine.add('Gel nettoyant purifiant');
        routine.add('Soin local anti-imperfections');
        routine.add('Hydratant non comedogène');
        break;
      default:
        routine.add('Serum hydratant');
    }
    
    // Produits selon les problèmes specifiques
    for (String probleme in problemes) {
      if (probleme.toLowerCase().contains('acne')) {
        if (!routine.contains('Soin local anti-imperfections')) {
          routine.add('Soin local anti-imperfections');
        }
      } else if (probleme.toLowerCase().contains('ride') || probleme.toLowerCase().contains('âge')) {
        routine.add('Serum anti-âge');
        routine.add('Crème contour des yeux');
      } else if (probleme.toLowerCase().contains('hyperpigmentation')) {
        routine.add('Serum eclaircissant à la vitamine C');
      } else if (probleme.toLowerCase().contains('point noir') || probleme.toLowerCase().contains('pore')) {
        routine.add('Masque purifiant hebdomadaire');
      }
    }
    
    // Ajustement selon les objectifs
    for (String objectif in objectifs) {
      if (objectif.toLowerCase().contains('eclat') || objectif.toLowerCase().contains('luminosite')) {
        routine.add('Exfoliant doux bi-hebdomadaire');
        routine.add('Serum vitamine C');
      } else if (objectif.toLowerCase().contains('hydratation')) {
        routine.add('Masque hydratant hebdomadaire');
        if (!routine.contains('Serum hydratant')) {
          routine.add('Serum hydratant');
        }
      } else if (objectif.toLowerCase().contains('apaisant') || objectif.toLowerCase().contains('calmer')) {
        routine.add('Masque apaisant bi-hebdomadaire');
        routine.add('Eau thermale');
      }
    }
    
    // Ajustement selon le budget
    if (budget == 'limite') {
      // Limiter aux essentiels
      if (routine.length > 5) {
        routine = routine.sublist(0, 5);
      }
    } else if (budget == 'premium') {
      // Ajouter des produits premium si pas dejà presents
      if (!routine.any((item) => item.toLowerCase().contains('serum'))) {
        routine.add('Serum multi-actifs');
      }
      routine.add('Soin de nuit regenerant');
      routine.add('Masque traitement hebdomadaire');
    }
    
    return routine;
  }
  
  /// Genère un rapport textuel complet du profil
  static String genererRapportComplet(ProfilDermatologique profil) {
    StringBuffer rapport = StringBuffer();
    
    // En-tête
    rapport.writeln('PROFIL DERMATOLOGIQUE PERSONNALISÉ');
    if (profil.prenom != null) {
      rapport.writeln('Pour: ${profil.prenom} ${profil.nom ?? ""}');
    }
    rapport.writeln('\n');
    
    // Caracteristiques principales
    rapport.writeln('CARACTÉRISTIQUES PRINCIPALES');
    rapport.writeln('• Âge: ${profil.age ?? "Non specifie"}');
    rapport.writeln('• Phototype: ${_phototypeName(profil.phototype)}');
    rapport.writeln('• Type de peau: ${_typeDepeauName(profil.typePeau)}');
    rapport.writeln('• Niveau de sensibilite: ${_sensibiliteName(profil.sensibilite)}');
    rapport.writeln('\n');
    
    // Problèmes et preoccupations
    rapport.writeln('PROBLÈMES ET PRÉOCCUPATIONS');
    if (profil.problemesCutanes.isEmpty) {
      rapport.writeln('• Aucun problème cutane specifique declare');
    } else {
      for (String probleme in profil.problemesCutanes) {
        rapport.writeln('• $probleme');
      }
    }
    rapport.writeln('\n');
    
    // Évaluation des risques
    rapport.writeln('ÉVALUATION DES RISQUES');
    rapport.writeln('• Score de risque: ${profil.scoreRisque.toStringAsFixed(1)}/10');
    rapport.writeln('• Niveau d\'urgence: ${_urgenceName(profil.urgence)}');
    if (profil.facteursRisque.isEmpty) {
      rapport.writeln('• Aucun facteur de risque identifie');
    } else {
      rapport.writeln('• Facteurs de risque identifies:');
      for (String facteur in profil.facteursRisque) {
        rapport.writeln('  - $facteur');
      }
    }
    rapport.writeln('\n');
    
    // Recommandations
    rapport.writeln('RECOMMANDATIONS PERSONNALISÉES');
    if (profil.recommandations.isEmpty) {
      rapport.writeln('• Aucune recommandation specifique');
    } else {
      for (int i = 0; i < profil.recommandations.length; i++) {
        rapport.writeln('${i + 1}. ${profil.recommandations[i]}');
      }
    }
    rapport.writeln('\n');
    
    // Routine suggeree
    rapport.writeln('ROUTINE SUGGÉRÉE');
    if (profil.routineSuggeree.isEmpty) {
      rapport.writeln('• Aucune routine suggeree');
    } else {
      rapport.writeln('Matin:');
      rapport.writeln('1. Nettoyant doux');
      rapport.writeln('2. Tonique (si recommande)');
      for (String produit in profil.routineSuggeree.where((p) => !p.contains('nuit') && !p.contains('Nettoyant'))) {
        if (produit.contains('Protection solaire')) {
          rapport.writeln('X. $produit (en dernière etape)');
        } else {
          rapport.writeln('• $produit');
        }
      }
      
      rapport.writeln('\nSoir:');
      rapport.writeln('1. Nettoyant doux');
      rapport.writeln('2. Tonique (si recommande)');
      for (String produit in profil.routineSuggeree.where((p) => p.contains('nuit') || (!p.contains('Protection') && !p.contains('Nettoyant')))) {
        rapport.writeln('• $produit');
      }
      
      rapport.writeln('\nTraitements specifiques:');
      for (String produit in profil.routineSuggeree.where((p) => p.contains('Masque') || p.contains('Exfoliant'))) {
        rapport.writeln('• $produit');
      }
    }
    
    return rapport.toString();
  }
  
  // Methodes utilitaires pour l'affichage
  static String _phototypeName(Phototype phototype) {
    switch (phototype) {
      case Phototype.i: return 'Type I - Peau très claire, brûle facilement';
      case Phototype.ii: return 'Type II - Peau claire, bronze difficilement';
      case Phototype.iii: return 'Type III - Peau claire à mate, bronze progressivement';
      case Phototype.iv: return 'Type IV - Peau mate, bronze facilement';
      case Phototype.v: return 'Type V - Peau foncee';
      case Phototype.vi: return 'Type VI - Peau très foncee à noire';
    }
  }
  
  static String _typeDepeauName(TypePeau typePeau) {
    switch (typePeau) {
      case TypePeau.normale: return 'Normale';
      case TypePeau.seche: return 'Sèche';
      case TypePeau.grasse: return 'Grasse';
      case TypePeau.mixte: return 'Mixte';
      case TypePeau.sensible: return 'Sensible';
      case TypePeau.reactive: return 'Reactive';
      case TypePeau.acneique: return 'Acneique';
    }
  }
  
  static String _sensibiliteName(NiveauSensibilite sensibilite) {
    switch (sensibilite) {
      case NiveauSensibilite.faible: return 'Faible';
      case NiveauSensibilite.modere: return 'Moderee';
      case NiveauSensibilite.eleve: return 'Élevee';
      case NiveauSensibilite.tres_eleve: return 'Très elevee';
    }
  }
  
  static String _urgenceName(NiveauUrgence urgence) {
    switch (urgence) {
      case NiveauUrgence.faible: return 'Faible - Pas d\'inquietude particulière';
      case NiveauUrgence.modere: return 'Moderee - Suivi regulier recommande';
      case NiveauUrgence.eleve: return 'Élevee - Attention particulière requise';
      case NiveauUrgence.consultation: return 'Consultation dermatologique recommandee';
    }
  }
}
