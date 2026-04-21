import 'package:flutter/material.dart';
import '../models/word_entry.dart';
import '../models/quiz_question.dart';
import '../services/quiz_service.dart';
import '../constants/app_colors.dart';
import '../widgets/quiz_question_widget.dart';
import '../widgets/quiz_result_widget.dart';

class PracticeScreen extends StatefulWidget {
  final List<WordEntry> wordEntries;

  const PracticeScreen({
    super.key,
    required this.wordEntries,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final IQuizService _quizService;
  List<QuizQuestion> _questions = [];
  int _currentQuestionIndex = 0;
  bool _isQuizCompleted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _quizService = QuizService();
    _generateNewQuiz();
  }

  void _generateNewQuiz() {
    setState(() {
      _isLoading = true;
    });

    try {
      _questions = _quizService.generateQuiz(widget.wordEntries, 10);
      _currentQuestionIndex = 0;
      _isQuizCompleted = false;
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
              Navigator.of(context).pop(); // Ana ekrana dön
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _handleAnswer(int selectedIndex) {
    if (_currentQuestionIndex >= _questions.length) return;

    setState(() {
      _questions[_currentQuestionIndex].answerQuestion(selectedIndex);
    });

    // 1 saniye bekle sonra sonraki soruya geç
    Future.delayed(const Duration(seconds: 1), () {
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
        });
      } else {
        setState(() {
          _isQuizCompleted = true;
        });
      }
    });
  }

  void _restartQuiz() {
    _generateNewQuiz();
  }

  int get _correctAnswers {
    return _questions.where((q) => q.isCorrect).length;
  }

  double get _scorePercentage {
    if (_questions.isEmpty) return 0;
    return (_correctAnswers / _questions.length) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 Quiz Ekranı'),
        actions: [
          if (!_isQuizCompleted && _questions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_currentQuestionIndex + 1}/${_questions.length}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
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
            Text('Quiz hazırlanıyor...'),
          ],
        ),
      );
    }

    if (_questions.isEmpty) {
      return _buildEmptyState();
    }

    if (_isQuizCompleted) {
      return QuizResultWidget(
        questions: _questions,
        correctAnswers: _correctAnswers,
        scorePercentage: _scorePercentage,
        onRestartQuiz: _restartQuiz,
      );
    }

    return _buildQuizContent();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Quiz oluşturulamadı',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'En az 10 kelime gerekli',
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

  Widget _buildQuizContent() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / _questions.length,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
          ),
          const SizedBox(height: 24),
          // Quiz question
          Expanded(
            child: QuizQuestionWidget(
              question: _questions[_currentQuestionIndex],
              onAnswerSelected: _handleAnswer,
            ),
          ),
        ],
      ),
    );
  }
}