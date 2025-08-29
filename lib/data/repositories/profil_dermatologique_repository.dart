import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/profil_dermatologique.dart';

/// Repository pour la persistance du profil dermatologique
class ProfilDermatologiqueRepository {
  static const String _keyProfilDermatologique = 'profil_dermatologique';

  /// Sauvegarde le profil dermatologique dans le stockage local
  Future<bool> sauvegarderProfil(ProfilDermatologique profil) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profilJson = jsonEncode(profil.toJson());
      return await prefs.setString(_keyProfilDermatologique, profilJson);
    } catch (e) {
      print('Erreur lors de la sauvegarde du profil dermatologique: $e');
      return false;
    }
  }

  /// Récupère le profil dermatologique depuis le stockage local
  Future<ProfilDermatologique?> obtenirProfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profilJson = prefs.getString(_keyProfilDermatologique);
      
      if (profilJson == null || profilJson.isEmpty) {
        return null;
      }
      
      final Map<String, dynamic> profilMap = jsonDecode(profilJson);
      return ProfilDermatologique.fromJson(profilMap);
    } catch (e) {
      print('Erreur lors de la récupération du profil dermatologique: $e');
      return null;
    }
  }

  /// Supprime le profil dermatologique du stockage local
  Future<bool> supprimerProfil() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_keyProfilDermatologique);
    } catch (e) {
      print('Erreur lors de la suppression du profil dermatologique: $e');
      return false;
    }
  }
}
