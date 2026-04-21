import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class EnhancedTurkeyMap extends StatefulWidget {
  final Function(double latitude, double longitude) onTap;
  final bool showResult;
  final Map<String, double>? targetLocation;
  final bool showCities;
  final String gameMode;

  const EnhancedTurkeyMap({
    super.key,
    required this.onTap,
    this.showResult = false,
    this.targetLocation,
    this.showCities = false,
    this.gameMode = '',
  });

  @override
  State<EnhancedTurkeyMap> createState() => _EnhancedTurkeyMapState();
}

class _EnhancedTurkeyMapState extends State<EnhancedTurkeyMap> {
  final MapController _mapController = MapController();
  LatLng? _userGuess;
  
  // Türkiye'nin merkezi ve sınırları
  static const LatLng _turkeyCenter = LatLng(39.0, 35.0);
  static const double _initialZoom = 6.2;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _turkeyCenter,
            initialZoom: _initialZoom,
            minZoom: 5.5,
            maxZoom: 10.0,
            // Türkiye sınırlarını sınırla - daha geniş alan
            cameraConstraint: CameraConstraint.contain(
              bounds: LatLngBounds(
                const LatLng(34.0, 24.0), // Güneybatı - daha geniş
                const LatLng(43.0, 46.0), // Kuzeydoğu - daha geniş
              ),
            ),
            onTap: (tapPosition, point) {
              if (!widget.showResult) {
                setState(() {
                  _userGuess = point;
                });
                widget.onTap(point.latitude, point.longitude);
              }
            },
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            // Harita katmanı - OpenStreetMap
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.kpss_cografya',
              maxZoom: 19,
            ),
            
            // Alternatif harita katmanı - Topografik
            // TileLayer(
            //   urlTemplate: 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png',
            //   subdomains: const ['a', 'b', 'c'],
            //   userAgentPackageName: 'com.example.kpss_cografya',
            // ),
            
            // Türkiye sınırları vurgusu
            PolygonLayer(
              polygons: [
                Polygon(
                  points: _getTurkeyBorderPoints(),
                  color: Colors.transparent, // İç dolgu yok
                  borderColor: const Color(0xFFE30A17), // Türk bayrağı kırmızısı
                  borderStrokeWidth: 3.0, // Kalın çizgi
                  isFilled: false, // Sadece sınır çizgisi
                ),
              ],
            ),
            
            // Şehir işaretleri - kaldırıldı
            // if (widget.showCities) _buildCityMarkers(),
            
            // Oyun markerları
            _buildGameMarkers(),
            
            // Polyline (çizgi) katmanı
            if (widget.showResult && _userGuess != null && widget.targetLocation != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [
                      _userGuess!,
                      LatLng(
                        widget.targetLocation!['lat']!,
                        widget.targetLocation!['lon']!,
                      ),
                    ],
                    color: Colors.blue,
                    strokeWidth: 3,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  // Oyun markerları
  Widget _buildGameMarkers() {
    List<Marker> markers = [];
    
    // Kullanıcının tahmini
    if (_userGuess != null) {
      markers.add(
        Marker(
          point: _userGuess!,
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.my_location,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }
    
    // Hedef konum (sonuç gösterildiğinde)
    if (widget.showResult && widget.targetLocation != null) {
      final targetPoint = LatLng(
        widget.targetLocation!['lat']!,
        widget.targetLocation!['lon']!,
      );
      
      markers.add(
        Marker(
          point: targetPoint,
          width: 50,
          height: 50,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              _getGameModeIcon(),
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      );
      
      // Mesafe göstergesi
      if (_userGuess != null) {
        final midPoint = LatLng(
          (_userGuess!.latitude + targetPoint.latitude) / 2,
          (_userGuess!.longitude + targetPoint.longitude) / 2,
        );
        
        markers.add(
          Marker(
            point: midPoint,
            width: 120,
            height: 40,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${_calculateDistance(_userGuess!, targetPoint).toStringAsFixed(0)} km',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return MarkerLayer(markers: markers);
  }

  // Şehir markerları
  Widget _buildCityMarkers() {
    final cities = [
      {'name': 'İstanbul', 'lat': 41.0082, 'lon': 28.9784},
      {'name': 'Ankara', 'lat': 39.9334, 'lon': 32.8597},
      {'name': 'İzmir', 'lat': 38.4192, 'lon': 27.1287},
      {'name': 'Bursa', 'lat': 40.1826, 'lon': 29.0665},
      {'name': 'Antalya', 'lat': 36.8969, 'lon': 30.7133},
      {'name': 'Adana', 'lat': 37.0000, 'lon': 35.3213},
    ];

    List<Marker> cityMarkers = cities.map((city) {
      return Marker(
        point: LatLng(city['lat'] as double, city['lon'] as double),
        width: 60,
        height: 30,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            city['name'] as String,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }).toList();

    return MarkerLayer(markers: cityMarkers);
  }

  // Oyun moduna göre ikon seç
  IconData _getGameModeIcon() {
    switch (widget.gameMode) {
      case 'cities':
        return Icons.location_city;
      case 'mountains':
        return Icons.terrain;
      case 'rivers':
        return Icons.water;
      case 'lakes':
        return Icons.water_drop;
      case 'plateaus':
        return Icons.landscape;
      case 'plains':
        return Icons.grass;
      default:
        return Icons.flag;
    }
  }

  // Türkiye sınırlarının detaylı noktaları
  List<LatLng> _getTurkeyBorderPoints() {
    // Gerçek Türkiye sınırları - detaylı koordinatlar
    return [
      // Karadeniz kıyısı (batıdan doğuya)
      const LatLng(41.8273, 27.9612), // İğneada
      const LatLng(41.7500, 28.2000), // Kırklareli
      const LatLng(41.6833, 28.8333), // İstanbul Boğazı
      const LatLng(41.5000, 29.1000), // İstanbul
      const LatLng(41.4500, 30.7833), // Sakarya
      const LatLng(41.3167, 31.8833), // Bartın
      const LatLng(41.2833, 32.3500), // Kastamonu
      const LatLng(41.2000, 33.7000), // Sinop
      const LatLng(41.1500, 35.9000), // Samsun
      const LatLng(41.0000, 37.8833), // Ordu
      const LatLng(40.9833, 39.7167), // Trabzon
      const LatLng(41.1167, 40.9167), // Rize
      const LatLng(41.1833, 41.6333), // Artvin
      
      // Gürcistan sınırı
      const LatLng(41.5500, 41.5500),
      const LatLng(41.6000, 42.6000),
      
      // Ermenistan sınırı
      const LatLng(41.0833, 43.5000), // Kars
      const LatLng(40.1667, 44.0000), // Ağrı
      const LatLng(39.7167, 44.2833), // Ağrı Dağı
      
      // İran sınırı
      const LatLng(39.5000, 44.4167), // Doğubayazıt
      const LatLng(38.7333, 44.0167), // Van
      const LatLng(38.1000, 43.3833), // Hakkari
      const LatLng(37.4167, 42.4500), // Şırnak
      
      // Irak sınırı
      const LatLng(37.0833, 42.3500), // Cizre
      const LatLng(37.0000, 41.1333), // Nusaybin
      
      // Suriye sınırı
      const LatLng(36.8333, 40.8000), // Mardin
      const LatLng(36.7000, 38.0500), // Gaziantep
      const LatLng(36.5833, 36.1667), // Antakya
      const LatLng(36.2000, 35.8333), // İskenderun
      
      // Akdeniz kıyısı (doğudan batıya)
      const LatLng(36.1333, 35.9167), // İskenderun Körfezi
      const LatLng(36.2000, 34.0000), // Mersin
      const LatLng(36.5000, 32.0000), // Antalya
      const LatLng(36.7000, 30.7000), // Kaş
      const LatLng(36.8000, 29.6000), // Fethiye
      const LatLng(37.0000, 28.2000), // Marmaris
      const LatLng(37.0333, 27.4167), // Bodrum
      
      // Ege kıyısı (güneyden kuzeye)
      const LatLng(37.5000, 27.2000), // Milas
      const LatLng(37.9500, 27.3500), // Kuşadası
      const LatLng(38.4167, 27.1333), // İzmir
      const LatLng(38.9167, 26.9000), // Bergama
      const LatLng(39.4667, 26.4000), // Ayvalık
      const LatLng(39.8500, 26.4000), // Çanakkale
      
      // Çanakkale Boğazı ve Marmara
      const LatLng(40.1500, 26.4000), // Gelibolu
      const LatLng(40.6500, 27.9500), // Tekirdağ
      const LatLng(41.0000, 28.0000), // Çorlu
      const LatLng(41.4000, 27.2000), // Kırklareli
      const LatLng(41.8273, 27.9612), // Başlangıç noktası
    ];
  }

  // İki nokta arasındaki mesafeyi hesapla
  double _calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, point1, point2);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}