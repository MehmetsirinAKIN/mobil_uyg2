import 'dart:ui';
import 'package:flutter/material.dart';
import '../data/quiz_data.dart';
import '../constants/colors.dart';

class QuizScreen extends StatefulWidget {
  final String? category; // 'namaz', 'abdest', 'dua', null (hepsi)
  final int questionCount;

  const QuizScreen({
    super.key,
    this.category,
    this.questionCount = 10,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<QuizQuestion> questions = [];
  int currentQuestionIndex = 0;
  int? selectedAnswer;
  int correctAnswers = 0;
  bool showResult = false;
  bool isAnswered = false;
  List<bool> results = []; // Her soru için doğru/yanlış

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  void _loadQuestions() {
    final loadedQuestions = widget.category != null
        ? QuizData.getRandomQuestions(
            count: widget.questionCount,
            category: widget.category,
          )
        : QuizData.getRandomQuestions(count: widget.questionCount);

    setState(() {
      questions = loadedQuestions;
      results = List.filled(questions.length, false);
    });
  }

  void _selectAnswer(int index) {
    if (isAnswered) return;

    setState(() {
      selectedAnswer = index;
      isAnswered = true;
    });

    // Cevabı kontrol et
    final isCorrect = index == questions[currentQuestionIndex].correctAnswer;
    if (isCorrect) {
      correctAnswers++;
      results[currentQuestionIndex] = true;
    }

    // Kısa bir gecikme sonrası sonraki soruya geç
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswer = null;
        isAnswered = false;
      });
    } else {
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    setState(() {
      showResult = true;
    });
    
    // İstatistikleri kaydet
    _saveQuizResult();
  }

  Future<void> _saveQuizResult() async {
    // Quiz sonuçlarını kaydet (ileride kullanılabilir)
    // Şimdilik sadece tamamlanma durumunu kaydediyoruz
  }

  void _restartQuiz() {
    setState(() {
      currentQuestionIndex = 0;
      selectedAnswer = null;
      correctAnswers = 0;
      showResult = false;
      isAnswered = false;
      results = List.filled(questions.length, false);
    });
    _loadQuestions();
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Quiz"),
          backgroundColor: AppColors.primary,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (showResult) {
      return _buildResultScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quiz"),
        backgroundColor: AppColors.primary,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${currentQuestionIndex + 1}/${questions.length}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Arka plan
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // İçerik
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // İlerleme çubuğu
                  LinearProgressIndicator(
                    value: (currentQuestionIndex + 1) / questions.length,
                    backgroundColor: AppColors.primaryLight.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 24),
                
                  // Soru kartı
                  Expanded(
                    child: Card(
                      elevation: 8,
                      color: Colors.white.withOpacity(0.95),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kategori etiketi
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getCategoryColor(questions[currentQuestionIndex].category)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _getCategoryName(questions[currentQuestionIndex].category),
                                style: TextStyle(
                                  color: _getCategoryColor(questions[currentQuestionIndex].category),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // Soru
                            Text(
                              questions[currentQuestionIndex].question,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Seçenekler
                            Expanded(
                              child: ListView.builder(
                                itemCount: questions[currentQuestionIndex].options.length,
                                itemBuilder: (context, index) {
                                  return _buildOptionButton(index);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int index) {
    final isSelected = selectedAnswer == index;
    final isCorrect = index == questions[currentQuestionIndex].correctAnswer;
    final showCorrect = isAnswered && isCorrect;
    final showWrong = isAnswered && isSelected && !isCorrect;

    Color backgroundColor = Colors.white;
    Color borderColor = AppColors.primary;
    Color textColor = AppColors.textPrimary;

    if (showCorrect) {
      backgroundColor = AppColors.success.withOpacity(0.2);
      borderColor = AppColors.success;
      textColor = AppColors.success;
    } else if (showWrong) {
      backgroundColor = AppColors.error.withOpacity(0.2);
      borderColor = AppColors.error;
      textColor = AppColors.error;
    } else if (isSelected) {
      backgroundColor = AppColors.primary.withOpacity(0.1);
      borderColor = AppColors.primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _selectAnswer(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            children: [
              // İkon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: showCorrect
                      ? const Icon(Icons.check, color: AppColors.success)
                      : showWrong
                          ? const Icon(Icons.close, color: AppColors.error)
                          : Text(
                              String.fromCharCode(65 + index), // A, B, C, D
                              style: TextStyle(
                                color: borderColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                ),
              ),
              const SizedBox(width: 16),
              // Metin
              Expanded(
                child: Text(
                  questions[currentQuestionIndex].options[index],
                  style: TextStyle(
                    fontSize: 16,
                    color: textColor,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final percentage = (correctAnswers / questions.length * 100).round();
    final isPassed = percentage >= 70;

    return Scaffold(
      body: Stack(
        children: [
          // Arka plan
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // İçerik
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  elevation: 8,
                  color: Colors.white.withOpacity(0.95),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Sonuç ikonu
                        Icon(
                          isPassed ? Icons.celebration : Icons.sentiment_dissatisfied,
                          size: 80,
                          color: isPassed ? AppColors.success : AppColors.error,
                        ),
                        const SizedBox(height: 24),
                        
                        // Başlık
                        Text(
                          isPassed ? 'Tebrikler!' : 'Tekrar Deneyin',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Skor
                        Text(
                          '$correctAnswers / ${questions.length}',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: isPassed ? AppColors.success : AppColors.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Yüzde
                        Text(
                          '%$percentage',
                          style: TextStyle(
                            fontSize: 24,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Detaylar
                        ...List.generate(questions.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  results[index]
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: results[index]
                                      ? AppColors.success
                                      : AppColors.error,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Soru ${index + 1}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 32),
                        
                        // Butonlar
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _restartQuiz,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: const BorderSide(color: AppColors.primary),
                                ),
                                child: const Text('Tekrar Dene'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _goHome,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                child: const Text('Ana Sayfa'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'namaz':
        return AppColors.primary;
      case 'abdest':
        return AppColors.info;
      case 'dua':
        return AppColors.accent;
      default:
        return AppColors.primary;
    }
  }

  String _getCategoryName(String category) {
    switch (category) {
      case 'namaz':
        return 'Namaz';
      case 'abdest':
        return 'Abdest';
      case 'dua':
        return 'Dua';
      default:
        return 'Genel';
    }
  }
}

