import 'package:flutter/material.dart';
import '../models/matching_game.dart';

class MatchingGameResultWidget extends StatelessWidget {
  final MatchingGameState gameState;
  final GameDifficulty difficulty;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;

  const MatchingGameResultWidget({
    super.key,
    required this.gameState,
    required this.difficulty,
    required this.onPlayAgain,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final performance = _calculatePerformance();
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              performance.color.withOpacity(0.1),
              performance.color.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Başarı ikonu ve başlık
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: performance.color,
                shape: BoxShape.circle,
              ),
              child: Icon(
                performance.icon,
                size: 48,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Tebrikler!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: performance.color,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              performance.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // İstatistikler
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildResultRow('Zorluk', difficulty.displayName),
                  _buildResultRow('Süre', _formatTime(gameState.timeElapsed)),
                  _buildResultRow('Hamle Sayısı', gameState.moves.toString()),
                  _buildResultRow('Toplam Puan', gameState.score.toString()),
                  _buildResultRow('En Uzun Seri', gameState.maxStreak.toString()),
                  _buildResultRow('Verimlilik', '%${gameState.efficiency}'),
                  const Divider(),
                  _buildResultRow(
                    'Performans', 
                    performance.title,
                    valueColor: performance.color,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Butonlar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onExit,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Ana Menü'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onPlayAgain,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: performance.color,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Tekrar Oyna'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  GamePerformance _calculatePerformance() {
    final efficiency = gameState.efficiency;
    final timePerMove = gameState.moves > 0 ? gameState.timeElapsed / gameState.moves : 0;
    
    // Mükemmel performans
    if (efficiency >= 90 && timePerMove <= 3 && gameState.maxStreak >= 5) {
      return GamePerformance(
        title: 'Mükemmel!',
        message: 'Harika bir performans sergileddin! Gerçek bir eşleştirme ustasısın.',
        icon: Icons.emoji_events,
        color: Colors.amber,
      );
    }
    
    // Çok iyi performans
    if (efficiency >= 75 && timePerMove <= 5) {
      return GamePerformance(
        title: 'Çok İyi!',
        message: 'Harika bir oyun oynadın! Stratejin çok başarılıydı.',
        icon: Icons.star,
        color: Colors.green,
      );
    }
    
    // İyi performans
    if (efficiency >= 60) {
      return GamePerformance(
        title: 'İyi!',
        message: 'Güzel bir performans! Biraz daha pratikle daha da iyileşebilirsin.',
        icon: Icons.thumb_up,
        color: Colors.blue,
      );
    }
    
    // Orta performans
    if (efficiency >= 40) {
      return GamePerformance(
        title: 'Fena Değil',
        message: 'İyi bir başlangıç! Daha dikkatli oynayarak gelişebilirsin.',
        icon: Icons.trending_up,
        color: Colors.orange,
      );
    }
    
    // Geliştirilmesi gereken performans
    return GamePerformance(
      title: 'Pratik Gerekli',
      message: 'Endişelenme! Her oyun bir öğrenme fırsatı. Tekrar dene!',
      icon: Icons.school,
      color: Colors.red,
    );
  }
}

class GamePerformance {
  final String title;
  final String message;
  final IconData icon;
  final Color color;

  const GamePerformance({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
  });
}