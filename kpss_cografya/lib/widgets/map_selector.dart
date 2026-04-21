import 'package:flutter/material.dart';
import 'interactive_turkey_map.dart';
import 'interactive_offline_map.dart';

enum MapType { online, offline }

class MapSelector extends StatefulWidget {
  final Function(double latitude, double longitude) onTap;
  final bool showResult;
  final Map<String, double>? targetLocation;
  final String gameMode;

  const MapSelector({
    super.key,
    required this.onTap,
    this.showResult = false,
    this.targetLocation,
    this.gameMode = '',
  });

  @override
  State<MapSelector> createState() => _MapSelectorState();
}

class _MapSelectorState extends State<MapSelector> {
  MapType _selectedMapType = MapType.online;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Harita türü seçici
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMapType = MapType.online),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _selectedMapType == MapType.online 
                          ? Theme.of(context).primaryColor 
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.public,
                          size: 18,
                          color: _selectedMapType == MapType.online 
                              ? Colors.white 
                              : Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Gerçek Harita',
                          style: TextStyle(
                            color: _selectedMapType == MapType.online 
                                ? Colors.white 
                                : Colors.grey[600],
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMapType = MapType.offline),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _selectedMapType == MapType.offline 
                          ? Theme.of(context).primaryColor 
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.map,
                          size: 18,
                          color: _selectedMapType == MapType.offline 
                              ? Colors.white 
                              : Colors.grey[600],
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Detaylı Harita',
                          style: TextStyle(
                            color: _selectedMapType == MapType.offline 
                                ? Colors.white 
                                : Colors.grey[600],
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Harita widget'ı
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _selectedMapType == MapType.online
                ? InteractiveTurkeyMap(
                    onTap: widget.onTap,
                    showResult: widget.showResult,
                    targetLocation: widget.targetLocation,
                    gameMode: widget.gameMode,
                    showCities: false, // Şehir isimlerini kaldırdık
                  )
                : InteractiveOfflineMap(
                    onTap: widget.onTap,
                    showResult: widget.showResult,
                    targetLocation: widget.targetLocation,
                    gameMode: widget.gameMode,
                  ),
          ),
        ),
        
        const SizedBox(height: 16),
      ],
    );
  }
}