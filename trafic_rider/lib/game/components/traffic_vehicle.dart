import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../traffic_rider_game.dart';

class TrafficVehicle extends PositionComponent with HasGameRef<TrafficRiderGame> {
  double laneX;
  bool isOncoming;
  double vehicleSpeed;
  double z = 1.0; // 0 = yakın, 1 = uzak
  final Color color;
  bool passed = false;

  TrafficVehicle({
    required this.laneX,
    required this.isOncoming,
    required this.vehicleSpeed,
  }) : color = _randomColor();

  static Color _randomColor() {
    final colors = [
      Colors.red, Colors.blue, Colors.white, 
      Colors.green, Colors.orange, Colors.purple,
      const Color(0xFF2196F3), const Color(0xFFFF5722),
    ];
    return colors[Random().nextInt(colors.length)];
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    double relativeSpeed = isOncoming 
        ? gameRef.speed + vehicleSpeed 
        : gameRef.speed - vehicleSpeed;
    
    z -= relativeSpeed * dt * 0.003;
    
    // Çarpışma kontrolü
    if (z < 0.15 && z > 0.05) {
      double playerLane = gameRef.playerX;
      if ((laneX - playerLane).abs() < 0.25) {
        gameRef.gameOver();
      }
    }
    
    // Geçiş bonusu
    if (!passed && z < 0.1) {
      passed = true;
      gameRef.score += 10;
    }
    
    // Kaldır
    if (z < 0) {
      gameRef.removeVehicle(this);
      removeFromParent();
    }
  }


  @override
  void render(Canvas canvas) {
    if (z <= 0 || z > 1) return;
    
    double horizonY = gameRef.size.y * 0.35;
    double roadBottom = gameRef.size.y * 0.75;
    
    double perspective = pow(1 - z, 1.5).toDouble();
    double y = horizonY + (roadBottom - horizonY) * perspective;
    
    // X pozisyonu hesapla
    double roadWidthAtY = 50 + perspective * (gameRef.size.x * 0.4);
    double centerX = gameRef.size.x / 2 - gameRef.playerX * gameRef.size.x * 0.3 * (1 - perspective);
    double x = centerX + laneX * roadWidthAtY;
    
    // Araç boyutu
    double vehicleWidth = 15 + perspective * 50;
    double vehicleHeight = 20 + perspective * 70;
    
    // Gölge
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y + vehicleHeight * 0.1),
        width: vehicleWidth * 1.2,
        height: vehicleHeight * 0.2,
      ),
      Paint()..color = Colors.black.withOpacity(0.3),
    );
    
    // Araç gövdesi
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, y - vehicleHeight * 0.3), width: vehicleWidth, height: vehicleHeight),
      Radius.circular(vehicleWidth * 0.15),
    );
    canvas.drawRRect(bodyRect, Paint()..color = color);
    
    // Cam
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, y - vehicleHeight * 0.5),
          width: vehicleWidth * 0.7,
          height: vehicleHeight * 0.25,
        ),
        Radius.circular(vehicleWidth * 0.1),
      ),
      Paint()..color = const Color(0xFF87CEEB).withOpacity(0.8),
    );
    
    // Farlar (karşıdan geliyorsa)
    if (isOncoming && z > 0.3) {
      canvas.drawCircle(
        Offset(x - vehicleWidth * 0.3, y - vehicleHeight * 0.1),
        vehicleWidth * 0.1,
        Paint()..color = Colors.yellow,
      );
      canvas.drawCircle(
        Offset(x + vehicleWidth * 0.3, y - vehicleHeight * 0.1),
        vehicleWidth * 0.1,
        Paint()..color = Colors.yellow,
      );
    }
    
    // Stop lambaları (aynı yönde gidiyorsa)
    if (!isOncoming) {
      canvas.drawCircle(
        Offset(x - vehicleWidth * 0.3, y + vehicleHeight * 0.15),
        vehicleWidth * 0.08,
        Paint()..color = Colors.red,
      );
      canvas.drawCircle(
        Offset(x + vehicleWidth * 0.3, y + vehicleHeight * 0.15),
        vehicleWidth * 0.08,
        Paint()..color = Colors.red,
      );
    }
  }
}
