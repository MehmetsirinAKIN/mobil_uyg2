import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../models/prayer_model.dart';

class PrayerStack extends StatelessWidget {
  final PrayerUnit prayerUnit;
  final int currentRekatIndex;
  final int currentStepIndex;
  final VoidCallback? onStepComplete;
  final VoidCallback? onRekatComplete;

  const PrayerStack({
    super.key,
    required this.prayerUnit,
    this.currentRekatIndex = 0,
    this.currentStepIndex = 0,
    this.onStepComplete,
    this.onRekatComplete,
  });

  @override
  Widget build(BuildContext context) {
    if (prayerUnit.rekats.isEmpty) {
      return const Center(
        child: Text('Namaz verisi bulunamadı'),
      );
    }

    final currentRekat = prayerUnit.rekats[currentRekatIndex];
    
    if (currentRekat.steps.isEmpty) {
      return const Center(
        child: Text('Rekat adımları bulunamadı'),
      );
    }

    final currentStep = currentRekat.steps[currentStepIndex];

    return Column(
      children: [
        // İlerleme göstergesi
        _buildProgressIndicator(),
        const SizedBox(height: 16),
        
        // Adım görseli
        Expanded(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                currentStep.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.image_not_supported, size: 64),
                  );
                },
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Adım bilgisi
        Card(
          color: AppColors.primaryLight.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  currentStep.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                if (currentStep.dua.isNotEmpty)
                  Text(
                    currentStep.dua,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    final totalSteps = prayerUnit.rekats.fold<int>(
      0,
      (sum, rekat) => sum + rekat.steps.length,
    );
    
    final completedSteps = prayerUnit.rekats
        .take(currentRekatIndex)
        .fold<int>(0, (sum, rekat) => sum + rekat.steps.length) +
        currentStepIndex;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${currentRekatIndex + 1}. Rekat',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              'Adım ${completedSteps + 1} / $totalSteps',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (completedSteps + 1) / totalSteps,
          backgroundColor: AppColors.primaryLight.withOpacity(0.2),
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          minHeight: 8,
        ),
      ],
    );
  }
}


