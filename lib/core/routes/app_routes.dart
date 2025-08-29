import 'package:flutter/material.dart';
import 'package:nuuance/domain/entities/profil_dermatologique.dart';
import 'package:nuuance/presentation/screens/profile/profil_dermatologique_screen.dart';
import 'package:nuuance/presentation/screens/qcm/qcm_dermatologique_screen.dart';

/// Classe de gestion des routes nommées de l'application
class AppRoutes {
  static const String qcmDermatologique = '/qcm-dermatologique';
  static const String profilDermatologique = '/profil-dermatologique';

  /// Génère les routes pour l'application
  /// Profil dermatologique par défaut pour la navigation via routes
  static final ProfilDermatologique _profilParDefaut = ProfilDermatologique(
    prenom: 'Utilisateur',
    nom: 'Par Défaut',
    age: 30,
    genre: 'Non spécifié',
    phototype: Phototype.iii,
    typePeau: TypePeau.normale,
    sensibilite: NiveauSensibilite.modere,
    problemesCutanes: const [],
    sensibilites: const [],
    allergies: const [],
    antecedentsMedicaux: const [],
    aConsulte: false,
    suitTraitement: false,
    medicamentsActuels: const [],
    routineActuelle: const [],
    utiliseProtectionSolaire: false,
    facteursMode: const [],
    niveauStress: 3,
    qualiteSommeil: 3,
    hydratation: 3,
    objectifsPrincipaux: const [],
    urgence: NiveauUrgence.faible,
    budgetMensuel: '50€',
    scoreRisque: 0.0,
    facteursRisque: const [],
    recommandations: const [],
    routineSuggeree: const [],
  );

  static Map<String, Widget Function(BuildContext)> getRoutes() {
    return {
      qcmDermatologique: (context) => const QcmDermatologiqueScreen(),
      profilDermatologique: (context) => ProfilDermatologiqueScreen(profil: _profilParDefaut),
    };
  }

  /// Gestionnaire de routes inconnus
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        body: Center(
          child: Text('Route non trouvée : ${settings.name}'),
        ),
      ),
    );
  }
}
