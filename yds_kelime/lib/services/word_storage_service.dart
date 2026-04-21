import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/word_entry.dart';

abstract class IWordStorageService {
  Future<void> saveWords(List<WordEntry> words);
  Future<List<WordEntry>> loadWords();
}

class WordStorageService implements IWordStorageService {
  static const String _storageKey = 'word_entries';

  @override
  Future<void> saveWords(List<WordEntry> words) async {
    final prefs = await SharedPreferences.getInstance();
    final wordsJson = words.map((word) => jsonEncode(word.toJson())).toList();
    await prefs.setStringList(_storageKey, wordsJson);
  }

  @override
  Future<List<WordEntry>> loadWords() async {
    final prefs = await SharedPreferences.getInstance();
    final wordsJson = prefs.getStringList(_storageKey);
    
    if (wordsJson != null) {
      return wordsJson
          .map((wordJson) => WordEntry.fromJson(jsonDecode(wordJson)))
          .toList();
    }
    
    return _getDefaultWords();
  }

  List<WordEntry> _getDefaultWords() {
    return [
      WordEntry(
        englishWord: 'scientist',
        synonyms: ['analyst', 'researcher', 'investigator'],
        turkishTranslation: 'bilim insanı',
      ),
      WordEntry(
        englishWord: 'conduct',
        synonyms: ['do', 'apply', 'perform', 'carry out'],
        turkishTranslation: 'yürütmek, yapmak',
      ),
      WordEntry(
        englishWord: 'experiment',
        synonyms: ['research', 'analysis', 'observation'],
        turkishTranslation: 'deney',
      ),
    ];
  }
}