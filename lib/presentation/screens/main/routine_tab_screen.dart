import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'add_routine_item_sheet.dart';
import 'edit_routine_item_sheet.dart';
import 'package:nuuance/presentation/widgets/weekly_calendar_bar.dart';
import 'package:nuuance/core/theme/theme.dart';
import 'package:nuuance/presentation/widgets/common/nuuance_card.dart';
import 'package:nuuance/domain/entities/routine_item.dart';

class RoutineTabScreen extends StatefulWidget {
  const RoutineTabScreen({super.key});

  @override
  State<RoutineTabScreen> createState() => _RoutineTabScreenState();
}

class _RoutineTabScreenState extends State<RoutineTabScreen> {
  void _showProductOptions(BuildContext context, RoutineItem item) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.edit, color: AppColors.indigo),
                title: Text('Modifier le produit', style: AppTypography.bodyLarge()),
                onTap: () {
                  Navigator.pop(context);
                  // Afficher la bottom sheet de modification
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => EditRoutineItemSheet(item: item),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text('Supprimer le produit', style: AppTypography.bodyLarge()),
                onTap: () {
                  // Récupérer l'AppModel avant de fermer le contexte
                  final appModel = context.read<AppModel>();
                  Navigator.pop(context);
                  // Afficher une confirmation avant de supprimer
                  showDialog(
                    context: context,
                    builder: (BuildContext dialogContext) {
                      return AlertDialog(
                        title: const Text('Confirmation'),
                        content: Text('Êtes-vous sûr de vouloir supprimer "${item.productName}" de votre routine ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () {
                              // Utiliser l'instance capturée de AppModel
                              appModel.deleteRoutineItem(item.id);
                              Navigator.of(dialogContext).pop();
                            },
                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    final items = model.itemsForSelectedDate;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      color: model.showMorning ? AppColors.mainBackground : AppColors.grayMedium,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16.0), // Marge au-dessus du calendrier
                  WeeklyCalendarBar(
                    selectedDate: model.selectedDate,
                    onDateSelected: (date) => model.setSelectedDate(date),
                    accentColor: AppColors.indigo,
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (context) => AddRoutineItemSheet(initialSelectedDay: model.selectedDate.weekday),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.indigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.auto_awesome, size: 20, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'Ajouter',
                            style: AppTypography.buttonLarge(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  Center(
                    child: GestureDetector(
                      onTap: () => model.setShowMorning(!model.showMorning),
                      child: Container(
                        width: 220, // Largeur fixe pour le toggle
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                        ),
                        child: Stack(
                          children: [
                            AnimatedAlign(
                              alignment: model.showMorning ? Alignment.centerLeft : Alignment.centerRight,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              child: Container(
                                width: 110, // Moitié de la largeur du conteneur parent
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.indigo,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.wb_sunny,
                                          size: 18,
                                          color: model.showMorning ? Colors.white : AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Matin',
                                          style: AppTypography.labelMedium(
                                            color: model.showMorning ? Colors.white : AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.nightlight_round,
                                          size: 18,
                                          color: !model.showMorning ? Colors.white : AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Soir',
                                          style: AppTypography.labelMedium(
                                            color: !model.showMorning ? Colors.white : AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          'Aucun produit prévu pour cette date',
                          style: AppTypography.bodyLarge(),
                        ),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (final item in items)
                          GestureDetector(
                            onTap: () => model.toggleCompletion(item.id, model.showMorning ? ApplicationMoment.morning : ApplicationMoment.evening),
                            onLongPress: () {
                              _showProductOptions(context, item);
                            },
                            child: Column(
                              children: [
                                if (model.isCompleted(item.id, model.showMorning ? ApplicationMoment.morning : ApplicationMoment.evening)) // If completed, remove card effect
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    child: Row(
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 180),
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: AppColors.indigo, // Same blue as Add button for completed circle
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: AppColors.completionBlue, // Border color for completed circle
                                              width: 2,
                                            ),
                                          ),
                                          child: const Icon(Icons.check, color: AppColors.completionBlue, size: 20), // Checkmark color
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.productName,
                                                style: AppTypography.bodyLarge(color: AppColors.textPrimary),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${item.category} • ${item.momentLabel}',
                                                style: AppTypography.bodyMedium(),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ) // No SizedBox after if block, it's handled by the else branch
                                else
                                  NuuanceCard(
                                    backgroundColor: AppColors.cardBackground,
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                    child: Row(
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 180),
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            color: AppColors.graySoft,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: AppColors.grayMedium,
                                              width: 2,
                                            ),
                                          ),
                                          child: null,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.productName,
                                                style: AppTypography.bodyLarge(color: AppColors.textPrimary),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${item.category} • ${item.momentLabel}',
                                                style: AppTypography.bodyMedium(),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 8), // This SizedBox applies to both cases
                              ],
                            ),
                          ),
                      ],
                    )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
