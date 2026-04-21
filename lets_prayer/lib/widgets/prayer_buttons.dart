import 'package:flutter/material.dart';
import '../constants/colors.dart';

class PrayerButtons extends StatelessWidget {
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onComplete;
  final bool isFirstStep;
  final bool isLastStep;
  final String? nextButtonText;

  const PrayerButtons({
    super.key,
    this.onPrevious,
    this.onNext,
    this.onComplete,
    this.isFirstStep = false,
    this.isLastStep = false,
    this.nextButtonText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Geri butonu
          if (!isFirstStep && onPrevious != null)
            ElevatedButton.icon(
              onPressed: onPrevious,
              icon: const Icon(Icons.arrow_back),
              label: const Text("Geri"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.textSecondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          else
            const SizedBox.shrink(),
          
          // İleri/Bitir butonu
          if (onNext != null || onComplete != null)
            ElevatedButton.icon(
              onPressed: isLastStep ? onComplete : onNext,
              icon: Icon(isLastStep ? Icons.check : Icons.arrow_forward),
              label: Text(isLastStep ? "Bitir" : (nextButtonText ?? "İleri")),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

// Namaz vakitleri için özel buton
class PrayerTimeButton extends StatelessWidget {
  final String prayerName;
  final String time;
  final bool isNext;
  final VoidCallback? onTap;

  const PrayerTimeButton({
    super.key,
    required this.prayerName,
    required this.time,
    this.isNext = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isNext ? 8 : 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: isNext ? AppColors.primary : Colors.white,
      child: ListTile(
        leading: Icon(
          _getPrayerIcon(prayerName),
          color: isNext ? Colors.white : AppColors.primary,
          size: 28,
        ),
        title: Text(
          prayerName,
          style: TextStyle(
            fontSize: 18,
            fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
            color: isNext ? Colors.white : AppColors.textPrimary,
          ),
        ),
        trailing: Text(
          time,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isNext ? AppColors.accent : AppColors.primary,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  IconData _getPrayerIcon(String prayerName) {
    switch (prayerName) {
      case 'İmsak':
        return Icons.wb_twilight;
      case 'Güneş':
        return Icons.wb_sunny;
      case 'Öğle':
        return Icons.wb_sunny_outlined;
      case 'İkindi':
        return Icons.sunny;
      case 'Akşam':
        return Icons.nightlight_outlined;
      case 'Yatsı':
        return Icons.nights_stay_outlined;
      default:
        return Icons.access_time;
    }
  }
}


