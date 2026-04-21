import 'dart:convert';
import 'package:http/http.dart' as http;

class PrayerTime {
  final String name;
  final DateTime time;
  final bool isNext;

  PrayerTime({
    required this.name,
    required this.time,
    this.isNext = false,
  });
}

class PrayerTimesService {
  // Diyanet İşleri Başkanlığı API
  static const String baseUrl = 'https://api.collectapi.com/pray/all';
  // Alternatif: Açık kaynak API
  // static const String baseUrl = 'https://api.aladhan.com/v1/calendar';
  
  // Şehir ID'leri (Diyanet API için)
  // İstanbul: 34, Ankara: 6, İzmir: 35, vs.
  static const Map<String, int> cityIds = {
    'İstanbul': 34,
    'Ankara': 6,
    'İzmir': 35,
    'Bursa': 16,
    'Antalya': 7,
    'Adana': 1,
    'Konya': 42,
    'Gaziantep': 27,
    'Kayseri': 38,
    'Mersin': 33,
  };

  // Basit bir API kullanarak namaz vakitlerini al
  // Not: Gerçek API key gerektirebilir, bu örnek için basit bir yapı
  static Future<Map<String, String>> getPrayerTimes({
    String? province,
    String? district,
  }) async {
    try {
      // Aladhan API (ücretsiz, API key gerektirmez)
      final now = DateTime.now();
      final day = now.day;
      final month = now.month;
      final year = now.year;
      
      // Konum koordinatlarını al
      double lat = 41.0082; // İstanbul varsayılan
      double lng = 28.9784;
      
      if (province != null) {
        final coords = _getProvinceCoordinates(province);
        if (coords != null) {
          lat = coords['lat']!;
          lng = coords['lng']!;
        }
      }
      
      final method = 13; // Diyanet İşleri Başkanlığı metodu
      
      final url = Uri.parse(
        'https://api.aladhan.com/v1/calendar/$year/$month?latitude=$lat&longitude=$lng&method=$method'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final todayData = data['data'][day - 1];
        final timings = todayData['timings'];

        return {
          'İmsak': _formatTime(timings['Fajr']),
          'Güneş': _formatTime(timings['Sunrise']),
          'Öğle': _formatTime(timings['Dhuhr']),
          'İkindi': _formatTime(timings['Asr']),
          'Akşam': _formatTime(timings['Maghrib']),
          'Yatsı': _formatTime(timings['Isha']),
        };
      } else {
        // API hatası durumunda örnek saatler döndür
        return _getDefaultTimes();
      }
    } catch (e) {
      // Hata durumunda varsayılan saatler
      return _getDefaultTimes();
    }
  }

  // Varsayılan saatler (API çalışmazsa)
  static Map<String, String> _getDefaultTimes() {
    return {
      'İmsak': '05:30',
      'Güneş': '07:00',
      'Öğle': '12:30',
      'İkindi': '15:30',
      'Akşam': '18:00',
      'Yatsı': '19:30',
    };
  }

  // Saat formatını düzenle (HH:mm)
  static String _formatTime(String timeString) {
    // "05:30 (GMT+3)" formatından "05:30" al
    return timeString.split(' ')[0];
  }

  // Namaz vakitlerini DateTime listesi olarak al
  static Future<List<PrayerTime>> getPrayerTimesList({String? province, String? district}) async {
    final times = await getPrayerTimes(province: province, district: district);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    List<PrayerTime> prayerTimes = [];
    bool nextFound = false;

    final prayerOrder = ['İmsak', 'Güneş', 'Öğle', 'İkindi', 'Akşam', 'Yatsı'];
    
    for (final prayerName in prayerOrder) {
      final timeStr = times[prayerName] ?? '00:00';
      final parts = timeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      
      DateTime prayerDateTime = DateTime(today.year, today.month, today.day, hour, minute);
      
      // Eğer vakit geçtiyse yarınki vakti al
      if (prayerDateTime.isBefore(now) && prayerName != 'Yatsı') {
        prayerDateTime = prayerDateTime.add(const Duration(days: 1));
      }
      
      // Bir sonraki namazı işaretle
      bool isNext = !nextFound && prayerDateTime.isAfter(now);
      if (isNext) {
        nextFound = true;
      }
      
      prayerTimes.add(PrayerTime(
        name: prayerName,
        time: prayerDateTime,
        isNext: isNext,
      ));
    }

    return prayerTimes;
  }

  // Bir sonraki namaz vakti
  static Future<PrayerTime?> getNextPrayerTime({String? province, String? district}) async {
    final times = await getPrayerTimesList(province: province, district: district);
    return times.firstWhere(
      (prayer) => prayer.isNext,
      orElse: () => times.first, // Eğer bulunamazsa ilkini döndür
    );
  }

  // Belirli bir namazın vakti
  static Future<DateTime?> getPrayerTime(String prayerName) async {
    final times = await getPrayerTimes();
    final timeStr = times[prayerName];
    
    if (timeStr == null) return null;
    
    final parts = timeStr.split(':');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return DateTime(
      today.year,
      today.month,
      today.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  // Kalan süreyi hesapla
  static String getTimeRemaining(DateTime prayerTime) {
    final now = DateTime.now();
    final difference = prayerTime.difference(now);
    
    if (difference.isNegative) {
      return 'Vakit geçti';
    }
    
    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);
    
    if (hours > 0) {
      return '$hours saat $minutes dakika';
    } else {
      return '$minutes dakika';
    }
  }

  // İl koordinatlarını al
  static Map<String, double>? _getProvinceCoordinates(String province) {
    final coordinates = {
      'İstanbul': {'lat': 41.0082, 'lng': 28.9784},
      'Ankara': {'lat': 39.9334, 'lng': 32.8597},
      'İzmir': {'lat': 38.4237, 'lng': 27.1428},
      'Bursa': {'lat': 40.1826, 'lng': 29.0665},
      'Antalya': {'lat': 36.8841, 'lng': 30.7056},
      'Konya': {'lat': 37.8746, 'lng': 32.4932},
      'Adana': {'lat': 36.9914, 'lng': 35.3308},
      'Gaziantep': {'lat': 37.0662, 'lng': 37.3833},
      'Kayseri': {'lat': 38.7312, 'lng': 35.4787},
      'Mersin': {'lat': 36.8000, 'lng': 34.6333},
    };
    return coordinates[province];
  }
}

