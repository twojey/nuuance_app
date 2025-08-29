import 'package:flutter/material.dart';
import 'package:nuuance/core/theme/app_colors.dart';
import 'package:nuuance/core/theme/app_typography.dart';
import 'package:nuuance/domain/entities/question.dart';

class OptionCard extends StatelessWidget {
  final QuestionOption option;
  final bool isSelected;
  final VoidCallback onTap;
  final Animation<Color?>? animationColor;
  final Animation<double>? animationScale;
  final Animation<Color?>? animationBorderColor;

  const OptionCard({
    super.key,
    required this.option,
    required this.isSelected,
    required this.onTap,
    this.animationColor,
    this.animationScale,
    this.animationBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          animationColor ?? AlwaysStoppedAnimation(isSelected ? AppColors.indigoLight : AppColors.cardBackground),
          animationScale ?? AlwaysStoppedAnimation(1.0),
          animationBorderColor ?? AlwaysStoppedAnimation(isSelected ? AppColors.indigo : AppColors.grayMedium),
        ]),
        builder: (context, child) {
          return Transform.scale(
            scale: animationScale?.value ?? 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: animationColor?.value ?? (isSelected ? AppColors.indigoLight : AppColors.cardBackground),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: animationBorderColor?.value ?? (isSelected ? AppColors.indigo : AppColors.grayMedium),
                  width: 2,
                ),
              ),
              child: child!,
            ),
          );
        },
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.text,
                style: AppTypography.bodyMedium().copyWith(
                  color: isSelected ? AppColors.indigoDark : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.indigo,
              ),
          ],
        ),
      ),
    );
  }
}
