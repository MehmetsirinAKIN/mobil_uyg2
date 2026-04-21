import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lets_prayer/screens/prayer_selector_screen.dart';
import 'ablution_screen.dart';
import '../widgets/daily_prayer_times.dart';
import 'prayer_times_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Arka plan görseli
          Positioned.fill(
            child: Image.asset(
              'assets/images/cami4.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // Blur efekti
          // Positioned.fill(
          //   child: BackdropFilter(
          //     filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          //     child: Container(color: Colors.black.withOpacity(0.5)),
          //   ),
          // ),

          // İçerik
          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  children: [
                    // Namaz vakitleri widget'ı
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
                        );
                      },
                      child: const DailyPrayerTimes(),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Ana içerik
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                  const Text(
                    'Namaz kılmadan önce abdest almanız gerekir.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  Card(
                    color: Colors.white.withOpacity(0.8),
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: const [
                          Icon(Icons.info, color: Colors.teal),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '“Abdest, bedeni ve ruhu temizleyen bir ibadettir.”',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Abdestim var butonu
                  ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text("Evet, abdestim var"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PrayerSelectorScreen()),
                      );
                    },
                  ),

                  const SizedBox(height: 20),



                  // Abdest almadım butonu
                  OutlinedButton.icon(
                    icon: const Icon(Icons.water_drop),
                    label: const Text("Hayır, abdest almadım"),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.black.withOpacity(0.5),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      side: const BorderSide(color: Colors.white70),
                      foregroundColor: Colors.orange,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AblutionScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 50),

                            const Text(
                              'M Ş A',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
