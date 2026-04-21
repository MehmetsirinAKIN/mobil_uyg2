import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/word_entry.dart';
import '../services/word_storage_service.dart';
import '../constants/app_colors.dart';
import '../widgets/simple_word_card.dart';

class DailyActivityScreen extends StatefulWidget {
  const DailyActivityScreen({super.key});

  @override
  State<DailyActivityScreen> createState() => _DailyActivityScreenState();
}

class _DailyActivityScreenState extends State<DailyActivityScreen> {
  final WordStorageService _wordService = WordStorageService();
  List<WordEntry> _allWords = [];
  Map<String, List<WordEntry>> _wordsByDate = {};
  bool _isLoading = true;
  String _selectedFilter = 'all';
  
  // Açık olan tarihleri takip et
  final Set<String> _expandedDates = {};

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  Future<void> _loadWords() async {
    setState(() => _isLoading = true);
    
    try {
      _allWords = await _wordService.loadWords();
      _groupWordsByDate();
    } catch (e) {
      print('Error loading words: $e');
    }
    
    setState(() => _isLoading = false);
  }

  void _groupWordsByDate() {
    _wordsByDate.clear();
    
    final now = DateTime.now();
    final filteredWords = _getFilteredWords(now);
    
    for (var word in filteredWords) {
      final dateKey = DateFormat('yyyy-MM-dd').format(word.createdAt);
      if (_wordsByDate[dateKey] == null) {
        _wordsByDate[dateKey] = [];
      }
      _wordsByDate[dateKey]!.add(word);
    }
  }

  List<WordEntry> _getFilteredWords(DateTime now) {
    switch (_selectedFilter) {
      case 'today':
        final today = DateFormat('yyyy-MM-dd').format(now);
        return _allWords.where((word) {
          final wordDate = DateFormat('yyyy-MM-dd').format(word.createdAt);
          return wordDate == today;
        }).toList();
      
      case 'week':
        final weekAgo = now.subtract(const Duration(days: 7));
        return _allWords.where((word) => word.createdAt.isAfter(weekAgo)).toList();
      
      case 'month':
        final monthAgo = DateTime(now.year, now.month - 1, now.day);
        return _allWords.where((word) => word.createdAt.isAfter(monthAgo)).toList();
      
      case 'all':
      default:
        return _allWords;
    }
  }

  String _getFilterTitle() {
    switch (_selectedFilter) {
      case 'today':
        return 'Bugünkü Kelimeler';
      case 'week':
        return 'Son 7 Gün';
      case 'month':
        return 'Son 30 Gün';
      case 'all':
      default:
        return 'Tüm Aktiviteler';
    }
  }

  void _toggleDate(String dateKey) {
    setState(() {
      if (_expandedDates.contains(dateKey)) {
        _expandedDates.remove(dateKey);
      } else {
        _expandedDates.add(dateKey);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getFilterTitle()),
        backgroundColor: Theme.of(context).brightness == Brightness.dark 
            ? const Color(0xFF1C1B1F)
            : Colors.black,
        elevation: 0,
        actions: [
          // Tümünü aç/kapat butonu
          IconButton(
            icon: Icon(
              _expandedDates.length == _wordsByDate.length 
                  ? Icons.unfold_less 
                  : Icons.unfold_more,
            ),
            tooltip: _expandedDates.length == _wordsByDate.length 
                ? 'Tümünü Kapat' 
                : 'Tümünü Aç',
            onPressed: () {
              setState(() {
                if (_expandedDates.length == _wordsByDate.length) {
                  _expandedDates.clear();
                } else {
                  _expandedDates.addAll(_wordsByDate.keys);
                }
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
                _groupWordsByDate();
                _expandedDates.clear();
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(Icons.all_inclusive, size: 20, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Tümü', style: TextStyle(color: Colors.green)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'today',
                child: Row(
                  children: [
                    Icon(Icons.today, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Bugün', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'week',
                child: Row(
                  children: [
                    Icon(Icons.date_range, size: 20, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Son 7 Gün', style: TextStyle(color: Colors.blue)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'month',
                child: Row(
                  children: [
                    Icon(Icons.calendar_month, size: 20, color: Colors.amberAccent),
                    SizedBox(width: 8),
                    Text('Son 30 Gün', style: TextStyle(color: Colors.orange)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_wordsByDate.isEmpty) {
      return _buildEmptyState();
    }

    final sortedDates = _wordsByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Column(
      children: [
        _buildSummaryCard(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDates.length,
            itemBuilder: (context, index) {
              final dateKey = sortedDates[index];
              return _buildDaySection(dateKey);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Bu dönemde kelime eklenmemiş',
            style: TextStyle(fontSize: 18, color: Theme.of(context).textTheme.titleMedium?.color),
          ),
          const SizedBox(height: 8),
          Text(
            'Farklı bir zaman aralığı seçmeyi deneyin',
            style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall?.color),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final totalWords = _wordsByDate.values.fold<int>(0, (sum, words) => sum + words.length);
    final totalDays = _wordsByDate.length;
    final avgPerDay = totalDays > 0 ? (totalWords / totalDays).toStringAsFixed(1) : '0';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.successGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.6), spreadRadius: 1, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _buildSummaryItem('Toplam Kelime', totalWords.toString(), Icons.library_books)),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          Expanded(child: _buildSummaryItem('Aktif Gün', totalDays.toString(), Icons.calendar_today)),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          Expanded(child: _buildSummaryItem('Günlük Ort.', avgPerDay, Icons.trending_up)),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.9)), textAlign: TextAlign.center),
      ],
    );
  }

  Widget _buildDaySection(String dateKey) {
    final words = _wordsByDate[dateKey]!;
    final date = DateTime.parse(dateKey);
    final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == dateKey;
    final isYesterday = DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 1))) == dateKey;
    final isExpanded = _expandedDates.contains(dateKey);
    
    String dateLabel;
    if (isToday) {
      dateLabel = 'Bugün';
    } else if (isYesterday) {
      dateLabel = 'Dün';
    } else {
      dateLabel = DateFormat('dd MMMM yyyy', 'tr_TR').format(date);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark 
            ? const Color(0xFF2B2930)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark 
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Tıklanabilir tarih başlığı
          InkWell(
            onTap: () => _toggleDate(dateKey),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isExpanded 
                    ? AppColors.lightBlue.withOpacity(0.15)
                    : AppColors.lightBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isToday 
                          ? Colors.green.withOpacity(0.2)
                          : AppColors.darkBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isToday ? Icons.today : Icons.calendar_today,
                      color: isToday ? Colors.green : AppColors.darkBlue,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isToday ? Colors.green.shade700 : AppColors.darkBlue,
                          ),
                        ),
                        Text(
                          '${words.length} kelime',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isToday ? Colors.green : AppColors.darkBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      words.length.toString(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Açılır kelime listesi
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: words.map((word) => Container(
                  margin: const EdgeInsets.only(top: 8),
                  child: SimpleWordCard(
                    word: word,
                    onStatusChanged: (status) async {
                      setState(() {
                        word.updateLearningStatus(status);
                      });
                      await _wordService.saveWords(_allWords);
                    },
                  ),
                )).toList(),
              ),
            ),
            crossFadeState: isExpanded 
                ? CrossFadeState.showSecond 
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }
}
