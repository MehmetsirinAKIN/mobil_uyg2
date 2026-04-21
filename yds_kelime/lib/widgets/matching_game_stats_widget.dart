import 'package:flutter/material.dart';
import '../models/matching_game.dart';

class MatchingGameStatsWidget extends StatelessWidget {
  final MatchingGameState gameState;

  const MatchingGameStatsWidget({
    super.key,
    required this.gameState,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // İlerleme çubuğu
          Row(
            children: [
              const Icon(Icons.track_changes, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: gameState.completionPercentage,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    gameState.completionPercentage > 0.7 
                        ? Colors.green 
                        : gameState.completionPercentage > 0.3 
                            ? Colors.orange 
                            : Colors.blue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${gameState.matches}/${gameState.totalPairs}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // İstatistikler
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.timer,
                label: 'Süre',
                value: _formatTime(gameState.timeElapsed),
                color: Colors.blue,
              ),
              _buildStatItem(
                icon: Icons.touch_app,
                label: 'Hamle',
                value: gameState.moves.toString(),
                color: Colors.orange,
              ),
              _buildStatItem(
                icon: Icons.stars,
                label: 'Puan',
                value: gameState.score.toString(),
                color: Colors.green,
              ),
              _buildStatItem(
                icon: Icons.local_fire_department,
                label: 'Seri',
                value: '${gameState.streak}/${gameState.maxStreak}',
                color: gameState.streak > 0 ? Colors.red : Colors.grey,
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Verimlilik göstergesi
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.trending_up, size: 16, color: Colors.purple),
              const SizedBox(width: 4),
              Text(
                'Verimlilik: %${gameState.efficiency}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.purple.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}