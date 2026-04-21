import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'models/word_entry.dart';
import 'services/word_storage_service.dart';
import 'services/word_search_service.dart';
import 'widgets/word_input_form.dart';
import 'widgets/search_bar_widget.dart';
import 'widgets/search_results_info.dart';
import 'widgets/word_list_widget.dart';
import 'widgets/existing_word_widget.dart';
import 'widgets/edit_word_dialog.dart';
import 'widgets/voice_settings_dialog.dart';
import 'utils/text_formatter.dart';
import 'utils/page_transitions.dart';
import 'screens/practice_screen.dart';
import 'screens/learning_practice_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/matching_game_menu_screen.dart';
import 'screens/word_cluster_game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize date formatting for Turkish locale
  await initializeDateFormatting('tr_TR', null);
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final isDarkMode = prefs.getBool('isDarkMode') ?? false;
    setState(() {
      _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final newThemeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await prefs.setBool('isDarkMode', newThemeMode == ThemeMode.dark);
    setState(() {
      _themeMode = newThemeMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WordYDS- Kelime Öğrenme',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFFFFF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF080843),
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFFFFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C1B1F),
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          color: Color(0xFF2B2930),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: SplashScreen(
        child: WordSynonymApp(onToggleTheme: _toggleTheme, themeMode: _themeMode),
      ),
    );
  }
}

class WordSynonymApp extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;
  
  const WordSynonymApp({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<WordSynonymApp> createState() => _WordSynonymAppState();
}

class _WordSynonymAppState extends State<WordSynonymApp> {
  final TextEditingController _searchController = TextEditingController();
  
  // Services - Dependency Injection
  late final IWordStorageService _storageService;
  late final IWordSearchService _searchService;
  
  // State
  List<WordEntry> _wordEntries = [];
  List<WordEntry> _filteredWordEntries = [];

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _searchController.addListener(_onSearchChanged);
    // Veri yüklemeyi frame sonrasına ertele
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWords();
    });
  }

  // Single Responsibility: Service initialization
  void _initializeServices() {
    _storageService = WordStorageService();
    _searchService = WordSearchService();
  }

  // Single Responsibility: Search handling
  void _onSearchChanged() {
    _filterWords();
  }

  void _filterWords() {
    setState(() {
      _filteredWordEntries = _searchService.searchWords(_wordEntries, _searchController.text);
    });
  }

  // Single Responsibility: Data loading
  Future<void> _loadWords() async {
    final words = await _storageService.loadWords();
    setState(() {
      _wordEntries = words;
      _filteredWordEntries = List.from(words);
    });
  }

  // Single Responsibility: Data saving
  Future<void> _saveWords() async {
    await _storageService.saveWords(_wordEntries);
  }

  // Single Responsibility: Word addition logic
  void _handleAddWord(String word, List<String> synonyms, String translation) {
    // Open/Closed Principle: Extensible validation
    if (!_validateWordInput(word, synonyms, translation)) return;
    
    // Dependency Inversion: Using abstraction
    if (_searchService.findWordByName(_wordEntries, word) != null) {
      _showWordExistsMessage(word);
      return;
    }

    final relatedWords = _searchService.findRelatedWords(_wordEntries, word, synonyms);
    final newEntry = _createWordEntry(word, synonyms, translation);

    _updateWordList(newEntry, relatedWords);
    _saveWords();
    _showSuccessMessage(relatedWords);
  }

  // Single Responsibility: Input validation
  bool _validateWordInput(String word, List<String> synonyms, String translation) {
    return word.isNotEmpty && synonyms.isNotEmpty && translation.isNotEmpty;
  }

  // Single Responsibility: Word entry creation
  WordEntry _createWordEntry(String word, List<String> synonyms, String translation) {
    return WordEntry(
      englishWord: word,
      synonyms: synonyms,
      turkishTranslation: translation,
    );
  }

  // Single Responsibility: Word list update
  void _updateWordList(WordEntry newEntry, List<WordEntry> relatedWords) {
    setState(() {
      _wordEntries.add(newEntry);
      _moveRelatedWordsToTop(relatedWords);
      _filterWords();
    });
  }

  // Single Responsibility: Related words management
  void _moveRelatedWordsToTop(List<WordEntry> relatedWords) {
    if (relatedWords.isEmpty) return;
    
    for (WordEntry word in relatedWords) {
      _wordEntries.remove(word);
    }
    
    for (int i = relatedWords.length - 1; i >= 0; i--) {
      relatedWords[i].toggleTranslation();
      _wordEntries.insert(0, relatedWords[i]);
    }
  }

  // Single Responsibility: User feedback
  void _showWordExistsMessage(String word) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bu kelime ("$word") daha önce eklenmiş!'),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessMessage(List<WordEntry> relatedWords) {
    final message = relatedWords.isNotEmpty
        ? 'Kelime eklendi! İlgili kelimeler en üste taşındı: ${relatedWords.map((w) => w.englishWord).join(', ')}'
        : 'Kelime başarıyla kaydedildi!';
    
    final backgroundColor = relatedWords.isNotEmpty ? Colors.blue : Colors.green;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: Duration(seconds: relatedWords.isNotEmpty ? 4 : 2),
      ),
    );
  }

  // Single Responsibility: Word deletion
  void _handleDeleteWord(int index) {
    final entryToDelete = _filteredWordEntries[index];
    final realIndex = _wordEntries.indexOf(entryToDelete);
    
    setState(() {
      _wordEntries.removeAt(realIndex);
      _filterWords();
    });
    
    _saveWords();
    _showDeleteMessage();
  }

  void _showDeleteMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kelime silindi!'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Single Responsibility: Word editing
  void _handleEditWord(int index) {
    final entryToEdit = _filteredWordEntries[index];
    
    showDialog(
      context: context,
      builder: (context) => EditWordDialog(
        entry: entryToEdit,
        onSave: (word, synonyms, translation) {
          _updateWord(entryToEdit, word, synonyms, translation);
        },
      ),
    );
  }

  void _updateWord(WordEntry oldEntry, String newWord, List<String> newSynonyms, String newTranslation) {
    final realIndex = _wordEntries.indexOf(oldEntry);
    
    if (realIndex != -1) {
      setState(() {
        _wordEntries[realIndex] = WordEntry(
          englishWord: newWord,
          synonyms: newSynonyms,
          turkishTranslation: newTranslation,
          isTranslationVisible: oldEntry.isTranslationVisible,
          learningStatus: oldEntry.learningStatus,
        );
        _filterWords();
      });
      
      _saveWords();
      _showUpdateMessage();
    }
  }

  void _showUpdateMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kelime güncellendi!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Single Responsibility: Translation toggle
  void _handleToggleTranslation(int index) {
    setState(() {
      _filteredWordEntries[index].toggleTranslation();
    });
    _saveWords();
  }

  // Single Responsibility: Search clearing
  void _clearSearch() {
    _searchController.clear();
  }

  // Helper methods for WordInputForm - Interface Segregation
  WordEntry? _findExistingWord(String word) {
    return _searchService.findWordByName(_wordEntries, word);
  }

  List<WordEntry> _getRelatedWords() {
    // This will be implemented in WordInputForm
    return [];
  }



  // Eş anlamlılardan mevcut kelimeleri bul
  List<WordEntry> _findExistingWordsFromSynonyms(String synonymsText) {
    if (synonymsText.isEmpty) return [];
    
    final synonyms = TextFormatter.parseSynonyms(synonymsText);
    Set<WordEntry> existingWords = {};
    
    for (String synonym in synonyms) {
      // Eş anlamlı ana kelime mi?
      WordEntry? wordBySynonym = _searchService.findWordBySynonym(_wordEntries, synonym);
      if (wordBySynonym != null) {
        existingWords.add(wordBySynonym);
      }
      
      // Eş anlamlı başka bir kelimenin eş anlamlısı mı?
      WordEntry? wordContainingSynonym = _searchService.findWordContainingSynonym(_wordEntries, synonym);
      if (wordContainingSynonym != null) {
        existingWords.add(wordContainingSynonym);
      }
    }
    
    return existingWords.toList();
  }

  // Hangi eş anlamlıdan geldiğini bul
  String? _findMatchedSynonym(WordEntry entry, String synonymsText) {
    final synonyms = TextFormatter.parseSynonyms(synonymsText);
    
    for (String synonym in synonyms) {
      // Ana kelime eşleşiyor mu?
      if (entry.isEqual(synonym)) {
        return synonym;
      }
      
      // Eş anlamlılar arasında var mı?
      if (entry.containsSynonym(synonym)) {
        return synonym;
      }
    }
    
    return null;
  }

  // Single Responsibility: Voice settings
  void _showVoiceSettings() {
    showDialog(
      context: context,
      builder: (context) => const VoiceSettingsDialog(),
    );
  }

  // Single Responsibility: Navigation to learning screen
  void _navigateToLearningScreen() {
    if (_wordEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kelime öğrenme için en az birkaç kelime ekleyin!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      PageTransitions.slideTransition(
        LearningPracticeScreen(wordEntries: _wordEntries),
      ),
    );
  }

  // Single Responsibility: Navigation to practice screen
  void _navigateToPracticeScreen() {
    if (_wordEntries.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quiz ekranı için en az 10 kelime gerekli!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      PageTransitions.scaleTransition(
        PracticeScreen(wordEntries: _wordEntries),
      ),
    );
  }

  // Single Responsibility: Navigation to matching game screen
  void _navigateToMatchingGameScreen() {
    if (_wordEntries.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Eşleştirme oyunu için en az 6 kelime gerekli!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      PageTransitions.slideTransition(
        MatchingGameMenuScreen(wordEntries: _wordEntries),
      ),
    );
  }

  // Single Responsibility: Navigation to cluster game screen
  void _navigateToClusterGameScreen() {
    // Eş anlamlısı olan kelimeleri say
    final wordsWithSynonyms = _wordEntries.where((w) => w.synonyms.isNotEmpty).length;
    
    if (wordsWithSynonyms < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kelime Toplama oyunu için en az 4 eş anlamlılı kelime gerekli!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      PageTransitions.slideTransition(
        WordClusterGameScreen(wordEntries: _wordEntries),
      ),
    );
  }

  // Single Responsibility: Navigation to statistics screen
  void _navigateToStatisticsScreen() {
    Navigator.of(context).push(
      PageTransitions.slideTransition(
        const StatisticsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📚 YDS'),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.themeMode == ThemeMode.light 
                ? Icons.dark_mode 
                : Icons.light_mode,
              color: widget.themeMode == ThemeMode.light 
                ? Colors.yellow 
                : Colors.orange,
            ),
            tooltip: widget.themeMode == ThemeMode.light 
              ? 'Koyu Tema' 
              : 'Açık Tema',
          ),
          IconButton(
            onPressed: _showVoiceSettings,
            icon: const Icon(Icons.record_voice_over, color: Colors.red),
            tooltip: 'Ses Ayarları',
          ),
          IconButton(
            onPressed: _navigateToStatisticsScreen,
            icon: const Icon(Icons.analytics, color: Colors.white),
            tooltip: 'İstatistikler',
          ),
          // Oyunlar popup menüsü
          PopupMenuButton<String>(
            icon: const Icon(Icons.sports_esports, color: Colors.amber),
            tooltip: 'Oyunlar',
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            offset: const Offset(0, 50),
            onSelected: (value) {
              switch (value) {
                case 'matching':
                  _navigateToMatchingGameScreen();
                  break;
                case 'cluster':
                  _navigateToClusterGameScreen();
                  break;
                case 'learning':
                  _navigateToLearningScreen();
                  break;
                case 'quiz':
                  _navigateToPracticeScreen();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'matching',
                child: Row(
                  children: [
                    Icon(Icons.extension, color: Colors.purple.shade400),
                    const SizedBox(width: 12),
                    const Text('Eşleştirme Oyunu'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'cluster',
                child: Row(
                  children: [
                    Icon(Icons.bubble_chart, color: Colors.teal.shade400),
                    const SizedBox(width: 12),
                    const Text('Kelime Toplama'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'learning',
                child: Row(
                  children: [
                    Icon(Icons.school, color: Colors.orange.shade400),
                    const SizedBox(width: 12),
                    const Text('Kelime Öğrenme'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'quiz',
                child: Row(
                  children: [
                    Icon(Icons.quiz, color: Colors.green.shade400),
                    const SizedBox(width: 12),
                    const Text('Quiz'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Dependency Inversion: Using widget abstractions
                    WordInputForm(
                      onAddWord: _handleAddWord,
                      wordEntries: _wordEntries,
                      findExistingWord: _findExistingWord,
                      getRelatedWords: _getRelatedWords,
                      findExistingWordsFromSynonyms: _findExistingWordsFromSynonyms,
                      findMatchedSynonym: _findMatchedSynonym,
                    ),
                    const SizedBox(height: 16),
                    SearchBarWidget(
                      controller: _searchController,
                      onClear: _clearSearch,
                    ),
                    const SizedBox(height: 12),
                    SearchResultsInfo(
                      searchTerm: _searchController.text,
                      resultCount: _filteredWordEntries.length,
                      totalCount: _wordEntries.length,
                      onShowAll: _clearSearch,
                    ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: WordListWidget(
                  words: _filteredWordEntries,
                  searchTerm: _searchController.text,
                  onDeleteWord: _handleDeleteWord,
                  onToggleTranslation: _handleToggleTranslation,
                  onEditWord: _handleEditWord,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }
}