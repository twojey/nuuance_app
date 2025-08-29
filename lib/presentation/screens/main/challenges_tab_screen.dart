import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nuuance/presentation/providers/app_model.dart';
import 'package:nuuance/core/theme/theme.dart';
import 'package:nuuance/presentation/widgets/common/nuuance_card.dart';

import 'package:nuuance/core/models/gamification_models.dart';

class ChallengesTabScreen extends StatelessWidget {
  const ChallengesTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AppModel>();
    return Container(
      color: AppColors.mainBackground,
      padding: const EdgeInsets.all(AppDimensions.screenPadding),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mes défis', style: AppTypography.h2()),
            const SizedBox(height: AppDimensions.paddingL),
            NuuanceCard(
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: AppColors.indigo, size: 40),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Niveau', style: AppTypography.labelMedium()),
                      Text('${model.level}', style: AppTypography.h1()),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('XP', style: AppTypography.labelMedium()),
                      Text('${model.xp}', style: AppTypography.h2(color: AppColors.emerald)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            Text('Badges débloqués', style: AppTypography.h3()),
            const SizedBox(height: AppDimensions.paddingM),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: model.gamificationState.unlockedBadgeIds.map((badgeId) {
                // Ici, vous pouvez récupérer les détails du badge si nécessaire
                // Pour l'instant, nous affichons juste une icône de coupe pour les badges débloqués
                return Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.indigoLight,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                  ),
                  child: const Icon(Icons.emoji_events, size: 40, color: AppColors.indigo),
                );
              }).toList(),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            Text('Mes Quêtes', style: AppTypography.h3()),
            const SizedBox(height: AppDimensions.paddingM),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: allQuests.map((quest) {
                final isCompleted = model.gamificationState.completedQuests.any((q) => q.id == quest.id);
                final isUnlocked = model.isQuestUnlocked(quest);

                return GestureDetector(
                  onTap: isCompleted || isUnlocked
                      ? () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text(quest.name),
                                content: Text(isCompleted
                                    ? 'Vous avez gagné ${quest.rewardXp} XP en complétant cette quête !'
                                    : quest.description), // Afficher la description si non complétée mais déverrouillée
                                actions: <Widget>[
                                  TextButton(
                                    child: const Text('Fermer'),
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        }
                      : null,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: isCompleted ? AppColors.pastelBlue : (isUnlocked ? AppColors.graySoft : AppColors.grayMedium),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusL),
                    ),
                    child: isCompleted || isUnlocked
                        ? const Icon(Icons.emoji_events, size: 40, color: AppColors.indigo) // Coupe si complétée ou déverrouillée
                        : const Icon(Icons.lock_outline, size: 40, color: Colors.white), // Cadenas si verrouillée
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

