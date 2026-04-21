import 'package:shared_preferences/shared_preferences.dart';
import 'distance_service.dart';

class GameService {
  static final GameService _instance = GameService._internal();
  factory GameService() => _instance;
  GameService._internal();

  // Oyun durumu
  int _currentScore = 0;
  int _totalScore = 0;
  int _level = 1;
  int _questionsAnswered = 0;
  int _correctAnswers = 0;
  String _currentGameMode = '';

  // Getters
  int get currentScore => _currentScore;
  int get totalScore => _totalScore;
  int get level => _level;
  int get questionsAnswered => _questionsAnswered;
  int get correctAnswers => _correctAnswers;
  String get currentGameMode => _currentGameMode;
  double get accuracy => _questionsAnswered > 0 ? (_correctAnswers / _questionsAnswered) * 100 : 0;

  // Oyun başlat
  void startGame(String gameMode) {
    _currentGameMode = gameMode;
    _currentScore = 0;
    _questionsAnswered = 0;
    _correctAnswers = 0;
  }

  // Cevap değerlendir
  GameResult evaluateAnswer(double targetLat, double targetLon, double guessLat, double guessLon) {
    _questionsAnswered++;
    
    double distance = DistanceService.calculateDistance(targetLat, targetLon, guessLat, guessLon);
    int points = DistanceService.calculateScore(distance);
    String category = DistanceService.getDistanceCategory(distance);
    
    _currentScore += points;
    
    if (points >= 60) {
      _correctAnswers++;
    }
    
    return GameResult(
      distance: distance,
      points: points,
      category: category,
      isCorrect: points >= 60,
    );
  }

  // Seviye kontrolü
  void checkLevelUp() {
    int requiredScore = _level * 500;
    if (_currentScore >= requiredScore) {
      _level++;
      _saveProgress();
    }
  }

  // Oyun bitir
  Future<void> endGame() async {
    _totalScore += _currentScore;
    await _saveProgress();
  }

  // İlerlemeyi kaydet
  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_score', _totalScore);
    await prefs.setInt('level', _level);
    await prefs.setInt('${_currentGameMode}_best_score', 
        max(prefs.getInt('${_currentGameMode}_best_score') ?? 0, _currentScore));
  }

  // İlerlemeyi yükle
  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    _totalScore = prefs.getInt('total_score') ?? 0;
    _level = prefs.getInt('level') ?? 1;
  }

  // En iyi skoru al
  Future<int> getBestScore(String gameMode) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('${gameMode}_best_score') ?? 0;
  }

  // Sıfırla
  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _totalScore = 0;
    _level = 1;
    _currentScore = 0;
    _questionsAnswered = 0;
    _correctAnswers = 0;
  }

  int max(int a, int b) => a > b ? a : b;
}

class GameResult {
  final double distance;
  final int points;
  final String category;
  final bool isCorrect;

  GameResult({
    required this.distance,
    required this.points,
    required this.category,
    required this.isCorrect,
  });
}