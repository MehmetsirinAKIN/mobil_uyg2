import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/word_entry.dart';
import '../models/matching_game.dart';
import '../services/matching_game_service.dart';
import '../services/tts_service.dart';
import '../widgets/matching_game_result_widget.dart';

enum GameRound { englishTurkish, englishSynonym }

class MatchingGameScreen extends StatefulWidget {
  final List<WordEntry> wordEntries;
  final GameDifficulty difficulty;

  const MatchingGameScreen({
    super.key,
    required this.wordEntries,
    required this.difficulty,
  });

  @override
  State<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends State<MatchingGameScreen>
    with TickerProviderStateMixin {
  late MatchingGameService _gameService;
  late Timer _gameTimer;
  late ConfettiController _confettiController;
  late AnimationController _shakeController;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  
  // TTS servisi
  final TtsService _ttsService = TtsService();
  
  // Tur sistemi
  GameRound _currentRound = GameRound.englishTurkish;
  bool _showRoundTransition = false;
  
  // Oyun durumu
  int _totalScore = 0;
  int _totalMoves = 0;
  int _totalMatches = 0;
  int _timeElapsed = 0;
  int _streak = 0;
  int _maxStreak = 0;
  int _comboCount = 0;
  int _hintsRemaining = 3;
  bool _isGameCompleted = false;
  bool _isProcessing = false;
  
  // Kartlar
  List<_MatchingItem> _leftItems = [];
  List<_MatchingItem> _rightItems = [];
  List<WordEntry> _selectedWords = [];
  
  // Seçili kartlar
  int? _selectedLeftIndex;
  int? _selectedRightIndex;

  // Çizgi animasyonu için
  GlobalKey? _selectedLeftKey;
  GlobalKey? _selectedRightKey;
  final Map<int, GlobalKey> _leftKeys = {};
  final Map<int, GlobalKey> _rightKeys = {};
  
  // Motivasyon
  String? _motivationMessage;
  bool _showMotivation = false;
  MaterialColor _bgColor = Colors.indigo;
  
  // Zaman bonusu
  DateTime? _lastMatchTime;
  
  final List<String> _encourageMessages = [
    '🔥 Harika!', '⚡ Süper!', '🌟 Mükemmel!', '💪 Devam!',
    '🎯 İsabet!', '✨ Muhteşem!', '🚀 Uçuş!', '👏 Bravo!',
  ];

  @override
  void initState() {
    super.initState();
    _gameService = MatchingGameService();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_glowController);
    
    _selectWordsForGame();
    _initializeRound();
    _startGameTimer();
  }

  void _selectWordsForGame() {
    final wordsWithSynonyms = widget.wordEntries
        .where((w) => w.synonyms.isNotEmpty)
        .toList()..shuffle();
    _selectedWords = wordsWithSynonyms.take(widget.difficulty.pairs).toList();
    
    if (_selectedWords.length < widget.difficulty.pairs) {
      final remaining = widget.wordEntries
          .where((w) => !_selectedWords.contains(w))
          .toList()..shuffle();
      _selectedWords.addAll(remaining.take(widget.difficulty.pairs - _selectedWords.length));
    }
  }

  void _initializeRound() {
    _leftItems = [];
    _rightItems = [];
    _leftKeys.clear();
    _rightKeys.clear();
    _selectedLeftIndex = null;
    _selectedRightIndex = null;
    
    for (int i = 0; i < _selectedWords.length; i++) {
      final word = _selectedWords[i];
      _leftKeys[i] = GlobalKey();
      _rightKeys[i] = GlobalKey();
      
      if (_currentRound == GameRound.englishTurkish) {
        _leftItems.add(_MatchingItem(id: i, mainWord: word.englishWord, isMatched: false, isVisible: true));
        _rightItems.add(_MatchingItem(id: i, mainWord: word.turkishTranslation, isMatched: false, isVisible: true));
      } else {
        if (word.synonyms.isNotEmpty) {
          _leftItems.add(_MatchingItem(id: i, mainWord: word.englishWord, isMatched: false, isVisible: true));
          _rightItems.add(_MatchingItem(id: i, mainWord: word.synonyms.first, isMatched: false, isVisible: true));
        }
      }
    }
    
    _leftItems.shuffle();
    _rightItems.shuffle();
    
    // Arka plan rengini güncelle
    _bgColor = _currentRound == GameRound.englishTurkish ? Colors.indigo : Colors.teal;
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isGameCompleted) {
        setState(() => _timeElapsed++);
      }
    });
  }

  Future<void> _onLeftCardTapped(int index) async {
    if (_isProcessing || _leftItems[index].isMatched || !_leftItems[index].isVisible) return;
    HapticFeedback.selectionClick();
    
    // Kelimeyi sesli oku (sol taraf her zaman İngilizce)
    _ttsService.speak(_leftItems[index].mainWord);
    
    setState(() {
      _selectedLeftIndex = index;
      _selectedLeftKey = _leftKeys[index];
    });
    
    if (_selectedRightIndex != null) await _checkMatch();
  }

  Future<void> _onRightCardTapped(int index) async {
    if (_isProcessing || _rightItems[index].isMatched || !_rightItems[index].isVisible) return;
    HapticFeedback.selectionClick();
    
    // Sağ taraf: 1. turda Türkçe (okuma), 2. turda İngilizce synonym (oku)
    if (_currentRound == GameRound.englishSynonym) {
      _ttsService.speak(_rightItems[index].mainWord);
    }
    
    setState(() {
      _selectedRightIndex = index;
      _selectedRightKey = _rightKeys[index];
    });
    
    if (_selectedLeftIndex != null) await _checkMatch();
  }

  Future<void> _checkMatch() async {
    if (_selectedLeftIndex == null || _selectedRightIndex == null) return;
    
    setState(() => _isProcessing = true);
    
    final leftItem = _leftItems[_selectedLeftIndex!];
    final rightItem = _rightItems[_selectedRightIndex!];
    final isMatch = leftItem.id == rightItem.id;
    
    if (isMatch) {
      await _handleCorrectMatch();
    } else {
      await _handleWrongMatch();
    }
    
    setState(() => _isProcessing = false);
  }

  Future<void> _handleCorrectMatch() async {
    HapticFeedback.mediumImpact();
    _confettiController.play();
    
    // Zaman bonusu hesapla
    int timeBonus = 0;
    if (_lastMatchTime != null) {
      final diff = DateTime.now().difference(_lastMatchTime!).inSeconds;
      if (diff < 3) timeBonus = 50;
      else if (diff < 5) timeBonus = 25;
    }
    _lastMatchTime = DateTime.now();
    
    _comboCount++;
    _totalMatches++;
    _totalMoves++;
    _streak++;
    if (_streak > _maxStreak) _maxStreak = _streak;
    
    // Skor hesapla
    int scoreGain = 100 + (_comboCount * 25) + timeBonus;
    if (_comboCount >= 3) scoreGain += 50;
    if (_comboCount >= 5) scoreGain += 100;
    _totalScore += scoreGain;
    
    // Arka plan rengini combo'ya göre değiştir
    if (_comboCount >= 5) {
      _bgColor = Colors.amber;
    } else if (_comboCount >= 3) {
      _bgColor = Colors.orange;
    }
    
    _showMotivationMessage(timeBonus > 0);
    
    // Kartları eşleşti olarak işaretle ve animasyonla kaybet
    final leftIdx = _selectedLeftIndex!;
    final rightIdx = _selectedRightIndex!;
    
    setState(() {
      _leftItems[leftIdx] = _leftItems[leftIdx].copyWith(isMatched: true);
      _rightItems[rightIdx] = _rightItems[rightIdx].copyWith(isMatched: true);
      _selectedLeftIndex = null;
      _selectedRightIndex = null;
    });
    
    // Kısa bekleyip kartları gizle
    await Future.delayed(const Duration(milliseconds: 400));
    
    setState(() {
      _leftItems[leftIdx] = _leftItems[leftIdx].copyWith(isVisible: false);
      _rightItems[rightIdx] = _rightItems[rightIdx].copyWith(isVisible: false);
    });
    
    // Tur tamamlandı mı?
    final visibleLeft = _leftItems.where((i) => i.isVisible).length;
    if (visibleLeft == 0) {
      await Future.delayed(const Duration(milliseconds: 500));
      await _handleRoundComplete();
    }
  }

  Future<void> _handleWrongMatch() async {
    HapticFeedback.heavyImpact();
    _shakeController.forward(from: 0);
    
    _comboCount = 0;
    _streak = 0;
    _totalMoves++;
    
    // Arka plan rengini sıfırla
    _bgColor = _currentRound == GameRound.englishTurkish ? Colors.indigo : Colors.teal;
    
    setState(() {
      _motivationMessage = '❌ Tekrar dene!';
      _showMotivation = true;
    });
    
    await Future.delayed(const Duration(milliseconds: 600));
    
    setState(() {
      _selectedLeftIndex = null;
      _selectedRightIndex = null;
      _showMotivation = false;
    });
  }

  void _showMotivationMessage(bool hasTimeBonus) {
    String message;
    if (_comboCount >= 5) {
      message = '🏆 ${_comboCount}x SÜPER COMBO! 🏆';
    } else if (_comboCount >= 2) {
      message = ['🔥🔥 2x Combo!', '⚡⚡⚡ 3x Combo!', '🌟🌟🌟🌟 4x Combo!'][math.min(_comboCount - 2, 2)];
    } else {
      message = _encourageMessages[math.Random().nextInt(_encourageMessages.length)];
    }
    
    if (hasTimeBonus) message += ' ⏱️+Bonus!';
    
    setState(() {
      _motivationMessage = message;
      _showMotivation = true;
    });
    
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _showMotivation = false);
    });
  }

  Future<void> _handleRoundComplete() async {
    if (_currentRound == GameRound.englishTurkish) {
      setState(() => _showRoundTransition = true);
      await Future.delayed(const Duration(seconds: 2));
      
      setState(() {
        _currentRound = GameRound.englishSynonym;
        _showRoundTransition = false;
        _comboCount = 0;
      });
      _initializeRound();
    } else {
      setState(() => _isGameCompleted = true);
      _gameTimer.cancel();
      HapticFeedback.heavyImpact();
      _confettiController.play();
      
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) _showGameResult();
    }
  }

  void _useHint() {
    if (_hintsRemaining <= 0 || _isProcessing) return;
    
    HapticFeedback.selectionClick();
    
    // Eşleşmemiş bir çift bul
    for (int i = 0; i < _leftItems.length; i++) {
      if (_leftItems[i].isVisible && !_leftItems[i].isMatched) {
        final matchingRight = _rightItems.indexWhere(
          (r) => r.id == _leftItems[i].id && r.isVisible && !r.isMatched
        );
        
        if (matchingRight != -1) {
          setState(() {
            _selectedLeftIndex = i;
            _selectedRightIndex = matchingRight;
            _hintsRemaining--;
          });
          
          // 1 saniye sonra eşleştir
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) _checkMatch();
          });
          break;
        }
      }
    }
  }

  void _showGameResult() {
    final gameState = MatchingGameState(
      cards: [],
      score: _totalScore,
      moves: _totalMoves,
      matches: _totalMatches,
      timeElapsed: _timeElapsed,
      isGameCompleted: true,
      streak: _streak,
      maxStreak: _maxStreak,
    );
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => MatchingGameResultWidget(
        gameState: gameState,
        difficulty: widget.difficulty,
        onPlayAgain: _restartGame,
        onExit: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _restartGame() {
    Navigator.of(context).pop();
    _gameTimer.cancel();
    setState(() {
      _currentRound = GameRound.englishTurkish;
      _totalScore = 0;
      _totalMoves = 0;
      _totalMatches = 0;
      _timeElapsed = 0;
      _streak = 0;
      _maxStreak = 0;
      _isGameCompleted = false;
      _comboCount = 0;
      _hintsRemaining = 3;
      _bgColor = Colors.indigo;
    });
    _selectWordsForGame();
    _initializeRound();
    _startGameTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animasyonlu arka plan
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _bgColor.shade100,
                  _bgColor.shade50,
                  Colors.white,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  _buildRoundIndicator(),
                  _buildStats(),
                  _buildMotivationBanner(),
                  Expanded(child: _buildGameArea()),
                ],
              ),
            ),
          ),
          
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: math.pi / 2,
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.1,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
          
          // Tur geçiş ekranı
          if (_showRoundTransition) _buildRoundTransition(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _buildIconButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Kelime Eşleştir',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _bgColor.shade800),
            ),
          ),
          // İpucu butonu
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: _hintsRemaining > 0 ? Colors.amber : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: _hintsRemaining > 0 ? _useHint : null,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: Colors.white, size: 18),
                    const SizedBox(width: 4),
                    Text('$_hintsRemaining', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          _buildIconButton(Icons.refresh, _restartGame),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: _bgColor.shade600),
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(),
      ),
    );
  }

  Widget _buildRoundIndicator() {
    final isRound1 = _currentRound == GameRound.englishTurkish;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(child: _buildRoundChip('1', 'EN → TR', isRound1, Colors.indigo)),
          const SizedBox(width: 6),
          Expanded(child: _buildRoundChip('2', 'Synonym', !isRound1, Colors.teal)),
        ],
      ),
    );
  }

  Widget _buildRoundChip(String num, String label, bool isActive, MaterialColor color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        gradient: isActive ? LinearGradient(colors: [color.shade400, color.shade600]) : null,
        color: isActive ? null : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isActive ? Colors.transparent : color.shade200),
        boxShadow: isActive ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))] : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 22, height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? Colors.white.withOpacity(0.3) : color.shade100,
            ),
            child: Center(
              child: Text(num, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isActive ? Colors.white : color)),
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isActive ? Colors.white : color.shade400)),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final progress = _leftItems.isEmpty ? 0.0 : _leftItems.where((i) => !i.isVisible).length / _leftItems.length;
    
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(Icons.stars, '$_totalScore', 'Puan', Colors.amber),
              _buildStatItem(Icons.timer, _formatTime(_timeElapsed), 'Süre', Colors.blue),
              _buildStatItem(Icons.local_fire_department, '$_streak', 'Seri', Colors.deepOrange),
              _buildStatItem(Icons.bolt, '${_comboCount}x', 'Combo', Colors.purple),
            ],
          ),
          const SizedBox(height: 10),
          // İlerleme çubuğu
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 8,
                width: MediaQuery.of(context).size.width * 0.85 * progress,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_bgColor.shade400, _bgColor.shade600]),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey.shade500)),
      ],
    );
  }

  Widget _buildMotivationBanner() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: _showMotivation ? 40 : 0,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: _showMotivation ? 1 : 0,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.amber.shade400, Colors.orange.shade400]),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Center(
            child: Text(_motivationMessage ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildGameArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Expanded(child: _buildWordColumn(isLeft: true)),
          const SizedBox(width: 8),
          Expanded(child: _buildWordColumn(isLeft: false)),
        ],
      ),
    );
  }

  Widget _buildWordColumn({required bool isLeft}) {
    final items = isLeft ? _leftItems : _rightItems;
    final selectedIndex = isLeft ? _selectedLeftIndex : _selectedRightIndex;
    final onTap = isLeft ? _onLeftCardTapped : _onRightCardTapped;
    final keys = isLeft ? _leftKeys : _rightKeys;
    
    final isRound1 = _currentRound == GameRound.englishTurkish;
    List<Color> headerColors = isLeft
        ? (isRound1 ? [Colors.indigo.shade400, Colors.indigo.shade600] : [Colors.teal.shade400, Colors.teal.shade600])
        : (isRound1 ? [Colors.orange.shade400, Colors.deepOrange.shade400] : [Colors.cyan.shade400, Colors.cyan.shade600]);
    
    String title = isLeft ? 'English' : (isRound1 ? 'Türkçe' : 'Synonym');
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: headerColors),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: headerColors[0].withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isLeft ? Icons.language : (isRound1 ? Icons.translate : Icons.sync_alt), size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              if (!item.isVisible) return const SizedBox(height: 42);
              
              final isSelected = index == selectedIndex;
              final isWrong = _isProcessing && isSelected && !item.isMatched;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: AnimatedBuilder(
                  animation: _shakeController,
                  builder: (context, child) {
                    double offset = 0;
                    if (isWrong) {
                      offset = math.sin(_shakeController.value * math.pi * 4) * 8;
                    }
                    return Transform.translate(
                      offset: Offset(offset, 0),
                      child: child,
                    );
                  },
                  child: _buildWordCard(
                    key: keys[index],
                    item: item,
                    isSelected: isSelected,
                    isWrong: isWrong,
                    onTap: () => onTap(index),
                    isLeft: isLeft,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWordCard({
    Key? key,
    required _MatchingItem item,
    required bool isSelected,
    required bool isWrong,
    required VoidCallback onTap,
    required bool isLeft,
  }) {
    final isRound1 = _currentRound == GameRound.englishTurkish;
    
    List<Color> gradientColors;
    Color shadowColor;
    double elevation = 3;
    
    if (item.isMatched) {
      gradientColors = [Colors.green.shade400, Colors.teal.shade400];
      shadowColor = Colors.green.withOpacity(0.4);
    } else if (isWrong) {
      gradientColors = [Colors.red.shade400, Colors.red.shade600];
      shadowColor = Colors.red.withOpacity(0.4);
    } else if (isSelected) {
      gradientColors = isLeft
          ? (isRound1 ? [Colors.indigo.shade500, Colors.indigo.shade700] : [Colors.teal.shade500, Colors.teal.shade700])
          : (isRound1 ? [Colors.orange.shade500, Colors.deepOrange.shade500] : [Colors.cyan.shade500, Colors.cyan.shade700]);
      shadowColor = gradientColors[0].withOpacity(0.5);
      elevation = 6;
    } else {
      gradientColors = [Colors.white, Colors.grey.shade50];
      shadowColor = Colors.black.withOpacity(0.08);
    }
    
    final isDark = item.isMatched || isSelected || isWrong;
    
    return AnimatedScale(
      scale: isSelected ? 1.03 : (item.isMatched ? 0.95 : 1.0),
      duration: const Duration(milliseconds: 150),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: item.isMatched ? 0.7 : 1.0,
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              key: key,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradientColors),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: shadowColor, blurRadius: elevation * 2, offset: Offset(0, elevation)),
                  if (isSelected)
                    BoxShadow(
                      color: gradientColors[0].withOpacity(0.3 + _glowAnimation.value * 0.2),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: child,
            );
          },
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: item.isMatched || _isProcessing ? null : onTap,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.mainWord,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.grey.shade800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.isMatched)
                      const Icon(Icons.check_circle, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoundTransition() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.teal.shade400, Colors.cyan.shade400]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration, size: 50, color: Colors.white),
              const SizedBox(height: 12),
              const Text('🎉 1. Tur Tamamlandı!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              const Text('Şimdi eş anlamlıları eşleştir!', style: TextStyle(fontSize: 15, color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _gameTimer.cancel();
    _confettiController.dispose();
    _shakeController.dispose();
    _glowController.dispose();
    super.dispose();
  }
}

class _MatchingItem {
  final int id;
  final String mainWord;
  final bool isMatched;
  final bool isVisible;
  
  _MatchingItem({required this.id, required this.mainWord, required this.isMatched, required this.isVisible});
  
  _MatchingItem copyWith({bool? isMatched, bool? isVisible}) {
    return _MatchingItem(id: id, mainWord: mainWord, isMatched: isMatched ?? this.isMatched, isVisible: isVisible ?? this.isVisible);
  }
}
