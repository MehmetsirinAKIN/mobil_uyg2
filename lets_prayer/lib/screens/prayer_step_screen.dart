import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/progress_service.dart';

class PrayerStepScreen extends StatefulWidget {
  final String prayerName;
  final String unitName;
  final int rekatCount;

  const PrayerStepScreen({
    super.key,
    required this.prayerName,
    required this.unitName,
    required this.rekatCount,
  });

  @override
  State<PrayerStepScreen> createState() => _PrayerStepScreenState();
}

class _PrayerStepScreenState extends State<PrayerStepScreen> {
  int currentStep = 0;
  FlutterTts flutterTts = FlutterTts();
  bool isPlaying = false;
  bool isArabicPlaying = false;
  bool isTtsAvailable = false;

  final List<Map<String, String>> baseSteps = [
    {
      'title': 'Kıyam',
      'image': 'assets/images/kiyam_el_bagli.png',
      'dua_ar': 'سُبْحَانَكَ اللّهُمَّ ... + الفَاتِحَةُ ... + قُلْ هُوَ اللَّهُ أَحَدٌ',
      'dua': 'Sübhâneke Allahümme ... + Fâtiha Suresi ... + Kısa sure (İhlâs Suresi)',
      'dua_tr': 'Sübhâneke duası, ardından Fâtiha Suresi ve bir kısa sure okunur.',
    },
    {
      'title': 'Rükû',
      'image': 'assets/images/ruku2.png',
      'dua_ar': 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
      'dua': 'Sübhâne rabbiyel azîm.',
      'dua_tr': 'Yüce Rabbimi tesbih ederim.',
    },
    {
      'title': 'Rükûdan Doğrulma',
      'image': 'assets/images/kiyam2.png',
      'dua_ar': 'سَمِعَ اللّٰهُ لِمَنْ حَمِدَهُ\nرَبَّنَا لَكَ الْـحَمْدُ',
      'dua': 'Semiallahu limen hamideh\nRabbena leke’l-hamd',
      'dua_tr': 'Allah, kendisine hamd edeni işitir.\nRabbimiz! Hamd sanadır.',
    },
    {
      'title': 'Secde',
      'image': 'assets/images/secde2.png',
      'dua_ar': 'سُبْحَانَ رَبِّيَ الأَعْلَى',
      'dua': 'Sübhâne rabbiyel a’lâ.',
      'dua_tr': 'En yüce Rabbimi tesbih ederim.',
    },
    {
      'title': '1. Oturma',
      'image': 'assets/images/oturus2.png',
      'dua_ar': '',
      'dua_tr': '',
    },
    {
      'title': 'Secde (2)',
      'image': 'assets/images/secde2.png',
      'dua_ar': 'سُبْحَانَ رَبِّيَ الأَعْلَى',
      'dua': 'Sübhâne rabbiyel a’lâ.',
      'dua_tr': 'En yüce Rabbimi tesbih ederim.',
    },
    {
      'title': '2. Oturma',
      'image': 'assets/images/oturus2.png',
      'dua_ar': 'التَّحِيَّاتُ لِلَّهِ...',
      'dua_tr': 'Ettehiyyâtü, Allahümme salli ve bârik duaları.',
    },
  ];

  List<Map<String, String>> getSteps() {
    List<Map<String, String>> steps = [];

    for (int i = 0; i < widget.rekatCount; i++) {
      final isFirstRekat = i == 0;
      final isSecondRekat = i == 1;
      final isLastRekat = i == widget.rekatCount - 1;

      if (isFirstRekat) {
        steps.add({
          'title': 'Niyet',
          'image': 'assets/images/niyet.png',
          'dua_ar': 'نَوَيْتُ أَنْ أُصَلِّيَ',
          'dua_tr': 'Niyet ettim Allah rızası için namaz kılmaya.',
        });
        steps.add({
          'title': 'İftitah Tekbiri',
          'image': 'assets/images/tekbir2.png',
          'dua_ar': 'اللَّهُ أَكْبَرُ',
          'dua_tr': 'Allah en büyüktür.',
        });
      }

      steps.addAll(baseSteps.sublist(0, 4));
      steps.add(baseSteps[4]);
      steps.add(baseSteps[5]);

      if (isSecondRekat && widget.rekatCount == 4) {
        steps.add({
          'title': '2. Oturuş',
          'image': 'assets/images/oturus2.png',
          'dua_ar': 'التَّحِيَّاتُ لِلَّهِ...',
          'dua_tr': 'Ettehiyyâtü duası',
        });
      }

      if (isSecondRekat && widget.rekatCount == 2 || isLastRekat) {
        steps.add({
          'title': '2. Oturuş',
          'image': 'assets/images/oturus2.png',
          'dua_ar': '''التَّحِيَّاتُ لِلَّهِ ...
اللَّهُمَّ صَلِّ ...
اللَّهُمَّ بَارِكْ ...
رَبَّنَا آتِنَا ...''',
          'dua_tr': 'Ettehiyyâtü, Allahümme salli, barik ve Rabbena duaları okunur.',
        });
      }
    }

    steps.addAll([
      {
        'title': 'Sağa Selam',
        'image': 'assets/images/selam_sag2.png',
        'dua_ar': 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
        'dua_tr': 'Allah’ın selamı ve rahmeti üzerinize olsun.',
      },
      {
        'title': 'Sola Selam',
        'image': 'assets/images/selam_sol2.png',
        'dua_ar': 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
        'dua_tr': 'Allah’ın selamı ve rahmeti üzerinize olsun.',
      },
      {
        'title': 'Namaz Sonu Dua',
        'image': 'assets/images/dua2.png',
        'dua_ar': 'اللّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ',
        'dua_tr': 'Allah’ım! Beni çokça tövbe edenlerden eyle.',
      },
    ]);

    return steps;
  }

  void nextStep() async {
    if (currentStep < getSteps().length - 1) {
      stopAudio();
      setState(() => currentStep++);
    } else {
      stopAudio();
      
      // Namaz tamamlandı - ilerlemeyi kaydet
      await ProgressService.markPrayerCompleted(widget.prayerName, widget.unitName);
      
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Tebrikler!"),
          content: Text("${widget.unitName} (${widget.rekatCount} Rekat) tamamlandı. İlerlemeniz kaydedildi."),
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

  void previousStep() {
    if (currentStep > 0) {
      stopAudio();
      setState(() => currentStep--);
    }
  }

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
              isArabicPlaying = false;
            });
          }
        });

        flutterTts.setErrorHandler((msg) {
          if (mounted) {
            setState(() {
              isPlaying = false;
              isArabicPlaying = false;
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

  Future<void> playArabicDua() async {
    if (!isTtsAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ses özelliği şu anda kullanılamıyor. Lütfen uygulamayı yeniden başlatın.")),
      );
      return;
    }

    final step = getSteps()[currentStep];
    final duaAr = step['dua_ar'] ?? '';
    
    if (duaAr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bu adım için Arapça dua bulunmuyor.")),
      );
      return;
    }

    try {
      await stopAudio();
      if (mounted) {
        setState(() => isArabicPlaying = true);
      }
      
      // Arapça için dil ayarı
      await flutterTts.setLanguage("ar-SA");
      await flutterTts.speak(duaAr);
    } catch (e) {
      if (mounted) {
        setState(() => isArabicPlaying = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Ses oynatma hatası: $e")),
        );
      }
    }
  }

  Future<void> playTurkishDua() async {
    if (!isTtsAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ses özelliği şu anda kullanılamıyor. Lütfen uygulamayı yeniden başlatın.")),
      );
      return;
    }

    final step = getSteps()[currentStep];
    final duaTr = step['dua_tr'] ?? '';
    
    if (duaTr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bu adım için Türkçe açıklama bulunmuyor.")),
      );
      return;
    }

    try {
      await stopAudio();
      if (mounted) {
        setState(() => isPlaying = true);
      }
      
      // Türkçe için dil ayarı
      await flutterTts.setLanguage("tr-TR");
      await flutterTts.speak(duaTr);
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
        setState(() {
          isPlaying = false;
          isArabicPlaying = false;
        });
      }
    } catch (e) {
      // Sessizce hata yönetimi
      debugPrint("Ses durdurma hatası: $e");
      if (mounted) {
        setState(() {
          isPlaying = false;
          isArabicPlaying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = getSteps();
    final step = steps[currentStep];

    return Scaffold(
      body: Stack(
        children: [
          /// Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),

          /// Blur effect
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: Container(color: Colors.black.withOpacity(0.4)),
            ),
          ),

          /// Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    "${widget.unitName} (${widget.rekatCount} Rekat) • ${step['title']}",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(step['image'] ?? '', fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: Column(
                      children: [
                        // Arapça Dua
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(step['dua_ar'] ?? '',
                                  style: const TextStyle(fontSize: 24, color: Colors.amberAccent),
                                  textAlign: TextAlign.center),
                            ),
                            if (step['dua_ar']?.isNotEmpty ?? false)
                              IconButton(
                                icon: Icon(
                                  isArabicPlaying ? Icons.pause_circle : Icons.play_circle,
                                  color: Colors.amberAccent,
                                  size: 32,
                                ),
                                onPressed: isArabicPlaying ? stopAudio : playArabicDua,
                                tooltip: 'Arapça Dua Dinle',
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Türkçe Açıklama
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(step['dua_tr'] ?? '',
                                  style: const TextStyle(fontSize: 16, color: Colors.white),
                                  textAlign: TextAlign.center),
                            ),
                            if (step['dua_tr']?.isNotEmpty ?? false)
                              IconButton(
                                icon: Icon(
                                  isPlaying ? Icons.pause_circle : Icons.play_circle,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                onPressed: isPlaying ? stopAudio : playTurkishDua,
                                tooltip: 'Türkçe Açıklama Dinle',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (currentStep > 0)
                        ElevatedButton.icon(
                          onPressed: previousStep,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text("Geri"),
                        ),
                      ElevatedButton.icon(
                        onPressed: nextStep,
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(currentStep < steps.length - 1 ? "İleri" : "Bitir"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
