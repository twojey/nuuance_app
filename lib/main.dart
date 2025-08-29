import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:nuuance/core/theme/theme.dart';

import 'package:nuuance/presentation/screens/loading/loading_screen.dart';
import 'package:nuuance/presentation/screens/welcome/welcome_screen.dart';
import 'package:nuuance/presentation/screens/qcm/qcm_question_screen.dart';
import 'package:nuuance/presentation/screens/main/main_screen.dart';



import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/presentation/widgets/gamification/badge_unlocked_overlay.dart';
import 'package:nuuance/core/models/gamification_models.dart' as gm;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const NuuanceAppWrapper());
}

class NuuanceAppWrapper extends StatefulWidget {
  const NuuanceAppWrapper({super.key});

  @override
  State<NuuanceAppWrapper> createState() => _NuuanceAppWrapperState();
}

class _NuuanceAppWrapperState extends State<NuuanceAppWrapper> {
  late final AppModel _appModel;
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();


  @override
  void initState() {
    super.initState();
    _appModel = AppModel();
    _appModel.onShowNotification = (message) {
      _scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
    };
    _appModel.init(); // Appel de l'initialisation ici
  }

  @override
  void dispose() {
    _appModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _appModel,
      child: NuuanceApp(scaffoldMessengerKey: _scaffoldMessengerKey),
    );
  }
}

class NuuanceApp extends StatelessWidget {
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey;

  const NuuanceApp({super.key, required this.scaffoldMessengerKey});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppModel>(
      builder: (context, appModel, _) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          color: appModel.showMorning
              ? AppColors.mainBackground
              : AppColors.grayMedium,
          child: MaterialApp(
            title: 'Nuuance',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            scaffoldMessengerKey: scaffoldMessengerKey,

            home: const NuuanceAppContainer(),
          ),
        );
      },
    );
  }
}

class NuuanceAppContainer extends StatefulWidget {
  const NuuanceAppContainer({super.key});


  @override
  State<NuuanceAppContainer> createState() => _NuuanceAppContainerState();
}

class _NuuanceAppContainerState extends State<NuuanceAppContainer> {
  OverlayEntry? _badgeOverlayEntry;

  @override
  void initState() {
    super.initState();
    // Listen to AppModel for badge unlocks
    Provider.of<AppModel>(context, listen: false).setOnBadgeUnlockedCallback(() {
      _showBadgeUnlockedOverlay();
    });

  }



  void _showBadgeUnlockedOverlay() {
    final appModel = Provider.of<AppModel>(context, listen: false);
    final unlockedBadge = appModel.gamificationState.unlockedBadgeIds.isNotEmpty
        ? gm.allBadges.firstWhere((b) => b.id == appModel.gamificationState.unlockedBadgeIds.last)
        : gm.allBadges.first; // Fallback

    _badgeOverlayEntry = OverlayEntry(
      builder: (context) => BadgeUnlockedOverlay(
        badge: unlockedBadge,
        onDismissed: () {
          _badgeOverlayEntry?.remove();
          _badgeOverlayEntry = null;
        },
      ),
    );
    Overlay.of(context).insert(_badgeOverlayEntry!);
  }

  @override
  void dispose() {
    _badgeOverlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppModel>(
      builder: (context, appModel, _) {
        if (appModel.isLoading) {
          return LoadingScreen(onLoadingComplete: () {});
        } else if (!appModel.isUserOnboarded) {
          return WelcomeScreen(onStart: () {
            appModel.userOnboarded();
          });
        } else if (!appModel.hasCompletedQCM) {
          return QcmQuestionScreen(
            question: appModel.currentQuestion!,
            onAnswerSelected: (int questionId, String answerId) => appModel.answerQuestion(questionId, answerId),
            onNextQuestion: () => appModel.nextQuestion(),
            onPreviousQuestion: () => appModel.previousQuestion(),
            isResponseValid: appModel.isResponseValid,
            totalQuestions: appModel.qcmQuestions.length,
            currentQuestionIndex: appModel.currentQuestionIndex,
          );
        } else {
          return const MainScreen(); // Default screen after onboarding and QCM
        }
      },
    );
  }
}
