import 'package:equatable/equatable.dart';

/// Représente le résultat d'un scan de code-barres
class ScanResult extends Equatable {
  /// Chemin d'accès à l'image scannée
  final String imagePath;
  
  /// Code EAN du produit scanné
  final String eanCode;
  
  /// Date et heure du scan
  final DateTime scanDate;
  
  /// Constructeur
  const ScanResult({
    required this.imagePath,
    required this.eanCode,
    required this.scanDate,
  });
  
  @override
  List<Object?> get props => [imagePath, eanCode, scanDate];
  
  /// Crée une copie de ce ScanResult avec les champs mis à jour
  ScanResult copyWith({
    String? imagePath,
    String? eanCode,
    DateTime? scanDate,
  }) {
    return ScanResult(
      imagePath: imagePath ?? this.imagePath,
      eanCode: eanCode ?? this.eanCode,
      scanDate: scanDate ?? this.scanDate,
    );
  }
}
