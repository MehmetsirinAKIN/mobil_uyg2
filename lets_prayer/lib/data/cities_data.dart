// Türkiye illeri ve ilçeleri verisi

class CitiesData {
  // Türkiye'nin tüm illeri
  static const List<String> provinces = [
    'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', 'Antalya',
    'Artvin', 'Aydın', 'Balıkesir', 'Bilecik', 'Bingöl', 'Bitlis', 'Bolu',
    'Burdur', 'Bursa', 'Çanakkale', 'Çankırı', 'Çorum', 'Denizli', 'Diyarbakır',
    'Edirne', 'Elazığ', 'Erzincan', 'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun',
    'Gümüşhane', 'Hakkari', 'Hatay', 'Isparta', 'Mersin', 'İstanbul', 'İzmir',
    'Kars', 'Kastamonu', 'Kayseri', 'Kırklareli', 'Kırşehir', 'Kocaeli', 'Konya',
    'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin', 'Muğla', 'Muş',
    'Nevşehir', 'Niğde', 'Ordu', 'Rize', 'Sakarya', 'Samsun', 'Siirt', 'Sinop',
    'Sivas', 'Tekirdağ', 'Tokat', 'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak',
    'Van', 'Yozgat', 'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman', 'Kırıkkale',
    'Batman', 'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük',
    'Kilis', 'Osmaniye', 'Düzce',
  ];

  // İlçeler (bazı büyük şehirler için)
  static const Map<String, List<String>> districts = {
    'İstanbul': [
      'Adalar', 'Arnavutköy', 'Ataşehir', 'Avcılar', 'Bağcılar', 'Bahçelievler',
      'Bakırköy', 'Başakşehir', 'Bayrampaşa', 'Beşiktaş', 'Beykoz', 'Beylikdüzü',
      'Beyoğlu', 'Büyükçekmece', 'Çatalca', 'Çekmeköy', 'Esenler', 'Esenyurt',
      'Eyüpsultan', 'Fatih', 'Gaziosmanpaşa', 'Güngören', 'Kadıköy', 'Kağıthane',
      'Kartal', 'Küçükçekmece', 'Maltepe', 'Pendik', 'Sancaktepe', 'Sarıyer',
      'Silivri', 'Sultanbeyli', 'Sultangazi', 'Şile', 'Şişli', 'Tuzla', 'Ümraniye',
      'Üsküdar', 'Zeytinburnu',
    ],
    'Ankara': [
      'Altındağ', 'Ayaş', 'Bala', 'Beypazarı', 'Çamlıdere', 'Çankaya', 'Çubuk',
      'Elmadağ', 'Güdül', 'Haymana', 'Kalecik', 'Kızılcahamam', 'Nallıhan',
      'Polatlı', 'Şereflikoçhisar', 'Yenimahalle', 'Gölbaşı', 'Keçiören', 'Mamak',
      'Sincan', 'Kazan', 'Akyurt', 'Etimesgut', 'Evren', 'Pursaklar',
    ],
    'İzmir': [
      'Aliağa', 'Bayındır', 'Bergama', 'Bornova', 'Çeşme', 'Dikili', 'Foça',
      'Karaburun', 'Karşıyaka', 'Kemalpaşa', 'Kınık', 'Kiraz', 'Menemen',
      'Ödemiş', 'Seferihisar', 'Selçuk', 'Tire', 'Torbalı', 'Urla', 'Beydağ',
      'Buca', 'Konak', 'Menderes', 'Balçova', 'Çiğli', 'Gaziemir', 'Narlıdere',
      'Güzelbahçe', 'Bayraklı', 'Karabağlar',
    ],
    'Bursa': [
      'Büyükorhan', 'Gemlik', 'Gürsu', 'Harmancık', 'İnegöl', 'İznik', 'Karacabey',
      'Keles', 'Kestel', 'Mudanya', 'Mustafakemalpaşa', 'Nilüfer', 'Orhaneli',
      'Orhangazi', 'Osmangazi', 'Yenişehir', 'Yıldırım',
    ],
    'Antalya': [
      'Akseki', 'Alanya', 'Elmalı', 'Finike', 'Gazipaşa', 'Gündoğmuş', 'Kaş',
      'Kemer', 'Korkuteli', 'Kumluca', 'Manavgat', 'Serik', 'Demre', 'İbradı',
      'Kale', 'Konyaaltı', 'Muratpaşa', 'Döşemealtı', 'Aksu', 'Kepez',
    ],
    'Konya': [
      'Ahırlı', 'Akören', 'Akşehir', 'Altınekin', 'Beyşehir', 'Bozkır', 'Cihanbeyli',
      'Çeltik', 'Çumra', 'Derbent', 'Derebucak', 'Doğanhisar', 'Emirgazi', 'Ereğli',
      'Güneysinir', 'Hadim', 'Halkapınar', 'Hüyük', 'Ilgın', 'Kadınhanı', 'Karapınar',
      'Kulu', 'Meram', 'Sarayönü', 'Selçuklu', 'Seydişehir', 'Taşkent', 'Tuzlukçu',
      'Yalıhüyük', 'Yunak', 'Karatay', 'Akören', 'Altınekin',
    ],
    'Adana': [
      'Aladağ', 'Ceyhan', 'Çukurova', 'Feke', 'İmamoğlu', 'Karaisalı', 'Karataş',
      'Kozan', 'Pozantı', 'Saimbeyli', 'Sarıçam', 'Seyhan', 'Tufanbeyli', 'Yumurtalık',
      'Yüreğir',
    ],
    'Gaziantep': [
      'Araban', 'İslahiye', 'Karkamış', 'Nizip', 'Nurdağı', 'Oğuzeli', 'Şahinbey',
      'Şehitkamil', 'Yavuzeli',
    ],
    'Kayseri': [
      'Akkışla', 'Bünyan', 'Develi', 'Felahiye', 'Hacılar', 'İncesu', 'Kocasinan',
      'Melikgazi', 'Özvatan', 'Pınarbaşı', 'Sarıoğlan', 'Sarız', 'Talas', 'Tomarza',
      'Yahyalı', 'Yeşilhisar',
    ],
    'Mersin': [
      'Anamur', 'Aydıncık', 'Bozyazı', 'Çamlıyayla', 'Erdemli', 'Gülnar', 'Mut',
      'Silifke', 'Tarsus', 'Akdeniz', 'Mezitli', 'Toroslar', 'Yenişehir',
    ],
    'Muş': [
      'Merkez', 'Varto', 'Bulanık', 'Hasköy', 'Korkut', 'Malazgirt',
    ],
  };

  // İlçeleri al
  static List<String> getDistricts(String province) {
    return districts[province] ?? ['Merkez'];
  }

  // İl koordinatları (yaklaşık)
  static Map<String, Map<String, double>> getProvinceCoordinates() {
    return {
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
  }

  // İl koordinatlarını al
  static Map<String, double>? getCoordinates(String province) {
    return getProvinceCoordinates()[province];
  }
}


