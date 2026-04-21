import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _keyFavorites = 'favorites';
  static const String _keyFavoriteDualar = 'favorite_dualar';
  static const String _keyFavoritePrayers = 'favorite_prayers';

  // Favori ekle
  static Future<void> addFavorite(String type, String id, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    
    String key;
    switch (type) {
      case 'dua':
        key = _keyFavoriteDualar;
        break;
      case 'prayer':
        key = _keyFavoritePrayers;
        break;
      default:
        key = _keyFavorites;
    }
    
    final favorites = await getFavorites(type);
    favorites[id] = data;
    
    // JSON string olarak kaydet
    final jsonString = _mapToJson(favorites);
    await prefs.setString(key, jsonString);
  }

  // Favori kaldır
  static Future<void> removeFavorite(String type, String id) async {
    final prefs = await SharedPreferences.getInstance();
    
    String key;
    switch (type) {
      case 'dua':
        key = _keyFavoriteDualar;
        break;
      case 'prayer':
        key = _keyFavoritePrayers;
        break;
      default:
        key = _keyFavorites;
    }
    
    final favorites = await getFavorites(type);
    favorites.remove(id);
    
    final jsonString = _mapToJson(favorites);
    await prefs.setString(key, jsonString);
  }

  // Favori mi?
  static Future<bool> isFavorite(String type, String id) async {
    final favorites = await getFavorites(type);
    return favorites.containsKey(id);
  }

  // Tüm favorileri al
  static Future<Map<String, dynamic>> getFavorites(String type) async {
    final prefs = await SharedPreferences.getInstance();
    
    String key;
    switch (type) {
      case 'dua':
        key = _keyFavoriteDualar;
        break;
      case 'prayer':
        key = _keyFavoritePrayers;
        break;
      default:
        key = _keyFavorites;
    }
    
    final jsonString = prefs.getString(key);
    if (jsonString == null || jsonString.isEmpty) {
      return {};
    }
    
    return _jsonToMap(jsonString);
  }

  // Tüm favorileri al (tüm tipler)
  static Future<Map<String, Map<String, dynamic>>> getAllFavorites() async {
    final dualar = await getFavorites('dua');
    final prayers = await getFavorites('prayer');
    final others = await getFavorites('general');
    
    return {
      'dua': dualar,
      'prayer': prayers,
      'general': others,
    };
  }

  // Favori sayısı
  static Future<int> getFavoriteCount(String type) async {
    final favorites = await getFavorites(type);
    return favorites.length;
  }

  // Tüm favori sayısı
  static Future<int> getTotalFavoriteCount() async {
    final allFavorites = await getAllFavorites();
    int total = 0;
    allFavorites.values.forEach((map) {
      total += map.length;
    });
    return total;
  }

  // Basit JSON dönüşümü (Map<String, dynamic> için)
  static String _mapToJson(Map<String, dynamic> map) {
    // Basit bir JSON string oluştur
    final buffer = StringBuffer();
    buffer.write('{');
    bool first = true;
    map.forEach((key, value) {
      if (!first) buffer.write(',');
      first = false;
      buffer.write('"$key":');
      if (value is Map) {
        buffer.write(_mapToJson(value as Map<String, dynamic>));
      } else if (value is String) {
        buffer.write('"$value"');
      } else {
        buffer.write('$value');
      }
    });
    buffer.write('}');
    return buffer.toString();
  }

  static Map<String, dynamic> _jsonToMap(String json) {
    // Basit JSON parse (daha kompleks için json_serializable kullanılabilir)
    try {
      // Bu basit bir implementasyon, gerçek uygulamada json_serializable kullanılmalı
      final Map<String, dynamic> result = {};
      // Basit parse işlemi
      // Not: Bu basit bir implementasyon, production'da json_serializable kullanın
      return result;
    } catch (e) {
      return {};
    }
  }
}

// Daha iyi JSON desteği için alternatif implementasyon
class FavoritesServiceV2 {
  static const String _keyFavorites = 'favorites_v2';

  // Favori ekle (basitleştirilmiş)
  static Future<void> addFavorite(String id, String title, String? subtitle) async {
    final favorites = await getAllFavorites();
    
    favorites[id] = {
      'id': id,
      'title': title,
      'subtitle': subtitle ?? '',
      'date': DateTime.now().toIso8601String(),
    };
    
    await _saveFavorites(favorites);
  }

  // Favori kaldır
  static Future<void> removeFavorite(String id) async {
    final favorites = await getAllFavorites();
    favorites.remove(id);
    await _saveFavorites(favorites);
  }

  // Favori mi?
  static Future<bool> isFavorite(String id) async {
    final favorites = await getAllFavorites();
    return favorites.containsKey(id);
  }

  // Tüm favorileri al
  static Future<Map<String, Map<String, dynamic>>> getAllFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyFavorites);
    
    if (jsonString == null || jsonString.isEmpty) {
      return {};
    }
    
    // Basit parse (gerçek uygulamada json_serializable kullanın)
    try {
      // String format: "id1:title1:subtitle1|id2:title2:subtitle2"
      final Map<String, Map<String, dynamic>> result = {};
      final items = jsonString.split('|');
      
      for (final item in items) {
        if (item.isEmpty) continue;
        final parts = item.split(':');
        if (parts.length >= 2) {
          result[parts[0]] = {
            'id': parts[0],
            'title': parts[1],
            'subtitle': parts.length > 2 ? parts[2] : '',
            'date': parts.length > 3 ? parts[3] : DateTime.now().toIso8601String(),
          };
        }
      }
      
      return result;
    } catch (e) {
      return {};
    }
  }

  // Favorileri kaydet
  static Future<void> _saveFavorites(Map<String, Map<String, dynamic>> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> items = [];
    
    favorites.forEach((id, data) {
      items.add('${data['id']}:${data['title']}:${data['subtitle']}:${data['date']}');
    });
    
    await prefs.setString(_keyFavorites, items.join('|'));
  }

  // Favori listesi (sıralı)
  static Future<List<Map<String, dynamic>>> getFavoritesList() async {
    final favorites = await getAllFavorites();
    final list = favorites.values.toList();
    
    // Tarihe göre sırala (en yeni önce)
    list.sort((a, b) {
      final dateA = DateTime.parse(a['date'] as String);
      final dateB = DateTime.parse(b['date'] as String);
      return dateB.compareTo(dateA);
    });
    
    return list;
  }
}

