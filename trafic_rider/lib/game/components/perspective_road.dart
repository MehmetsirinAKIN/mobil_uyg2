import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../traffic_rider_game.dart';

class PerspectiveRoad extends PositionComponent with HasGameRef<TrafficRiderGame> {
  double _lineOffset = 0;
  final List<_Tree> _leftTrees = [];
  final List<_Tree> _rightTrees = [];
  
  // Perspektif parametreleri
  double get horizonY => gameRef.size.y * 0.35;
  double get roadBottom => gameRef.size.y * 0.75;
  
  @override
  Future<void> onLoad() async {
    size = gameRef.size;
    // Ağaçları oluştur
    for (int i = 0; i < 12; i++) {
      _leftTrees.add(_Tree(z: i * 0.15));
      _rightTrees.add(_Tree(z: i * 0.15));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lineOffset += gameRef.speed * dt * 0.01;
    if (_lineOffset > 1) _lineOffset -= 1;
    
    // Ağaçları güncelle
    for (var tree in [..._leftTrees, ..._rightTrees]) {
      tree.z -= gameRef.speed * dt * 0.005;
      if (tree.z < 0) tree.z += 1.8;
    }
  }


  @override
  void render(Canvas canvas) {
    _drawSky(canvas);
    _drawGrass(canvas);
    _drawRoad(canvas);
    _drawTrees(canvas);
    _drawBarriers(canvas);
  }

  void _drawSky(Canvas canvas) {
    final skyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF87CEEB),
        const Color(0xFFB0E0E6),
        const Color(0xFFE0E8E8),
      ],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, horizonY + 20),
      Paint()..shader = skyGradient.createShader(Rect.fromLTWH(0, 0, size.x, horizonY + 20)),
    );
  }

  void _drawGrass(Canvas canvas) {
    final grassGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF4A7C23),
        const Color(0xFF5D8A2D),
        const Color(0xFF6B9B35),
      ],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, size.x, size.y - horizonY),
      Paint()..shader = grassGradient.createShader(Rect.fromLTWH(0, horizonY, size.x, size.y)),
    );
  }

  void _drawRoad(Canvas canvas) {
    final path = Path();
    double roadWidthTop = size.x * 0.15;
    double roadWidthBottom = size.x * 0.9;
    double centerX = size.x / 2 - gameRef.playerX * size.x * 0.3;
    
    path.moveTo(centerX - roadWidthTop / 2, horizonY);
    path.lineTo(centerX + roadWidthTop / 2, horizonY);
    path.lineTo(size.x / 2 + roadWidthBottom / 2, roadBottom);
    path.lineTo(size.x / 2 - roadWidthBottom / 2, roadBottom);
    path.close();
    
    canvas.drawPath(path, Paint()..color = const Color(0xFF3D3D3D));
    
    _drawRoadLines(canvas, centerX, roadWidthTop, roadWidthBottom);
  }


  void _drawRoadLines(Canvas canvas, double centerX, double roadWidthTop, double roadWidthBottom) {
    final linePaint = Paint()
      ..color = Colors.yellow
      ..strokeWidth = 3;
    
    // Sol kenar çizgisi
    canvas.drawLine(
      Offset(centerX - roadWidthTop / 2, horizonY),
      Offset(size.x / 2 - roadWidthBottom / 2, roadBottom),
      linePaint,
    );
    
    // Sağ kenar çizgisi
    canvas.drawLine(
      Offset(centerX + roadWidthTop / 2, horizonY),
      Offset(size.x / 2 + roadWidthBottom / 2, roadBottom),
      linePaint,
    );
    
    // Orta kesikli çizgiler
    for (int i = 0; i < 15; i++) {
      double t = (i * 0.08 + _lineOffset) % 1.2;
      if (t > 1) continue;
      
      double perspective = pow(t, 1.5).toDouble();
      double y = horizonY + (roadBottom - horizonY) * perspective;
      double lineWidth = 2 + perspective * 4;
      double xOffset = (centerX - size.x / 2) * (1 - perspective);
      
      if ((i % 2) == 0) {
        canvas.drawLine(
          Offset(size.x / 2 + xOffset, y),
          Offset(size.x / 2 + xOffset, y + 15 * perspective + 5),
          Paint()..color = Colors.yellow..strokeWidth = lineWidth,
        );
      }
    }
  }

  void _drawTrees(Canvas canvas) {
    List<_Tree> allTrees = [..._leftTrees.map((t) => t..isLeft = true), 
                           ..._rightTrees.map((t) => t..isLeft = false)];
    allTrees.sort((a, b) => b.z.compareTo(a.z));
    
    for (var tree in allTrees) {
      if (tree.z <= 0 || tree.z > 1.5) continue;
      _drawTree(canvas, tree);
    }
  }

  void _drawTree(Canvas canvas, _Tree tree) {
    double perspective = pow(tree.z, 1.2).toDouble();
    double y = horizonY + (roadBottom - horizonY) * (1 - perspective);
    double treeHeight = 30 + (1 - perspective) * 120;
    double treeWidth = treeHeight * 0.6;
    
    double roadEdge = tree.isLeft 
        ? size.x / 2 - (size.x * 0.45) * (1 - perspective * 0.5) - gameRef.playerX * size.x * 0.3 * perspective
        : size.x / 2 + (size.x * 0.45) * (1 - perspective * 0.5) - gameRef.playerX * size.x * 0.3 * perspective;
    
    double x = tree.isLeft ? roadEdge - treeWidth : roadEdge + treeWidth * 0.5;
    
    // Gövde
    canvas.drawRect(
      Rect.fromLTWH(x + treeWidth * 0.4, y - treeHeight * 0.3, treeWidth * 0.2, treeHeight * 0.3),
      Paint()..color = const Color(0xFF4A3728),
    );
    
    // Yapraklar (üçgen)
    final treePath = Path();
    treePath.moveTo(x + treeWidth / 2, y - treeHeight);
    treePath.lineTo(x, y - treeHeight * 0.2);
    treePath.lineTo(x + treeWidth, y - treeHeight * 0.2);
    treePath.close();
    canvas.drawPath(treePath, Paint()..color = const Color(0xFF1B4D1B));
  }


  void _drawBarriers(Canvas canvas) {
    for (double t = 0; t < 1; t += 0.05) {
      double perspective = pow(t, 1.5).toDouble();
      double y = horizonY + (roadBottom - horizonY) * perspective;
      double barrierHeight = 3 + perspective * 8;
      double xOffset = gameRef.playerX * size.x * 0.3 * (1 - perspective);
      
      double leftX = size.x / 2 - (size.x * 0.42) * (1 - perspective * 0.3) - xOffset;
      double rightX = size.x / 2 + (size.x * 0.42) * (1 - perspective * 0.3) - xOffset;
      
      // Sol bariyer
      canvas.drawRect(
        Rect.fromLTWH(leftX - 5, y - barrierHeight, 10, barrierHeight),
        Paint()..color = const Color(0xFF6B6B6B),
      );
      
      // Sağ bariyer
      canvas.drawRect(
        Rect.fromLTWH(rightX - 5, y - barrierHeight, 10, barrierHeight),
        Paint()..color = const Color(0xFF6B6B6B),
      );
    }
  }
}

class _Tree {
  double z;
  bool isLeft = true;
  _Tree({required this.z});
}
