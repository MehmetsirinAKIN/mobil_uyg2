import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/geographic_data.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  List<City>? _cities;
  List<Mountain>? _mountains;
  List<River>? _rivers;
  List<Lake>? _lakes;
  List<Plateau>? _plateaus;
  List<Plain>? _plains;

  // Şehirler
  Future<List<City>> getCities() async {
    if (_cities != null) return _cities!;
    
    final String response = await rootBundle.loadString('assets/data/cities.json');
    final Map<String, dynamic> data = json.decode(response);
    _cities = (data['cities'] as List).map((json) => City.fromJson(json)).toList();
    return _cities!;
  }

  // Dağlar
  Future<List<Mountain>> getMountains() async {
    if (_mountains != null) return _mountains!;
    
    final String response = await rootBundle.loadString('assets/data/mountains.json');
    final Map<String, dynamic> data = json.decode(response);
    _mountains = (data['mountains'] as List).map((json) => Mountain.fromJson(json)).toList();
    return _mountains!;
  }

  // Akarsular
  Future<List<River>> getRivers() async {
    if (_rivers != null) return _rivers!;
    
    final String response = await rootBundle.loadString('assets/data/rivers.json');
    final Map<String, dynamic> data = json.decode(response);
    _rivers = (data['rivers'] as List).map((json) => River.fromJson(json)).toList();
    return _rivers!;
  }

  // Göller
  Future<List<Lake>> getLakes() async {
    if (_lakes != null) return _lakes!;
    
    final String response = await rootBundle.loadString('assets/data/lakes.json');
    final Map<String, dynamic> data = json.decode(response);
    _lakes = (data['lakes'] as List).map((json) => Lake.fromJson(json)).toList();
    return _lakes!;
  }

  // Platolar
  Future<List<Plateau>> getPlateaus() async {
    if (_plateaus != null) return _plateaus!;
    
    final String response = await rootBundle.loadString('assets/data/plateaus.json');
    final Map<String, dynamic> data = json.decode(response);
    _plateaus = (data['plateaus'] as List).map((json) => Plateau.fromJson(json)).toList();
    return _plateaus!;
  }

  // Ovalar
  Future<List<Plain>> getPlains() async {
    if (_plains != null) return _plains!;
    
    final String response = await rootBundle.loadString('assets/data/plains.json');
    final Map<String, dynamic> data = json.decode(response);
    _plains = (data['plains'] as List).map((json) => Plain.fromJson(json)).toList();
    return _plains!;
  }

  // Zorluk seviyesine göre filtreleme
  List<T> filterByDifficulty<T>(List<T> items, String difficulty) {
    return items.where((item) {
      if (item is City) return item.difficulty == difficulty;
      if (item is Mountain) return item.difficulty == difficulty;
      if (item is River) return item.difficulty == difficulty;
      if (item is Lake) return item.difficulty == difficulty;
      if (item is Plateau) return item.difficulty == difficulty;
      if (item is Plain) return item.difficulty == difficulty;
      return false;
    }).toList();
  }

  // Rastgele öğe seçme
  T getRandomItem<T>(List<T> items) {
    items.shuffle();
    return items.first;
  }
}