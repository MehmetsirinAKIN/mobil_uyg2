import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/word_entry.dart';
import '../services/tts_service.dart';

enum ClusterDifficulty {
  easy(groupCount: 3, name: 'Kolay', color: Colors.green),
  medium(groupCount: 5, name: 'Orta', color: Colors.orange),
  hard(groupCount: 7, name: 'Zor', color: Colors.red),
  expert(groupCount: 9, name: 'Uzman', color: Colors.purple);

  const ClusterDifficulty({
    required this.groupCount,
    required this.name,
    required this.color,
  });

  final int groupCount;
  final String name;
  final MaterialColor color;
}

class WordClusterGameScreen extends StatefulWidget {
  final List<WordEntry> wordEntries;

  const WordClusterGameScreen({
    super.key,
    required this.wordEntries,
  });

  @override
  State<WordClusterGameScreen> createState() => _WordClusterGameScreenState();
}

class _WordClusterGameScreenState extends State<WordClusterGameScreen>
    with TickerProviderStateMixin {
  // Aşama sistemi
  ClusterDifficulty _currentDifficulty = ClusterDifficulty.easy;
  bool _showLevelTransition = false;
  bool _showDifficultySelect = true;
  
  // Oyun verileri
  List<_WordBubble> _bubbles = [];
  List<_WordGroup> _groups = [];
  List<_CompletedCluster> _completedClusters = [];
  
  // Seçili balonlar
  final Set<int> _selectedBubbleIds = {};
  
  // Oyun durumu
  int _score = 0;
  int _moves = 0;
  int _completedGroups = 0;
  int _timeElapsed = 0;
  int _streak = 0;
  int _maxStreak = 0;
  bool _isGameCompleted = false;
  Timer? _gameTimer;
  
  // TTS servisi
  final TtsService _ttsService = TtsService();

  // Animasyon
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _mergeController;
  
  // Motivasyon
  String? _feedbackMessage;
  Color _feedbackColor = Colors.green;
  bool _showFeedback = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _mergeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  void _startGame(ClusterDifficulty difficulty) {
    setState(() {
      _currentDifficulty = difficulty;
      _showDifficultySelect = false;
    });
    _initializeLevel();
    _startTimer();
  }

  void _initializeLevel() {
    _bubbles = [];
    _groups = [];
    _completedClusters = [];
    _selectedBubbleIds.clear();
    _completedGroups = 0;
    
    // Eş anlamlısı olan kelimeleri filtrele ve HER ZAMAN karıştır
    final wordsWithSynonyms = widget.wordEntries
        .where((w) => w.synonyms.isNotEmpty)
        .toList()
      ..shuffle(); // Her seviyede random kelimeler
    
    // Zorluk seviyesine göre kelime seç
    final selectedWords = wordsWithSynonyms.take(_currentDifficulty.groupCount).toList();
    
    // Her kelime için grup oluştur
    int bubbleId = 0;
    for (int groupId = 0; groupId < selectedWords.length; groupId++) {
      final word = selectedWords[groupId];
      final groupColor = _getGroupColor(groupId);
      
      // TÜM eş anlamlıları dahil et
      final synonymCount = word.synonyms.length;
      
      _groups.add(_WordGroup(
        id: groupId,
        mainWord: word.englishWord,
        turkishMeaning: word.turkishTranslation,
        color: groupColor,
        memberCount: 1 + synonymCount, // Ana kelime + tüm eş anlamlılar
      ));
      
      // Ana kelime balonu
      _bubbles.add(_WordBubble(
        id: bubbleId++,
        groupId: groupId,
        word: word.englishWord,
        isMainWord: true,
      ));
      
      // TÜM eş anlamlı balonları
      for (int i = 0; i < synonymCount; i++) {
        _bubbles.add(_WordBubble(
          id: bubbleId++,
          groupId: groupId,
          word: word.synonyms[i],
          isMainWord: false,
        ));
      }
    }
    
    _bubbles.shuffle();
    _assignRandomPositions();
  }

  void _assignRandomPositions() {
    final random = math.Random();
    for (int i = 0; i < _bubbles.length; i++) {
      _bubbles[i] = _bubbles[i].copyWith(
        x: 0.05 + random.nextDouble() * 0.65,
        y: 0.05 + random.nextDouble() * 0.75,
      );
    }
  }

  Color _getGroupColor(int index) {
    final colors = [
      Colors.blue.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.pink.shade400,
      Colors.teal.shade400,
      Colors.red.shade400,
      Colors.indigo.shade400,
      Colors.amber.shade600,
    ];
    return colors[index % colors.length];
  }

  void _startTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isGameCompleted && !_showDifficultySelect) {
        setState(() => _timeElapsed++);
      }
    });
  }

  void _onBubbleTap(int bubbleId) {
    if (_isGameCompleted) return;
    
    final bubble = _bubbles.firstWhere((b) => b.id == bubbleId);
    if (bubble.isCompleted) return;
    
    HapticFeedback.selectionClick();
    
    // Kelimeyi sesli oku
    _ttsService.speak(bubble.word);
    
    setState(() {
      if (_selectedBubbleIds.contains(bubbleId)) {
        _selectedBubbleIds.remove(bubbleId);
      } else {
        _selectedBubbleIds.add(bubbleId);
      }
    });
    
    if (_selectedBubbleIds.length >= 2) {
      _checkSelection();
    }
  }

  void _checkSelection() {
    final selectedBubbles = _bubbles
        .where((b) => _selectedBubbleIds.contains(b.id))
        .toList();
    
    final groupIds = selectedBubbles.map((b) => b.groupId).toSet();
    
    if (groupIds.length == 1) {
      final groupId = groupIds.first;
      final group = _groups.firstWhere((g) => g.id == groupId);
      final groupBubbles = _bubbles.where((b) => b.groupId == groupId && !b.isCompleted).toList();
      
      if (selectedBubbles.length == groupBubbles.length) {
        _completeGroup(groupId);
      }
    } else if (_selectedBubbleIds.length > 2) {
      _showWrongSelection();
    }
  }

  void _completeGroup(int groupId) {
    HapticFeedback.mediumImpact();
    
    final group = _groups.firstWhere((g) => g.id == groupId);
    final groupBubbles = _bubbles.where((b) => b.groupId == groupId).toList();
    
    // Birleşme noktasını hesapla (seçili balonların ortası)
    double centerX = 0, centerY = 0;
    for (var b in groupBubbles) {
      centerX += b.x;
      centerY += b.y;
    }
    centerX /= groupBubbles.length;
    centerY /= groupBubbles.length;
    
    setState(() {
      // Birleşmiş küme oluştur
      _completedClusters.add(_CompletedCluster(
        groupId: groupId,
        mainWord: group.mainWord,
        turkishMeaning: group.turkishMeaning,
        color: group.color,
        x: centerX,
        y: centerY,
        words: groupBubbles.map((b) => b.word).toList(),
      ));
      
      // Tamamlanan balonları listeden kaldır (arkada kalmasınlar)
      _bubbles.removeWhere((b) => b.groupId == groupId);
      
      _selectedBubbleIds.clear();
      _completedGroups++;
      _moves++;
      _streak++;
      if (_streak > _maxStreak) _maxStreak = _streak;
      
      // Skor hesapla
      int scoreGain = 100 + (_streak * 25);
      if (_currentDifficulty == ClusterDifficulty.hard) scoreGain += 50;
      if (_currentDifficulty == ClusterDifficulty.expert) scoreGain += 100;
      _score += scoreGain;
      
      _feedbackMessage = '✨ ${group.mainWord} = ${group.turkishMeaning}';
      _feedbackColor = group.color;
      _showFeedback = true;
    });
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _showFeedback = false);
    });
    
    // Seviye tamamlandı mı?
    if (_completedGroups == _groups.length) {
      _levelCompleted();
    }
  }

  void _showWrongSelection() {
    HapticFeedback.lightImpact();
    
    setState(() {
      _selectedBubbleIds.clear();
      _moves++;
      _streak = 0;
      
      _feedbackMessage = '❌ Farklı gruplar! Tekrar dene';
      _feedbackColor = Colors.red;
      _showFeedback = true;
    });
    
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _showFeedback = false);
    });
  }

  void _levelCompleted() {
    HapticFeedback.heavyImpact();
    
    // Sonraki seviye var mı?
    final nextDifficulty = _getNextDifficulty();
    
    if (nextDifficulty != null) {
      // Sonraki seviyeye geçiş
      setState(() => _showLevelTransition = true);
      
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _currentDifficulty = nextDifficulty;
            _showLevelTransition = false;
          });
          _initializeLevel();
        }
      });
    } else {
      // Oyun tamamlandı
      setState(() => _isGameCompleted = true);
      _gameTimer?.cancel();
      
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _showFinalResultDialog();
      });
    }
  }

  ClusterDifficulty? _getNextDifficulty() {
    switch (_currentDifficulty) {
      case ClusterDifficulty.easy:
        return ClusterDifficulty.medium;
      case ClusterDifficulty.medium:
        return ClusterDifficulty.hard;
      case ClusterDifficulty.hard:
        return ClusterDifficulty.expert;
      case ClusterDifficulty.expert:
        return null;
    }
  }

  void _showFinalResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            const Text('🏆', style: TextStyle(fontSize: 50)),
            const SizedBox(height: 8),
            const Text('Tüm Seviyeler Tamamlandı!', 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildResultRow(Icons.stars, 'Toplam Puan', '$_score', Colors.amber),
            _buildResultRow(Icons.timer, 'Toplam Süre', _formatTime(_timeElapsed), Colors.blue),
            _buildResultRow(Icons.touch_app, 'Toplam Hamle', '$_moves', Colors.purple),
            _buildResultRow(Icons.local_fire_department, 'Max Seri', '$_maxStreak', Colors.orange),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Çıkış'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _restartGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Baştan Başla', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _restartGame() {
    _gameTimer?.cancel();
    setState(() {
      _score = 0;
      _moves = 0;
      _timeElapsed = 0;
      _streak = 0;
      _maxStreak = 0;
      _isGameCompleted = false;
      _showDifficultySelect = true;
    });
  }

  Widget _buildResultRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showDifficultySelect) {
      return _buildDifficultySelectScreen();
    }
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _currentDifficulty.color.shade100,
              Colors.purple.shade50,
              Colors.pink.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildHeader(),
                  _buildLevelIndicator(),
                  _buildStats(),
                  _buildFeedbackBanner(),
                  _buildGroupHints(),
                  Expanded(child: _buildGameArea()),
                  _buildBottomInfo(),
                ],
              ),
              if (_showLevelTransition) _buildLevelTransition(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultySelectScreen() {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.indigo.shade100, Colors.purple.shade50, Colors.pink.shade50],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _buildIconButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                    const SizedBox(width: 16),
                    Text(
                      '🎯 Kelime Toplama',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo.shade800),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Text('Zorluk Seviyesi Seç', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('Her seviyeyi tamamlayarak ilerle!', style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 32),
              ...ClusterDifficulty.values.map((d) => _buildDifficultyCard(d)),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyCard(ClusterDifficulty difficulty) {
    final hasEnoughWords = widget.wordEntries
        .where((w) => w.synonyms.isNotEmpty)
        .length >= difficulty.groupCount;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      child: Material(
        color: hasEnoughWords ? Colors.white : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: hasEnoughWords ? () => _startGame(difficulty) : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: difficulty.color.shade300, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: difficulty.color.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${difficulty.groupCount}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: difficulty.color.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        difficulty.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: hasEnoughWords ? Colors.black87 : Colors.grey,
                        ),
                      ),
                      Text(
                        '${difficulty.groupCount} kelime grubu',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(
                  hasEnoughWords ? Icons.play_circle_fill : Icons.lock,
                  color: hasEnoughWords ? difficulty.color : Colors.grey,
                  size: 32,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelTransition() {
    final nextDifficulty = _getNextDifficulty();
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [nextDifficulty!.color.shade400, nextDifficulty.color.shade600],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: nextDifficulty.color.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration, size: 60, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                '🎉 ${_currentDifficulty.name} Seviye Tamamlandı!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Sonraki: ${nextDifficulty.name} (${nextDifficulty.groupCount} grup)',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildIconButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '🎯 Kelime Toplama',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo.shade800),
            ),
          ),
          _buildIconButton(Icons.refresh, () {
            _gameTimer?.cancel();
            setState(() {
              _initializeLevel();
              _startTimer();
            });
          }),
        ],
      ),
    );
  }

  Widget _buildLevelIndicator() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: ClusterDifficulty.values.map((d) {
          final isActive = d == _currentDifficulty;
          final isCompleted = d.index < _currentDifficulty.index;
          
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                gradient: isActive || isCompleted
                    ? LinearGradient(colors: [d.color.shade400, d.color.shade600])
                    : null,
                color: isActive || isCompleted ? null : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: d.color.shade300),
              ),
              child: Column(
                children: [
                  if (isCompleted)
                    const Icon(Icons.check, color: Colors.white, size: 16)
                  else
                    Text(
                      '${d.groupCount}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.white : d.color,
                        fontSize: 14,
                      ),
                    ),
                  Text(
                    d.name,
                    style: TextStyle(
                      fontSize: 10,
                      color: isActive || isCompleted ? Colors.white70 : d.color.shade300,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: IconButton(onPressed: onTap, icon: Icon(icon, size: 20, color: Colors.indigo.shade600)),
    );
  }

  Widget _buildStats() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.stars, '$_score', 'Puan', Colors.amber),
          _buildStatItem(Icons.timer, _formatTime(_timeElapsed), 'Süre', Colors.blue),
          _buildStatItem(Icons.check_circle, '$_completedGroups/${_groups.length}', 'Grup', Colors.green),
          _buildStatItem(Icons.local_fire_department, '$_streak', 'Seri', Colors.deepOrange),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey.shade500)),
      ],
    );
  }

  Widget _buildFeedbackBanner() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _showFeedback ? 45 : 0,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: _showFeedback ? 1 : 0,
        child: Container(
          decoration: BoxDecoration(
            color: _feedbackColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: _feedbackColor.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Center(
            child: Text(_feedbackMessage ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupHints() {
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _groups.length,
        itemBuilder: (context, index) {
          final group = _groups[index];
          final isCompleted = _completedClusters.any((c) => c.groupId == group.id);
          
          return Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isCompleted ? group.color : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: group.color, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCompleted) const Icon(Icons.check, color: Colors.white, size: 14),
                if (isCompleted) const SizedBox(width: 4),
                Text(
                  group.turkishMeaning,
                  style: TextStyle(
                    color: isCompleted ? Colors.white : group.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Tamamlanmamış balonlar (tamamlananları gösterme)
            ..._bubbles.where((b) => !b.isCompleted).map((bubble) {
              final isSelected = _selectedBubbleIds.contains(bubble.id);
              final group = _groups.firstWhere((g) => g.id == bubble.groupId);
              
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                left: bubble.x * constraints.maxWidth,
                top: bubble.y * constraints.maxHeight,
                child: _DraggableBubble(
                  bubble: bubble,
                  isSelected: isSelected,
                  group: group,
                  pulseAnimation: _pulseAnimation,
                  onTap: () => _onBubbleTap(bubble.id),
                  onDrag: (dx, dy) {
                    setState(() {
                      final index = _bubbles.indexWhere((b) => b.id == bubble.id);
                      final newX = (_bubbles[index].x + dx / constraints.maxWidth).clamp(0.0, 0.85);
                      final newY = (_bubbles[index].y + dy / constraints.maxHeight).clamp(0.0, 0.85);
                      _bubbles[index] = _bubbles[index].copyWith(x: newX, y: newY);
                    });
                  },
                  buildBubble: () => _buildBubble(bubble, group, isSelected),
                ),
              );
            }),
            
            // Birleşmiş kümeler - sürüklenebilir
            ..._completedClusters.asMap().entries.map((entry) {
              final index = entry.key;
              final cluster = entry.value;
              
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                left: cluster.x * constraints.maxWidth,
                top: cluster.y * constraints.maxHeight,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      final newX = (cluster.x + details.delta.dx / constraints.maxWidth).clamp(0.0, 0.85);
                      final newY = (cluster.y + details.delta.dy / constraints.maxHeight).clamp(0.0, 0.85);
                      _completedClusters[index].x = newX;
                      _completedClusters[index].y = newY;
                    });
                  },
                  child: _buildCompletedCluster(cluster),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildBubble(_WordBubble bubble, _WordGroup group, bool isSelected) {
    // Kelime uzunluğuna göre dinamik boyut
    final wordLength = bubble.word.length;
    double size;
    double fontSize;
    
    if (wordLength <= 5) {
      size = 60;
      fontSize = 11;
    } else if (wordLength <= 8) {
      size = 70;
      fontSize = 10;
    } else if (wordLength <= 12) {
      size = 85;
      fontSize = 9;
    } else {
      size = 100;
      fontSize = 8;
    }
    
    // Ana kelime biraz daha büyük
    if (bubble.isMainWord) {
      size += 10;
      fontSize += 1;
    }
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? group.color.withOpacity(0.2) : Colors.white,
        border: Border.all(color: isSelected ? group.color : Colors.grey.shade300, width: isSelected ? 3 : 2),
        boxShadow: [
          BoxShadow(
            color: isSelected ? group.color.withOpacity(0.4) : Colors.black.withOpacity(0.1),
            blurRadius: isSelected ? 15 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              bubble.word,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: bubble.isMainWord ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? group.color : Colors.grey.shade800,
              ),
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedCluster(_CompletedCluster cluster) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [cluster.color, cluster.color.withOpacity(0.7)],
        ),
        boxShadow: [
          BoxShadow(color: cluster.color.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 6)),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              cluster.mainWord,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${cluster.words.length} kelime',
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomInfo() {
    final selectedCount = _selectedBubbleIds.length;
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.grey.shade400, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              selectedCount == 0
                  ? 'Eş anlamlı kelimeleri seç ve grupla!'
                  : '$selectedCount kelime seçili',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          if (selectedCount > 0)
            TextButton(
              onPressed: () => setState(() => _selectedBubbleIds.clear()),
              child: const Text('Temizle', style: TextStyle(fontSize: 12)),
            ),
        ],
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
    _gameTimer?.cancel();
    _pulseController.dispose();
    _mergeController.dispose();
    super.dispose();
  }
}

// Veri modelleri
class _WordBubble {
  final int id;
  final int groupId;
  final String word;
  final bool isMainWord;
  final bool isCompleted;
  final double x;
  final double y;

  _WordBubble({
    required this.id,
    required this.groupId,
    required this.word,
    required this.isMainWord,
    this.isCompleted = false,
    this.x = 0.5,
    this.y = 0.5,
  });

  _WordBubble copyWith({bool? isCompleted, double? x, double? y}) {
    return _WordBubble(id: id, groupId: groupId, word: word, isMainWord: isMainWord,
      isCompleted: isCompleted ?? this.isCompleted, x: x ?? this.x, y: y ?? this.y);
  }
}

class _WordGroup {
  final int id;
  final String mainWord;
  final String turkishMeaning;
  final Color color;
  final int memberCount;

  _WordGroup({required this.id, required this.mainWord, required this.turkishMeaning,
    required this.color, required this.memberCount});
}

class _CompletedCluster {
  final int groupId;
  final String mainWord;
  final String turkishMeaning;
  final Color color;
  double x;
  double y;
  final List<String> words;

  _CompletedCluster({required this.groupId, required this.mainWord, required this.turkishMeaning,
    required this.color, required this.x, required this.y, required this.words});
}

// Sürüklenebilir ve tıklanabilir balon widget'ı
class _DraggableBubble extends StatefulWidget {
  final _WordBubble bubble;
  final bool isSelected;
  final _WordGroup group;
  final Animation<double> pulseAnimation;
  final VoidCallback onTap;
  final Function(double dx, double dy) onDrag;
  final Widget Function() buildBubble;

  const _DraggableBubble({
    required this.bubble,
    required this.isSelected,
    required this.group,
    required this.pulseAnimation,
    required this.onTap,
    required this.onDrag,
    required this.buildBubble,
  });

  @override
  State<_DraggableBubble> createState() => _DraggableBubbleState();
}

class _DraggableBubbleState extends State<_DraggableBubble> {
  bool _isDragging = false;
  Offset _startPosition = Offset.zero;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        _isDragging = false;
        _startPosition = details.localPosition;
      },
      onPanUpdate: (details) {
        final distance = (details.localPosition - _startPosition).distance;
        if (distance > 10) {
          _isDragging = true;
        }
        if (_isDragging) {
          widget.onDrag(details.delta.dx, details.delta.dy);
        }
      },
      onPanEnd: (details) {
        if (!_isDragging) {
          // Sürükleme olmadıysa tap olarak kabul et
          widget.onTap();
        }
        _isDragging = false;
      },
      child: AnimatedScale(
        scale: widget.isSelected ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: AnimatedBuilder(
          animation: widget.pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: widget.isSelected ? widget.pulseAnimation.value : 1.0,
              child: child,
            );
          },
          child: widget.buildBubble(),
        ),
      ),
    );
  }
}
