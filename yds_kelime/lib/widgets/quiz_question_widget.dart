import 'package:flutter/material.dart';
import '../models/quiz_question.dart';
import '../constants/app_colors.dart';
import '../services/tts_service.dart';
import 'colored_synonyms_display.dart';

class QuizQuestionWidget extends StatefulWidget {
  final QuizQuestion question;
  final Function(int) onAnswerSelected;

  const QuizQuestionWidget({
    super.key,
    required this.question,
    required this.onAnswerSelected,
  });

  @override
  State<QuizQuestionWidget> createState() => _QuizQuestionWidgetState();
}

class _QuizQuestionWidgetState extends State<QuizQuestionWidget> {
  final TtsService _ttsService = TtsService();
  bool _hasPronounced = false;

  @override
  void initState() {
    super.initState();
    _pronounceQuestion();
  }

  @override
  void didUpdateWidget(QuizQuestionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Yeni soru geldiğinde seslendirme yap
    if (oldWidget.question != widget.question) {
      _hasPronounced = false;
      _pronounceQuestion();
    }
  }

  void _pronounceQuestion() {
    if (_hasPronounced) return;
    
    // Soru tipine göre İngilizce kelimeyi seslendir
    String textToSpeak = '';
    
    if (widget.question.options.contains(widget.question.turkishTranslation)) {
      // İngilizce -> Türkçe sorusu: İngilizce kelimeyi seslendir
      textToSpeak = widget.question.englishWord;
    } else if (!widget.question.options.contains(widget.question.englishWord)) {
      // Eş anlamlı sorusu: Ana kelimeyi seslendir
      textToSpeak = widget.question.englishWord;
    }
    
    if (textToSpeak.isNotEmpty) {
      _ttsService.speak(textToSpeak);
      _hasPronounced = true;
    }
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildQuestionCard(),
        const SizedBox(height: 24),
        _buildOptionsSection(),
      ],
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.lightBlue, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildQuestionHeader(),
          const SizedBox(height: 16),
          _buildQuestionContent(),
        ],
      ),
    );
  }

  Widget _buildQuestionHeader() {
    return Row(
      children: [
        Icon(
          Icons.quiz,
          color: Colors.blue.shade600,
          size: 24,
        ),
        const SizedBox(width: 8),
        Text(
          _getQuestionTypeText(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.darkBlue,
          ),
        ),
      ],
    );
  }

  String _getQuestionTypeText() {
    // Soru tipini belirle
    if (widget.question.options.contains(widget.question.englishWord)) {
      return 'Türkçe karşılığını seçin:';
    } else if (widget.question.options.contains(widget.question.turkishTranslation)) {
      return 'İngilizce karşılığını seçin:';
    } else {
      return 'Eş anlamlısını seçin:';
    }
  }

  Widget _buildQuestionContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          _buildQuestionText(),
          if (_shouldShowSynonyms()) ...[
            const SizedBox(height: 12),
            _buildSynonymsDisplay(),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionText() {
    String questionText;
    bool showPronunciationButton = false;
    
    if (widget.question.options.contains(widget.question.englishWord)) {
      // Türkçe -> İngilizce
      questionText = widget.question.turkishTranslation;
    } else if (widget.question.options.contains(widget.question.turkishTranslation)) {
      // İngilizce -> Türkçe
      questionText = widget.question.englishWord;
      showPronunciationButton = true;
    } else {
      // Eş anlamlı sorusu
      questionText = widget.question.englishWord;
      showPronunciationButton = true;
    }

    return Column(
      children: [
        Text(
          questionText,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          textAlign: TextAlign.center,
        ),
        if (showPronunciationButton) ...[
          const SizedBox(height: 8),
          IconButton(
            onPressed: () => _ttsService.speak(widget.question.englishWord),
            icon: Icon(
              Icons.volume_up,
              color: Colors.blue.shade600,
              size: 28,
            ),
            tooltip: 'Telaffuzu dinle',
          ),
        ],
      ],
    );
  }

  bool _shouldShowSynonyms() {
    // Eş anlamlı sorusu değilse ve eş anlamlılar varsa göster
    return !widget.question.options.any((option) => widget.question.synonyms.contains(option)) &&
           widget.question.synonyms.isNotEmpty;
  }

  Widget _buildSynonymsDisplay() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'Eş anlamlıları:',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: widget.question.synonyms.asMap().entries.map((entry) {
              int index = entry.key;
              String synonym = entry.value;
              Color color = AppColors.synonymColors[index % AppColors.synonymColors.length];
              
              return Text(
                synonym,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsSection() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Seçenekler:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: widget.question.options.length,
              itemBuilder: (context, index) {
                return _buildOptionButton(index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int index) {
    final isSelected = widget.question.selectedAnswerIndex == index;
    final isCorrect = index == widget.question.correctAnswerIndex;

    Color backgroundColor;
    Color textColor;
    Color borderColor;

    if (!widget.question.isAnswered) {
      backgroundColor = Colors.white;
      textColor = Colors.black;
      borderColor = Colors.grey.shade300;
    } else if (isCorrect) {
      // Doğru cevabı yeşil yap
      backgroundColor = Colors.green.shade100;
      textColor = Colors.green.shade800;
      borderColor = Colors.green.shade400;
    } else if (isSelected) {
      // Seçilen yanlış cevabı kırmızı yap
      backgroundColor = Colors.red.shade100;
      textColor = Colors.red.shade800;
      borderColor = Colors.red.shade400;
    } else {
      // Diğer seçenekleri normal bırak
      backgroundColor = Colors.grey.shade100;
      textColor = Colors.grey.shade600;
      borderColor = Colors.grey.shade300;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: widget.question.isAnswered ? null : () => widget.onAnswerSelected(index),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.question.isAnswered
                        ? (isCorrect 
                            ? Colors.green 
                            : (isSelected ? Colors.red : Colors.transparent))
                        : Colors.transparent,
                    border: Border.all(
                      color: widget.question.isAnswered
                          ? (isCorrect 
                              ? Colors.green 
                              : (isSelected ? Colors.red : Colors.grey.shade400))
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: widget.question.isAnswered
                      ? (isCorrect
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            )
                          : (isSelected
                              ? const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                )
                              : Center(
                                  child: Text(
                                    String.fromCharCode(65 + index), // A, B, C, D
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                )))
                      : Center(
                          child: Text(
                            String.fromCharCode(65 + index), // A, B, C, D
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.question.options[index],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}