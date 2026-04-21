import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NamazScreen extends StatefulWidget {
  const NamazScreen({super.key});

  @override
  State<NamazScreen> createState() => _NamazScreenState();
}

class _NamazScreenState extends State<NamazScreen> {
  int currentIndex = 0;
  FlutterTts flutterTts = FlutterTts();
  bool isPlaying = false;
  bool isTtsAvailable = false;

  final List<Map<String, String>> namazSteps = [
    {
      'title': 'Niyet',
      'image': 'assets/images/kiyam.png',
      'dua': 'Niyet ettim Allah rızası için namaz kılmaya.',
    },
    {
      'title': 'Kıyam',
      'image': 'assets/images/kiyam.png',
      'dua': 'Subhâneke, Fâtiha ve kısa bir sûre okunur.',
    },
    {
      'title': 'Rükû',
      'image': 'assets/images/ruku.png',
      'dua': 'Sübhâne rabbiyel azîm.',
    },
    {
      'title': 'Secde',
      'image': 'assets/images/secde.png',
      'dua': 'Sübhâne rabbiyel a’lâ.',
    },
    {
      'title': 'Oturma',
      'image': 'assets/images/oturus.png',
      'dua': 'Ettehiyyâtü, Allahümme salli ve bârik duaları.',
    },
    {
      'title': 'Secde (2)',
      'image': 'assets/images/secde.png',
      'dua': 'Sübhâne rabbiyel a’lâ.',
    },
    {
      'title': 'Kıyam (2)',
      'image': 'assets/images/kiyam.png',
      'dua': 'Fâtiha ve kısa sûre tekrar okunur.',
    },
    {
      'title': 'Selam Sağ',
      'image': 'assets/images/selam_sag.png',
      'dua': 'Esselâmü aleyküm ve rahmetullah.',
    },
    {
      'title': 'Selam Sol',
      'image': 'assets/images/selam_sol.png',
      'dua': 'Esselâmü aleyküm ve rahmetullah.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeTts();
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  Future<void> _initializeTts() async {
    try {
      // TTS plugin'inin mevcut olup olmadığını kontrol et
      final languages = await flutterTts.getLanguages;
      if (languages != null && languages.isNotEmpty) {
        isTtsAvailable = true;
        await flutterTts.setLanguage("tr-TR");
        await flutterTts.setSpeechRate(0.5);
        await flutterTts.setVolume(1.0);
        await flutterTts.setPitch(1.0);

        flutterTts.setCompletionHandler(() {
          if (mounted) {
            setState(() {
              isPlaying = false;
            });
          }
        });

        flutterTts.setErrorHandler((msg) {
          if (mounted) {
            setState(() {
              isPlaying = false;
            });
          }
        });
      }
    } catch (e) {
      // Plugin yüklenmemişse sessizce devam et
      isTtsAvailable = false;
      debugPrint("TTS plugin yüklenemedi: $e");
    }
  }

  Future<void> playDua() async {
    if (!isTtsAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ses özelliği şu anda kullanılamıyor. Lütfen uygulamayı yeniden başlatın.")),
      );
      return;
    }

    final duaText = namazSteps[currentIndex]['dua'] ?? '';
    
    if (duaText.isEmpty) {
      return;
    }

    try {
      if (isPlaying) {
        await stopAudio();
      } else {
        if (mounted) {
          setState(() => isPlaying = true);
        }
        await flutterTts.speak(duaText);
      }
    } catch (e) {
      if (mounted) {
        setState(() => isPlaying = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Ses oynatma hatası: $e")),
        );
      }
    }
  }

  Future<void> stopAudio() async {
    if (!isTtsAvailable) return;
    
    try {
      await flutterTts.stop();
      if (mounted) {
        setState(() => isPlaying = false);
      }
    } catch (e) {
      // Sessizce hata yönetimi
      debugPrint("Ses durdurma hatası: $e");
      if (mounted) {
        setState(() => isPlaying = false);
      }
    }
  }

  void nextStep() {
    if (currentIndex < namazSteps.length - 1) {
      stopAudio();
      setState(() {
        currentIndex++;
      });
    }
  }

  void previousStep() {
    if (currentIndex > 0) {
      stopAudio();
      setState(() {
        currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = namazSteps[currentIndex];
    final String title = step['title'] ?? 'Hareket Bilinmiyor';
    final String imagePath = step['image'] ?? 'assets/images/kiyam.png';
    final String duaText = step['dua'] ?? 'Bu adım için dua girilmedi.';

    return Scaffold(
      appBar: AppBar(title: const Text("Namaz Kılma Oyunu")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            Text(
              "Hareket: $title",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            Expanded(
              flex: 5,
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),

            const SizedBox(height: 20),

            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Okunacak Dua:",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(
                            isPlaying ? Icons.pause_circle : Icons.play_circle,
                            color: Colors.teal,
                            size: 28,
                          ),
                          onPressed: playDua,
                          tooltip: 'Dua Dinle',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(duaText,
                        style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (currentIndex > 0)
                  ElevatedButton.icon(
                    onPressed: previousStep,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text("Geri"),
                  ),
                if (currentIndex < namazSteps.length - 1)
                  ElevatedButton.icon(
                    onPressed: nextStep,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text("İleri"),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
