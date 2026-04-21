import 'dart:math';
import '../models/word_entry.dart';

abstract class ILearningService {
  List<WordEntry> generateLearningSet(List<WordEntry> allWords, int count);
  List<WordEntry> getWordsByStatus(List<WordEntry> words, LearningStatus status);
  Map<LearningStatus, int> getStatusCounts(List<WordEntry> words);
}

class LearningService implements ILearningService {
  final Random _random = Random();

  @override
  List<WordEntry> generateLearningSet(List<WordEntry> allWords, int count) {
    if (allWords.length < count) {
      return List.from(allWords)..shuffle(_random);
    }

    // Kelimeleri durumlarına göre ayır
    final unknownWords = getWordsByStatus(allWords, LearningStatus.unknown);
    final uncertainWords = getWordsByStatus(allWords, LearningStatus.uncertain);
    final knownWords = getWordsByStatus(allWords, LearningStatus.known);

    // Hedef dağılım: %70 bilinmeyen, %20 kararsız, %10 bilinen
    final unknownTarget = (count * 0.7).round();
    final uncertainTarget = (count * 0.2).round();
    final knownTarget = count - unknownTarget - uncertainTarget;

    List<WordEntry> selectedWords = [];

    // Bilinmeyen kelimeler (%70)
    selectedWords.addAll(_selectRandomWords(unknownWords, unknownTarget));

    // Kararsız kelimeler (%20)
    selectedWords.addAll(_selectRandomWords(uncertainWords, uncertainTarget));

    // Bilinen kelimeler (%10)
    selectedWords.addAll(_selectRandomWords(knownWords, knownTarget));

    // Eğer yeterli kelime yoksa, kalan yerleri diğer kategorilerden doldur
    if (selectedWords.length < count) {
      final remaining = count - selectedWords.length;
      final availableWords = allWords.where((word) => !selectedWords.contains(word)).toList();
      selectedWords.addAll(_selectRandomWords(availableWords, remaining));
    }

    // Karıştır ve döndür
    selectedWords.shuffle(_random);
    return selectedWords.take(count).toList();
  }

  @override
  List<WordEntry> getWordsByStatus(List<WordEntry> words, LearningStatus status) {
    return words.where((word) => word.learningStatus == status).toList();
  }

  List<WordEntry> _selectRandomWords(List<WordEntry> words, int count) {
    if (words.isEmpty || count <= 0) return [];
    
    final shuffled = List<WordEntry>.from(words)..shuffle(_random);
    return shuffled.take(count).toList();
  }

  // İstatistikler için
  Map<LearningStatus, int> getStatusCounts(List<WordEntry> words) {
    return {
      LearningStatus.unknown: getWordsByStatus(words, LearningStatus.unknown).length,
      LearningStatus.uncertain: getWordsByStatus(words, LearningStatus.uncertain).length,
      LearningStatus.known: getWordsByStatus(words, LearningStatus.known).length,
    };
  }
}