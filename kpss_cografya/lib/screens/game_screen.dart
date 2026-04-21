import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/geographic_data.dart';
import '../services/data_service.dart';
import '../services/game_service.dart';
import '../widgets/map_selector.dart';

class GameScreen extends StatefulWidget {
  final String gameMode;
  final String title;

  const GameScreen({
    super.key,
    required this.gameMode,
    required this.title,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final DataService _dataService = DataService();
  final GameService _gameService = GameService();
  
  dynamic _currentTarget;
  bool _isLoading = true;
  bool _showResult = false;
  GameResult? _lastResult;
  int _questionCount = 0;
  final int _maxQuestions = 10;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  Future<void> _initGame() async {
    _gameService.startGame(widget.gameMode);
    await _loadNextQuestion();
  }

  Future<void> _loadNextQuestion() async {
    if (_questionCount >= _maxQuestions) {
      _endGame();
      return;
    }

    setState(() {
      _isLoading = true;
      _showResult = false;
    });

    try {
      switch (widget.gameMode) {
        case 'cities':
          final cities = await _dataService.getCities();
          _currentTarget = _dataService.getRandomItem(cities);
          break;
        case 'mountains':
          final mountains = await _dataService.getMountains();
          _currentTarget = _dataService.getRandomItem(mountains);
          break;
        case 'rivers':
          final rivers = await _dataService.getRivers();
          _currentTarget = _dataService.getRandomItem(rivers);
          break;
        case 'lakes':
          final lakes = await _dataService.getLakes();
          _currentTarget = _dataService.getRandomItem(lakes);
          break;
        case 'plateaus':
          final plateaus = await _dataService.getPlateaus();
          _currentTarget = _dataService.getRandomItem(plateaus);
          break;
        case 'plains':
          final plains = await _dataService.getPlains();
          _currentTarget = _dataService.getRandomItem(plains);
          break;
      }
      
      _questionCount++;
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onMapTap(double latitude, double longitude) {
    if (_currentTarget == null || _showResult) return;

    double targetLat = 0, targetLon = 0;
    
    if (_currentTarget is City) {
      targetLat = (_currentTarget as City).latitude;
      targetLon = (_currentTarget as City).longitude;
    } else if (_currentTarget is Mountain) {
      targetLat = (_currentTarget as Mountain).latitude;
      targetLon = (_currentTarget as Mountain).longitude;
    } else if (_currentTarget is Lake) {
      targetLat = (_currentTarget as Lake).latitude;
      targetLon = (_currentTarget as Lake).longitude;
    } else if (_currentTarget is Plateau) {
      targetLat = (_currentTarget as Plateau).latitude;
      targetLon = (_currentTarget as Plateau).longitude;
    } else if (_currentTarget is Plain) {
      targetLat = (_currentTarget as Plain).latitude;
      targetLon = (_currentTarget as Plain).longitude;
    }

    final result = _gameService.evaluateAnswer(targetLat, targetLon, latitude, longitude);
    
    setState(() {
      _lastResult = result;
      _showResult = true;
    });
  }

  void _nextQuestion() {
    _loadNextQuestion();
  }

  void _endGame() {
    _gameService.endGame();
    Navigator.of(context).pop();
  }

  String _getTargetName() {
    if (_currentTarget == null) return '';
    
    if (_currentTarget is City) return (_currentTarget as City).name;
    if (_currentTarget is Mountain) return (_currentTarget as Mountain).name;
    if (_currentTarget is River) return (_currentTarget as River).name;
    if (_currentTarget is Lake) return (_currentTarget as Lake).name;
    if (_currentTarget is Plateau) return (_currentTarget as Plateau).name;
    if (_currentTarget is Plain) return (_currentTarget as Plain).name;
    
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                'Skor: ${_gameService.currentScore}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Soru alanı
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Column(
                    children: [
                      Text(
                        'Soru $_questionCount/$_maxQuestions',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_getTargetName()} nerede?',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                // Harita alanı
                Expanded(
                  child: MapSelector(
                    onTap: _onMapTap,
                    showResult: _showResult,
                    targetLocation: _currentTarget != null ? _getTargetLocation() : null,
                    gameMode: widget.gameMode,
                  ),
                ),
                
                // Sonuç alanı
                if (_showResult && _lastResult != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: _lastResult!.isCorrect ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    child: Column(
                      children: [
                        Text(
                          _lastResult!.category,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _lastResult!.isCorrect ? Colors.green : Colors.red,
                          ),
                        ),
                        Text(
                          'Mesafe: ${_lastResult!.distance.toStringAsFixed(0)} km',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                        Text(
                          'Puan: ${_lastResult!.points}',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _questionCount >= _maxQuestions ? _endGame : _nextQuestion,
                          child: Text(_questionCount >= _maxQuestions ? 'Oyunu Bitir' : 'Sonraki Soru'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Map<String, double>? _getTargetLocation() {
    if (_currentTarget == null) return null;
    
    double lat = 0, lon = 0;
    
    if (_currentTarget is City) {
      lat = (_currentTarget as City).latitude;
      lon = (_currentTarget as City).longitude;
    } else if (_currentTarget is Mountain) {
      lat = (_currentTarget as Mountain).latitude;
      lon = (_currentTarget as Mountain).longitude;
    } else if (_currentTarget is Lake) {
      lat = (_currentTarget as Lake).latitude;
      lon = (_currentTarget as Lake).longitude;
    } else if (_currentTarget is Plateau) {
      lat = (_currentTarget as Plateau).latitude;
      lon = (_currentTarget as Plateau).longitude;
    } else if (_currentTarget is Plain) {
      lat = (_currentTarget as Plain).latitude;
      lon = (_currentTarget as Plain).longitude;
    }
    
    return {'lat': lat, 'lon': lon};
  }
}