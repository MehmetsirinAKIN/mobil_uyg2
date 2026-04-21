import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../traffic_rider_game.dart';

class GameHud extends PositionComponent with HasGameRef<TrafficRiderGame> {
  @override
  int get priority => 200;

  @override
  void render(Canvas canvas) {
    _drawScorePanel(canvas);
    _drawSpeedPanel(canvas);
  }

  void _drawScorePanel(Canvas canvas) {
    // Sol üst köşe - Skor
    final bgPaint = Paint()..color = Colors.black.withOpacity(0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 30, 120, 40),
        const Radius.circular(8),
      ),
      bgPaint,
    );
    
    // Kupa ikonu
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = const TextSpan(
      text: '🏆',
      style: TextStyle(fontSize: 20),
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(20, 38));
    
    // Skor
    textPainter.text = TextSpan(
      text: '${gameRef.score}',
      style: const TextStyle(
        color: Colors.orange,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(50, 38));
  }

  void _drawSpeedPanel(Canvas canvas) {
    double right = gameRef.size.x - 10;
    
    // Sağ üst köşe - Hız ve mesafe
    final bgPaint = Paint()..color = Colors.black.withOpacity(0.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(right - 100, 30, 100, 70),
        const Radius.circular(8),
      ),
      bgPaint,
    );
    
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    
    // Hız
    textPainter.text = TextSpan(
      text: '${gameRef.speed.toInt()}',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(right - 90, 35));
    
    textPainter.text = const TextSpan(
      text: 'KM/H',
      style: TextStyle(color: Colors.grey, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(right - 45, 42));
    
    // Mesafe
    textPainter.text = TextSpan(
      text: gameRef.distance.toStringAsFixed(2),
      style: const TextStyle(
        color: Colors.lightGreen,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(right - 90, 65));
    
    textPainter.text = const TextSpan(
      text: 'KM',
      style: TextStyle(color: Colors.grey, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(right - 35, 70));
  }
}
