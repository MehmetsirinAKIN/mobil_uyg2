import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:math';

class OfflineTurkeyMap extends StatefulWidget {
  final Function(double latitude, double longitude) onTap;
  final bool showResult;
  final Map<String, double>? targetLocation;
  final String gameMode;

  const OfflineTurkeyMap({
    super.key,
    required this.onTap,
    this.showResult = false,
    this.targetLocation,
    this.gameMode = '',
  });

  @override
  State<OfflineTurkeyMap> createState() => _OfflineTurkeyMapState();
}

class _OfflineTurkeyMapState extends State<OfflineTurkeyMap> {
  Offset? _userTapPosition;
  
  // Türkiye'nin yaklaşık sınırları
  static const double _minLat = 35.8;
  static const double _maxLat = 42.1;
  static const double _minLon = 25.7;
  static const double _maxLon = 44.8;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.blue[50],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            // SVG Harita
            Positioned.fill(
              child: SvgPicture.asset(
                'assets/maps/turkey_outline.svg',
                fit: BoxFit.contain,
              ),
            ),
            
            // Dokunma algılama katmanı
            Positioned.fill(
              child: GestureDetector(
                onTapDown: (details) {
                  if (!widget.showResult) {
                    final RenderBox renderBox = context.findRenderObject() as RenderBox;
                    final localPosition = renderBox.globalToLocal(details.globalPosition);
                    
                    // Ekran koordinatlarını coğrafi koordinatlara çevir
                    final double widgetWidth = renderBox.size.width;
                    final double widgetHeight = renderBox.size.height;
                    
                    final double longitude = _minLon + (localPosition.dx / widgetWidth) * (_maxLon - _minLon);
                    final double latitude = _maxLat - (localPosition.dy / widgetHeight) * (_maxLat - _minLat);
                    
                    setState(() {
                      _userTapPosition = localPosition;
                    });
                    
                    widget.onTap(latitude, longitude);
                  }
                },
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
            
            // Markerlar
            if (_userTapPosition != null)
              Positioned(
                left: _userTapPosition!.dx - 15,
                top: _userTapPosition!.dy - 30,
                child: Container(
                  width: 30,
                  height: 30,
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
                    size: 16,
                  ),
                ),
              ),
            
            // Hedef konum markeri
            if (widget.showResult && widget.targetLocation != null)
              _buildTargetMarker(),
            
            // Mesafe çizgisi
            if (widget.showResult && _userTapPosition != null && widget.targetLocation != null)
              _buildDistanceLine(),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetMarker() {
    final targetPosition = _getScreenPosition(
      widget.targetLocation!['lat']!,
      widget.targetLocation!['lon']!,
    );

    return Positioned(
      left: targetPosition.dx - 20,
      top: targetPosition.dy - 40,
      child: Container(
        width: 40,
        height: 40,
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
          size: 20,
        ),
      ),
    );
  }

  Widget _buildDistanceLine() {
    final targetPosition = _getScreenPosition(
      widget.targetLocation!['lat']!,
      widget.targetLocation!['lon']!,
    );

    return CustomPaint(
      painter: DistanceLinePainter(
        start: _userTapPosition!,
        end: targetPosition,
        distance: _calculateDistance(),
      ),
      size: Size.infinite,
    );
  }

  Offset _getScreenPosition(double latitude, double longitude) {
    // Widget boyutlarını al
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return Offset.zero;
    
    final double widgetWidth = renderBox.size.width;
    final double widgetHeight = renderBox.size.height;
    
    final double x = (longitude - _minLon) / (_maxLon - _minLon) * widgetWidth;
    final double y = (_maxLat - latitude) / (_maxLat - _minLat) * widgetHeight;
    
    return Offset(x, y);
  }

  double _calculateDistance() {
    if (_userTapPosition == null || widget.targetLocation == null) return 0;
    
    // Basit mesafe hesaplama (Haversine formülü yerine)
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return 0;
    
    final double widgetWidth = renderBox.size.width;
    final double widgetHeight = renderBox.size.height;
    
    final double userLon = _minLon + (_userTapPosition!.dx / widgetWidth) * (_maxLon - _minLon);
    final double userLat = _maxLat - (_userTapPosition!.dy / widgetHeight) * (_maxLat - _minLat);
    
    final double targetLat = widget.targetLocation!['lat']!;
    final double targetLon = widget.targetLocation!['lon']!;
    
    // Basit Euclidean mesafe (km cinsinden yaklaşık)
    final double latDiff = (targetLat - userLat) * 111; // 1 derece ≈ 111 km
    final double lonDiff = (targetLon - userLon) * 111 * 0.7; // Türkiye enleminde düzeltme
    
    return sqrt(latDiff * latDiff + lonDiff * lonDiff);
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
}

class DistanceLinePainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final double distance;

  DistanceLinePainter({
    required this.start,
    required this.end,
    required this.distance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Kesikli çizgi çiz
    _drawDashedLine(canvas, start, end, paint);

    // Mesafe metnini ortaya yerleştir
    final midPoint = Offset(
      (start.dx + end.dx) / 2,
      (start.dy + end.dy) / 2,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${distance.toStringAsFixed(0)} km',
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    
    // Arka plan çiz
    final rect = Rect.fromCenter(
      center: midPoint,
      width: textPainter.width + 8,
      height: textPainter.height + 4,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = Colors.white.withOpacity(0.9),
    );
    
    textPainter.paint(
      canvas,
      Offset(
        midPoint.dx - textPainter.width / 2,
        midPoint.dy - textPainter.height / 2,
      ),
    );
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const double dashLength = 8;
    const double gapLength = 4;
    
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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}