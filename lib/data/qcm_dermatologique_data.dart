import '../domain/entities/question.dart';

/// Données du questionnaire dermatologique complet
final List<Question> questionnaireDeramtologique = [
  // Informations personnelles

  Question(
    id: 1,
    title: 'Quel est votre âge?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'age_18_24', text: '18-24 ans', nextQuestionId: 2),
      QuestionOption(id: 'age_25_34', text: '25-34 ans', nextQuestionId: 2),
      QuestionOption(id: 'age_35_44', text: '35-44 ans', nextQuestionId: 2),
      QuestionOption(id: 'age_45_54', text: '45-54 ans', nextQuestionId: 2),
      QuestionOption(id: 'age_55_64', text: '55-64 ans', nextQuestionId: 2),
      QuestionOption(id: 'age_65_plus', text: '65 ans et plus', nextQuestionId: 2),
    ],
  ),
  Question(
    id: 2,
    title: 'À quel genre vous identifiez-vous?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'femme', text: 'Femme', nextQuestionId: 3),
      QuestionOption(id: 'homme', text: 'Homme', nextQuestionId: 3),
      QuestionOption(id: 'autre', text: 'Autre', nextQuestionId: 3),
      QuestionOption(id: 'ne_pas_preciser', text: 'Je préfère ne pas préciser', nextQuestionId: 3),
    ],
  ),
  
  // Phototype (classification de Fitzpatrick)
  Question(
    id: 3,
    title: 'Comment votre peau réagit-elle au soleil?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'i', text: 'Je brûle toujours, je ne bronze jamais', nextQuestionId: 4),
      QuestionOption(id: 'ii', text: 'Je brûle souvent, je bronze peu', nextQuestionId: 4),
      QuestionOption(id: 'iii', text: 'Je brûle parfois, je bronze progressivement', nextQuestionId: 4),
      QuestionOption(id: 'iv', text: 'Je brûle rarement, je bronze facilement', nextQuestionId: 4),
      QuestionOption(id: 'v', text: 'Je brûle rarement, ma peau est naturellement foncée', nextQuestionId: 4),
      QuestionOption(id: 'vi', text: 'Je ne brûle jamais, ma peau est très foncée', nextQuestionId: 4),
    ],
  ),
  
  // Type de peau
  Question(
    id: 4,
    title: 'Comment décririez-vous votre type de peau?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'normale', text: 'Normale (ni trop grasse, ni trop sèche)', nextQuestionId: 5),
      QuestionOption(id: 'seche', text: 'Sèche (tiraillements, desquamation)', nextQuestionId: 5),
      QuestionOption(id: 'grasse', text: 'Grasse (brillance, pores dilatés)', nextQuestionId: 5),
      QuestionOption(id: 'mixte', text: 'Mixte (zone T grasse, joues normales/sèches)', nextQuestionId: 5),
      QuestionOption(id: 'sensible', text: 'Sensible (rougeurs, irritations fréquentes)', nextQuestionId: 5),
      QuestionOption(id: 'reactive', text: 'Réactive (réagit facilement aux produits)', nextQuestionId: 5),
      QuestionOption(id: 'acneique', text: 'Acnéique (boutons, points noirs)', nextQuestionId: 5),
    ],
  ),
  
  // Niveau de sensibilité
  Question(
    id: 5,
    title: 'Quel est votre niveau de sensibilité cutanée?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'faible', text: 'Faible (ma peau tolère la plupart des produits)', nextQuestionId: 6),
      QuestionOption(id: 'modere', text: 'Modéré (ma peau réagit occasionnellement)', nextQuestionId: 6),
      QuestionOption(id: 'eleve', text: 'Élevé (ma peau réagit souvent aux produits)', nextQuestionId: 6),
      QuestionOption(id: 'tres_eleve', text: 'Très élevé (ma peau réagit à presque tout)', nextQuestionId: 6),
    ],
  ),
  
  // Problèmes cutanés
  Question(
    id: 6,
    title: 'Quels problèmes cutanés rencontrez-vous? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'acne', text: 'Acné', nextQuestionId: 7),
      QuestionOption(id: 'points_noirs', text: 'Points noirs', nextQuestionId: 7),
      QuestionOption(id: 'rosacee', text: 'Rosacée', nextQuestionId: 7),
      QuestionOption(id: 'eczema', text: 'Eczéma', nextQuestionId: 7),
      QuestionOption(id: 'psoriasis', text: 'Psoriasis', nextQuestionId: 7),
      QuestionOption(id: 'taches_pigmentaires', text: 'Taches pigmentaires', nextQuestionId: 7),
      QuestionOption(id: 'rides', text: 'Rides et ridules', nextQuestionId: 7),
      QuestionOption(id: 'cicatrices', text: 'Cicatrices', nextQuestionId: 7),
      QuestionOption(id: 'seheresse', text: 'Sécheresse cutanée', nextQuestionId: 7),
      QuestionOption(id: 'pores_dilates', text: 'Pores dilatés', nextQuestionId: 7),
      QuestionOption(id: 'brillance', text: 'Brillance excessive', nextQuestionId: 7),
      QuestionOption(id: 'cernes', text: 'Cernes', nextQuestionId: 7),
      QuestionOption(id: 'rougeurs', text: 'Rougeurs', nextQuestionId: 7),
      QuestionOption(id: 'teint_terne', text: 'Teint terne', nextQuestionId: 7),
      QuestionOption(id: 'aucun', text: 'Aucun problème particulier', nextQuestionId: 7),
    ],
  ),
  
  // Sensibilités spécifiques
  Question(
    id: 7,
    title: 'Avez-vous des sensibilités spécifiques? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'parfums', text: 'Parfums', nextQuestionId: 9),
      QuestionOption(id: 'alcool', text: 'Alcool dans les cosmétiques', nextQuestionId: 9),
      QuestionOption(id: 'conservateurs', text: 'Conservateurs', nextQuestionId: 9),
      QuestionOption(id: 'huiles_essentielles', text: 'Huiles essentielles', nextQuestionId: 9),
      QuestionOption(id: 'colorants', text: 'Colorants', nextQuestionId: 9),
      QuestionOption(id: 'silicones', text: 'Silicones', nextQuestionId: 9),
      QuestionOption(id: 'soleil', text: 'Soleil', nextQuestionId: 9),
      QuestionOption(id: 'froid', text: 'Froid', nextQuestionId: 9),
      QuestionOption(id: 'aucune', text: 'Aucune sensibilité particulière', nextQuestionId: 9),
    ],
  ),
  
  // Allergies
  Question(
    id: 9,
    title: 'Avez-vous des allergies connues? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'nickel', text: 'Nickel', nextQuestionId: 10),
      QuestionOption(id: 'latex', text: 'Latex', nextQuestionId: 10),
      QuestionOption(id: 'parabens', text: 'Parabènes', nextQuestionId: 10),
      QuestionOption(id: 'parfums', text: 'Parfums', nextQuestionId: 10),
      QuestionOption(id: 'conservateurs', text: 'Conservateurs', nextQuestionId: 10),
      QuestionOption(id: 'huiles', text: 'Certaines huiles', nextQuestionId: 10),
      QuestionOption(id: 'pollen', text: 'Pollen', nextQuestionId: 10),
      QuestionOption(id: 'autre', text: 'Autre', nextQuestionId: 10),
      QuestionOption(id: 'aucune', text: 'Aucune allergie connue', nextQuestionId: 10),
    ],
  ),
  
  // Antécédents médicaux
  Question(
    id: 10,
    title: 'Avez-vous des antécédents médicaux dermatologiques? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'acne_severe', text: 'Acné sévère', nextQuestionId: 11),
      QuestionOption(id: 'eczema_chronique', text: 'Eczéma chronique', nextQuestionId: 11),
      QuestionOption(id: 'psoriasis', text: 'Psoriasis', nextQuestionId: 11),
      QuestionOption(id: 'melanome', text: 'Mélanome ou autre cancer de la peau', nextQuestionId: 11),
      QuestionOption(id: 'vitiligo', text: 'Vitiligo', nextQuestionId: 11),
      QuestionOption(id: 'rosacee', text: 'Rosacée', nextQuestionId: 11),
      QuestionOption(id: 'autre', text: 'Autre', nextQuestionId: 11),
      QuestionOption(id: 'aucun', text: 'Aucun antécédent particulier', nextQuestionId: 11),
    ],
  ),
  
  // Consultation dermatologique
  Question(
    id: 11,
    title: 'Avez-vous déjà consulté un dermatologue?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'oui', text: 'Oui', nextQuestionId: 12),
      QuestionOption(id: 'non', text: 'Non', nextQuestionId: 12),
    ],
  ),
  
  // Traitement médical
  Question(
    id: 12,
    title: 'Suivez-vous actuellement un traitement médical pour votre peau?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'oui', text: 'Oui', nextQuestionId: 14),
      QuestionOption(id: 'non', text: 'Non', nextQuestionId: 14),
    ],
  ),
  
  // Routine actuelle
  Question(
    id: 14,
    title: 'Quels produits utilisez-vous actuellement dans votre routine? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'nettoyant', text: 'Nettoyant visage', nextQuestionId: 15),
      QuestionOption(id: 'tonique', text: 'Tonique/Lotion', nextQuestionId: 15),
      QuestionOption(id: 'serum', text: 'Sérum', nextQuestionId: 15),
      QuestionOption(id: 'hydratant', text: 'Crème hydratante', nextQuestionId: 15),
      QuestionOption(id: 'spf', text: 'Protection solaire', nextQuestionId: 15),
      QuestionOption(id: 'exfoliant', text: 'Exfoliant/Gommage', nextQuestionId: 15),
      QuestionOption(id: 'masque', text: 'Masque facial', nextQuestionId: 15),
      QuestionOption(id: 'contour_yeux', text: 'Crème contour des yeux', nextQuestionId: 15),
      QuestionOption(id: 'huile', text: 'Huile faciale', nextQuestionId: 15),
      QuestionOption(id: 'acide_hyaluronique', text: 'Acide hyaluronique', nextQuestionId: 15),
      QuestionOption(id: 'vitamine_c', text: 'Vitamine C', nextQuestionId: 15),
      QuestionOption(id: 'retinol', text: 'Rétinol', nextQuestionId: 15),
      QuestionOption(id: 'acides', text: 'AHA/BHA/PHA', nextQuestionId: 15),
      QuestionOption(id: 'autres', text: 'Autres actifs spécifiques', nextQuestionId: 15),
      QuestionOption(id: 'aucun', text: 'Je n\'utilise aucun produit', nextQuestionId: 15),
    ],
  ),
  
  // Protection solaire
  Question(
    id: 15,
    title: 'Utilisez-vous quotidiennement une protection solaire?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'oui', text: 'Oui, tous les jours', nextQuestionId: 16),
      QuestionOption(id: 'parfois', text: 'Parfois, quand il fait beau', nextQuestionId: 16),
      QuestionOption(id: 'rarement', text: 'Rarement', nextQuestionId: 16),
      QuestionOption(id: 'jamais', text: 'Jamais', nextQuestionId: 16),
    ],
  ),
  
  // Facteurs mode de vie
  Question(
    id: 16,
    title: 'Quel est votre régime alimentaire général?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'equilibree', text: 'Équilibré et varié', nextQuestionId: 17),
      QuestionOption(id: 'riche_sucre', text: 'Riche en sucres et produits transformés', nextQuestionId: 17),
      QuestionOption(id: 'vegetarien', text: 'Végétarien/Végétalien', nextQuestionId: 17),
      QuestionOption(id: 'sans_gluten', text: 'Sans gluten/Sans lactose', nextQuestionId: 17),
      QuestionOption(id: 'autre', text: 'Autre (précisez)', nextQuestionId: 17),
    ],
  ),
  
  // Hydratation
  Question(
    id: 17,
    title: 'Combien de verres d\'eau buvez-vous par jour?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'moins_1', text: 'Moins de 1 verre', nextQuestionId: 18),
      QuestionOption(id: '1_3', text: '1 à 3 verres', nextQuestionId: 18),
      QuestionOption(id: '4_6', text: '4 à 6 verres', nextQuestionId: 18),
      QuestionOption(id: 'plus_6', text: 'Plus de 6 verres', nextQuestionId: 18),
    ],
  ),
  
  // Facteurs mode de vie
  Question(
    id: 18,
    title: 'Quels facteurs de mode de vie pourraient affecter votre peau? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'tabac', text: 'Tabagisme', nextQuestionId: 19),
      QuestionOption(id: 'alcool', text: 'Consommation régulière d\'alcool', nextQuestionId: 19),
      QuestionOption(id: 'alimentation', text: 'Alimentation déséquilibrée', nextQuestionId: 19),
      QuestionOption(id: 'pollution', text: 'Exposition à la pollution urbaine', nextQuestionId: 19),
      QuestionOption(id: 'ecrans', text: 'Exposition prolongée aux écrans', nextQuestionId: 19),
      QuestionOption(id: 'maquillage', text: 'Port de maquillage quotidien', nextQuestionId: 19),
      QuestionOption(id: 'masque', text: 'Port régulier de masque facial', nextQuestionId: 19),
      QuestionOption(id: 'sport', text: 'Activité sportive intense', nextQuestionId: 19),
      QuestionOption(id: 'climatisation', text: 'Exposition prolongée à la climatisation', nextQuestionId: 19),
      QuestionOption(id: 'aucun', text: 'Aucun facteur particulier', nextQuestionId: 19),
    ],
  ),
  
  // Niveau de stress
  Question(
    id: 19,
    title: 'Comment évalueriez-vous votre niveau de stress quotidien?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: '1', text: 'Très faible', nextQuestionId: 20),
      QuestionOption(id: '2', text: 'Faible', nextQuestionId: 20),
      QuestionOption(id: '3', text: 'Modéré', nextQuestionId: 20),
      QuestionOption(id: '4', text: 'Élevé', nextQuestionId: 20),
      QuestionOption(id: '5', text: 'Très élevé', nextQuestionId: 20),
    ],
  ),
  
  // Objectifs principaux
  Question(
    id: 20,
    title: 'Quels sont vos objectifs principaux concernant votre peau? (plusieurs choix possibles)',
    type: QuestionType.multipleChoice,
    options: [
      QuestionOption(id: 'anti_age', text: 'Anti-âge, réduction des rides', nextQuestionId: 21),
      QuestionOption(id: 'hydratation', text: 'Améliorer l\'hydratation', nextQuestionId: 21),
      QuestionOption(id: 'acne', text: 'Traiter l\'acné', nextQuestionId: 21),
      QuestionOption(id: 'eclat', text: 'Booster l\'éclat du teint', nextQuestionId: 21),
      QuestionOption(id: 'taches', text: 'Réduire les taches pigmentaires', nextQuestionId: 21),
      QuestionOption(id: 'rougeurs', text: 'Calmer les rougeurs', nextQuestionId: 21),
      QuestionOption(id: 'pores', text: 'Réduire la visibilité des pores', nextQuestionId: 21),
      QuestionOption(id: 'texture', text: 'Améliorer la texture de la peau', nextQuestionId: 21),
      QuestionOption(id: 'cicatrices', text: 'Atténuer les cicatrices', nextQuestionId: 21),
      QuestionOption(id: 'prevention', text: 'Prévention et protection', nextQuestionId: 21),
      QuestionOption(id: 'naturel', text: 'Utiliser des produits naturels', nextQuestionId: 21),
      QuestionOption(id: 'simplicite', text: 'Simplifier ma routine', nextQuestionId: 21),
    ],
  ),
  
  // Urgence des problèmes
  Question(
    id: 21,
    title: 'Comment évaluez-vous l\'urgence de vos problèmes de peau?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'faible', text: 'Faible - Je souhaite simplement améliorer ma peau', nextQuestionId: 22),
      QuestionOption(id: 'modere', text: 'Modérée - J\'ai des préoccupations que je souhaite traiter', nextQuestionId: 22),
      QuestionOption(id: 'eleve', text: 'Élevée - Mes problèmes affectent mon quotidien', nextQuestionId: 22),
      QuestionOption(id: 'consultation', text: 'Je pense avoir besoin d\'une consultation médicale', nextQuestionId: 22),
    ],
  ),
  
  // Budget
  Question(
    id: 22,
    title: 'Quel budget mensuel envisagez-vous pour vos produits de soins?',
    type: QuestionType.singleChoice,
    options: [
      QuestionOption(id: 'economique', text: 'Économique (moins de 30€/mois)', nextQuestionId: null),
      QuestionOption(id: 'modere', text: 'Modéré (30-60€/mois)', nextQuestionId: null),
      QuestionOption(id: 'premium', text: 'Premium (60-100€/mois)', nextQuestionId: null),
      QuestionOption(id: 'luxe', text: 'Luxe (plus de 100€/mois)', nextQuestionId: null),
    ],
  ),
];
