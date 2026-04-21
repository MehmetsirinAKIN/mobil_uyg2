import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/progress_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int ablutionCount = 0;
  int totalPrayerCount = 0;
  int streakDays = 0;
  int todayActivity = 0;
  Map<String, int> prayerStats = {};

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final ablution = await ProgressService.getAblutionCount();
    final total = await ProgressService.getTotalPrayerCount();
    final streak = await ProgressService.getStreakDays();
    final today = await ProgressService.getTodayActivityCount();
    final stats = await ProgressService.getAllPrayerStats();

    setState(() {
      ablutionCount = ablution;
      totalPrayerCount = total;
      streakDays = streak;
      todayActivity = today;
      prayerStats = stats;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İstatistikler"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatistics,
            tooltip: 'Yenile',
          ),
        ],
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
          RefreshIndicator(
            onRefresh: _loadStatistics,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Genel İstatistikler
                _buildSectionTitle("Genel İstatistikler"),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Abdest Sayısı",
                        ablutionCount.toString(),
                        Icons.water_drop,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        "Toplam Namaz",
                        totalPrayerCount.toString(),
                        Icons.mosque,
                        Colors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Seri Gün",
                        "$streakDays gün",
                        Icons.local_fire_department,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        "Bugün",
                        "$todayActivity aktivite",
                        Icons.today,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Namaz Detayları
                if (prayerStats.isNotEmpty) ...[
                  _buildSectionTitle("Namaz Detayları"),
                  const SizedBox(height: 12),
                  ...prayerStats.entries.map((entry) => _buildPrayerStatItem(
                        entry.key,
                        entry.value,
                      )),
                  const SizedBox(height: 24),
                ],

                // Sıfırla Butonu
                Card(
                  color: Colors.red.withOpacity(0.8),
                  child: ListTile(
                    leading: const Icon(Icons.delete_outline, color: Colors.white),
                    title: const Text(
                      "Tüm İstatistikleri Sıfırla",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    onTap: () => _showResetDialog(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      color: Colors.white.withOpacity(0.9),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerStatItem(String prayerName, int count) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white.withOpacity(0.9),
      child: ListTile(
        leading: const Icon(Icons.check_circle, color: Colors.teal),
        title: Text(
          prayerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          "$count kez",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("İstatistikleri Sıfırla"),
        content: const Text(
          "Tüm istatistikler silinecek. Bu işlem geri alınamaz. Emin misiniz?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          TextButton(
            onPressed: () async {
              await ProgressService.resetStats();
              Navigator.pop(context);
              _loadStatistics();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("İstatistikler sıfırlandı.")),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Sıfırla"),
          ),
        ],
      ),
    );
  }
}


