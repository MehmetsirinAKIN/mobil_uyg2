import 'package:flutter/material.dart';
import '../services/prayer_times_service.dart';
import '../services/location_service.dart';

class DailyPrayerTimes extends StatefulWidget {
  const DailyPrayerTimes({super.key});

  @override
  State<DailyPrayerTimes> createState() => _DailyPrayerTimesState();
}

class _DailyPrayerTimesState extends State<DailyPrayerTimes> {
  Map<String, String> vakitler = {};
  bool isLoading = true;
  PrayerTime? nextPrayer;

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
  }

  Future<void> _loadPrayerTimes() async {
    setState(() => isLoading = true);
    
    try {
      final location = await LocationService.getLocation();
      final times = await PrayerTimesService.getPrayerTimes(
        province: location['province'],
        district: location['district'],
      );
      final next = await PrayerTimesService.getNextPrayerTime(
        province: location['province'],
        district: location['district'],
      );
      
      setState(() {
        vakitler = times;
        nextPrayer = next;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Card(
      color: Colors.black.withOpacity(0.4),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bir sonraki namaz
            if (nextPrayer != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.amberAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sıradaki: ${nextPrayer!.name}',
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            PrayerTimesService.getTimeRemaining(nextPrayer!.time),
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Tüm vakitler
            ...vakitler.entries.map((entry) {
              final isNext = nextPrayer?.name == entry.key;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: isNext ? Colors.amberAccent : Colors.white,
                          fontSize: 14,
                          fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                    Text(
                      entry.value,
                      style: TextStyle(
                        color: isNext ? Colors.amberAccent : Colors.white,
                        fontSize: 14,
                        fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 8),
            // Yenile butonu
            TextButton.icon(
              onPressed: _loadPrayerTimes,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Yenile'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
