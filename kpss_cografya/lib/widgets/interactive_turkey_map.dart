import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class InteractiveTurkeyMap extends StatefulWidget {
  final Function(double latitude, double longitude) onTap;
  final bool showResult;
  final Map<String, double>? targetLocation;
  final String gameMode;
  final bool showCities;

  const InteractiveTurkeyMap({
    super.key,
    required this.onTap,
    this.showResult = false,
    this.targetLocation,
    this.gameMode = '',
    this.showCities = true,
  });

  @override
  State<InteractiveTurkeyMap> createState() => _InteractiveTurkeyMapState();
}

class _InteractiveTurkeyMapState extends State<InteractiveTurkeyMap> {
  final MapController _mapController = MapController();
  LatLng? _userGuess;
  bool _isMapReady = false;
  
  // Türkiye'nin merkezi ve sınırları
  static const LatLng _turkeyCenter = LatLng(39.0, 35.0);
  static const double _initialZoom = 6.0;

  @override
  void initState() {
    super.initState();
    // Harita hazır olduğunda işaretle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _isMapReady = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Ana harita
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _turkeyCenter,
                initialZoom: _initialZoom,
                minZoom: 5.0,
                maxZoom: 12.0,
                onTap: (tapPosition, point) {
                  if (!widget.showResult && _isMapReady) {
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
                // Harita katmanı
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.kpss_cografya',
                  maxZoom: 19,
                ),
                
                // Türkiye sınırları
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
                
                // Şehir markerları - kaldırıldı
                // if (widget.showCities) _buildCityMarkers(),
                
                // Oyun markerları
                _buildGameMarkers(),
                
                // Bağlantı çizgisi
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
                        color: Colors.blue.shade600,
                        strokeWidth: 4,
                      ),
                    ],
                  ),
              ],
            ),
            
            // Harita kontrolleri
            _buildMapControls(),
            
            // Yükleme göstergesi
            if (!_isMapReady)
              Container(
                color: Colors.white.withOpacity(0.8),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      top: 16,
      right: 16,
      child: Column(
        children: [
          // Zoom in
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {
                final currentZoom = _mapController.camera.zoom;
                _mapController.move(_mapController.camera.center, currentZoom + 1);
              },
              icon: const Icon(Icons.add),
              iconSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          // Zoom out
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {
                final currentZoom = _mapController.camera.zoom;
                _mapController.move(_mapController.camera.center, currentZoom - 1);
              },
              icon: const Icon(Icons.remove),
              iconSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          // Merkeze dön
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: () {
                _mapController.move(_turkeyCenter, _initialZoom);
              },
              icon: const Icon(Icons.my_location),
              iconSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameMarkers() {
    List<Marker> markers = [];
    
    // Kullanıcının tahmini
    if (_userGuess != null) {
      markers.add(
        Marker(
          point: _userGuess!,
          width: 50,
          height: 50,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.red.shade600,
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
            child: const Icon(
              Icons.my_location,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      );
    }
    
    // Hedef konum
    if (widget.showResult && widget.targetLocation != null) {
      final targetPoint = LatLng(
        widget.targetLocation!['lat']!,
        widget.targetLocation!['lon']!,
      );
      
      markers.add(
        Marker(
          point: targetPoint,
          width: 60,
          height: 60,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green.shade600,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              _getGameModeIcon(),
              color: Colors.white,
              size: 28,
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
            width: 140,
            height: 50,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade600,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${_calculateDistance(_userGuess!, targetPoint).toStringAsFixed(0)} km',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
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

  Widget _buildCityMarkers() {
    final cities = [
      {'name': 'İstanbul', 'lat': 41.0082, 'lon': 28.9784},
      {'name': 'Ankara', 'lat': 39.9334, 'lon': 32.8597},
      {'name': 'İzmir', 'lat': 38.4192, 'lon': 27.1287},
      {'name': 'Bursa', 'lat': 40.1826, 'lon': 29.0665},
      {'name': 'Antalya', 'lat': 36.8969, 'lon': 30.7133},
      {'name': 'Adana', 'lat': 37.0000, 'lon': 35.3213},
      {'name': 'Konya', 'lat': 37.8667, 'lon': 32.4833},
      {'name': 'Gaziantep', 'lat': 37.0662, 'lon': 37.3833},
    ];

    List<Marker> cityMarkers = cities.map((city) {
      return Marker(
        point: LatLng(city['lat'] as double, city['lon'] as double),
        width: 80,
        height: 35,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white, width: 1),
          ),
          child: Center(
            child: Text(
              city['name'] as String,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }).toList();

    return MarkerLayer(markers: cityMarkers);
  }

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