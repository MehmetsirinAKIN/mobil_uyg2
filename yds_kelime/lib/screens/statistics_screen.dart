import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/word_entry.dart';
import '../services/word_storage_service.dart';
import '../constants/app_colors.dart';
import '../utils/page_transitions.dart';
import 'daily_activity_screen.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final WordStorageService _wordService = WordStorageService();
  List<WordEntry> _allWords = [];
  Map<String, List<WordEntry>> _wordsByDate = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);
    
    try {
      _allWords = await _wordService.loadWords();
      _groupWordsByDate();
    } catch (e) {
      print('Error loading statistics: $e');
    }
    
    setState(() => _isLoading = false);
  }

  void _groupWordsByDate() {
    _wordsByDate.clear();
    
    for (var word in _allWords) {
      final dateKey = DateFormat('yyyy-MM-dd').format(word.createdAt);
      if (_wordsByDate[dateKey] == null) {
        _wordsByDate[dateKey] = [];
      }
      _wordsByDate[dateKey]!.add(word);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊    İstatistikler'),
        backgroundColor: Theme.of(context).brightness == Brightness.dark 
            ? const Color(0xFF1C1B1F)
            : const Color(0xFF080843),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverallStats(),
                  const SizedBox(height: 24),
                  _buildLearningStatusStats(),
                  const SizedBox(height: 24),
                  _buildDailyActivityButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildOverallStats() {
    final totalWords = _allWords.length;
    final knownWords = _allWords.where((w) => w.learningStatus == LearningStatus.known).length;
    final uncertainWords = _allWords.where((w) => w.learningStatus == LearningStatus.uncertain).length;
    final unknownWords = _allWords.where((w) => w.learningStatus == LearningStatus.unknown).length;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: AppColors.darkBlue, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Genel İstatistikler',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Toplam Kelime',
                    totalWords.toString(),
                    Icons.library_books,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Öğrenilen',
                    knownWords.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Belirsiz',
                    uncertainWords.toString(),
                    Icons.help_outline,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Bilinmeyen',
                    unknownWords.toString(),
                    Icons.circle_outlined,
                    Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLearningStatusStats() {
    final totalWords = _allWords.length;
    if (totalWords == 0) return const SizedBox();

    final knownWords = _allWords.where((w) => w.learningStatus == LearningStatus.known).length;
    final uncertainWords = _allWords.where((w) => w.learningStatus == LearningStatus.uncertain).length;
    final unknownWords = _allWords.where((w) => w.learningStatus == LearningStatus.unknown).length;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart, color: AppColors.darkBlue, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Öğrenme Durumu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildProgressBar('Öğrenilen', knownWords, totalWords, Colors.green),
            const SizedBox(height: 12),
            _buildProgressBar('Belirsiz', uncertainWords, totalWords, Colors.orange),
            const SizedBox(height: 12),
            _buildProgressBar('Bilinmeyen', unknownWords, totalWords, Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(String label, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total) : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            Text(
              '$count (${(percentage * 100).toInt()}%)',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Theme.of(context).brightness == Brightness.dark 
              ? Colors.grey.shade700
              : Colors.grey.shade200,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _buildDailyActivityButton() {
    final totalDays = _wordsByDate.length;
    final recentDays = _wordsByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    final recentActivity = recentDays.take(3).map((date) {
      final words = _wordsByDate[date]!.length;
      final dateObj = DateTime.parse(date);
      final isToday = DateFormat('yyyy-MM-dd').format(DateTime.now()) == date;
      final isYesterday = DateFormat('yyyy-MM-dd').format(
        DateTime.now().subtract(const Duration(days: 1))
      ) == date;
      
      String label;
      if (isToday) {
        label = 'Bugün: $words kelime';
      } else if (isYesterday) {
        label = 'Dün: $words kelime';
      } else {
        label = '${DateFormat('dd/MM').format(dateObj)}: $words kelime';
      }
      return label;
    }).toList();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            PageTransitions.slideTransition(const DailyActivityScreen()),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.calendar_today,
                      color: AppColors.darkBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Günlük Aktiviteler',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey.shade400,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Özet bilgiler
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.grey.shade800
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.insights,
                          color: Colors.blue.shade600,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$totalDays aktif gün',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                    if (recentActivity.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...recentActivity.map((activity) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade400,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              activity,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ],
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Detay butonu
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.lightBlue.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  'Detaylı görünüm için tıklayın',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.darkBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}