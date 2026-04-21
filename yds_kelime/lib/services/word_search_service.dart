import '../models/word_entry.dart';

abstract class IWordSearchService {
  List<WordEntry> searchWords(List<WordEntry> words, String searchTerm);
  WordEntry? findWordByName(List<WordEntry> words, String wordName);
  WordEntry? findWordBySynonym(List<WordEntry> words, String synonym);
  WordEntry? findWordContainingSynonym(List<WordEntry> words, String synonym);
  List<WordEntry> findRelatedWords(List<WordEntry> words, String newWord, List<String> newSynonyms);
}

class WordSearchService implements IWordSearchService {
  @override
  List<WordEntry> searchWords(List<WordEntry> words, String searchTerm) {
    if (searchTerm.isEmpty) return List.from(words);
    
    return words.where((word) => word.containsSearchTerm(searchTerm)).toList();
  }

  @override
  WordEntry? findWordByName(List<WordEntry> words, String wordName) {
    try {
      return words.firstWhere((word) => word.isEqual(wordName));
    } catch (e) {
      return null;
    }
  }

  @override
  WordEntry? findWordBySynonym(List<WordEntry> words, String synonym) {
    if (synonym.trim().isEmpty) return null;
    
    try {
      return words.firstWhere((word) => word.isEqual(synonym));
    } catch (e) {
      return null;
    }
  }

  @override
  WordEntry? findWordContainingSynonym(List<WordEntry> words, String synonym) {
    if (synonym.trim().isEmpty) return null;
    
    try {
      return words.firstWhere((word) => word.containsSynonym(synonym));
    } catch (e) {
      return null;
    }
  }

  @override
  List<WordEntry> findRelatedWords(List<WordEntry> words, String newWord, List<String> newSynonyms) {
    List<WordEntry> relatedWords = [];
    
    for (WordEntry entry in words) {
      bool isRelated = false;
      
      // Ana kelime eş anlamlılar arasında var mı?
      if (newSynonyms.any((synonym) => entry.isEqual(synonym))) {
        isRelated = true;
      }
      
      // Yeni kelime mevcut eş anlamlılar arasında var mı?
      if (entry.containsSynonym(newWord)) {
        isRelated = true;
      }
      
      // Eş anlamlılar kesişiyor mu?
      for (String newSynonym in newSynonyms) {
        if (entry.containsSynonym(newSynonym)) {
          isRelated = true;
          break;
        }
      }
      
      if (isRelated) {
        relatedWords.add(entry);
      }
    }
    
    return relatedWords;
  }
}