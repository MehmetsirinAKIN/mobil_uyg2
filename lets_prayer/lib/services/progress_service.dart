import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const String _keyAblutionCompleted = 'ablution_completed';
  static const String _keyAblutionCount = 'ablution_count';
  static const String _keyPrayerCompleted = 'prayer_completed_';
  static const String _keyPrayerCount = 'prayer_count_';
  static const String _keyTotalPrayers = 'total_prayers';
  static const String _keyLastAblutionDate = 'last_ablution_date';
  static const String _keyLastPrayerDate = 'last_prayer_date_';
  static const String _keyStreakDays = 'streak_days';
  static const String _keyLastActivityDate = 'last_activity_date';

  // Abdest tamamlandı
  static Future<void> markAblutionCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAblutionCompleted, true);
    final count = await getAblutionCount();
    await prefs.setInt(_keyAblutionCount, count + 1);
    await prefs.setString(_keyLastAblutionDate, DateTime.now().toIso8601String());
    await _updateStreak();
  }

  // Abdest sayısını al
  static Future<int> getAblutionCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyAblutionCount) ?? 0;
  }

  // Abdest tamamlandı mı?
  static Future<bool> isAblutionCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAblutionCompleted) ?? false;
  }

  // Namaz tamamlandı
  static Future<void> markPrayerCompleted(String prayerName, String unitName) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_keyPrayerCompleted}$prayerName-$unitName';
    await prefs.setBool(key, true);
    
    // Toplam namaz sayısını artır
    final totalCount = await getTotalPrayerCount();
    await prefs.setInt(_keyTotalPrayers, totalCount + 1);
    
    // Bu namaz için sayacı artır
    final countKey = '${_keyPrayerCount}$prayerName-$unitName';
    final currentCount = prefs.getInt(countKey) ?? 0;
    await prefs.setInt(countKey, currentCount + 1);
    
    await prefs.setString('${_keyLastPrayerDate}$prayerName', DateTime.now().toIso8601String());
    await _updateStreak();
  }

  // Belirli bir namaz tamamlandı mı?
  static Future<bool> isPrayerCompleted(String prayerName, String unitName) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_keyPrayerCompleted}$prayerName-$unitName';
    return prefs.getBool(key) ?? false;
  }

  // Belirli bir namazın sayısını al
  static Future<int> getPrayerCount(String prayerName, String unitName) async {
    final prefs = await SharedPreferences.getInstance();
    final countKey = '${_keyPrayerCount}$prayerName-$unitName';
    return prefs.getInt(countKey) ?? 0;
  }

  // Toplam namaz sayısı
  static Future<int> getTotalPrayerCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyTotalPrayers) ?? 0;
  }

  // Tüm namaz istatistiklerini al
  static Future<Map<String, int>> getAllPrayerStats() async {
    final prefs = await SharedPreferences.getInstance();
    final prayers = ['Sabah', 'Öğle', 'İkindi', 'Akşam', 'Yatsı'];
    final units = ['Sünnet', 'Farz', 'Son Sünnet'];
    
    Map<String, int> stats = {};
    
    for (final prayer in prayers) {
      for (final unit in units) {
        final countKey = '${_keyPrayerCount}$prayer-$unit';
        final count = prefs.getInt(countKey) ?? 0;
        if (count > 0) {
          stats['$prayer $unit'] = count;
        }
      }
    }
    
    return stats;
  }

  // Seri gün sayısı (arka arkaya günler)
  static Future<int> getStreakDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyStreakDays) ?? 0;
  }

  // Seri günü güncelle
  static Future<void> _updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActivityDate = prefs.getString(_keyLastActivityDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (lastActivityDate == null) {
      // İlk aktivite
      await prefs.setInt(_keyStreakDays, 1);
      await prefs.setString(_keyLastActivityDate, today.toIso8601String());
      return;
    }
    
    final lastDate = DateTime.parse(lastActivityDate);
    final lastDay = DateTime(lastDate.year, lastDate.month, lastDate.day);
    final difference = today.difference(lastDay).inDays;
    
    if (difference == 0) {
      // Aynı gün, değişiklik yok
      return;
    } else if (difference == 1) {
      // Ardışık gün
      final currentStreak = prefs.getInt(_keyStreakDays) ?? 0;
      await prefs.setInt(_keyStreakDays, currentStreak + 1);
    } else {
      // Seri kırıldı, sıfırla
      await prefs.setInt(_keyStreakDays, 1);
    }
    
    await prefs.setString(_keyLastActivityDate, today.toIso8601String());
  }

  // Son abdest tarihi
  static Future<DateTime?> getLastAblutionDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString(_keyLastAblutionDate);
    if (dateStr == null) return null;
    return DateTime.parse(dateStr);
  }

  // Son namaz tarihi
  static Future<DateTime?> getLastPrayerDate(String prayerName) async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('${_keyLastPrayerDate}$prayerName');
    if (dateStr == null) return null;
    return DateTime.parse(dateStr);
  }

  // İstatistikleri sıfırla
  static Future<void> resetStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Bugünkü aktivite sayısı
  static Future<int> getTodayActivityCount() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    int count = 0;
    
    // Bugün abdest alındı mı?
    final lastAblution = await getLastAblutionDate();
    if (lastAblution != null) {
      final ablutionDay = DateTime(lastAblution.year, lastAblution.month, lastAblution.day);
      if (ablutionDay == today) count++;
    }
    
    // Bugün namaz kılındı mı?
    final prayers = ['Sabah', 'Öğle', 'İkindi', 'Akşam', 'Yatsı'];
    for (final prayer in prayers) {
      final lastPrayer = await getLastPrayerDate(prayer);
      if (lastPrayer != null) {
        final prayerDay = DateTime(lastPrayer.year, lastPrayer.month, lastPrayer.day);
        if (prayerDay == today) {
          count++;
          break; // Her namaz için bir kez say
        }
      }
    }
    
    return count;
  }
}

