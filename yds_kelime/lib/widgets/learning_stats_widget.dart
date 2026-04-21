import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../services/learning_service.dart';

class LearningStatsWidget extends StatelessWidget {
  final List<WordEntry> words;
  final ILearningService learningService;

  const LearningStatsWidget({
    super.key,
    required this.words,
    required this.learningService,
  });

  @override
  Widget build(BuildContext context) {
    final stats = learningService.getStatusCounts(words);
    final total = words.length;

    return Container(
      width: double.maxFinite,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Toplam kelime sayısı
          _buildTotalCard(total),
          
          const SizedBox(height: 16),
          
          // Durum kartları
          _buildStatusCard(
            'Bilmediğim Kelimeler',
            stats[LearningStatus.unknown] ?? 0,
            total,
            Colors.red,
            Icons.help_outline,
          ),
          
          const SizedBox(height: 8),
          
          _buildStatusCard(
            'Kararsız Olduğum Kelimeler',
            stats[LearningStatus.uncertain] ?? 0,
            total,
            Colors.orange,
            Icons.psychology,
          ),
          
          const SizedBox(height: 8),
          
          _buildStatusCard(
            'Bildiğim Kelimeler',
            stats[LearningStatus.known] ?? 0,
            total,
            Colors.green,
            Icons.check_circle_outline,
          ),
          
          const SizedBox(height: 16),
          
          // İlerleme çubuğu
          _buildProgressBar(stats, total),
        ],
      ),
    );
  }

  Widget _buildTotalCard(int total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.library_books, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Toplam Kelime',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    String title,
    int count,
    int total,
    Color color,
    IconData icon,
  ) {
    final percentage = total > 0 ? (count / total * 100).round() : 0;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$count kelime (%$percentage)',
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(Map<LearningStatus, int> stats, int total) {
    if (total == 0) return const SizedBox.shrink();

    final knownCount = stats[LearningStatus.known] ?? 0;
    final uncertainCount = stats[LearningStatus.uncertain] ?? 0;
    final unknownCount = stats[LearningStatus.unknown] ?? 0;

    final knownPercent = knownCount / total;
    final uncertainPercent = uncertainCount / total;
    final unknownPercent = unknownCount / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Öğrenme İlerlemesi',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade200,
          ),
          child: Row(
            children: [
              if (knownPercent > 0)
                Expanded(
                  flex: (knownPercent * 100).round(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              if (uncertainPercent > 0)
                Expanded(
                  flex: (uncertainPercent * 100).round(),
                  child: Container(
                    color: Colors.orange,
                  ),
                ),
              if (unknownPercent > 0)
                Expanded(
                  flex: (unknownPercent * 100).round(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Başlangıç',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              'Uzman',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}