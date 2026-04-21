import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../traffic_rider_game.dart';

class Cockpit extends PositionComponent with HasGameRef<TrafficRiderGame> {
  @override
  int get priority => 100;

  @override
  void render(Canvas canvas) {
    _drawHandlebars(canvas);
    _drawMirrors(canvas);
    _drawSpeedometer(canvas);
    _drawHands(canvas);
  }

  void _drawHandlebars(Canvas canvas) {
    double centerX = gameRef.size.x / 2;
    double bottomY = gameRef.size.y;
    
    // Ana gidon gövdesi
    final handlebarPath = Path();
    handlebarPath.moveTo(centerX - 180, bottomY - 80);
    handlebarPath.quadraticBezierTo(centerX - 100, bottomY - 120, centerX - 40, bottomY - 140);
    handlebarPath.lineTo(centerX + 40, bottomY - 140);
    handlebarPath.quadraticBezierTo(centerX + 100, bottomY - 120, centerX + 180, bottomY - 80);
    handlebarPath.lineTo(centerX + 180, bottomY);
    handlebarPath.lineTo(centerX - 180, bottomY);
    handlebarPath.close();
    
    canvas.drawPath(handlebarPath, Paint()..color = const Color(0xFF1A1A1A));
    
    // Gidon tutacakları
    _drawGrip(canvas, centerX - 160, bottomY - 100, true);
    _drawGrip(canvas, centerX + 160, bottomY - 100, false);
    
    // Orta panel
    final panelGradient = RadialGradient(
      colors: [const Color(0xFF4A4A4A), const Color(0xFF2A2A2A)],
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(centerX, bottomY - 100), width: 120, height: 80),
      Paint()..shader = panelGradient.createShader(
        Rect.fromCenter(center: Offset(centerX, bottomY - 100), width: 120, height: 80)
      ),
    );
  }

  void _drawGrip(Canvas canvas, double x, double y, bool isLeft) {
    // Mavi tutacak
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y + 20), width: 25, height: 60),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF2196F3),
    );
    
    // Tutacak çizgileri
    for (int i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(x - 10, y + i * 10),
        Offset(x + 10, y + i * 10),
        Paint()..color = const Color(0xFF1565C0)..strokeWidth = 2,
      );
    }
  }


  void _drawMirrors(Canvas canvas) {
    double centerX = gameRef.size.x / 2;
    double bottomY = gameRef.size.y;
    
    // Sol ayna
    _drawMirror(canvas, centerX - 200, bottomY - 200, true);
    // Sağ ayna
    _drawMirror(canvas, centerX + 200, bottomY - 200, false);
  }

  void _drawMirror(Canvas canvas, double x, double y, bool isLeft) {
    // Ayna kolu
    canvas.drawLine(
      Offset(x, y + 60),
      Offset(isLeft ? x + 40 : x - 40, y + 100),
      Paint()..color = Colors.black..strokeWidth = 6,
    );
    
    // Ayna çerçevesi
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 70, height: 90),
      Paint()..color = Colors.black,
    );
    
    // Ayna camı
    final mirrorGradient = LinearGradient(
      colors: [const Color(0xFFE0E0E0), const Color(0xFFA0A0A0)],
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 60, height: 80),
      Paint()..shader = mirrorGradient.createShader(
        Rect.fromCenter(center: Offset(x, y), width: 60, height: 80)
      ),
    );
  }

  void _drawSpeedometer(Canvas canvas) {
    double centerX = gameRef.size.x / 2;
    double centerY = gameRef.size.y - 110;
    double radius = 50;
    
    // Gösterge arka planı
    final bgGradient = RadialGradient(
      colors: [const Color(0xFFE8D4C4), const Color(0xFFC4A484)],
    );
    canvas.drawCircle(
      Offset(centerX, centerY),
      radius,
      Paint()..shader = bgGradient.createShader(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius)
      ),
    );
    
    // Çerçeve
    canvas.drawCircle(
      Offset(centerX, centerY),
      radius,
      Paint()..color = const Color(0xFF2A2A2A)..style = PaintingStyle.stroke..strokeWidth = 4,
    );
    
    // Hız rakamları
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i <= 200; i += 40) {
      double angle = -pi * 0.75 + (i / 200) * pi * 1.5;
      double numX = centerX + cos(angle) * (radius - 15);
      double numY = centerY + sin(angle) * (radius - 15);
      
      textPainter.text = TextSpan(
        text: '$i',
        style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(numX - textPainter.width / 2, numY - textPainter.height / 2));
    }
    
    // İbre
    double speedAngle = -pi * 0.75 + (gameRef.speed / 200).clamp(0, 1) * pi * 1.5;
    canvas.drawLine(
      Offset(centerX, centerY),
      Offset(centerX + cos(speedAngle) * (radius - 20), centerY + sin(speedAngle) * (radius - 20)),
      Paint()..color = Colors.red..strokeWidth = 3,
    );
    
    // Merkez
    canvas.drawCircle(Offset(centerX, centerY), 6, Paint()..color = Colors.red);
    
    // Dijital hız
    textPainter.text = TextSpan(
      text: '${gameRef.speed.toInt()}',
      style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(centerX - textPainter.width / 2, centerY + 15));
  }


  void _drawHands(Canvas canvas) {
    double centerX = gameRef.size.x / 2;
    double bottomY = gameRef.size.y;
    
    // Sol el
    _drawHand(canvas, centerX - 160, bottomY - 60, true);
    // Sağ el
    _drawHand(canvas, centerX + 160, bottomY - 60, false);
  }

  void _drawHand(Canvas canvas, double x, double y, bool isLeft) {
    // Eldiven
    final glovePath = Path();
    double dir = isLeft ? 1 : -1;
    
    glovePath.moveTo(x - 20 * dir, y + 30);
    glovePath.quadraticBezierTo(x - 25 * dir, y, x - 15 * dir, y - 20);
    glovePath.quadraticBezierTo(x, y - 30, x + 15 * dir, y - 20);
    glovePath.quadraticBezierTo(x + 25 * dir, y, x + 20 * dir, y + 30);
    glovePath.close();
    
    canvas.drawPath(glovePath, Paint()..color = const Color(0xFF3A3A3A));
    
    // Parmaklar
    for (int i = 0; i < 4; i++) {
      double fingerX = x + (i - 1.5) * 8 * dir;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(fingerX, y - 35), width: 7, height: 20),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF3A3A3A),
      );
    }
    
    // Eldiven detayları
    canvas.drawLine(
      Offset(x - 15 * dir, y + 10),
      Offset(x + 15 * dir, y + 10),
      Paint()..color = const Color(0xFF2A2A2A)..strokeWidth = 2,
    );
  }
}
