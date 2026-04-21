import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/prayer_times_service.dart';
import '../services/notification_service.dart';
import '../services/location_service.dart';
import 'location_selection_screen.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Map<String, String> vakitler = {};
  PrayerTime? nextPrayer;
  bool isLoading = true;
  bool notificationsEnabled = false;
  String currentProvince = 'İstanbul';
  String currentDistrict = 'Merkez';

  @override
  void initState() {
    super.initState();
    _loadLocation();
    _checkNotificationStatus();
  }

  Future<void> _loadLocation() async {
    final location = await LocationService.getLocation();
    setState(() {
      currentProvince = location['province'] ?? 'İstanbul';
      currentDistrict = location['district'] ?? 'Merkez';
    });
    _loadPrayerTimes();
  }

  Future<void> _loadPrayerTimes() async {
    setState(() => isLoading = true);
    
    try {
      final times = await PrayerTimesService.getPrayerTimes(
        province: currentProvince,
        district: currentDistrict,
      );
      final next = await PrayerTimesService.getNextPrayerTime(
        province: currentProvince,
        district: currentDistrict,
      );
      
      setState(() {
        vakitler = times;
        nextPrayer = next;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vakitler yüklenirken hata oluştu: $e')),
        );
      }
    }
  }

  Future<void> _selectLocation() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LocationSelectionScreen()),
    );
    
    if (result == true) {
      // Konum değişti, vakitleri yenile
      await _loadLocation();
    }
  }

  Future<void> _checkNotificationStatus() async {
    // Bildirim durumunu kontrol et (basit bir kontrol)
    setState(() {
      notificationsEnabled = true; // Varsayılan olarak açık
    });
  }

  Future<void> _toggleNotifications() async {
    if (notificationsEnabled) {
      await NotificationService.cancelAllNotifications();
      setState(() => notificationsEnabled = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirimler kapatıldı')),
        );
      }
    } else {
      await NotificationService.requestPermissions();
      await NotificationService.schedulePrayerNotifications();
      setState(() => notificationsEnabled = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirimler açıldı ve zamanlandı')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Namaz Vakitleri"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: Icon(notificationsEnabled ? Icons.notifications : Icons.notifications_off),
            onPressed: _toggleNotifications,
            tooltip: notificationsEnabled ? 'Bildirimleri Kapat' : 'Bildirimleri Aç',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPrayerTimes,
            tooltip: 'Yenile',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selectLocation,
        icon: const Icon(Icons.location_on),
        label: Text('$currentProvince${currentDistrict != 'Merkez' ? ' - $currentDistrict' : ''}'),
        backgroundColor: Colors.teal,
      ),
      body: Stack(
        children: [
          // Arka plan
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          // İçerik
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadPrayerTimes,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Bir sonraki namaz kartı
                      if (nextPrayer != null) ...[
                        Card(
                          elevation: 8,
                          color: Colors.teal.withOpacity(0.9),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: Colors.white,
                                  size: 48,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Sıradaki Namaz',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  nextPrayer!.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  PrayerTimesService.getTimeRemaining(nextPrayer!.time),
                                  style: const TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Vakit: ${_formatTime(nextPrayer!.time)}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      // Konum bilgisi
                      Card(
                        color: Colors.white.withOpacity(0.9),
                        child: ListTile(
                          leading: const Icon(Icons.location_on, color: Colors.teal),
                          title: const Text(
                            'Konum',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('$currentProvince${currentDistrict != 'Merkez' ? ' - $currentDistrict' : ''}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit_location),
                            onPressed: _selectLocation,
                            tooltip: 'Konum Değiştir',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Tüm vakitler
                      const Text(
                        'Bugünün Namaz Vakitleri',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...vakitler.entries.map((entry) {
                        final isNext = nextPrayer?.name == entry.key;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          color: isNext
                              ? Colors.teal.withOpacity(0.8)
                              : Colors.white.withOpacity(0.9),
                          child: ListTile(
                            leading: Icon(
                              _getPrayerIcon(entry.key),
                              color: isNext ? Colors.amberAccent : Colors.teal,
                              size: 32,
                            ),
                            title: Text(
                              entry.key,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                                color: isNext ? Colors.white : Colors.black87,
                              ),
                            ),
                            trailing: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: isNext ? Colors.amberAccent : Colors.teal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  IconData _getPrayerIcon(String prayerName) {
    switch (prayerName) {
      case 'İmsak':
        return Icons.wb_twilight;
      case 'Güneş':
        return Icons.wb_sunny;
      case 'Öğle':
        return Icons.wb_sunny_outlined;
      case 'İkindi':
        return Icons.sunny;
      case 'Akşam':
        return Icons.nightlight_outlined;
      case 'Yatsı':
        return Icons.nights_stay_outlined;
      default:
        return Icons.access_time;
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}

