import 'dart:math';

class DistanceService {
  // İki nokta arasındaki mesafeyi hesapla (Haversine formülü)
  static double calculateDistance(
    double lat1, double lon1, 
    double lat2, double lon2
  ) {
    const double earthRadius = 6371; // km
    
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  // Mesafeye göre puan hesapla
  static int calculateScore(double distance) {
    if (distance <= 50) return 100;
    if (distance <= 100) return 80;
    if (distance <= 200) return 60;
    if (distance <= 300) return 40;
    if (distance <= 500) return 20;
    return 10;
  }

  // Mesafe kategorisi
  static String getDistanceCategory(double distance) {
    if (distance <= 50) return 'Mükemmel!';
    if (distance <= 100) return 'Çok İyi!';
    if (distance <= 200) return 'İyi!';
    if (distance <= 300) return 'Fena Değil';
    if (distance <= 500) return 'Uzak';
    return 'Çok Uzak';
  }
}