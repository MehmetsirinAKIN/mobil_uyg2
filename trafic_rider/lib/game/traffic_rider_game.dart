import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'components/perspective_road.dart';
import 'components/cockpit.dart';
import 'components/traffic_vehicle.dart';
import 'components/game_hud.dart';

class TrafficRiderGame extends FlameGame with HasCollisionDetection {
  final Function(int) onGameOver;
  
  late Cockpit cockpit;
  late GameHud hud;
  late PerspectiveRoad road;
  
  double playerX = 0; // -1 to 1 (sol-sağ)
  bool _movingLeft = false;
  bool _movingRight = false;
  bool isGameOver = false;
  
  int score = 0;
  double speed = 20; // km/h
  double distance = 0; // km
  double maxSpeed = 200;
  
  double _carSpawnTimer = 0;
  final Random _random = Random();
  
  final List<TrafficVehicle> vehicles = [];

  TrafficRiderGame({required this.onGameOver});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    road = PerspectiveRoad();
    add(road);
    
    cockpit = Cockpit();
    add(cockpit);
    
    hud = GameHud();
    add(hud);
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (isGameOver) return;
    
    // Hız artışı
    if (speed < maxSpeed) {
      speed += dt * 5;
    }
    
    // Mesafe
    distance += (speed / 3600) * dt;
    
    // Hareket
    if (_movingLeft) {
      playerX -= 1.5 * dt;
    }
    if (_movingRight) {
      playerX += 1.5 * dt;
    }
    playerX = playerX.clamp(-0.8, 0.8);
    
    // Araç spawn
    _carSpawnTimer += dt;
    double spawnInterval = 2.0 - (speed / 200);
    if (_carSpawnTimer > spawnInterval.clamp(0.8, 2.0)) {
      _carSpawnTimer = 0;
      _spawnVehicle();
    }
    
    // Skor
    score = (distance * 100).toInt();
  }

  void _spawnVehicle() {
    double laneX = (_random.nextDouble() * 1.6) - 0.8;
    bool oncoming = _random.nextBool();
    
    final vehicle = TrafficVehicle(
      laneX: laneX,
      isOncoming: oncoming,
      vehicleSpeed: oncoming ? speed + 40 : speed * 0.6,
    );
    vehicles.add(vehicle);
    add(vehicle);
  }

  void moveLeft(bool moving) => _movingLeft = moving;
  void moveRight(bool moving) => _movingRight = moving;

  void gameOver() {
    if (isGameOver) return;
    isGameOver = true;
    pauseEngine();
    onGameOver(score);
  }
  
  void removeVehicle(TrafficVehicle v) {
    vehicles.remove(v);
  }
}
