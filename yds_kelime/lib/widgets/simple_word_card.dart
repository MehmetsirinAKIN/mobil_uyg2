import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../constants/app_colors.dart';
import 'colored_synonyms_display.dart';

class SimpleWordCard extends StatelessWidget {
  final WordEntry word;
  final Function(LearningStatus)? onStatusChanged;

  const SimpleWordCard({
    super.key,
    required this.word,
    this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ana kelime ve durum
            Row(
              children: [
                Expanded(
                  child: Text(
                    word.englishWord,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                _buildStatusIndicator(),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Türkçe çeviri
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.blue.shade800.withOpacity(0.3)
                    : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                word.turkishTranslation,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.blue.shade200
                      : Colors.blue.shade700,
                ),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Eş anlamlılar
            if (word.synonyms.isNotEmpty) ...[
              ColoredSynonymsDisplay(entry: word),
              const SizedBox(height: 12),
            ],
            
            // Öğrenme durumu butonları
            if (onStatusChanged != null) _buildStatusButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    Color color;
    IconData icon;
    String tooltip;

    switch (word.learningStatus) {
      case LearningStatus.known:
        color = Colors.green;
        icon = Icons.check_circle;
        tooltip = 'Öğrenildi';
        break;
      case LearningStatus.uncertain:
        color = Colors.orange;
        icon = Icons.help_outline;
        tooltip = 'Belirsiz';
        break;
      case LearningStatus.unknown:
      default:
        color = Colors.red;
        icon = Icons.circle_outlined;
        tooltip = 'Bilinmiyor';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        icon,
        color: color,
        size: 20,
      ),
    );
  }

  Widget _buildStatusButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatusButton(
          LearningStatus.unknown,
          Icons.circle_outlined,
          Colors.red,
          'Bilmiyorum',
        ),
        _buildStatusButton(
          LearningStatus.uncertain,
          Icons.help_outline,
          Colors.orange,
          'Belirsiz',
        ),
        _buildStatusButton(
          LearningStatus.known,
          Icons.check_circle,
          Colors.green,
          'Biliyorum',
        ),
      ],
    );
  }

  Widget _buildStatusButton(
    LearningStatus status,
    IconData icon,
    Color color,
    String label,
  ) {
    final isSelected = word.learningStatus == status;
    
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: () => onStatusChanged?.call(status),
          icon: Icon(
            icon,
            size: 16,
            color: isSelected ? Colors.white : color,
          ),
          label: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? Colors.white : color,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected ? color : color.withOpacity(0.1),
            foregroundColor: isSelected ? Colors.white : color,
            elevation: isSelected ? 2 : 0,
            padding: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }
}