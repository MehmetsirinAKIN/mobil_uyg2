import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../models/matching_game.dart';
import '../utils/page_transitions.dart';
import 'matching_game_screen.dart';

class MatchingGameMenuScreen extends StatelessWidget {
  final List<WordEntry> wordEntries;

  const MatchingGameMenuScreen({
    super.key,
    required this.wordEntries,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 Eşleştirme Oyunu'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.1),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Başlık ve açıklama
                const SizedBox(height: 20),
                Text(
                  'Kelime Eşleştirme',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue.shade700,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'İngilizce kelimeleri Türkçe karşılıklarıyla eşleştir!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Hızlı eşleştirme bonus puan getirir\n'
                        '• Ardışık doğru eşleştirmeler seri bonusu verir\n'
                        '• Daha az hamleyle bitirmek daha yüksek puan demektir',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Zorluk seviyeleri
                Text(
                  'Zorluk Seviyesi Seç',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: GameDifficulty.values.map((difficulty) {
                        final isAvailable = _isDifficultyAvailable(difficulty);
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildDifficultyCard(
                            context,
                            difficulty,
                            isAvailable,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                
                // Kelime sayısı bilgisi
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.library_books,
                        color: Colors.grey.shade600,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Toplam ${wordEntries.length} kelimen var',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyCard(
    BuildContext context,
    GameDifficulty difficulty,
    bool isAvailable,
  ) {
    return Card(
      elevation: isAvailable ? 4 : 1,
      child: InkWell(
        onTap: isAvailable 
            ? () => _startGame(context, difficulty)
            : () => _showNotEnoughWordsDialog(context, difficulty),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: isAvailable 
                ? LinearGradient(
                    colors: _getDifficultyColors(difficulty),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isAvailable ? null : Colors.grey.shade200,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isAvailable 
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getDifficultyIcon(difficulty),
                  size: 32,
                  color: isAvailable ? Colors.white : Colors.grey.shade500,
                ),
              ),
              
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      difficulty.displayName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isAvailable ? Colors.white : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getDifficultyDescription(difficulty),
                      style: TextStyle(
                        fontSize: 14,
                        color: isAvailable 
                            ? Colors.white.withOpacity(0.9)
                            : Colors.grey.shade500,
                      ),
                    ),
                    if (!isAvailable) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${difficulty.pairs} kelime gerekli',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              Icon(
                isAvailable ? Icons.play_arrow : Icons.lock,
                color: isAvailable ? Colors.white : Colors.grey.shade500,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isDifficultyAvailable(GameDifficulty difficulty) {
    return wordEntries.length >= difficulty.pairs;
  }

  List<Color> _getDifficultyColors(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return [Colors.green.shade400, Colors.green.shade600];
      case GameDifficulty.medium:
        return [Colors.orange.shade400, Colors.orange.shade600];
      case GameDifficulty.hard:
        return [Colors.red.shade400, Colors.red.shade600];
    }
  }

  IconData _getDifficultyIcon(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return Icons.sentiment_satisfied;
      case GameDifficulty.medium:
        return Icons.sentiment_neutral;
      case GameDifficulty.hard:
        return Icons.sentiment_very_dissatisfied;
    }
  }

  String _getDifficultyDescription(GameDifficulty difficulty) {
    switch (difficulty) {
      case GameDifficulty.easy:
        return 'Yeni başlayanlar için ideal';
      case GameDifficulty.medium:
        return 'Orta seviye zorluk';
      case GameDifficulty.hard:
        return 'Uzmanlar için meydan okuma';
    }
  }

  void _startGame(BuildContext context, GameDifficulty difficulty) {
    Navigator.of(context).push(
      PageTransitions.slideTransition(
        MatchingGameScreen(
          wordEntries: wordEntries,
          difficulty: difficulty,
        ),
      ),
    );
  }

  void _showNotEnoughWordsDialog(BuildContext context, GameDifficulty difficulty) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yetersiz Kelime'),
        content: Text(
          '${difficulty.displayName} seviyesi için en az ${difficulty.pairs} kelimeye ihtiyacın var.\n\n'
          'Şu anda ${wordEntries.length} kelimen bulunuyor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}