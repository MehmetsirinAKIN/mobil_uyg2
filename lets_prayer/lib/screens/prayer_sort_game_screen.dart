import 'dart:ui';
import 'package:flutter/material.dart';
import '../constants/colors.dart';

class PrayerSortGameScreen extends StatefulWidget {
  const PrayerSortGameScreen({super.key});

  @override
  State<PrayerSortGameScreen> createState() => _PrayerSortGameScreenState();
}

class _PrayerSortGameScreenState extends State<PrayerSortGameScreen> {
  // Namaz adımları verisi (resimlerle)
  List<Map<String, String>> steps = [];
  
  // Doğru sıralama (2 rekatlı namaz) - resimlerle
  final List<Map<String, String>> correctOrder = [
    {'title': 'Niyet', 'image': 'assets/images/niyet.png'},
    {'title': 'İftitah Tekbiri', 'image': 'assets/images/tekbir2.png'},
    {'title': 'Kıyam', 'image': 'assets/images/kiyam_el_bagli.png'},
    {'title': 'Rükû', 'image': 'assets/images/ruku2.png'},
    {'title': 'Rükûdan Doğrulma', 'image': 'assets/images/kiyam2.png'},
    {'title': 'Secde', 'image': 'assets/images/secde2.png'},
    {'title': '1. Oturma', 'image': 'assets/images/oturus2.png'},
    {'title': 'Secde (2)', 'image': 'assets/images/secde2.png'},
    {'title': 'Kıyam (2. Rekat)', 'image': 'assets/images/kiyam_el_bagli.png'},
    {'title': 'Rükû (2. Rekat)', 'image': 'assets/images/ruku2.png'},
    {'title': 'Rükûdan Doğrulma (2. Rekat)', 'image': 'assets/images/kiyam2.png'},
    {'title': 'Secde (2. Rekat)', 'image': 'assets/images/secde2.png'},
    {'title': '1. Oturma (2. Rekat)', 'image': 'assets/images/oturus2.png'},
    {'title': 'Secde (2) (2. Rekat)', 'image': 'assets/images/secde2.png'},
    {'title': '2. Oturma (Son oturuş)', 'image': 'assets/images/oturus2.png'},
    {'title': 'Sağa Selam', 'image': 'assets/images/selam_sag2.png'},
    {'title': 'Sola Selam', 'image': 'assets/images/selam_sol2.png'},
  ];

  bool isCompleted = false;
  int attempts = 0;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    setState(() {
      steps = List.from(correctOrder);
      steps.shuffle();
      isCompleted = false;
      attempts = 0;
    });
  }

  void _checkOrder() {
    setState(() {
      attempts++;
    });

    bool isCorrect = true;
    for (int i = 0; i < steps.length && i < correctOrder.length; i++) {
      if (steps[i]['title'] != correctOrder[i]['title']) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect && steps.length == correctOrder.length) {
      setState(() {
        isCompleted = true;
      });
      
      _showSuccessDialog();
    } else {
      _showErrorSnackBar();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.celebration, color: AppColors.success, size: 32),
            const SizedBox(width: 12),
            const Text(
              'Tebrikler!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Namaz adımlarını doğru sıraya koydunuz!',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Deneme sayısı: $attempts',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            child: const Text('Tekrar Oyna'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Ana Sayfa'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 8),
            Text('Sıralama hatalı, tekrar deneyin.'),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _showHint() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İpucu'),
        content: const Text(
          'Namaz adımları sırası:\n\n'
          '1. Niyet ve Tekbir\n'
          '2. Kıyam (1. Rekat)\n'
          '3. Rükû ve Doğrulma\n'
          '4. Secde (2 kez)\n'
          '5. Kıyam (2. Rekat)\n'
          '6. Rükû ve Doğrulma (2. Rekat)\n'
          '7. Secde (2 kez) (2. Rekat)\n'
          '8. Son Oturuş\n'
          '9. Selam (Sağ ve Sol)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Namaz Adımları Sıralama"),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHint,
            tooltip: 'İpucu',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
            tooltip: 'Yeniden Başla',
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
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Başlık ve bilgi
                  Card(
                    elevation: 4,
                    color: Colors.white.withOpacity(0.95),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.mosque,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Namaz Adımlarını Sıralayın',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Adımları doğru sıraya göre sürükleyerek yerleştirin',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (attempts > 0) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.info.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.refresh,
                                    size: 16,
                                    color: AppColors.info,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Deneme: $attempts',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.info,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Adımlar listesi
                  Expanded(
                    child: Card(
                      color: Colors.white.withOpacity(0.95),
                      child: ReorderableListView.builder(
                        itemCount: steps.length,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (oldIndex < newIndex) newIndex--;
                            final item = steps.removeAt(oldIndex);
                            steps.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          final step = steps[index];
                          final stepTitle = step['title'] ?? '';
                          final stepImage = step['image'] ?? '';
                          final isCorrect = index < correctOrder.length &&
                              stepTitle == correctOrder[index]['title'];
                          
                          return Card(
                            key: ValueKey('$stepTitle-$index'),
                            margin: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 8,
                            ),
                            elevation: isCorrect && isCompleted ? 4 : 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isCorrect && isCompleted
                                    ? AppColors.success
                                    : AppColors.primary.withOpacity(0.3),
                                width: isCorrect && isCompleted ? 2 : 1,
                              ),
                            ),
                            color: isCorrect && isCompleted
                                ? AppColors.success.withOpacity(0.1)
                                : Colors.white,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              leading: Stack(
                                children: [
                                  // Resim
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      stepImage,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(
                                            Icons.image_not_supported,
                                            color: AppColors.primary,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  // Sıra numarası
                                  Positioned(
                                    top: -4,
                                    right: -4,
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: isCorrect && isCompleted
                                            ? AppColors.success
                                            : AppColors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              title: Text(
                                stepTitle,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isCorrect && isCompleted
                                      ? AppColors.success
                                      : AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Adım ${index + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: isCorrect && isCompleted
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: AppColors.success,
                                      size: 28,
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(
                                          Icons.drag_handle,
                                          color: AppColors.textSecondary,
                                        ),
                                      ],
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Kontrol butonu
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _resetGame,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Yeniden Başla'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: isCompleted ? null : _checkOrder,
                          icon: Icon(
                            isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                          ),
                          label: Text(
                            isCompleted ? 'Tamamlandı!' : 'Kontrol Et',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCompleted
                                ? AppColors.success
                                : AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: isCompleted ? 0 : 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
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

