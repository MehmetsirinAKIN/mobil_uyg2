import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../game/traffic_rider_game.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late TrafficRiderGame game;

  @override
  void initState() {
    super.initState();
    game = TrafficRiderGame(onGameOver: _showGameOver);
  }

  void _showGameOver(int score) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a2e),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'OYUN BİTTİ',
          style: TextStyle(color: Colors.orange, fontSize: 28),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber, color: Colors.orange, size: 60),
            const SizedBox(height: 20),
            Text(
              'Skor: $score',
              style: const TextStyle(color: Colors.white, fontSize: 24),
            ),
            const SizedBox(height: 10),
            Text(
              'Mesafe: ${(game.distance).toStringAsFixed(2)} km',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    game = TrafficRiderGame(onGameOver: _showGameOver);
                  });
                },
                icon: const Icon(Icons.refresh, color: Colors.orange),
                label: const Text('TEKRAR', style: TextStyle(color: Colors.orange)),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.home, color: Colors.orange),
                label: const Text('MENÜ', style: TextStyle(color: Colors.orange)),
              ),
            ],
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          // Sol kontrol - basılı tutma
          Positioned(
            left: 0,
            top: 0,
            bottom: 150,
            width: MediaQuery.of(context).size.width / 2,
            child: GestureDetector(
              onTapDown: (_) => game.moveLeft(true),
              onTapUp: (_) => game.moveLeft(false),
              onTapCancel: () => game.moveLeft(false),
              onPanStart: (_) => game.moveLeft(true),
              onPanEnd: (_) => game.moveLeft(false),
              child: Container(color: Colors.transparent),
            ),
          ),
          // Sağ kontrol - basılı tutma
          Positioned(
            right: 0,
            top: 0,
            bottom: 150,
            width: MediaQuery.of(context).size.width / 2,
            child: GestureDetector(
              onTapDown: (_) => game.moveRight(true),
              onTapUp: (_) => game.moveRight(false),
              onTapCancel: () => game.moveRight(false),
              onPanStart: (_) => game.moveRight(true),
              onPanEnd: (_) => game.moveRight(false),
              child: Container(color: Colors.transparent),
            ),
          ),
          // Görsel kontrol göstergeleri
          Positioned(
            left: 20,
            bottom: 180,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white54, size: 30),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 180,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white54, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
