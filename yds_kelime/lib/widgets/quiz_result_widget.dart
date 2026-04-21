import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import '../constants/app_colors.dart';
import 'colored_synonyms_display.dart';

class QuizResultWidget extends StatelessWidget {
  final List<QuizQuestion> questions;
  final int correctAnswers;
  final double scorePercentage;
  final VoidCallback onRestartQuiz;

  const QuizResultWidget({
    super.key,
    required this.questions,
    required this.correctAnswers,
    required this.scorePercentage,
    required this.onRestartQuiz,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildScoreCard(),
          const SizedBox(height: 24),
          _buildActionButtons(context),
          const SizedBox(height: 24),
          _buildResultsList(),
        ],
      ),
    );
  }

  Widget _buildScoreCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _getScoreGradientColors(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            _getScoreIcon(),
            size: 64,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            _getScoreTitle(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$correctAnswers/${questions.length} Doğru',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${scorePercentage.toStringAsFixed(0)}%',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getScoreGradientColors() {
    if (scorePercentage >= 80) {
      return [Colors.green.shade400, Colors.green.shade600];
    } else if (scorePercentage >= 60) {
      return [Colors.orange.shade400, Colors.orange.shade600];
    } else {
      return [Colors.red.shade400, Colors.red.shade600];
    }
  }

  IconData _getScoreIcon() {
    if (scorePercentage >= 80) {
      return Icons.emoji_events;
    } else if (scorePercentage >= 60) {
      return Icons.thumb_up;
    } else {
      return Icons.refresh;
    }
  }

  String _getScoreTitle() {
    if (scorePercentage >= 80) {
      return 'Harika!';
    } else if (scorePercentage >= 60) {
      return 'İyi!';
    } else {
      return 'Tekrar Dene!';
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onRestartQuiz,
            icon: const Icon(Icons.refresh),
            label: const Text('Yeni Quiz'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.home),
            label: const Text('Ana Ekran'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsList() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sonuçlar:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: questions.length,
              itemBuilder: (context, index) {
                return _buildResultItem(questions[index], index + 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(QuizQuestion question, int questionNumber) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: question.isCorrect ? Colors.green : Colors.red,
                  ),
                  child: Icon(
                    question.isCorrect ? Icons.check : Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Soru $questionNumber',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Text(
                  question.isCorrect ? 'Doğru' : 'Yanlış',
                  style: TextStyle(
                    color: question.isCorrect ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Kelime ve eş anlamlıları
            Row(
              children: [
                Text(
                  question.englishWord,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                if (question.synonyms.isNotEmpty) ...[
                  const Text(
                    ' = ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Expanded(
                    child: Wrap(
                      spacing: 4,
                      children: question.synonyms.asMap().entries.map((entry) {
                        int index = entry.key;
                        String synonym = entry.value;
                        Color color = AppColors.synonymColors[index % AppColors.synonymColors.length];
                        
                        return Text(
                          synonym + (index < question.synonyms.length - 1 ? ', ' : ''),
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Türkçe: ${question.turkishTranslation}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Doğru cevap: ${question.options[question.correctAnswerIndex]}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}