import 'package:flutter/material.dart';
import 'package:nuuance/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/core/models/gamification_models.dart' as gm;
import 'package:nuuance/presentation/widgets/gamification/badge_unlocked_overlay.dart';

import 'package:nuuance/presentation/screens/main/challenges_tab_screen.dart';
import 'package:nuuance/presentation/screens/main/profile_tab_screen.dart';
import 'package:nuuance/presentation/screens/main/routine_tab_screen.dart';
import 'package:nuuance/presentation/screens/main/scan_tab_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  OverlayEntry? _badgeOverlayEntry;

  static const List<Widget> _widgetOptions = <Widget>[
    RoutineTabScreen(),
    ScanTabScreen(),
    ChallengesTabScreen(),
    ProfileTabScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    // Enregistrement du callback pour l'animation des badges débloqués
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppModel>(context, listen: false).setOnBadgeUnlockedCallback(() {
        _showBadgeUnlockedOverlay();
      });
    });
  }
  
  void _showBadgeUnlockedOverlay() {
    final appModel = Provider.of<AppModel>(context, listen: false);
    final unlockedBadge = appModel.gamificationState.unlockedBadgeIds.isNotEmpty
        ? gm.allBadges.firstWhere((b) => b.id == appModel.gamificationState.unlockedBadgeIds.last)
        : gm.allBadges.first; // Fallback

    // Retirer l'overlay précédent s'il existe
    _badgeOverlayEntry?.remove();
    _badgeOverlayEntry = null;
    
    // Créer un nouvel overlay avec l'animation de badge
    _badgeOverlayEntry = OverlayEntry(
      builder: (context) => BadgeUnlockedOverlay(
        badge: unlockedBadge,
        onDismissed: () {
          if (_badgeOverlayEntry != null) {
            _badgeOverlayEntry!.remove();
            _badgeOverlayEntry = null;
          }
        },
      ),
    );
    
    // Vérifier que le contexte est valide avant d'insérer l'overlay
    if (mounted) {
      Overlay.of(context).insert(_badgeOverlayEntry!);
    }
  }
  
  @override
  void dispose() {
    // S'assurer de nettoyer l'overlay lorsque le widget est détruit
    if (_badgeOverlayEntry != null) {
      _badgeOverlayEntry!.remove();
      _badgeOverlayEntry = null;
    }
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Routine',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Challenges',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.indigo, 
        unselectedItemColor: AppColors.textSecondary, 
        backgroundColor: AppColors.cardBackground, 
        type: BottomNavigationBarType.fixed, 
        elevation: AppDimensions.elevationM, 
        selectedLabelStyle: AppTypography.labelMedium(color: AppColors.indigo), 
        unselectedLabelStyle: AppTypography.labelMedium(color: AppColors.textSecondary), 
        onTap: _onItemTapped,
      ),
    );
  }
}
