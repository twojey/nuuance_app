import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';

import 'package:http/http.dart' as http;

import 'package:nuuance/domain/entities/routine_item.dart';
import 'package:nuuance/domain/entities/scan_result.dart' as app_scan;
import 'package:nuuance/domain/entities/user_profile.dart';
import 'package:nuuance/domain/entities/product.dart';
import 'package:nuuance/data/services/open_beauty_facts_service.dart';
import 'package:nuuance/core/models/gamification_models.dart' as nuuance_models;
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/qcm_dermatologique_data.dart' as qcm_dermatologique_data;
import '../../domain/entities/question.dart';



typedef ShowNotificationCallback = void Function(String message);

class AppModel extends ChangeNotifier {
  VoidCallback? onBadgeUnlocked;

  void setOnBadgeUnlockedCallback(VoidCallback callback) {
    onBadgeUnlocked = callback;
  }
  ShowNotificationCallback? onShowNotification;
  // Propriétés pour le scan
  bool _isScanning = false;
  String? _scanError;
  final BarcodeScanner _barcodeScanner = BarcodeScanner(
    formats: [BarcodeFormat.ean8, BarcodeFormat.ean13],
  );
  final OpenBeautyFactsService _openBeautyFactsService =
      OpenBeautyFactsService();
  final List<Product> _scannedProducts = [];
  final List<app_scan.ScanResult> _scanHistory = [];

  // Propriétés de gamification
  UserProfile _userProfile = const UserProfile(
    id: '1',
    name: 'Nouvel Utilisateur',
    email: 'user@example.com',
    photoUrl: null,
    skinType: SkinType.normal,
    skinConcerns: [],
    allergies: [],
  );
  nuuance_models.GamificationState _gamificationState;

  // Propriétés de routine
  DateTime _selectedDate = DateTime.now();
  final List<RoutineItem> _routineItems = [
    const RoutineItem(
      id: '1',
      productName: 'Gel Nettoyant Doux',
      category: 'Nettoyant',
      moment: ApplicationMoment.both,
      order: 1,
      instructions:
          'Appliquer sur peau humide, masser doucement puis rincer à l\'eau tiède.',
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
    ),
    const RoutineItem(
      id: '2',
      productName: 'Tonique Apaisant',
      category: 'Tonique',
      moment: ApplicationMoment.both,
      order: 2,
      instructions:
          'Appliquer avec un coton sur l\'ensemble du visage après le nettoyage.',
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
    ),
    const RoutineItem(
      id: '3',
      productName: 'Sérum Hydratant Intensif',
      category: 'Sérum',
      moment: ApplicationMoment.morning,
      order: 3,
      instructions: 'Appliquer quelques gouttes sur peau propre et sèche.',
      daysOfWeek: [1, 2, 3, 4, 5],
    ),
    const RoutineItem(
      id: '4',
      productName: 'Crème Anti-âge',
      category: 'Soin',
      moment: ApplicationMoment.evening,
      order: 4,
      instructions:
          'Appliquer en mouvements circulaires sur l\'ensemble du visage.',
      daysOfWeek: [1, 2, 3, 4, 5],
    ),
    const RoutineItem(
      id: '5',
      productName: 'Écran Solaire SPF 50',
      category: 'Protection',
      moment: ApplicationMoment.morning,
      order: 5,
      instructions:
          'Appliquer généreusement 15-20 minutes avant l\'exposition au soleil.',
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
    ),
  ];
  final Map<String, Map<ApplicationMoment, Set<String>>> _completed = {};

  bool isCompleted(String itemId, ApplicationMoment moment) {
    final dateKey = _selectedDate.toIso8601String().split('T')[0];
    return _completed.containsKey(dateKey) &&
        _completed[dateKey]!.containsKey(moment) &&
        _completed[dateKey]![moment]!.contains(itemId);
  }
  bool _showMorning = true;

  // Validation de la réponse actuelle
  bool get isResponseValid {
    if (currentQuestion == null) return false;

    switch (currentQuestion!.type) {
      case QuestionType.singleChoice:
        return _selectedOptionId != null;
      case QuestionType.multipleChoice:
        return _selectedOptions.isNotEmpty;
      case QuestionType.text:
        return _textAnswer != null && _textAnswer!.isNotEmpty;
      case QuestionType.number:
        return _textAnswer != null && double.tryParse(_textAnswer!) != null;
    }
  }

  // Propriétés de l'état de l'application pour la navigation
  bool _isLoading = true;
  bool _isUserOnboarded = false;
  bool _hasCompletedQCM = false;
  bool _hasCompletedCompatibilityCheck = false;
  bool _showAnalysisResult = false;
  bool _isQcmFinished = false; // Variable pour indiquer si le QCM est terminé

  // QCM Properties
  List<Question> _qcmQuestions = [];
  int _currentQuestionIndex = 0;
  int get currentQuestionIndex => _currentQuestionIndex;
  List<int> _questionHistory = []; // Historique des indices pour navigation retour
  String? _selectedOptionId; // Pour les questions à choix unique
  List<String> _selectedOptions = []; // Pour les questions à choix multiples
  String? _textAnswer; // Pour les questions textuelles et numériques
  final Map<int, dynamic> _qcmAnswers = {}; // Stocke les réponses du QCM

  // Getter pour accéder aux réponses du QCM
  Map<int, dynamic> get qcmAnswers => _qcmAnswers;

  // Helpers pour extraire les réponses du QCM
  String? _getQcmAnswer(int questionId) {
    final value = _qcmAnswers[questionId];
    if (value == null) {
      debugPrint('QCM GET: Aucune réponse trouvée pour la question $questionId');
      return null;
    }
    
    if (value is String && value.isEmpty) {
      debugPrint('QCM GET: Réponse vide pour la question $questionId');
      return null;
    }
    
    debugPrint('QCM GET: Réponse trouvée pour la question $questionId: ${value.toString()}');
    return value.toString();
  }

  List<String> _getQcmMultiAnswers(int questionId) {
    final dynamic answer = _qcmAnswers[questionId];
    
    if (answer == null) {
      debugPrint('QCM GET MULTI: Aucune réponse multi-choix trouvée pour la question $questionId');
      return [];
    }
    
    // Si la réponse est déjà une liste
    if (answer is List) {
      final result = List<String>.from(answer);
      debugPrint('QCM GET MULTI: ${result.length} réponses trouvées pour la question $questionId: ${result.join(", ")}');
      return result;
    }
    
    // Si c'est une chaîne de caractères séparée par des virgules (format de stockage alternatif)
    if (answer is String && answer.contains(',')) {
      final result = answer.split(',').where((s) => s.isNotEmpty).toList();
      debugPrint('QCM GET MULTI: Conversion de chaîne en ${result.length} réponses pour la question $questionId');
      return result;
    }
    
    // Si c'est une réponse unique mais non-vide, la traiter comme une liste à un élément
    if (answer is String && answer.isNotEmpty) {
      debugPrint('QCM GET MULTI: Conversion de réponse simple "$answer" en liste pour question $questionId');
      return [answer];
    }
    
    debugPrint('QCM GET MULTI: Format de réponse non reconnu pour la question $questionId: ${answer.runtimeType}');
    return [];
  }

  Question? get currentQuestion {
    if (_qcmQuestions.isEmpty || _currentQuestionIndex >= _qcmQuestions.length) {
      return null;
    }
    return _qcmQuestions[_currentQuestionIndex];
  }

  List<Question> get qcmQuestions => _qcmQuestions;
  int get totalQCMQuestions => _qcmQuestions.length;

  void userOnboarded() {
    _isUserOnboarded = true;
    notifyListeners();
  }

  AppModel({nuuance_models.GamificationState? initialState})
    : _gamificationState =
          initialState ??
          nuuance_models.GamificationState(
            currentXp: 0,
            currentLevel: 1,
            activeQuests: [],
            completedQuests: [],
            unlockedBadgeIds: [],
          );

  Future<void> init() async {
    debugPrint('APPMODEL: init() started.');
    await _loadUserProfile();
    debugPrint('APPMODEL: _loadUserProfile() completed.');

    // Charger l'état d'achèvement du QCM
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedQCM = prefs.getBool('hasCompletedQCM') ?? false;

    // Initialize QCM questions
    _qcmQuestions = List.from(qcm_dermatologique_data.questionnaireDeramtologique);
    debugPrint('APPMODEL: _qcmQuestions.length = ${_qcmQuestions.length}');
    _currentQuestionIndex = 0;
    _questionHistory = [];  // Réinitialiser l'historique

    _isLoading = false;
    debugPrint('APPMODEL: _isLoading set to false.');
    notifyListeners();
    debugPrint('APPMODEL: _init() completed.');
  }

  // Méthode d'initialisation pour les tests
  Future<void> initForTest() async {
    // Réinitialiser les états pour les tests
    _isLoading = true;
    _isUserOnboarded = false;
    _hasCompletedQCM = false;
    _hasCompletedCompatibilityCheck = false;
    _showAnalysisResult = false;
    _gamificationState = nuuance_models.GamificationState(
      currentXp: 0,
      currentLevel: 1,
      activeQuests: [],
      completedQuests: [],
      unlockedBadgeIds: [],
    );
    await init();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Gérer la réponse à une question à choix unique/multiple et la progression dans le QCM


  // Gérer la réponse à une question à choix unique/multiple et la progression dans le QCM
  void answerQuestion(int questionId, String answer) {
    debugPrint('QCM: Réponse sélectionnée: $answer pour la question $questionId');
    if (currentQuestion == null) return;

    // Pour les questions à choix unique
    if (currentQuestion!.type == QuestionType.singleChoice) {
      _selectedOptionId = answer;
      _qcmAnswers[questionId] = answer; // Enregistrer la réponse
    } else if (currentQuestion!.type == QuestionType.multipleChoice) {
      // Pour les questions à choix multiples
      if (_selectedOptions.contains(answer)) {
        _selectedOptions.remove(answer);
      } else {
        _selectedOptions.add(answer);
      }
      _qcmAnswers[questionId] = List<String>.from(_selectedOptions); // Enregistrer la liste des réponses
    } else if (currentQuestion!.type == QuestionType.text || currentQuestion!.type == QuestionType.number) {
      _textAnswer = answer;
      _qcmAnswers[questionId] = answer; // Enregistrer la réponse
    }
    notifyListeners();
  }

  // Méthode pour avancer à la prochaine question
  void nextQuestion() {
    if (currentQuestion == null) return;
    
    // Ne sauvegarde la réponse QUE si elle n'a pas déjà été enregistrée par answerQuestion
    if (!_qcmAnswers.containsKey(currentQuestion!.id)) {
      if (currentQuestion!.type == QuestionType.multipleChoice && _selectedOptions.isNotEmpty) {
        // Pour les questions à choix multiples, enregistrer la liste complète
        _qcmAnswers[currentQuestion!.id] = List<String>.from(_selectedOptions);
        debugPrint('QCM: Sauvegarde réponse multiple pour question ${currentQuestion!.id}: ${_selectedOptions.toString()}');
      } else {
        // Pour les autres types de questions
        _qcmAnswers[currentQuestion!.id] = _selectedOptionId ?? '';
        debugPrint('QCM: Sauvegarde réponse simple pour question ${currentQuestion!.id}: ${_selectedOptionId ?? "non renseigné"}');
      }
    } else {
      debugPrint('QCM: La réponse pour la question ${currentQuestion!.id} est déjà enregistrée: ${_qcmAnswers[currentQuestion!.id]}');
    }

    if (_currentQuestionIndex < _qcmQuestions.length - 1) {
      _questionHistory.add(_currentQuestionIndex); // Ajoute l'index actuel à l'historique
      _currentQuestionIndex++;
      _selectedOptionId = null;
      _selectedOptions = [];
      _textAnswer = null;
      notifyListeners();
    } else {
      // QCM terminé
      _hasCompletedQCM = true;
      _isUserOnboarded = true;
      _isQcmFinished = true; // Indiquer que le QCM est terminé
      debugPrint('QCM: Questionnaire terminé dans nextQuestion, appel à completeQCM');
      // Appeler la méthode de finalisation qui met à jour le profil utilisateur
      completeQCM(); // Cette méthode sauvegarde aussi le profil
    }
  }

  // Méthode pour revenir à la question précédente
  void previousQuestion() {
    if (_questionHistory.isNotEmpty) {
      _currentQuestionIndex = _questionHistory.removeLast();
      // Réinitialiser les sélections pour la question précédente
      _selectedOptionId = null;
      _selectedOptions = [];
      _textAnswer = null;
      notifyListeners();
    } else if (_currentQuestionIndex == 0) {
      // Si on est à la première question et qu'il n'y a plus d'historique, on ne fait rien ici.
      // La navigation vers WelcomeScreen sera gérée par le widget QcmQuestionScreen lui-même.
    }
  }





  void resetStateForTesting() {
    _gamificationState = nuuance_models.GamificationState(
      currentXp: 0,
      currentLevel: 1,
      activeQuests: [],
      completedQuests: [],
      unlockedBadgeIds: [],
    );

    notifyListeners();
  }

  // Getters pour accéder à l'état du scan
  bool get isScanning => _isScanning;
  String? get scanError => _scanError;
  List<Product> get scannedProducts => _scannedProducts;
  List<app_scan.ScanResult> get scanHistory => _scanHistory;

  /// Met à jour le profil utilisateur et notifie les listeners.
  void updateUserProfile(UserProfile newProfile) {
    _userProfile = newProfile;
    notifyListeners();
  }

  // Getters pour la gamification
  UserProfile get userProfile => _userProfile;
  nuuance_models.GamificationState get gamificationState => _gamificationState;

  // Getters pour la routine
  DateTime get selectedDate => _selectedDate;
  List<RoutineItem> get routineItems => _routineItems;
  bool get showMorning => _showMorning;

  void toggleShowMorning(bool value) {
    _showMorning = value;
    notifyListeners();
  }

  // Getters pour l'état de l'application
  bool get isLoading => _isLoading;
  bool get isUserOnboarded => _isUserOnboarded;
  bool get isQcmFinished => _isQcmFinished; // Getter pour la nouvelle variable
  bool get hasCompletedQCM => _hasCompletedQCM;
  bool get hasCompletedCompatibilityCheck => _hasCompletedCompatibilityCheck;
  bool get showAnalysisResult => _showAnalysisResult;



  void restartQCM() {
    _currentQuestionIndex = 0;
    _qcmAnswers.clear();
    _questionHistory.clear();
    _selectedOptionId = null;
    _selectedOptions.clear();
    _textAnswer = null;

    // On ne modifie pas _hasCompletedQCM ici, car l'utilisateur peut vouloir annuler.
    // Le flag sera mis à jour uniquement à la fin du nouveau QCM.

    _isQcmFinished = false; // Réinitialiser l'état de fin du QCM
    notifyListeners();
    debugPrint('QCM: Questionnaire redémarré.');
  }

  Future<void> completeQCM() async {
    debugPrint('QCM: Questionnaire terminé!');
    _hasCompletedQCM = true;

    // Sauvegarder l'état d'achèvement du QCM
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasCompletedQCM', true);
    
    // Debug: Vérifier si _qcmAnswers contient des données
    debugPrint('QCM DEBUG: Contenu de _qcmAnswers avant la mise à jour: ${_qcmAnswers.toString()}');
    
    // S'assurer que nous avons des réponses avant de mettre à jour le profil
    if (_qcmAnswers.isEmpty) {
      debugPrint('QCM ERROR: Aucune réponse trouvée dans _qcmAnswers! Vérifier la saisie du formulaire.');
      // Nous pourrions retourner ici, mais continuons pour voir si d'autres problèmes apparaissent
    }

    // Mettre à jour le UserProfile avec les réponses du QCM
    _userProfile = _userProfile.copyWith(
      ageRange: _getQcmAnswer(1),
      gender: _getQcmAnswer(2),
      phototype: _getQcmAnswer(3),
      skinType: SkinType.values.firstWhere(
        (e) {
          final skinTypeValue = _getQcmAnswer(4);
          return skinTypeValue != null ? e.toString().split('.').last == skinTypeValue : false;
        },
        orElse: () => SkinType.normal,
      ),
      skinSensitivityLevel: _getQcmAnswer(5),
      skinConcerns: _getQcmMultiAnswers(6),
      specificSensitivities: _getQcmMultiAnswers(7),
      allergies: _getQcmMultiAnswers(9),
      dermatologicalHistory: _getQcmMultiAnswers(10),
      consultedDermatologist: _getQcmAnswer(11),
      currentMedicalTreatment: _getQcmAnswer(12),
      currentProducts: _getQcmMultiAnswers(14),
      dailySunscreenUse: _getQcmAnswer(15),
      diet: _getQcmAnswer(16),
      waterIntake: _getQcmAnswer(17),
      lifestyleFactors: _getQcmMultiAnswers(18),
      stressLevel: _getQcmAnswer(19),
      mainSkinGoals: _getQcmMultiAnswers(20),
      urgencyLevel: _getQcmAnswer(21),
    );
    
    // Debug: Vérifier si le profil a été correctement mis à jour
    debugPrint('QCM DEBUG: Profil mis à jour avec les valeurs suivantes:');
    debugPrint('- ageRange: ${_userProfile.ageRange}');
    debugPrint('- gender: ${_userProfile.gender}');
    debugPrint('- skinType: ${_userProfile.skinType}');
    debugPrint('- skinConcerns: ${_userProfile.skinConcerns}');

    setLoading(true);
    _hasCompletedCompatibilityCheck = true;
    _currentQuestionIndex = 0;
    _questionHistory.clear();
    await _saveUserProfile(); // Assurez-vous que c'est await
    Future.delayed(const Duration(seconds: 2), () {
      setLoading(false);
      debugPrint('QCM: Transition directe vers l\'écran principal après délai');
    });
    notifyListeners();
  }





  // La méthode completeCompatibilityCheck est déjà définie plus haut



  void completeOnboarding() {
    _isUserOnboarded = true;
    notifyListeners();
  }

  void showAnalysisResultScreen() {
    _showAnalysisResult = true;
    notifyListeners();
  }

  void viewedAnalysisResult() {
    _showAnalysisResult = false;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Méthode pour attribuer de l'XP pour un scan
  bool isQuestUnlocked(nuuance_models.Quest quest) {
    if (quest.unlockCriteria.startsWith('level:')) {
      final requiredLevel = int.parse(quest.unlockCriteria.split(':')[1]);
      return gamificationState.currentLevel >= requiredLevel;
    }
    // Si le critère n'est pas reconnu ou non défini, la quête est considérée comme verrouillée par défaut.
    return false; // Rendre la logique plus stricte
  }

  void _awardXpForScan() {
    // XP désormais attribués via le système de quêtes pour le premier scan.
    // Cette méthode est laissée vide pour éviter la double attribution.
  }

  // Méthode pour attribuer de l'XP pour un scan (pour les tests)
  void awardXpForScanForTest() {
    _awardXpForScan();
  }

  // Méthode pour scanner un produit
  Future<bool> scanProduct(ImageSource source) async {
    if (_isScanning) return false;

    _isScanning = true;
    _scanError = null;
    notifyListeners();
    debugPrint('SCAN: Début de la fonction scanProduct.');

    try {
      final pickedFile = await ImagePicker().pickImage(source: source);
      if (pickedFile == null) {
        _scanError = 'Aucune image sélectionnée.';
        debugPrint('SCAN: Aucune image sélectionnée.');
        return false;
      }

      final inputImage = InputImage.fromFilePath(pickedFile.path);
      final List<Barcode> barcodes = await _barcodeScanner.processImage(
        inputImage,
      );

      if (barcodes.isEmpty) {
        _scanError = 'Aucun code-barres détecté.';
        debugPrint('SCAN: Aucun code-barres détecté dans l\'image.');
        return false;
      }

      final eanCode = barcodes.first.rawValue;
      if (eanCode == null) {
        _scanError = 'Code-barres non valide.';
        debugPrint('SCAN: Code-barres détecté est null.');
        return false;
      }

      debugPrint('SCAN: Code-barres détecté: $eanCode');

      final product = await _openBeautyFactsService.getProductByBarcode(
        eanCode,
      );

      if (product != null) {
        // Vérifier si le produit a déjà été scanné
        if (_scannedProducts.any((p) => p.barcode == product.barcode)) {
          debugPrint(
            'SCAN: Produit [${product.productName}] déjà scanné. Pas d\'XP supplémentaire.',
          );
          _scanError = 'Ce produit a déjà été scanné.';
          return false;
        }

        _scannedProducts.add(product);
        _scanHistory.add(
          app_scan.ScanResult(
            imagePath: pickedFile.path,
            eanCode: eanCode,
            scanDate: DateTime.now(),
          ),
        );
        _awardXpForScan(); // Attribuer de l'XP pour un nouveau scan

        // Marquer l'étape de quête "scan_produit_unique" de la quête "premier_scan" comme complétée
        completeQuestStep('premier_scan', 'scan_produit_unique');
        debugPrint('SCAN: Produit [${product.productName}] scanné et ajouté.');
        return true;
      } else {
        _scanError = 'Produit non trouvé sur Open Beauty Facts.';
        debugPrint('SCAN: Produit non trouvé pour le code-barres: $eanCode');
        return false;
      }
    } on TimeoutException catch (e) {
      _scanError = 'Le service a mis trop de temps à répondre: ${e.message}';
      debugPrint('SCAN ERROR: TimeoutException: ${e.message}');
      return false;
    } on http.ClientException catch (e) {
      _scanError = 'Erreur de connexion: ${e.message}';
      debugPrint('SCAN ERROR: ClientException: ${e.message}');
      return false;
    } on FormatException catch (e) {
      _scanError = 'Réponse invalide du service: ${e.message}';
      debugPrint('SCAN ERROR: FormatException: ${e.message}');
      return false;
    } catch (e) {
      _scanError = 'Erreur lors du scan: ${e.toString()}';
      debugPrint('SCAN ERROR: ${e.toString()}');
      return false;
    } finally {
      _isScanning = false;
      notifyListeners();
      debugPrint('SCAN: Fin de la fonction scanProduct.');
    }
  }

  // Méthodes de routine
  List<RoutineItem> get itemsForSelectedDate {
    final weekday = _selectedDate.weekday;
    return _routineItems.where((item) {
      final isMorning =
          item.moment == ApplicationMoment.morning ||
          item.moment == ApplicationMoment.both;
      final isEvening =
          item.moment == ApplicationMoment.evening ||
          item.moment == ApplicationMoment.both;
      final isToday = item.daysOfWeek.contains(weekday);

      if (_showMorning) {
        return isMorning && isToday;
      } else {
        return isEvening && isToday;
      }
    }).toList();
  }

  void toggleCompletion(String itemId, ApplicationMoment moment) {
    debugPrint('ROUTINE: toggleCompletion called for itemId: $itemId, moment: $moment');
    final dateKey = _selectedDate.toIso8601String().split('T')[0];

    _completed.putIfAbsent(dateKey, () => {});
    _completed[dateKey]!.putIfAbsent(moment, () => {});

    if (_completed[dateKey]![moment]!.contains(itemId)) {
      _completed[dateKey]![moment]!.remove(itemId);
      debugPrint('ROUTINE: Item $itemId removed from completed for $dateKey ($moment)');
    } else {
      _completed[dateKey]![moment]!.add(itemId);
      debugPrint('ROUTINE: Item $itemId added to completed for $dateKey ($moment)');
    }
    notifyListeners();
    _checkRoutineCompletion();
    debugPrint('ROUTINE: _checkRoutineCompletion called from toggleCompletion');
  }

  void _checkRoutineCompletion() {
    debugPrint('ROUTINE: _checkRoutineCompletion started.');
    final currentMoment = _showMorning ? ApplicationMoment.morning : ApplicationMoment.evening;
    debugPrint('ROUTINE: Current moment: ${currentMoment.toString().split('.').last}');
    final weekday = _selectedDate.weekday;
    final routineItemsForMoment = _routineItems.where((item) {
      final isMorning = item.moment == ApplicationMoment.morning || item.moment == ApplicationMoment.both;
      final isEvening = item.moment == ApplicationMoment.evening || item.moment == ApplicationMoment.both;
      final isToday = item.daysOfWeek.contains(weekday);

      if (_showMorning) {
        return isMorning && isToday;
      } else {
        return isEvening && isToday;
      }
    }).toList();
    debugPrint('ROUTINE: ${routineItemsForMoment.length} items found for current moment.');
    debugPrint('ROUTINE: Expected routine items IDs: ${routineItemsForMoment.map((e) => e.id).join(', ')}');

    final completedItemsForMoment = _completed[_selectedDate.toIso8601String().split('T')[0]]?[currentMoment] ?? {};
    debugPrint('ROUTINE: Completed items IDs for current moment: ${completedItemsForMoment.join(', ')}');

    final allItemsCompleted = routineItemsForMoment.every((item) => _completed[_selectedDate.toIso8601String().split('T')[0]]![currentMoment]!.contains(item.id));
    debugPrint('ROUTINE: All items completed for current moment: $allItemsCompleted');

    if (allItemsCompleted) {
      debugPrint('ROUTINE: All items for ${currentMoment.toString().split('.').last} routine are completed!');
      final premiereRoutineCompleteQuest = nuuance_models.allQuests.firstWhere((q) => q.id == 'premiere_routine_complete');
      debugPrint('GAMIFICATION: Premiere Routine Complete Quest found: ${premiereRoutineCompleteQuest.name}');

      // Vérifier si la quête n'est pas déjà complétée
      if (!_gamificationState.completedQuests.any((q) => q.id == premiereRoutineCompleteQuest.id)) {
        debugPrint('GAMIFICATION: Quest not yet completed. Proceeding to complete.');
        debugPrint('GAMIFICATION: Completing quest: ${premiereRoutineCompleteQuest.name}');
        _gamificationState.completeQuest(premiereRoutineCompleteQuest);
        _saveUserProfile(); // Sauvegarder l'état de gamification mis à jour

        // Déclencher la notification de badge débloqué
        debugPrint('GAMIFICATION: Calling onBadgeUnlocked callback.');
        onBadgeUnlocked?.call();
      } else {
        debugPrint('GAMIFICATION: Quest already completed. Skipping.');
      }
    } else {
      debugPrint('ROUTINE: Not all items completed for current moment. Skipping quest completion.');
    }
  }

  void setShowMorning(bool value) {
    _showMorning = value;
    notifyListeners();
  }

  void addRoutineItem(RoutineItem newItem) {
    _routineItems.add(newItem);
    notifyListeners();
  }

  void updateRoutineItem(String itemId, RoutineItem updatedItem) {
    final index = _routineItems.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _routineItems[index] = updatedItem;
      notifyListeners();
      _saveUserProfile(); // Persister les changements
    }
  }

  void deleteRoutineItem(String itemId) {
    _routineItems.removeWhere((item) => item.id == itemId);
    
    // Supprimer également les données de complétion associées à cet item
    _completed.forEach((dateKey, moments) {
      moments.forEach((moment, items) {
        items.remove(itemId);
      });
    });
    
    notifyListeners();
    _saveUserProfile(); // Persister les changements
  }

  void completeMorningRoutine() {
    _gamificationState.addXp(10); // +10 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour routine matin. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
  }

  void completeEveningRoutine() {
    _gamificationState.addXp(10); // +10 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour routine soir. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
  }

  void addProductToRoutine() {
    _gamificationState.addXp(20); // +20 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour ajout produit routine. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
  }

  void viewDailyInsight() {
    _gamificationState.addXp(5); // +5 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour insight du jour. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
  }

  void readArticle() {
    _gamificationState.addXp(50); // +50 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour lecture article. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
  }

  void performWeeklyFacialScan() {
    _gamificationState.addXp(100); // +100 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour scan facial. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
  }

  void identifyKeyIngredient() {
    _gamificationState.addXp(30); // +30 XP
    debugPrint(
      'GAMIFICATION: XP attribués pour ingrédient clé. XP actuel: ${_gamificationState.currentXp}',
    );
    notifyListeners();
    checkAndAwardBadges(); // Vérifier les badges après chaque action qui pourrait en débloquer
  }

  void checkAndAwardBadges() {
    debugPrint(
      'GAMIFICATION LOG: checkAndAwardBadges - Début de la vérification des badges.',
    );
    for (var badge in nuuance_models.allBadges) {
      debugPrint(
        'GAMIFICATION LOG: checkAndAwardBadges - Vérification du badge: [${badge.name}] (ID: ${badge.id}).',
      );
      if (!_gamificationState.unlockedBadgeIds.contains(badge.id)) {
        debugPrint(
          'GAMIFICATION LOG: checkAndAwardBadges - Badge [${badge.name}] non encore débloqué. Vérification des critères...',
        );

        // Pour l'instant, une logique simple, à complexifier selon les critères réels
        // Exemple: débloquer 'nuuance_initiee' si l'XP est suffisant (placeholder)
        if (badge.id == 'nuuance_initiee' &&
            _gamificationState.currentXp >= 100) {
          _gamificationState.unlockedBadgeIds.add(badge.id);
          debugPrint(
            'GAMIFICATION LOG: checkAndAwardBadges - CRITÈRE REMPLI: Badge [${badge.name}] débloqué (XP >= 100).',
          );
          // TODO: Afficher une notification ou animation pour le badge débloqué
          notifyListeners();
          debugPrint(
            'GAMIFICATION LOG: checkAndAwardBadges - NOTIFICATION ENVOYÉE. unlockedBadgeIds après notification: ${_gamificationState.unlockedBadgeIds}',
          );
        } else if (badge.id == 'detective_produit' &&
            _gamificationState.completedQuests.any(
              (q) => q.id == 'premier_diagnostic_produit',
            )) {
          _gamificationState.unlockedBadgeIds.add(badge.id);
          debugPrint(
            'GAMIFICATION LOG: checkAndAwardBadges - CRITÈRE REMPLI: Badge [${badge.name}] débloqué (Quête \'premier_diagnostic_produit\' complétée).',
          );
          notifyListeners();
          debugPrint(
            'GAMIFICATION LOG: checkAndAwardBadges - NOTIFICATION ENVOYÉE. unlockedBadgeIds après notification: ${_gamificationState.unlockedBadgeIds}',
          );
        } else {
          debugPrint(
            'GAMIFICATION LOG: checkAndAwardBadges - CRITÈRES NON REMPLIS pour le badge [${badge.name}].',
          );
        }
        // Ajouter d'autres conditions pour les badges ici
      } else {
        debugPrint(
          'GAMIFICATION LOG: checkAndAwardBadges - Badge [${badge.name}] déjà débloqué. Ignoré.',
        );
      }
    }
    debugPrint(
      'GAMIFICATION LOG: checkAndAwardBadges - Fin de la vérification des badges. Nombre de badges débloqués: ${_gamificationState.unlockedBadgeIds.length}',
    );
  }

  // Méthode pour activer une quête
  void activateQuest(String questId) {
    final quest = nuuance_models.allQuests.firstWhere(
      (q) => q.id == questId,
      orElse: () => throw Exception('Quest not found'),
    );
    if (!_gamificationState.activeQuests.contains(quest) &&
        !_gamificationState.completedQuests.contains(quest)) {
      _gamificationState.activeQuests.add(quest);
      debugPrint('GAMIFICATION: Quête activée: ${quest.name}');
      notifyListeners();
    }
  }

  void completeQuestStep(String questId, String stepId) {
    try {
      final questIndex = _gamificationState.activeQuests.indexWhere(
        (q) => q.id == questId,
      );
      if (questIndex != -1) {
        final quest = _gamificationState.activeQuests[questIndex];
        final stepIndex = quest.steps.indexWhere((s) => s.id == stepId);
        if (stepIndex != -1) {
          final currentStep = quest.steps[stepIndex];

          nuuance_models.Quest updatedQuest = quest;

          if (!currentStep.isCompleted) {
            final List<nuuance_models.QuestStep> newSteps = quest.steps.map((step) {
              if (step.id == stepId) {
                return step.copyWith(isCompleted: true);
              }
              return step;
            }).toList();

            updatedQuest = quest.copyWith(steps: newSteps);
            final List<nuuance_models.Quest> updatedActiveQuests = List.from(
              _gamificationState.activeQuests,
            );
            updatedActiveQuests[questIndex] = updatedQuest;
            _gamificationState = _gamificationState.copyWith(
              activeQuests: updatedActiveQuests,
            );

            _gamificationState.addXp(currentStep.xpReward);
            debugPrint(
              'GAMIFICATION LOG: completeQuestStep - Ajout de ${currentStep.xpReward} XP. XP actuel: ${_gamificationState.currentXp}',
            );
            final updatedStepInUpdatedQuest = updatedQuest.steps.firstWhere(
              (s) => s.id == currentStep.id,
            );
            debugPrint(
              'GAMIFICATION LOG: completeQuestStep - Updated step [${updatedStepInUpdatedQuest.id}] isCompleted AFTER update: ${updatedStepInUpdatedQuest.isCompleted}',
            );
          } else {
            debugPrint(
              'GAMIFICATION LOG: completeQuestStep - Step [${currentStep.id}] already completed. No action taken.',
            );
          }

          debugPrint(
            'GAMIFICATION LOG: completeQuestStep - Appel de checkQuestCompletion pour la quête [${updatedQuest.id}].',
          );
          checkQuestCompletion(updatedQuest);
          notifyListeners();
        }
      }
    } catch (e, stack) {
      debugPrint(
        'GAMIFICATION ERROR: Exception in completeQuestStep: $e\n$stack',
      );
      rethrow;
    }
  }

  // Méthode pour vérifier si une quête est complétée
  void checkQuestCompletion(nuuance_models.Quest quest) {
    try {
      final currentQuestInState = quest;
      debugPrint(
        'GAMIFICATION LOG: checkQuestCompletion - GamificationState hash: ${identityHashCode(_gamificationState)}',
      );
      debugPrint(
        'GAMIFICATION LOG: checkQuestCompletion - Received quest object hash: ${identityHashCode(quest)}',
      );
      debugPrint(
        'GAMIFICATION LOG: checkQuestCompletion - Quest object in state hash: ${identityHashCode(currentQuestInState)}',
      );
      debugPrint(
        'GAMIFICATION LOG: checkQuestCompletion - Vérification de la quête [${quest.name}] (ID: ${quest.id}). Nombre d\'étapes: ${quest.steps.length}. Étapes complétées: ${quest.steps.where((s) => s.isCompleted).length}',
      );
      for (var step in quest.steps) {
        debugPrint(
          'GAMIFICATION LOG: checkQuestCompletion - Étape [${step.id}] (hash: ${identityHashCode(step)}): isCompleted = ${step.isCompleted}',
        );
      }
      debugPrint(
        'GAMIFICATION LOG: checkQuestCompletion - Vérification de toutes les étapes complétées...',
      );
      if (quest.steps.every((step) => step.isCompleted)) {
        debugPrint(
          'GAMIFICATION LOG: checkQuestCompletion - La quête [${quest.name}] est complétée !',
        );
        debugPrint('GAMIFICATION LOG: Notification de quête complétée déclenchée pour: ${quest.name}');
        _gamificationState.addXp(quest.rewardXp);
        debugPrint(
          'GAMIFICATION LOG: checkQuestCompletion - Ajout de ${quest.rewardXp} XP pour la quête. XP actuel: ${_gamificationState.currentXp}',
        );
        _gamificationState.unlockedBadgeIds.add(quest.rewardBadgeId);
        debugPrint(
          'GAMIFICATION LOG: checkQuestCompletion - Badge [${quest.rewardBadgeId}] débloqué.',
        );
        debugPrint('GAMIFICATION LOG: checkQuestCompletion - Tentative de recherche du badge avec ID: ${quest.rewardBadgeId}');
        debugPrint('GAMIFICATION LOG: checkQuestCompletion - allBadges contient les IDs: ${nuuance_models.allBadges.map((b) => b.id).toList()}');
        try {
          final unlockedBadge = nuuance_models.allBadges.firstWhere((badge) => badge.id == quest.rewardBadgeId);
          debugPrint('GAMIFICATION LOG: Notification de badge débloqué déclenchée pour: ${unlockedBadge.name}');
          onBadgeUnlocked?.call();
        } catch (e) {
          debugPrint('GAMIFICATION ERROR: Impossible de trouver le badge avec l\'ID ${quest.rewardBadgeId}. Erreur: $e');
          onShowNotification?.call('Erreur: Badge non trouvé pour la quête ${quest.name}.');
        }
        final List<nuuance_models.Quest> updatedActiveQuests = List.from(
          _gamificationState.activeQuests,
        );
        updatedActiveQuests.removeWhere((q) => q.id == quest.id);
        final List<nuuance_models.Quest> updatedCompletedQuests = List.from(
          _gamificationState.completedQuests,
        );
        updatedCompletedQuests.add(quest);
        _gamificationState = _gamificationState.copyWith(
          activeQuests: updatedActiveQuests,
          completedQuests: updatedCompletedQuests,
        );
        debugPrint(
          'GAMIFICATION LOG: checkQuestCompletion - Quête [${quest.name}] déplacée vers les quêtes complétées.',
        );
        checkAndAwardBadges();
        notifyListeners(); // Notify listeners after state change in checkQuestCompletion
      } else {
        debugPrint(
          'GAMIFICATION LOG: checkQuestCompletion - La quête [${quest.name}] n\'est pas encore complétée. Étapes restantes.',
        );
      }
    } catch (e, stack) {
      debugPrint(
        'GAMIFICATION ERROR: Exception in checkQuestCompletion: $e\n$stack',
      );
      rethrow;
    }
  }

  @override
  void dispose() {
    _barcodeScanner.close();
    super.dispose();
  }

  // Persistence methods
  Future<void> _loadUserProfile() async {
    debugPrint('PROFILE: _loadUserProfile() started.');
    final prefs = await SharedPreferences.getInstance();
    final userProfileJson = prefs.getString('userProfile');
    if (userProfileJson != null) {
      _userProfile = UserProfile.fromJson(jsonDecode(userProfileJson));
      // Load the _completed state from the loaded UserProfile
      _completed.addAll(_userProfile.routineCompletion);
      debugPrint('PROFILE: User profile loaded. Routine completion: $_completed');
    } else {
      debugPrint('PROFILE: No user profile found in SharedPreferences. Initializing with default.');
      _userProfile = const UserProfile(
        id: '1',
        name: 'Nouvel Utilisateur',
        email: 'user@example.com',
        photoUrl: null,
        skinType: SkinType.normal,
        skinConcerns: [],
        allergies: [],
        routineCompletion: {},
      );
      _completed.clear(); // Ensure _completed is empty for a new user
    }

    // Temporarily force gamification state reset for debugging
    debugPrint('GAMIFICATION: Forcing gamification state reset for debugging.');
    _gamificationState = nuuance_models.GamificationState(
      currentXp: 0,
      currentLevel: 1,
      activeQuests: [],
      completedQuests: [],
      unlockedBadgeIds: [],
    );
    debugPrint('GAMIFICATION: State after forced reset - Unlocked Badges: ${_gamificationState.unlockedBadgeIds.length}, Active Quests: ${_gamificationState.activeQuests.length}, Completed Quests: ${_gamificationState.completedQuests.length}');

    // Original logic (commented out for debugging):
    // final gamificationStateString = prefs.getString('gamificationState');
    // if (gamificationStateString != null) {
    //   _gamificationState = nuuance_models.GamificationState.fromJson(jsonDecode(gamificationStateString));
    //   debugPrint('GAMIFICATION: Gamification state loaded: ${_gamificationState.toJson()}');
    //   debugPrint('GAMIFICATION: Unlocked Badges on load: ${_gamificationState.unlockedBadgeIds}');
    //   debugPrint('GAMIFICATION: Active Quests on load: ${_gamificationState.activeQuests.map((q) => q.id).toList()}');
    //   debugPrint('GAMIFICATION: Completed Quests on load: ${_gamificationState.completedQuests.map((q) => q.id).toList()}');
    // } else {
    //   debugPrint('GAMIFICATION: No gamification state found in SharedPreferences. Initializing with default.');
    //   _gamificationState = nuuance_models.GamificationState(
    //     currentXp: 0,
    //     currentLevel: 1,
    //     activeQuests: [],
    //     completedQuests: [],
    //     unlockedBadgeIds: [],
    //   );
    // }

    // Logic to activate "Premier Scan" quest if not already active or completed
    final premierScanQuest = nuuance_models.allQuests.firstWhere(
      (quest) => quest.id == 'premier_scan',
      orElse: () => throw Exception('Quest "premier_scan" not found'),
    );

    if (!_gamificationState.activeQuests.any((q) => q.id == premierScanQuest.id) &&
        !_gamificationState.completedQuests.any((q) => q.id == premierScanQuest.id)) {
      final questToActivate = premierScanQuest.copyWith(
        steps: premierScanQuest.steps.map((step) => step.copyWith(isCompleted: false)).toList(),
      );
      _gamificationState = _gamificationState.copyWith(
        activeQuests: List.from(_gamificationState.activeQuests)..add(questToActivate),
      );
      debugPrint('GAMIFICATION LOG: Quête "Premier Scan" activée.');
    }

    notifyListeners();
    debugPrint('PROFILE: _loadUserProfile() completed.');
  }

  Future<void> _saveUserProfile() async {
    debugPrint('PROFILE: _saveUserProfile() started.');
    final prefs = await SharedPreferences.getInstance();

    // Update _userProfile with the current _completed state before saving
    _userProfile = _userProfile.copyWith(routineCompletion: _completed);

    await prefs.setString('userProfile', jsonEncode(_userProfile.toJson()));
    await prefs.setString('gamificationState', jsonEncode(_gamificationState.toJson()));
    debugPrint('GAMIFICATION: Gamification state saved: ${_gamificationState.toJson()}');
    debugPrint('GAMIFICATION: Unlocked Badges on save: ${_gamificationState.unlockedBadgeIds}');
    debugPrint('GAMIFICATION: Active Quests on save: ${_gamificationState.activeQuests.map((q) => q.id).toList()}');
    debugPrint('GAMIFICATION: Completed Quests on save: ${_gamificationState.completedQuests.map((q) => q.id).toList()}');
    debugPrint('PROFILE: _saveUserProfile() completed.');
  }

  // Getters pour l'état de gamification
  int get xp => _gamificationState.currentXp;
  int get level => _gamificationState.currentLevel;
  List<nuuance_models.Badge> get unlockedBadges => nuuance_models.allBadges
      .where((badge) => _gamificationState.unlockedBadgeIds.contains(badge.id))
      .toList();
  List<nuuance_models.Quest> get availableChallenges =>
      _gamificationState.activeQuests;
}
