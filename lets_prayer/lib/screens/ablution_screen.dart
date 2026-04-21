import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/progress_service.dart';

class AblutionScreen extends StatefulWidget {
  const AblutionScreen({super.key});

  @override
  State<AblutionScreen> createState() => _AblutionScreenState();
}

class _AblutionScreenState extends State<AblutionScreen> {
  final AudioPlayer player = AudioPlayer();
  int currentStep = 0;

  final List<Map<String, String>> steps = [
    {
      'title': 'Niyet',
      'description': 'Abdest almaya niyet edilir.',
      'image': 'assets/images/niyet_abdest.png',
      'audio': 'audio/niyet.mp3',
    },
    {
      'title': 'Eller Yıkama',
      'description': 'Eller bileklere kadar üç kere yıkanır.',
      'image': 'assets/images/eller_yikama.png',
      'audio': 'audio/eller.mp3',
    },
    {
      'title': 'Ağız – Burun – Yüz',
      'description': 'Ağız ve burun üçer kez, yüz tamamen yıkanır.',
      'image': 'assets/images/agiz_burun_yikama.png',
      'audio': 'audio/agiz.mp3',
    },
    {
      'title': 'Yüz Yıkama',
      'description': 'Yüz tamamen üç defa yıkanır.',
      'image': 'assets/images/yuz_yikama.png',
      'audio': 'audio/yuz.mp3',
    },
    {
      'title': 'Kollar',
      'description': 'Kollar dirseklerle birlikte üç defa yıkanır.',
      'image': 'assets/images/kol_yikama.png',
      'audio': 'audio/kol.mp3',
    },
    {
      'title': 'Baş Meshi',
      'description': 'Başın dörtte biri mesh edilir.',
      'image': 'assets/images/bas_mesh.png',
      'audio': 'audio/bas.mp3',
    },
    {
      'title': 'Kulaklar',
      'description': 'Kulakların içi işaret parmaklarıyla, arkası başparmakla mesh edilir.',
      'image': 'assets/images/kulak_yikama.png',
      'audio': 'audio/kulak.mp3',
    },
    {
      'title': 'Ayaklar',
      'description': 'Ayaklar topuklarla birlikte üç kez yıkanır.',
      'image': 'assets/images/ayak_yikama.png',
      'audio': 'audio/ayak.mp3',
    },
  ];

  @override
  void initState() {
    super.initState();
    playAudio();
  }

  void playAudio() async {
    await player.stop();
    await player.play(AssetSource(steps[currentStep]['audio']!));
  }

  void nextStep() async {
    if (currentStep < steps.length - 1) {
      setState(() {
        currentStep++;
      });
      playAudio();
    } else {
      // Abdest tamamlandı - ilerlemeyi kaydet
      await ProgressService.markAblutionCompleted();
      
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Tebrikler!"),
          content: const Text("Abdest eğitimi tamamlandı. İlerlemeniz kaydedildi."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text("Anasayfa"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = steps[currentStep];
    final totalSteps = steps.length;

    return Scaffold(
      body: Stack(
        children: [
          // Arka plan görseli
          Positioned.fill(
            child: Image.asset(
              'assets/images/cami3.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // Blur efekti


          // İçerik
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // sadece içeriği ortalar
                  children: [
                    Text(
                      "Adım ${currentStep + 1} / $totalSteps",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.teal.shade100,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Ortalanmış Card
                    Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      color: Colors.white.withOpacity(0.95),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              step['title'] ?? '',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(step['image']!, height: 200),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              step['description'] ?? '',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    ElevatedButton.icon(
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(currentStep == totalSteps - 1 ? "Bitir" : "Sonraki Adım"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                        textStyle: const TextStyle(fontSize: 18),
                        backgroundColor: Colors.teal,
                      ),
                      onPressed: nextStep,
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
