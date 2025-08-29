import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import 'package:nuuance/core/theme/app_typography.dart';
import 'package:nuuance/core/theme/app_colors.dart';
import 'package:nuuance/core/theme/app_dimensions.dart';
import 'package:nuuance/domain/entities/user_profile.dart';
import 'package:nuuance/domain/entities/question.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/presentation/widgets/common/widgets.dart';
import 'package:nuuance/data/qcm_dermatologique_data.dart' as qcm_dermatologique_data;

/// Écran de profil utilisateur Nuuance
///
/// Affiche les informations personnelles de l'utilisateur,
/// ses préférences et caractéristiques de peau
class ProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const ProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
  
  /// Convertit un identifiant technique en texte lisible à partir des données du questionnaire
  String _getReadableTextForId(String? id, int questionId) {
    if (id == null || id.isEmpty) {
      debugPrint('PROFIL: Valeur nulle ou vide pour la question $questionId');
      return 'Non renseigné';
    }
    
    try {
      // Vérifier si la question existe dans le questionnaire
      final questionsList = qcm_dermatologique_data.questionnaireDeramtologique;
      final questionExists = questionsList.any((q) => q.id == questionId);
      
      if (!questionExists) {
        debugPrint('PROFIL: Question $questionId non trouvée dans le questionnaire');
        return id; // Retourner l'ID tel quel si la question n'existe pas
      }
      
      final question = questionsList.firstWhere((q) => q.id == questionId);
      
      // Pour les choix simples (non multiples)
      final option = question.options.firstWhere(
        (o) => o.id.toLowerCase() == id.toLowerCase(), 
        orElse: () => QuestionOption(id: id, text: 'Option $id')
      );
      
      debugPrint('PROFIL: Conversion réussie de $id à "${option.text}" pour question $questionId');
      return option.text;
    } catch (e) {
      // Utilisation d'un logger serait préférable en production
      debugPrint('PROFIL ERREUR: Récupération du texte pour ID: $id, question: $questionId - ${e.toString()}');
      return id; // Retourner l'ID tel quel en cas d'erreur
    }
  }
  
  /// Convertit une liste d'identifiants techniques en liste de textes lisibles
  List<String> _getReadableTextsForIds(List<String>? ids, int questionId) {
    if (ids == null || ids.isEmpty) {
      debugPrint('PROFIL: Liste nulle ou vide pour la question multi-choix $questionId');
      return [];
    }
    
    // Vérifier le contenu de la liste avant conversion
    debugPrint('PROFIL: Conversion d\'une liste pour question $questionId: ${ids.join(", ")}');
    
    // Conversion de chaque élément de la liste avec gestion des erreurs
    final result = ids.map((id) => _getReadableTextForId(id, questionId)).where((text) => text != 'Non renseigné').toList();
    
    // Si la liste est vide après filtrage des valeurs non renseignées, retourner une liste vide
    if (result.isEmpty) {
      debugPrint('PROFIL: Aucune valeur valide trouvée après conversion pour question $questionId');
    } else {
      debugPrint('PROFIL: Conversion réussie en ${result.length} éléments pour question $questionId');
    }
    
    return result;
  }
  

  
  /// Construit une ligne d'information de profil avec label, valeur et bouton d'édition
  Widget _buildProfileInfoRow(String label, String value, {required VoidCallback onEdit}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.labelMedium(color: AppColors.textTertiary)),
                const SizedBox(height: 4),
                Text(value, style: AppTypography.bodyMedium()),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
            onPressed: onEdit,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
  
  /// Construit une liste de tags à partir d'une liste de valeurs
  Widget _buildTagsList(List<String> values, {required int questionId}) {
    debugPrint('PROFIL: Construction liste de tags pour question $questionId avec ${values.length} valeurs');
    
    return Wrap(
      spacing: AppDimensions.paddingS,
      runSpacing: AppDimensions.paddingS,
      children: [
        // Si la liste est vide, afficher un message explicite
        if (values.isEmpty)
          Chip(
            label: Text('Non renseigné', style: AppTypography.labelMedium(color: AppColors.textTertiary)),
            backgroundColor: AppColors.graySoft,
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXS),
          )
        else
          // Sinon afficher les valeurs sous forme de chips
          ...values.map((value) => Chip(
            label: Text(value, style: AppTypography.labelMedium()),
            backgroundColor: AppColors.indigoLight,
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXS),
          )),
        // Toujours afficher le bouton d'édition
        ActionChip(
          label: const Icon(Icons.edit_outlined, size: 16),
          backgroundColor: AppColors.graySoft,
          onPressed: () {
            // Récupérer la question pour obtenir le type - utilisée directement dans les cas spécifiques ci-dessous
            
            // Récupérer les valeurs actuelles en fonction de la question
            List<String> currentValues = [];
            String title = '';
            Function(dynamic) onSave = (_) {};
            
            switch (questionId) {
              case 6: // Préoccupations cutanées
                currentValues = widget.profile.skinConcerns;
                title = 'Modifier mes préoccupations';
                onSave = (newValue) {
                  final appModel = Provider.of<AppModel>(context, listen: false);
                  final updatedProfile = appModel.userProfile.copyWith(skinConcerns: newValue);
                  appModel.updateUserProfile(updatedProfile);
                };
                break;
              case 7: // Sensibilités spécifiques
                currentValues = widget.profile.specificSensitivities;
                title = 'Modifier mes sensibilités';
                onSave = (newValue) {
                  final appModel = Provider.of<AppModel>(context, listen: false);
                  final updatedProfile = appModel.userProfile.copyWith(specificSensitivities: newValue);
                  appModel.updateUserProfile(updatedProfile);
                };
                break;
              case 9: // Allergies
                currentValues = widget.profile.allergies;
                title = 'Modifier mes allergies';
                onSave = (newValue) {
                  final appModel = Provider.of<AppModel>(context, listen: false);
                  final updatedProfile = appModel.userProfile.copyWith(allergies: newValue);
                  appModel.updateUserProfile(updatedProfile);
                };
                break;
              case 14: // Produits actuels
                currentValues = widget.profile.currentProducts;
                title = 'Modifier mes produits actuels';
                onSave = (newValue) {
                  final appModel = Provider.of<AppModel>(context, listen: false);
                  final updatedProfile = appModel.userProfile.copyWith(currentProducts: newValue);
                  appModel.updateUserProfile(updatedProfile);
                };
                break;
              case 20: // Objectifs principaux
                currentValues = widget.profile.mainSkinGoals;
                title = 'Modifier mes objectifs';
                onSave = (newValue) {
                  final appModel = Provider.of<AppModel>(context, listen: false);
                  final updatedProfile = appModel.userProfile.copyWith(mainSkinGoals: newValue);
                  appModel.updateUserProfile(updatedProfile);
                };
                break;
            }
            
            // Afficher la boîte de dialogue appropriée
            _showMultipleChoiceDialog(
              context: context,
              title: title,
              questionId: questionId,
              currentValues: currentValues,
              onSave: onSave,
            );
          },
        ),
      ],
    );
  }
  
  /// Affiche un message lorsqu'une section est vide
  Widget _buildEmptySectionMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.graySoft,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.grayMedium, size: 18),
          const SizedBox(width: AppDimensions.paddingS),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodyMedium(color: AppColors.textSecondary),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
  
  /// Construit un titre de section
  Widget _buildSectionTitle(String title, {bool isSub = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingXS),
      child: Text(
        title,
        style: isSub 
            ? AppTypography.h3().copyWith(fontSize: 16.0)
            : AppTypography.h3(),
      ),
    );
  }
  
  /// Construit une carte expansible
  Widget _buildExpansionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingL),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM)),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: AppColors.graySoft,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.indigo),
        ),
        title: Text(title, style: AppTypography.h3()),
        childrenPadding: const EdgeInsets.all(AppDimensions.paddingM),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
  
  /// Construit une carte pour afficher le type de peau
  Widget _buildSkinTypeCard() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppDimensions.paddingS),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM)),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.indigoLight,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          child: const Icon(Icons.face_outlined, color: AppColors.indigo, size: 24),
        ),
        title: Text('Type de peau', style: AppTypography.labelMedium(color: AppColors.textTertiary)),
        subtitle: Text(
          widget.profile.skinTypeLabel,
          style: AppTypography.bodyLarge().copyWith(fontWeight: FontWeight.w500),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
          onPressed: () {
            final question = qcm_dermatologique_data.questionnaireDeramtologique.firstWhere((q) => q.id == 4);
            _showSingleChoiceDialog(
              context: context,
              title: 'Modifier le type de peau',
              options: question.options,
              currentValue: widget.profile.skinType.toString().split('.').last,
              onSave: (newValue) {
                final appModel = Provider.of<AppModel>(context, listen: false);
                final skinType = SkinType.values.firstWhere(
                  (type) => type.toString().split('.').last == newValue,
                  orElse: () => SkinType.normal,
                );
                final updatedProfile = appModel.userProfile.copyWith(skinType: skinType);
                appModel.updateUserProfile(updatedProfile);
              },
            );
          },
        ),
      ),
    );
  }
  
  /// Affiche une boîte de dialogue pour modifier une valeur avec un menu déroulant (choix unique)
  Future<void> _showSingleChoiceDialog({
    required BuildContext context,
    required String title,
    required List<QuestionOption> options,
    required String? currentValue,
    required Function(String) onSave,
  }) async {
    String? selectedValue = currentValue;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppDimensions.radiusL),
                  topRight: Radius.circular(AppDimensions.radiusL),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingM,
                AppDimensions.paddingL,
                AppDimensions.paddingM,
                AppDimensions.paddingL,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: AppDimensions.paddingS),
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.graySoft,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppDimensions.paddingM),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(title, style: AppTypography.h3()),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM),
                      itemCount: options.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final option = options[index];
                        final isSelected = selectedValue == option.id;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingM,
                          ),
                          title: Text(
                            option.text,
                            style: isSelected
                                ? AppTypography.bodyLarge(color: AppColors.primary)
                                : AppTypography.bodyLarge(),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: AppColors.primary)
                              : const Icon(Icons.circle_outlined, color: AppColors.grayMedium),
                          onTap: () {
                            setState(() {
                              selectedValue = option.id;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  Container(
                    padding: const EdgeInsets.only(top: AppDimensions.paddingS),
                    decoration: BoxDecoration(
                      border: const Border(top: BorderSide(color: AppColors.grayMedium)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: NuuanceButton.secondary(
                            label: 'Annuler',
                            onPressed: () => Navigator.pop(context),
                            isFullWidth: false,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.paddingM),
                        Expanded(
                          child: NuuanceButton.primary(
                            label: 'Enregistrer',
                            onPressed: selectedValue != null
                                ? () {
                                    Navigator.pop(context);
                                    onSave(selectedValue!);
                                  }
                                : null,
                            isFullWidth: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  
  /// Affiche une boîte de dialogue pour modifier des valeurs avec choix multiples
  Future<void> _showMultipleChoiceDialog({
    required BuildContext context,
    required String title,
    required int questionId,
    required List<String> currentValues,
    required Function(List<String>) onSave,
  }) async {
    List<String> selectedValues = List.from(currentValues);
    final question = qcm_dermatologique_data.questionnaireDeramtologique.firstWhere((q) => q.id == questionId);
    final options = question.options;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppDimensions.radiusL),
                  topRight: Radius.circular(AppDimensions.radiusL),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingM,
                AppDimensions.paddingL,
                AppDimensions.paddingM,
                AppDimensions.paddingL,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: AppDimensions.paddingS),
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.graySoft,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.paddingM),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppDimensions.paddingM),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(title, style: AppTypography.h3()),
                            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingM),
                      itemCount: options.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final option = options[index];
                        final isSelected = selectedValues.contains(option.id);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
                          title: Text(option.text, style: isSelected ? AppTypography.bodyLarge(color: AppColors.primary) : AppTypography.bodyLarge()),
                          trailing: isSelected ? const Icon(Icons.check_box, color: AppColors.primary) : const Icon(Icons.check_box_outline_blank, color: AppColors.grayMedium),
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                selectedValues.remove(option.id);
                              } else {
                                selectedValues.add(option.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  Container(
                    padding: const EdgeInsets.only(top: AppDimensions.paddingS),
                    decoration: BoxDecoration(
                      border: const Border(top: BorderSide(color: AppColors.grayMedium)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: NuuanceButton.secondary(
                            label: 'Annuler',
                            onPressed: () => Navigator.pop(context),
                            isFullWidth: false,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.paddingM),
                        Expanded(
                          child: NuuanceButton.primary(
                            label: 'Enregistrer',
                            onPressed: () {
                              Navigator.pop(context);
                              onSave(selectedValues);
                            },
                            isFullWidth: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = qcm_dermatologique_data.questionnaireDeramtologique;
    return Container(
      color: AppColors.mainBackground,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête personnalisé avec avatar et nom
                Padding(
                  padding: const EdgeInsets.only(bottom: AppDimensions.paddingL),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Mon Profil', style: AppTypography.h2()),
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.indigoLight,
                        child: Icon(Icons.person, size: 28, color: AppColors.indigo),
                      ),
                    ],
                  ),
                ),
                
                // Section 1: Identité et Peau
                _buildExpansionCard(
                  icon: Icons.person_outline,
                  title: 'Identité et Peau',
                  children: [
                    _buildProfileInfoRow(
                      'Tranche d\'âge',
                      _getReadableTextForId(widget.profile.ageRange, 1),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 1);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier la tranche d\'âge',
                          options: question.options,
                          currentValue: widget.profile.ageRange,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(ageRange: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Genre',
                      _getReadableTextForId(widget.profile.gender ?? '', 2),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 2);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier le genre',
                          options: question.options,
                          currentValue: widget.profile.gender,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(gender: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Type de peau (selon vous)',
                      _getReadableTextForId(widget.profile.skinType.name, 3),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 3);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier votre type de peau',
                          options: question.options,
                          currentValue: widget.profile.skinType.name,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final skinType = SkinType.values.firstWhere(
                              (type) => type.name == newValue,
                              orElse: () => SkinType.normal,
                            );
                            final updatedProfile = appModel.userProfile.copyWith(skinType: skinType);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                  ],
                ),
                // Section 2: Besoins et Sensibilités
                _buildExpansionCard(
                  icon: Icons.flare_outlined,
                  title: 'Besoins et Sensibilités',
                  children: [
                    _buildSectionTitle('Mes préoccupations', isSub: true),
                    const SizedBox(height: AppDimensions.paddingS),
                            widget.profile.skinConcerns.isNotEmpty
                                ? _buildTagsList(_getReadableTextsForIds(widget.profile.skinConcerns, 6), questionId: 6)
                                : _buildEmptySectionMessage('Aucune préoccupation renseignée'),
                    const SizedBox(height: AppDimensions.paddingM),
                    _buildSectionTitle('Sensibilités spécifiques', isSub: true),
                    const SizedBox(height: AppDimensions.paddingS),
                            widget.profile.specificSensitivities.isNotEmpty
                                ? _buildTagsList(_getReadableTextsForIds(widget.profile.specificSensitivities, 7), questionId: 7)
                                : _buildEmptySectionMessage('Aucune sensibilité spécifique renseignée'),
                    const SizedBox(height: AppDimensions.paddingM),
                    _buildSectionTitle('Mes allergies', isSub: true),
                    const SizedBox(height: AppDimensions.paddingS),
                            widget.profile.allergies.isNotEmpty
                                ? _buildTagsList(_getReadableTextsForIds(widget.profile.allergies, 9), questionId: 9)
                                : _buildEmptySectionMessage('Aucune allergie renseignée'),
                  ],
                ),
                // Section 3: Contexte et Habitudes
                _buildExpansionCard(
                  icon: Icons.history_edu_outlined,
                  title: 'Contexte et Habitudes',
                  children: [
                    _buildSectionTitle('Historique et Routine', isSub: true),
                    _buildProfileInfoRow(
                      'Antécédents', 
                      widget.profile.dermatologicalHistory.isEmpty 
                          ? 'Aucun antécédent renseigné' 
                          : widget.profile.dermatologicalHistory
                              .map((id) => _getReadableTextForId(id, 10))
                              .join(', '),
                      onEdit: () {
                        _showMultipleChoiceDialog(
                          context: context,
                          title: 'Modifier les antécédents',
                          questionId: 10,
                          currentValues: widget.profile.dermatologicalHistory,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(dermatologicalHistory: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Dermatologue consulté', 
                      _getReadableTextForId(widget.profile.consultedDermatologist ?? '', 11),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 11);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier la consultation dermatologique',
                          options: question.options,
                          currentValue: widget.profile.consultedDermatologist,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(consultedDermatologist: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Traitement médical', 
                      _getReadableTextForId(widget.profile.currentMedicalTreatment ?? '', 12),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 12);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier le traitement médical',
                          options: question.options,
                          currentValue: widget.profile.currentMedicalTreatment,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(currentMedicalTreatment: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Protection solaire', 
                      _getReadableTextForId(widget.profile.dailySunscreenUse ?? '', 15),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 15);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier l\'utilisation de protection solaire',
                          options: question.options,
                          currentValue: widget.profile.dailySunscreenUse,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(dailySunscreenUse: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingM),
                    _buildSectionTitle('Produits actuels', isSub: true),
                    const SizedBox(height: AppDimensions.paddingS),
                            widget.profile.currentProducts.isNotEmpty
                                ? _buildTagsList(_getReadableTextsForIds(widget.profile.currentProducts, 14), questionId: 14)
                                : _buildEmptySectionMessage('Aucun produit renseigné'),
                    const SizedBox(height: AppDimensions.paddingM),
                    _buildSectionTitle('Mode de vie', isSub: true),
                    _buildProfileInfoRow(
                      'Régime alimentaire', 
                      _getReadableTextForId(widget.profile.diet ?? '', 16),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 16);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier le régime alimentaire',
                          options: question.options,
                          currentValue: widget.profile.diet,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(diet: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Consommation d\'eau', 
                      _getReadableTextForId(widget.profile.waterIntake ?? '', 17),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 17);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier la consommation d\'eau',
                          options: question.options,
                          currentValue: widget.profile.waterIntake,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(waterIntake: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    _buildProfileInfoRow(
                      'Niveau de stress', 
                      _getReadableTextForId(widget.profile.stressLevel ?? '', 19),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 19);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier le niveau de stress',
                          options: question.options,
                          currentValue: widget.profile.stressLevel,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(stressLevel: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingM),
                    _buildSectionTitle('Objectifs et Urgence', isSub: true),
                    _buildProfileInfoRow(
                      'Niveau d\'urgence', 
                      _getReadableTextForId(widget.profile.urgencyLevel ?? '', 21),
                      onEdit: () {
                        final question = questions.firstWhere((q) => q.id == 21);
                        _showSingleChoiceDialog(
                          context: context,
                          title: 'Modifier le niveau d\'urgence',
                          options: question.options,
                          currentValue: widget.profile.urgencyLevel,
                          onSave: (newValue) {
                            final appModel = Provider.of<AppModel>(context, listen: false);
                            final updatedProfile = appModel.userProfile.copyWith(urgencyLevel: newValue);
                            appModel.updateUserProfile(updatedProfile);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppDimensions.paddingS),
                            widget.profile.mainSkinGoals.isNotEmpty
                                ? _buildTagsList(_getReadableTextsForIds(widget.profile.mainSkinGoals, 20), questionId: 20)
                                : _buildEmptySectionMessage('Aucun objectif renseigné'),
                  ],
                ),

                const SizedBox(height: AppDimensions.paddingL),

                // Boutons d'action
                // Supprimé les sections 'Reprendre le questionnaire' et 'Partager mon profil' selon la demande.
                // Supprimé la carte d'information de complétude du profil.
              ],
            ),
          ),
        ),
      ),
    );
  }


}
