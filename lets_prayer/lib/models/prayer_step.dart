// PrayerStep modeli (prayer_model.dart'dan ayrı bir dosya olarak)

class PrayerStepModel {
  final String title;
  final String image;
  final String duaAr;
  final String duaTr;
  final String? dua;

  PrayerStepModel({
    required this.title,
    required this.image,
    required this.duaAr,
    required this.duaTr,
    this.dua,
  });

  // Map'ten oluştur
  factory PrayerStepModel.fromMap(Map<String, String> map) {
    return PrayerStepModel(
      title: map['title'] ?? '',
      image: map['image'] ?? '',
      duaAr: map['dua_ar'] ?? '',
      duaTr: map['dua_tr'] ?? '',
      dua: map['dua'],
    );
  }

  // Map'e dönüştür
  Map<String, String> toMap() {
    return {
      'title': title,
      'image': image,
      'dua_ar': duaAr,
      'dua_tr': duaTr,
      if (dua != null) 'dua': dua!,
    };
  }
}

// Rekat modeli
class RekatModel {
  final String name;
  final int number;
  final List<PrayerStepModel> steps;

  RekatModel({
    required this.name,
    required this.number,
    required this.steps,
  });
}

// Namaz birimi modeli
class PrayerUnitModel {
  final String name;
  final String prayerName;
  final int rekatCount;
  final List<RekatModel> rekats;

  PrayerUnitModel({
    required this.name,
    required this.prayerName,
    required this.rekatCount,
    required this.rekats,
  });
}


