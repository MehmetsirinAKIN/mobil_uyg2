import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';


Future<LatLng?> adresiKoordinataCevir(String adres) async {
  final url =
      'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(adres)}&format=json&limit=1';

  final response = await http.get(Uri.parse(url), headers: {
    'User-Agent': 'flutter-parsel-uygulamasi' // Nominatim bunu zorunlu tutar
  });

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data.isNotEmpty) {
      final lat = double.parse(data[0]['lat']);
      final lon = double.parse(data[0]['lon']);
      return LatLng(lat, lon);
    }
  }
  return null;
}
