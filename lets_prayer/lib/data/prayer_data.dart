// Namaz verileri ve yapılandırması

class PrayerData {
  // Namaz vakitleri ve rekat sayıları
  static const Map<String, List<Map<String, dynamic>>> prayerUnits = {
    'Sabah': [
      {'unit': 'Sünnet', 'rekat': 2},
      {'unit': 'Farz', 'rekat': 2},
    ],
    'Öğle': [
      {'unit': 'Sünnet', 'rekat': 4},
      {'unit': 'Farz', 'rekat': 4},
      {'unit': 'Son Sünnet', 'rekat': 2},
    ],
    'İkindi': [
      {'unit': 'Sünnet', 'rekat': 4},
      {'unit': 'Farz', 'rekat': 4},
    ],
    'Akşam': [
      {'unit': 'Farz', 'rekat': 3},
      {'unit': 'Son Sünnet', 'rekat': 2},
    ],
    'Yatsı': [
      {'unit': 'Sünnet', 'rekat': 4},
      {'unit': 'Farz', 'rekat': 4},
      {'unit': 'Son Sünnet', 'rekat': 2},
    ],
  };

  // Namaz bilgileri
  static const Map<String, String> prayerInfo = {
    'Sabah': 'Sabah namazı 2 sünnet ve 2 farzdan oluşur. Güne huzurla başlamak için önemlidir.',
    'Öğle': 'Öğle namazı gün ortasında nefes alma ve kulluk bilincini tazeleme fırsatıdır.',
    'İkindi': 'İkindi namazı, öğleden sonra kılınır ve gafletten korunmayı hatırlatır.',
    'Akşam': 'Akşam namazı güneş battıktan sonra kılınır. Günü ibadetle sonlandırmak için mühimdir.',
    'Yatsı': 'Yatsı namazı gecenin bereketine ulaşmak ve manevi huzur bulmak içindir.',
  };

  // Namaz ikonları
  static const Map<String, String> prayerIcons = {
    'Sabah': 'wb_twilight',
    'Öğle': 'wb_sunny_outlined',
    'İkindi': 'sunny',
    'Akşam': 'nightlight_outlined',
    'Yatsı': 'nights_stay_outlined',
  };

  // Namaz vakitleri için renkler
  static const Map<String, int> prayerColors = {
    'Sabah': 0xFF1A237E, // Koyu mavi
    'Öğle': 0xFFFF6F00, // Turuncu
    'İkindi': 0xFFE65100, // Koyu turuncu
    'Akşam': 0xFF424242, // Gri
    'Yatsı': 0xFF1A237E, // Koyu mavi
  };

  // Namaz birimlerini al
  static List<Map<String, dynamic>> getPrayerUnits(String prayerName) {
    return prayerUnits[prayerName] ?? [];
  }

  // Namaz bilgisini al
  static String getPrayerInfo(String prayerName) {
    return prayerInfo[prayerName] ?? 'Bilgi bulunamadı.';
  }

  // Namaz ikonunu al
  static String getPrayerIcon(String prayerName) {
    return prayerIcons[prayerName] ?? 'access_time';
  }

  // Tüm namaz vakitleri listesi
  static List<String> get allPrayers => prayerUnits.keys.toList();
}


