import 'dart:ui';
import 'package:flutter/material.dart';
import 'prayer_detail_screen.dart';
import 'statistics_screen.dart';
import 'quiz_selection_screen.dart';
import 'games_selection_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';

class PrayerSelectorScreen extends StatelessWidget {
  const PrayerSelectorScreen({super.key});

  void navigateToDetail(BuildContext context, String prayerName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrayerDetailScreen(prayerName: prayerName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prayers = [
      {
        'name': 'Sabah',
        'subtitle': '2 sünnet + 2 farz',
        'icon': Icons.wb_twilight,
      },
      {
        'name': 'Öğle',
        'subtitle': '4 sünnet + 4 farz + 2 sünnet',
        'icon': Icons.wb_sunny_outlined,
      },
      {
        'name': 'İkindi',
        'subtitle': '4 sünnet + 4 farz',
        'icon': Icons.sunny,
      },
      {
        'name': 'Akşam',
        'subtitle': '3 farz + 2 sünnet',
        'icon': Icons.nightlight_outlined,
      },
      {
        'name': 'Yatsı',
        'subtitle': '4 sünnet + 4 farz + 2 sünnet',
        'icon': Icons.nights_stay_outlined,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Namaz Vakti Seçimi"),
        centerTitle: true,
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
            tooltip: 'Ara',
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
            tooltip: 'Favoriler',
          ),
          /*IconButton(
            icon: const Icon(Icons.sports_esports),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GamesSelectionScreen()),
              );
            },
            tooltip: 'Oyunlar',
          ),
          IconButton(
            icon: const Icon(Icons.quiz),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuizSelectionScreen()),
              );
            },
            tooltip: 'Quiz',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
            tooltip: 'İstatistikler',
          ),*/
        ],
      ),
      body: Stack(
        children: [
          // 🔻 Seccade arka plan (tam ekran kaplar)
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // 🔺 İçerik
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              children: [
                // Üst butonlar (İstatistikler, Testler, Oyunlar) - Yan yana
                Row(
                  children: [
                    Expanded(
                      child: _buildActionCard(
                        context,
                        title: 'İstatistikler',
                        subtitle: 'İlerleme',
                        icon: Icons.bar_chart,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const StatisticsScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildActionCard(
                        context,
                        title: 'Testler',
                        subtitle: 'Bilgi testi',
                        icon: Icons.quiz,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QuizSelectionScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildActionCard(
                        context,
                        title: 'Oyunlar',
                        subtitle: 'Eğitici',
                        icon: Icons.sports_esports,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const GamesSelectionScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Namaz listesi
                Expanded(
                  child: ListView.builder(
              itemCount: prayers.length,
              itemBuilder: (context, index) {
                final prayer = prayers[index];

                return GestureDetector(
                  onTap: () => navigateToDetail(context, prayer['name'].toString()),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.0),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.teal.shade100, width: 1),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(prayer['icon'] as IconData, color: Colors.yellowAccent, size: 32),
                        const SizedBox(width: 26),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prayer['name'].toString(),
                              style: const TextStyle(color: Colors.white ,fontSize: 20, fontWeight: FontWeight.bold),

                            ),
                            const SizedBox(height: 4),
                            Text(
                              prayer['subtitle'].toString(),
                              style: const TextStyle(fontSize: 14, color: Colors.white),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_forward_ios, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.0),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.teal.shade100, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.yellowAccent, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
