import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../services/learning_service.dart';
import '../services/word_storage_service.dart';
import '../constants/app_colors.dart';
import '../widgets/learning_word_card.dart';
import '../widgets/learning_stats_widget.dart';

class LearningPracticeScreen extends StatefulWidget {
  final List<WordEntry> wordEntries;

  const LearningPracticeScreen({
    super.key,
    required this.wordEntries,
  });

  @override
  State<LearningPracticeScreen> createState() => _LearningPracticeScreenState();
}

class _LearningPracticeScreenState extends State<LearningPracticeScreen> {
  late final ILearningService _learningService;
  late final IWordStorageService _storageService;
  
  List<WordEntry> _practiceWords = [];
  int _currentIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _learningService = LearningService();
    _storageService = WordStorageService();
    _generatePracticeSet();
  }

  void _generatePracticeSet() {
    setState(() {
      _isLoading = true;
    });

    try {
      _practiceWords = _learningService.generateLearningSet(widget.wordEntries, 20);
      _currentIndex = 0;
    } catch (e) {
      _showErrorDialog(e.toString());
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hata'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _handleStatusUpdate(LearningStatus status) async {
    if (_currentIndex >= _practiceWords.length) return;

    // Kelime durumunu güncelle
    final currentWord = _practiceWords[_currentIndex];
    final originalIndex = widget.wordEntries.indexOf(currentWord);
    
    if (originalIndex != -1) {
      widget.wordEntries[originalIndex].updateLearningStatus(status);
      await _storageService.saveWords(widget.wordEntries);
    }

    // Sonraki kelimeye geç
    if (_currentIndex < _practiceWords.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      _showCompletionDialog();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Tebrikler!'),
        content: const Text('Pratik seansını tamamladınız!\n\nYeni bir seans başlatmak ister misiniz?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Ana Ekrana Dön'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _generatePracticeSet();
            },
            child: const Text('Yeni Seans'),
          ),
        ],
      ),
    );
  }

  void _previousWord() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _nextWord() {
    if (_currentIndex < _practiceWords.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎓 Kelime Öğrenme'),
        actions: [
          IconButton(
            onPressed: _showStatsDialog,
            icon: const Icon(Icons.analytics),
            tooltip: 'İstatistikler',
          ),
          IconButton(
            onPressed: _generatePracticeSet,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yeni Set',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Kelimeler hazırlanıyor...'),
          ],
        ),
      );
    }

    if (_practiceWords.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        // Progress indicator
        _buildProgressIndicator(),
        
        // Word card
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: LearningWordCard(
              word: _practiceWords[_currentIndex],
              onStatusUpdate: _handleStatusUpdate,
            ),
          ),
        ),
        
        // Navigation buttons
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Pratik için kelime bulunamadı',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'En az birkaç kelime ekleyin',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Ana Ekrana Dön'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kelime ${_currentIndex + 1} / ${_practiceWords.length}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${((_currentIndex + 1) / _practiceWords.length * 100).round()}%',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _practiceWords.length,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton.icon(
            onPressed: _currentIndex > 0 ? _previousWord : null,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Önceki'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade200,
              foregroundColor: Colors.grey.shade700,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _currentIndex < _practiceWords.length - 1 ? _nextWord : null,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Sonraki'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade100,
              foregroundColor: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  void _showStatsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📊 Öğrenme İstatistikleri'),
        content: LearningStatsWidget(
          words: widget.wordEntries,
          learningService: _learningService,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }
}