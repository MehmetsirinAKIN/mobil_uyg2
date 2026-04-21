import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  static const String _keyProvince = 'selected_province';
  static const String _keyDistrict = 'selected_district';

  // İl kaydet
  static Future<void> setProvince(String province) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProvince, province);
  }

  // İlçe kaydet
  static Future<void> setDistrict(String district) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDistrict, district);
  }

  // İl al
  static Future<String> getProvince() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyProvince) ?? 'İstanbul';
  }

  // İlçe al
  static Future<String> getDistrict() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDistrict) ?? 'Merkez';
  }

  // Konum bilgisini al
  static Future<Map<String, String>> getLocation() async {
    final province = await getProvince();
    final district = await getDistrict();
    return {
      'province': province,
      'district': district,
    };
  }
}


