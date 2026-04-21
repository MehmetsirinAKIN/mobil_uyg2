import 'package:flutter/material.dart';
import 'dart:math';
import '../models/geographic_data.dart';
import '../services/data_service.dart';

class InteractiveOfflineMap extends StatefulWidget {
  final Function(double latitude, double longitude) onTap;
  final bool showResult;
  final Map<String, double>? targetLocation;
  final String gameMode;

  const InteractiveOfflineMap({
    super.key,
    required this.onTap,
    this.showResult = false,
    this.targetLocation,
    this.gameMode = '',
  });

  @override
  State<InteractiveOfflineMap> createState() => _InteractiveOfflineMapState();
}

class _InteractiveOfflineMapState extends State<InteractiveOfflineMap> {
  final TransformationController _transformationController = TransformationController();
  final DataService _dataService = DataService();
  Offset? _userTapPosition;
  Size? _mapSize;
  List<City> _cities = [];
  List<Mountain> _mountains = [];
  String? _clickedCityName;
  String? _clickedMountainName;
  
  // Sürükleme kontrolü için
  bool _isDragging = false;
  Offset? _panStartPosition;
  
  // Türkiye'nin yaklaşık sınırları
  static const double _minLat = 35.8;
  static const double _maxLat = 42.1;
  static const double _minLon = 25.7;
  static const double _maxLon = 44.8;

  @override
  void initState() {
    super.initState();
    // Başlangıçta haritayı merkeze getir
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resetMapPosition();
    });
    _loadCities();
    _loadMountains();
  }

  Future<void> _loadCities() async {
    try {
      final cities = await _dataService.getCities();
      setState(() {
        _cities = cities;
      });
    } catch (e) {
      print('Şehirler yüklenirken hata: $e');
    }
  }

  Future<void> _loadMountains() async {
    try {
      final mountains = await _dataService.getMountains();
      setState(() {
        _mountains = mountains;
      });
    } catch (e) {
      print('Dağlar yüklenirken hata: $e');
    }
  }

  void _resetMapPosition() {
    _transformationController.value = Matrix4.identity();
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
            // Ana harita - InteractiveViewer ile zoom ve pan
            InteractiveViewer(
              transformationController: _transformationController,
              minScale: 0.5,
              maxScale: 4.0,
              constrained: false,
              child: Listener(
                onPointerDown: (event) {
                  _isDragging = false;
                  _panStartPosition = event.localPosition;
                },
                onPointerMove: (event) {
                  if (_panStartPosition != null) {
                    final distance = (event.localPosition - _panStartPosition!).distance;
                    if (distance > 15) { // 15 piksel tolerans
                      _isDragging = true;
                    }
                  }
                },
                onPointerUp: (event) {
                  if (!_isDragging && !widget.showResult) {
                    // Önce şehir tıklaması kontrol et
                    final clickedCity = _checkCityClick(event.localPosition);
                    if (clickedCity != null) {
                      setState(() {
                        _clickedCityName = clickedCity.name;
                        _clickedMountainName = null; // Diğerini temizle
                      });
                      // 2 saniye sonra şehir adını gizle
                      Future.delayed(const Duration(seconds: 2), () {
                        if (mounted) {
                          setState(() {
                            _clickedCityName = null;
                          });
                        }
                      });
                    } else {
                      // Dağ tıklaması kontrol et
                      final clickedMountain = _checkMountainClick(event.localPosition);
                      if (clickedMountain != null) {
                        setState(() {
                          _clickedMountainName = clickedMountain.name;
                          _clickedCityName = null; // Diğerini temizle
                        });
                        // 3 saniye sonra dağ adını gizle
                        Future.delayed(const Duration(seconds: 3), () {
                          if (mounted) {
                            setState(() {
                              _clickedMountainName = null;
                            });
                          }
                        });
                      } else {
                        // Normal tıklama
                        _handleMapTap(event.localPosition);
                      }
                    }
                  }
                  // Reset
                  Future.delayed(const Duration(milliseconds: 200), () {
                    _isDragging = false;
                    _panStartPosition = null;
                  });
                },
                child: Container(
                  width: 1200,
                  height: 600,
                  child: Stack(
                    children: [
                      // PNG Harita
                      Positioned.fill(
                        child: _buildMapContent(),
                      ),
                      
                      // Custom Paint overlay - markerlar için
                      Positioned.fill(
                        child: CustomPaint(
                          painter: MapMarkerPainter(
                            userTapPosition: _userTapPosition,
                            targetLocation: widget.targetLocation,
                            showResult: widget.showResult,
                            gameMode: widget.gameMode,
                            mapSize: const Size(1200, 600),
                            cities: _cities,
                            mountains: _mountains,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Kontrol butonları
            _buildControlButtons(),
            
            // Bilgi paneli
            if (widget.showResult && _userTapPosition != null && widget.targetLocation != null)
              _buildInfoPanel(),
            
            // Şehir adı gösterimi
            if (_clickedCityName != null)
              _buildCityNameDisplay(),
            
            // Dağ adı gösterimi
            if (_clickedMountainName != null)
              _buildMountainNameDisplay(),
          ],
        ),
      ),
    );
  }

  Widget _buildMapContent() {
    // PNG harita görseli kullan
    return Image.asset(
      'assets/images/turkiye3.jpg',
      fit: BoxFit.contain,
      width: 1200,
      height: 600,
    );
  }

  Widget _buildControlButtons() {
    return Positioned(
      top: 16,
      right: 16,
      child: Column(
        children: [
          // Zoom In
          _buildControlButton(
            icon: Icons.add,
            onPressed: () {
              final Matrix4 matrix = _transformationController.value.clone();
              matrix.scale(1.2);
              _transformationController.value = matrix;
            },
          ),
          const SizedBox(height: 8),
          
          // Zoom Out
          _buildControlButton(
            icon: Icons.remove,
            onPressed: () {
              final Matrix4 matrix = _transformationController.value.clone();
              matrix.scale(0.8);
              _transformationController.value = matrix;
            },
          ),
          const SizedBox(height: 8),
          
          // Reset Position
          _buildControlButton(
            icon: Icons.center_focus_strong,
            onPressed: _resetMapPosition,
          ),
          const SizedBox(height: 8),
          
          // Fit to Screen
          _buildControlButton(
            icon: Icons.fit_screen,
            onPressed: () {
              _transformationController.value = Matrix4.identity();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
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
        onPressed: onPressed,
        icon: Icon(icon),
        iconSize: 20,
        padding: const EdgeInsets.all(8),
      ),
    );
  }

  Widget _buildInfoPanel() {
    final distance = _calculateDistance();
    
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.straighten, color: Colors.blue),
                const SizedBox(height: 4),
                Text(
                  '${distance.toStringAsFixed(0)} km',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Mesafe', style: TextStyle(fontSize: 12)),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getGameModeIcon(), color: Colors.green),
                const SizedBox(height: 4),
                Text(
                  _getScoreText(distance),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Puan', style: TextStyle(fontSize: 12)),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, color: Colors.orange),
                const SizedBox(height: 4),
                Text(
                  _getAccuracyText(distance),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Sonuç', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCityNameDisplay() {
    return Positioned(
      top: 20,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue.shade600,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            _clickedCityName!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMountainNameDisplay() {
    final mountain = _mountains.firstWhere((m) => m.name == _clickedMountainName);
    
    return Positioned(
      top: 20,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.brown.shade600,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '⛰️ ${mountain.name}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${mountain.height}m - ${mountain.region}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleMapTap(Offset localPosition) {
    // PNG koordinatlarını coğrafi koordinatlara çevir
    final coords = _svgToLatLon(localPosition);
    
    setState(() {
      _userTapPosition = localPosition;
    });
    
    widget.onTap(coords['lat']!, coords['lon']!);
  }

  City? _checkCityClick(Offset tapPosition) {
    const double clickRadius = 30.0; // 30 piksel yarıçap
    
    for (final city in _cities) {
      final cityScreenPos = _latLonToSvg(city.latitude, city.longitude);
      final distance = (tapPosition - cityScreenPos).distance;
      
      if (distance <= clickRadius) {
        return city;
      }
    }
    return null;
  }

  Mountain? _checkMountainClick(Offset tapPosition) {
    const double clickRadius = 25.0; // 25 piksel yarıçap
    
    for (final mountain in _mountains) {
      final mountainScreenPos = _latLonToSvg(mountain.latitude, mountain.longitude);
      final distance = (tapPosition - mountainScreenPos).distance;
      
      if (distance <= clickRadius) {
        return mountain;
      }
    }
    return null;
  }

  // Koordinat dönüşüm fonksiyonu - Gerçek lat/lon'u PNG koordinatlarına çevir
  Offset _latLonToSvg(double latitude, double longitude) {
    // Türkiye'nin gerçek sınırları
    const double minLat = 35.8;
    const double maxLat = 42.1;
    const double minLon = 25.7;
    const double maxLon = 44.8;
    
    // PNG boyutları (1200x600 olarak ayarlandı)
    const double imageWidth = 1200;
    const double imageHeight = 600;
    
    // PNG'de Türkiye'nin konumu (tüm görsel Türkiye haritası olduğu varsayımıyla)
    const double mapStartX = 0;
    const double mapEndX = imageWidth;
    const double mapStartY = 0;
    const double mapEndY = imageHeight;
    
    // Koordinat dönüşümü
    final double x = mapStartX + (longitude - minLon) / (maxLon - minLon) * (mapEndX - mapStartX);
    final double y = mapStartY + (maxLat - latitude) / (maxLat - minLat) * (mapEndY - mapStartY);
    
    return Offset(x, y);
  }

  // PNG koordinatlarını gerçek lat/lon'a çevir
  Map<String, double> _svgToLatLon(Offset pngPosition) {
    // Türkiye'nin gerçek sınırları
    const double minLat = 35.8;
    const double maxLat = 42.1;
    const double minLon = 25.7;
    const double maxLon = 44.8;
    
    // PNG'de Türkiye'nin konumu
    const double mapStartX = 0;
    const double mapEndX = 1200;
    const double mapStartY = 0;
    const double mapEndY = 600;
    
    // Koordinat dönüşümü
    final double longitude = minLon + (pngPosition.dx - mapStartX) / (mapEndX - mapStartX) * (maxLon - minLon);
    final double latitude = maxLat - (pngPosition.dy - mapStartY) / (mapEndY - mapStartY) * (maxLat - minLat);
    
    return {'lat': latitude, 'lon': longitude};
  }

  double _calculateDistance() {
    if (_userTapPosition == null || widget.targetLocation == null) return 0;
    
    final userCoords = _svgToLatLon(_userTapPosition!);
    final double userLat = userCoords['lat']!;
    final double userLon = userCoords['lon']!;
    
    final double targetLat = widget.targetLocation!['lat']!;
    final double targetLon = widget.targetLocation!['lon']!;
    
    // Haversine formülü
    const double earthRadius = 6371; // km
    final double dLat = (targetLat - userLat) * (pi / 180);
    final double dLon = (targetLon - userLon) * (pi / 180);
    
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(userLat * (pi / 180)) * cos(targetLat * (pi / 180)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  String _getScoreText(double distance) {
    if (distance <= 50) return '100';
    if (distance <= 100) return '80';
    if (distance <= 200) return '60';
    if (distance <= 300) return '40';
    if (distance <= 500) return '20';
    return '10';
  }

  String _getAccuracyText(double distance) {
    if (distance <= 50) return 'Mükemmel!';
    if (distance <= 100) return 'Çok İyi!';
    if (distance <= 200) return 'İyi!';
    if (distance <= 300) return 'Fena Değil';
    if (distance <= 500) return 'Uzak';
    return 'Çok Uzak';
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

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }
}

class MapMarkerPainter extends CustomPainter {
  final Offset? userTapPosition;
  final Map<String, double>? targetLocation;
  final bool showResult;
  final String gameMode;
  final Size mapSize;
  final List<City> cities;
  final List<Mountain> mountains;

  // Türkiye'nin yaklaşık sınırları
  static const double _minLat = 35.8;
  static const double _maxLat = 42.1;
  static const double _minLon = 25.7;
  static const double _maxLon = 44.8;

  MapMarkerPainter({
    this.userTapPosition,
    this.targetLocation,
    required this.showResult,
    required this.gameMode,
    required this.mapSize,
    this.cities = const [],
    this.mountains = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Dağları çiz (her zaman göster)
    _drawMountains(canvas);
    
    // Şehir markerlarını çiz (sadece cities modunda)
    if (gameMode == 'cities') {
      _drawCityMarkers(canvas);
    }
    
    // Kullanıcının tahmini
    if (userTapPosition != null) {
      _drawUserMarker(canvas, userTapPosition!);
    }

    // Hedef konum
    if (showResult && targetLocation != null) {
      final targetPosition = _getScreenPosition(
        targetLocation!['lat']!,
        targetLocation!['lon']!,
      );
      _drawTargetMarker(canvas, targetPosition);

      // Bağlantı çizgisi
      if (userTapPosition != null) {
        _drawConnectionLine(canvas, userTapPosition!, targetPosition);
      }
    }
  }

  void _drawUserMarker(Canvas canvas, Offset position) {
    final paint = Paint()
      ..color = Colors.red.shade600
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    // Dış çember (beyaz border)
    canvas.drawCircle(position, 20, borderPaint);
    // İç çember (kırmızı)
    canvas.drawCircle(position, 16, paint);

    // İkon çiz
    final iconPainter = TextPainter(
      text: const TextSpan(
        text: '📍',
        style: TextStyle(fontSize: 20),
      ),
      textDirection: TextDirection.ltr,
    );
    iconPainter.layout();
    iconPainter.paint(
      canvas,
      Offset(position.dx - 10, position.dy - 10),
    );
  }

  void _drawTargetMarker(Canvas canvas, Offset position) {
    final paint = Paint()
      ..color = Colors.green.shade600
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    // Dış çember (beyaz border)
    canvas.drawCircle(position, 22, borderPaint);
    // İç çember (yeşil)
    canvas.drawCircle(position, 18, paint);

    // İkon çiz
    final iconPainter = TextPainter(
      text: TextSpan(
        text: _getGameModeEmoji(),
        style: const TextStyle(fontSize: 24),
      ),
      textDirection: TextDirection.ltr,
    );
    iconPainter.layout();
    iconPainter.paint(
      canvas,
      Offset(position.dx - 12, position.dy - 12),
    );
  }

  void _drawConnectionLine(Canvas canvas, Offset start, Offset end) {
    final paint = Paint()
      ..color = Colors.blue.shade600
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Kesikli çizgi çiz
    _drawDashedLine(canvas, start, end, paint);
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const double dashLength = 10;
    const double gapLength = 5;
    
    final double totalDistance = (end - start).distance;
    final double dashCount = totalDistance / (dashLength + gapLength);
    
    for (int i = 0; i < dashCount; i++) {
      final double startRatio = i * (dashLength + gapLength) / totalDistance;
      final double endRatio = (i * (dashLength + gapLength) + dashLength) / totalDistance;
      
      if (endRatio > 1) break;
      
      final Offset dashStart = Offset.lerp(start, end, startRatio)!;
      final Offset dashEnd = Offset.lerp(start, end, endRatio)!;
      
      canvas.drawLine(dashStart, dashEnd, paint);
    }
  }

  Offset _getScreenPosition(double latitude, double longitude) {
    // Türkiye'nin gerçek sınırları
    const double minLat = 35.8;
    const double maxLat = 42.1;
    const double minLon = 25.7;
    const double maxLon = 44.8;
    
    // PNG'de Türkiye'nin konumu (tüm görsel Türkiye haritası)
    const double mapStartX = 0;
    const double mapEndX = 1200;
    const double mapStartY = 0;
    const double mapEndY = 600;
    
    // Koordinat dönüşümü
    final double x = mapStartX + (longitude - minLon) / (maxLon - minLon) * (mapEndX - mapStartX);
    final double y = mapStartY + (maxLat - latitude) / (maxLat - minLat) * (mapEndY - mapStartY);
    
    return Offset(x, y);
  }

  String _getGameModeEmoji() {
    switch (gameMode) {
      case 'cities':
        return '🏙️';
      case 'mountains':
        return '⛰️';
      case 'rivers':
        return '🌊';
      case 'lakes':
        return '🏞️';
      case 'plateaus':
        return '🗻';
      case 'plains':
        return '🌾';
      default:
        return '🎯';
    }
  }

  void _drawCityMarkers(Canvas canvas) {
    // Bu fonksiyon şehir markerlarını çizer
    // Şimdilik boş bırakıyoruz çünkü şehirler PNG haritada zaten görünür
    // İsteğe bağlı olarak küçük noktalar eklenebilir
  }

  void _drawMountains(Canvas canvas) {
    for (final mountain in mountains) {
      final position = _getScreenPosition(mountain.latitude, mountain.longitude);
      
      // Dağ ikonu için paint
      final mountainPaint = Paint()
        ..color = Colors.brown.shade700
        ..style = PaintingStyle.fill;

      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Dağ şekli çiz (üçgen)
      final path = Path();
      path.moveTo(position.dx, position.dy - 8); // Tepe
      path.lineTo(position.dx - 6, position.dy + 4); // Sol alt
      path.lineTo(position.dx + 6, position.dy + 4); // Sağ alt
      path.close();

      // Beyaz border
      canvas.drawPath(path, borderPaint);
      // Kahverengi dağ
      canvas.drawPath(path, mountainPaint);

      // Yükseklik göstergesi (isteğe bağlı)
      if (mountain.height > 3000) {
        // Yüksek dağlar için kar efekti
        final snowPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        
        final snowPath = Path();
        snowPath.moveTo(position.dx, position.dy - 8);
        snowPath.lineTo(position.dx - 3, position.dy - 2);
        snowPath.lineTo(position.dx + 3, position.dy - 2);
        snowPath.close();
        
        canvas.drawPath(snowPath, snowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}