class QuizQuestion {
  final String englishWord;
  final List<String> synonyms;
  final String turkishTranslation;
  final List<String> options;
  final int correctAnswerIndex;
  bool isAnswered;
  bool isCorrect;
  int? selectedAnswerIndex;

  QuizQuestion({
    required this.englishWord,
    required this.synonyms,
    required this.turkishTranslation,
    required this.options,
    required this.correctAnswerIndex,
    this.isAnswered = false,
    this.isCorrect = false,
    this.selectedAnswerIndex,
  });

  void answerQuestion(int selectedIndex) {
    isAnswered = true;
    selectedAnswerIndex = selectedIndex;
    isCorrect = selectedIndex == correctAnswerIndex;
  }

  void resetAnswer() {
    isAnswered = false;
    isCorrect = false;
    selectedAnswerIndex = null;
  }
}