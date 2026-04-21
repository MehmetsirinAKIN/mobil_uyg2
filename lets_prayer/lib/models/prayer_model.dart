class PrayerStep {
  final String title;     // Kıyam, Rükû, Secde
  final String image;     // assets/images/...
  final String dua;       // okunacak dua

  PrayerStep({required this.title, required this.image, required this.dua});
}

class Rekat {
  final String name;      // 1. Rekat, 2. Rekat
  final List<PrayerStep> steps;

  Rekat({required this.name, required this.steps});
}

class PrayerUnit {
  final String name;             // Sabah Sünneti
  final List<Rekat> rekats;

  PrayerUnit({required this.name, required this.rekats});
}
