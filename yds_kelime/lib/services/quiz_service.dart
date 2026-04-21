import 'dart:math';
import '../models/word_entry.dart';
import '../models/quiz_question.dart';

abstract class IQuizService {
  List<QuizQuestion> generateQuiz(List<WordEntry> wordEntries, int questionCount);
  List<String> generateOptions(String correctAnswer, List<WordEntry> allWords);
}

class QuizService implements IQuizService {
  final Random _random = Random();

  @override
  List<QuizQuestion> generateQuiz(List<WordEntry> wordEntries, int questionCount) {
    if (wordEntries.length < questionCount) {
      throw Exception('Yeterli kelime yok. En az $questionCount kelime gerekli.');
    }

    // Random kelimeler seç
    final shuffledWords = List<WordEntry>.from(wordEntries)..shuffle(_random);
    final selectedWords = shuffledWords.take(questionCount).toList();

    return selectedWords.map((word) => _createQuestion(word, wordEntries)).toList();
  }

  QuizQuestion _createQuestion(WordEntry word, List<WordEntry> allWords) {
    // Soru tipini random seç (0: Türkçe->İngilizce, 1: İngilizce->Türkçe, 2: Eş anlamlı)
    final questionType = _random.nextInt(3);
    
    switch (questionType) {
      case 0:
        return _createTurkishToEnglishQuestion(word, allWords);
      case 1:
        return _createEnglishToTurkishQuestion(word, allWords);
      case 2:
        return _createSynonymQuestion(word, allWords);
      default:
        return _createEnglishToTurkishQuestion(word, allWords);
    }
  }

  QuizQuestion _createTurkishToEnglishQuestion(WordEntry word, List<WordEntry> allWords) {
    final options = generateOptions(word.englishWord, allWords);
    final correctIndex = options.indexOf(word.englishWord);

    return QuizQuestion(
      englishWord: word.englishWord,
      synonyms: word.synonyms,
      turkishTranslation: word.turkishTranslation,
      options: options,
      correctAnswerIndex: correctIndex,
    );
  }

  QuizQuestion _createEnglishToTurkishQuestion(WordEntry word, List<WordEntry> allWords) {
    final options = _generateTurkishOptions(word.turkishTranslation, allWords);
    final correctIndex = options.indexOf(word.turkishTranslation);

    return QuizQuestion(
      englishWord: word.englishWord,
      synonyms: word.synonyms,
      turkishTranslation: word.turkishTranslation,
      options: options,
      correctAnswerIndex: correctIndex,
    );
  }

  QuizQuestion _createSynonymQuestion(WordEntry word, List<WordEntry> allWords) {
    if (word.synonyms.isEmpty) {
      return _createEnglishToTurkishQuestion(word, allWords);
    }

    final correctSynonym = word.synonyms[_random.nextInt(word.synonyms.length)];
    final options = generateOptions(correctSynonym, allWords);
    final correctIndex = options.indexOf(correctSynonym);

    return QuizQuestion(
      englishWord: word.englishWord,
      synonyms: word.synonyms,
      turkishTranslation: word.turkishTranslation,
      options: options,
      correctAnswerIndex: correctIndex,
    );
  }

  @override
  List<String> generateOptions(String correctAnswer, List<WordEntry> allWords) {
    final options = <String>[correctAnswer];
    final availableWords = allWords
        .where((word) => word.englishWord != correctAnswer)
        .map((word) => word.englishWord)
        .toList();

    // Eş anlamlıları da ekle
    for (final word in allWords) {
      for (final synonym in word.synonyms) {
        if (synonym != correctAnswer && !availableWords.contains(synonym)) {
          availableWords.add(synonym);
        }
      }
    }

    availableWords.shuffle(_random);

    // 3 yanlış seçenek ekle
    for (int i = 0; i < 3 && i < availableWords.length; i++) {
      options.add(availableWords[i]);
    }

    // Seçenekleri karıştır
    options.shuffle(_random);
    return options;
  }

  List<String> _generateTurkishOptions(String correctAnswer, List<WordEntry> allWords) {
    final options = <String>[correctAnswer];
    final availableTranslations = allWords
        .where((word) => word.turkishTranslation != correctAnswer)
        .map((word) => word.turkishTranslation)
        .toList();

    availableTranslations.shuffle(_random);

    // 3 yanlış seçenek ekle
    for (int i = 0; i < 3 && i < availableTranslations.length; i++) {
      options.add(availableTranslations[i]);
    }

    // Seçenekleri karıştır
    options.shuffle(_random);
    return options;
  }
}