enum LearningStatus { unknown, uncertain, known }

class WordEntry {
  final String englishWord;
  final List<String> synonyms;
  final String turkishTranslation;
  final DateTime createdAt;
  bool isTranslationVisible;
  LearningStatus learningStatus;

  WordEntry({
    required this.englishWord,
    required this.synonyms,
    required this.turkishTranslation,
    DateTime? createdAt,
    this.isTranslationVisible = false,
    this.learningStatus = LearningStatus.unknown,
  }) : createdAt = createdAt ?? DateTime.now();

  // JSON'a çevirmek için
  Map<String, dynamic> toJson() {
    return {
      'englishWord': englishWord,
      'synonyms': synonyms,
      'turkishTranslation': turkishTranslation,
      'isTranslationVisible': isTranslationVisible,
      'learningStatus': learningStatus.index,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // JSON'dan oluşturmak için
  factory WordEntry.fromJson(Map<String, dynamic> json) {
    return WordEntry(
      englishWord: json['englishWord'],
      synonyms: List<String>.from(json['synonyms']),
      turkishTranslation: json['turkishTranslation'],
      isTranslationVisible: json['isTranslationVisible'] ?? false,
      learningStatus: LearningStatus.values[json['learningStatus'] ?? 0],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
    );
  }

  // Kelime eşitliği kontrolü
  bool isEqual(String word) {
    return englishWord.toLowerCase() == word.toLowerCase().trim();
  }

  // Eş anlamlı içeriyor mu kontrolü
  bool containsSynonym(String synonym) {
    return synonyms.any((s) => s.toLowerCase().trim() == synonym.toLowerCase().trim());
  }

  // Arama terimi içeriyor mu kontrolü
  bool containsSearchTerm(String searchTerm) {
    final term = searchTerm.toLowerCase().trim();
    
    // Ana kelimede ara
    if (englishWord.toLowerCase().contains(term)) return true;
    
    // Eş anlamlılarda ara
    if (synonyms.any((synonym) => synonym.toLowerCase().contains(term))) return true;
    
    // Türkçe çeviride ara
    if (turkishTranslation.toLowerCase().contains(term)) return true;
    
    return false;
  }

  // Çeviri durumunu değiştir
  void toggleTranslation() {
    isTranslationVisible = !isTranslationVisible;
  }

  // Öğrenme durumunu güncelle
  void updateLearningStatus(LearningStatus status) {
    learningStatus = status;
  }
}