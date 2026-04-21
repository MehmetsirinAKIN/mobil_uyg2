import '../data/steps.dart';
import '../data/prayer_data.dart';
import '../data/quiz_data.dart';

class SearchResult {
  final String id;
  final String title;
  final String? subtitle;
  final String type; // 'dua', 'prayer', 'abdest', 'step'
  final Map<String, dynamic>? data;

  SearchResult({
    required this.id,
    required this.title,
    this.subtitle,
    required this.type,
    this.data,
  });
}

class SearchService {
  // Tüm içerikleri ara
  static List<SearchResult> search(String query) {
    if (query.isEmpty) return [];
    
    final queryLower = query.toLowerCase();
    final List<SearchResult> results = [];
    
    // Abdest adımlarını ara
    for (final step in AblutionSteps.steps) {
      final title = step['title'] ?? '';
      final description = step['description'] ?? '';
      
      if (title.toLowerCase().contains(queryLower) ||
          description.toLowerCase().contains(queryLower)) {
        results.add(SearchResult(
          id: 'abdest_${step['title']}',
          title: title,
          subtitle: description,
          type: 'abdest',
          data: step,
        ));
      }
    }
    
    // Namaz adımlarını ara
    for (final step in PrayerSteps.baseSteps) {
      final title = step['title'] ?? '';
      final duaTr = step['dua_tr'] ?? '';
      final duaAr = step['dua_ar'] ?? '';
      
      if (title.toLowerCase().contains(queryLower) ||
          duaTr.toLowerCase().contains(queryLower) ||
          duaAr.toLowerCase().contains(queryLower)) {
        results.add(SearchResult(
          id: 'prayer_step_${step['title']}',
          title: title,
          subtitle: duaTr,
          type: 'prayer',
          data: step,
        ));
      }
    }
    
    // Namaz vakitlerini ara
    for (final prayer in PrayerData.allPrayers) {
      if (prayer.toLowerCase().contains(queryLower)) {
        final info = PrayerData.getPrayerInfo(prayer);
        results.add(SearchResult(
          id: 'prayer_$prayer',
          title: prayer,
          subtitle: info,
          type: 'prayer',
          data: {'prayerName': prayer},
        ));
      }
    }
    
    // Quiz sorularını ara
    for (final question in QuizData.getAllQuestions()) {
      if (question.question.toLowerCase().contains(queryLower)) {
        results.add(SearchResult(
          id: 'quiz_${question.question}',
          title: question.question,
          subtitle: question.explanation,
          type: 'quiz',
          data: {
            'question': question.question,
            'options': question.options,
            'correctAnswer': question.correctAnswer,
          },
        ));
      }
    }
    
    // Duaları ara (namaz adımlarından)
    final dualar = _extractDualar();
    for (final dua in dualar) {
      final title = (dua['title'] ?? '') as String;
      final duaTr = (dua['dua_tr'] ?? '') as String;
      final duaAr = (dua['dua_ar'] ?? '') as String;
      
      if (title.toLowerCase().contains(queryLower) ||
          duaTr.toLowerCase().contains(queryLower) ||
          duaAr.toLowerCase().contains(queryLower)) {
        results.add(SearchResult(
          id: 'dua_$title',
          title: title,
          subtitle: duaTr,
          type: 'dua',
          data: dua,
        ));
      }
    }
    
    return results;
  }

  // Duaları çıkar
  static List<Map<String, String>> _extractDualar() {
    final List<Map<String, String>> dualar = [];
    
    // Namaz adımlarından duaları çıkar
    for (final step in PrayerSteps.baseSteps) {
      if ((step['dua_ar']?.isNotEmpty ?? false) ||
          (step['dua_tr']?.isNotEmpty ?? false)) {
        dualar.add({
          'title': step['title'] ?? '',
          'dua_ar': step['dua_ar'] ?? '',
          'dua_tr': step['dua_tr'] ?? '',
          'dua': step['dua'] ?? '',
        });
      }
    }
    
    // Niyet, Tekbir, Selam duaları
    if (PrayerSteps.niyet['dua_tr']?.isNotEmpty ?? false) {
      dualar.add({
        'title': PrayerSteps.niyet['title'] ?? '',
        'dua_ar': PrayerSteps.niyet['dua_ar'] ?? '',
        'dua_tr': PrayerSteps.niyet['dua_tr'] ?? '',
      });
    }
    
    if (PrayerSteps.tekbir['dua_tr']?.isNotEmpty ?? false) {
      dualar.add({
        'title': PrayerSteps.tekbir['title'] ?? '',
        'dua_ar': PrayerSteps.tekbir['dua_ar'] ?? '',
        'dua_tr': PrayerSteps.tekbir['dua_tr'] ?? '',
      });
    }
    
    if (PrayerSteps.selamSag['dua_tr']?.isNotEmpty ?? false) {
      dualar.add({
        'title': PrayerSteps.selamSag['title'] ?? '',
        'dua_ar': PrayerSteps.selamSag['dua_ar'] ?? '',
        'dua_tr': PrayerSteps.selamSag['dua_tr'] ?? '',
      });
    }
    
    return dualar;
  }

  // Kategoriye göre filtrele
  static List<SearchResult> filterByCategory(
    List<SearchResult> results,
    String category,
  ) {
    if (category == 'all') return results;
    return results.where((r) => r.type == category).toList();
  }

  // Tüm kategoriler
  static List<String> getCategories() {
    return ['all', 'dua', 'prayer', 'abdest', 'quiz'];
  }
}

