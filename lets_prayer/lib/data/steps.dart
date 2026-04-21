// Abdest adımları verisi
class AblutionSteps {
  static const List<Map<String, String>> steps = [
    {
      'title': 'Niyet',
      'description': 'Abdest almaya niyet edilir.',
      'image': 'assets/images/niyet_abdest.png',
      'audio': 'audio/niyet.mp3',
    },
    {
      'title': 'Eller Yıkama',
      'description': 'Eller bileklere kadar üç kere yıkanır.',
      'image': 'assets/images/eller_yikama.png',
      'audio': 'audio/eller.mp3',
    },
    {
      'title': 'Ağız – Burun – Yüz',
      'description': 'Ağız ve burun üçer kez, yüz tamamen yıkanır.',
      'image': 'assets/images/agiz_burun_yikama.png',
      'audio': 'audio/agiz.mp3',
    },
    {
      'title': 'Yüz Yıkama',
      'description': 'Yüz tamamen üç defa yıkanır.',
      'image': 'assets/images/yuz_yikama.png',
      'audio': 'audio/yuz.mp3',
    },
    {
      'title': 'Kollar',
      'description': 'Kollar dirseklerle birlikte üç defa yıkanır.',
      'image': 'assets/images/kol_yikama.png',
      'audio': 'audio/kol.mp3',
    },
    {
      'title': 'Baş Meshi',
      'description': 'Başın dörtte biri mesh edilir.',
      'image': 'assets/images/bas_mesh.png',
      'audio': 'audio/bas.mp3',
    },
    {
      'title': 'Kulaklar',
      'description': 'Kulakların içi işaret parmaklarıyla, arkası başparmakla mesh edilir.',
      'image': 'assets/images/kulak_yikama.png',
      'audio': 'audio/kulak.mp3',
    },
    {
      'title': 'Ayaklar',
      'description': 'Ayaklar topuklarla birlikte üç kez yıkanır.',
      'image': 'assets/images/ayak_yikama.png',
      'audio': 'audio/ayak.mp3',
    },
  ];

  // Doğru sıralama (oyun için)
  static const List<String> correctOrder = [
    'Niyet et',
    'Ellerini yıka',
    'Ağız ve burunu yıka',
    'Yüzünü yıka',
    'Kolları yıka',
    'Başını mesh et',
    'Kulaklarını mesh et',
    'Ayakları yıka',
  ];
}

// Namaz adımları verisi
class PrayerSteps {
  // Temel namaz adımları
  static const List<Map<String, String>> baseSteps = [
    {
      'title': 'Kıyam',
      'image': 'assets/images/kiyam_el_bagli.png',
      'dua_ar': 'سُبْحَانَكَ اللّهُمَّ ... + الفَاتِحَةُ ... + قُلْ هُوَ اللَّهُ أَحَدٌ',
      'dua': 'Sübhâneke Allahümme ... + Fâtiha Suresi ... + Kısa sure (İhlâs Suresi)',
      'dua_tr': 'Sübhâneke duası, ardından Fâtiha Suresi ve bir kısa sure okunur.',
    },
    {
      'title': 'Rükû',
      'image': 'assets/images/ruku2.png',
      'dua_ar': 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
      'dua': 'Sübhâne rabbiyel azîm.',
      'dua_tr': 'Yüce Rabbimi tesbih ederim.',
    },
    {
      'title': 'Rükûdan Doğrulma',
      'image': 'assets/images/kiyam2.png',
      'dua_ar': 'سَمِعَ اللّٰهُ لِمَنْ حَمِدَهُ\nرَبَّنَا لَكَ الْـحَمْدُ',
      'dua': 'Semiallahu limen hamideh\nRabbena leke\'l-hamd',
      'dua_tr': 'Allah, kendisine hamd edeni işitir.\nRabbimiz! Hamd sanadır.',
    },
    {
      'title': 'Secde',
      'image': 'assets/images/secde2.png',
      'dua_ar': 'سُبْحَانَ رَبِّيَ الأَعْلَى',
      'dua': 'Sübhâne rabbiyel a\'lâ.',
      'dua_tr': 'En yüce Rabbimi tesbih ederim.',
    },
    {
      'title': '1. Oturma',
      'image': 'assets/images/oturus2.png',
      'dua_ar': '',
      'dua_tr': '',
    },
    {
      'title': 'Secde (2)',
      'image': 'assets/images/secde2.png',
      'dua_ar': 'سُبْحَانَ رَبِّيَ الأَعْلَى',
      'dua': 'Sübhâne rabbiyel a\'lâ.',
      'dua_tr': 'En yüce Rabbimi tesbih ederim.',
    },
    {
      'title': '2. Oturma',
      'image': 'assets/images/oturus2.png',
      'dua_ar': 'التَّحِيَّاتُ لِلَّهِ...',
      'dua_tr': 'Ettehiyyâtü, Allahümme salli ve bârik duaları.',
    },
  ];

  // Niyet ve Tekbir
  static const Map<String, String> niyet = {
    'title': 'Niyet',
    'image': 'assets/images/niyet.png',
    'dua_ar': 'نَوَيْتُ أَنْ أُصَلِّيَ',
    'dua_tr': 'Niyet ettim Allah rızası için namaz kılmaya.',
  };

  static const Map<String, String> tekbir = {
    'title': 'İftitah Tekbiri',
    'image': 'assets/images/tekbir2.png',
    'dua_ar': 'اللَّهُ أَكْبَرُ',
    'dua_tr': 'Allah en büyüktür.',
  };

  // Selam adımları
  static const Map<String, String> selamSag = {
    'title': 'Sağa Selam',
    'image': 'assets/images/selam_sag2.png',
    'dua_ar': 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
    'dua_tr': 'Allah\'ın selamı ve rahmeti üzerinize olsun.',
  };

  static const Map<String, String> selamSol = {
    'title': 'Sola Selam',
    'image': 'assets/images/selam_sol2.png',
    'dua_ar': 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
    'dua_tr': 'Allah\'ın selamı ve rahmeti üzerinize olsun.',
  };

  static const Map<String, String> namazSonuDua = {
    'title': 'Namaz Sonu Dua',
    'image': 'assets/images/dua2.png',
    'dua_ar': 'اللّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ',
    'dua_tr': 'Allah\'ım! Beni çokça tövbe edenlerden eyle.',
  };
}


