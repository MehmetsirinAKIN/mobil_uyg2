import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:async';

void main() {
  runApp(const PowerMatApp());
}

// Oyun verileri için sınıflar
class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int requirement;
  bool isUnlocked;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.requirement,
    this.isUnlocked = false,
  });
}

class GameStats {
  int totalScore = 0;
  int totalQuestions = 0;
  int totalCorrect = 0;
  int maxStreak = 0;
  int totalPlayTime = 0; // saniye
  Map<String, int> operationStats = {
    'toplama': 0,
    'cikarma': 0,
    'carpma': 0,
    'bolme': 0,
  };
  List<Achievement> achievements = [];
  int level = 1;
  int xp = 0;

  GameStats() {
    _initializeAchievements();
  }

  void _initializeAchievements() {
    achievements = [
      Achievement(
        id: 'first_correct',
        title: '🎯 İlk Adım',
        description: 'İlk doğru cevabını ver',
        icon: Icons.star,
        color: const Color(0xFF42A5F5),
        requirement: 1,
      ),
      Achievement(
        id: 'streak_5',
        title: '🔥 Ateş Topu',
        description: '5 soru üst üste doğru cevapla',
        icon: Icons.local_fire_department,
        color: const Color(0xFF1976D2),
        requirement: 5,
      ),
      Achievement(
        id: 'streak_10',
        title: '⚡ Şimşek Hızı',
        description: '10 soru üst üste doğru cevapla',
        icon: Icons.flash_on,
        color: const Color(0xFF0D47A1),
        requirement: 10,
      ),
      Achievement(
        id: 'score_100',
        title: '💯 Yüzlük',
        description: '100 puan topla',
        icon: Icons.emoji_events,
        color: const Color(0xFF1565C0),
        requirement: 100,
      ),
      Achievement(
        id: 'score_500',
        title: '🏆 Şampiyon',
        description: '500 puan topla',
        icon: Icons.military_tech,
        color: const Color(0xFF1976D2),
        requirement: 500,
      ),
      Achievement(
        id: 'questions_50',
        title: '📚 Çalışkan',
        description: '50 soru çöz',
        icon: Icons.school,
        color: const Color(0xFF42A5F5),
        requirement: 50,
      ),
      Achievement(
        id: 'questions_100',
        title: '🎓 Uzman',
        description: '100 soru çöz',
        icon: Icons.psychology,
        color: const Color(0xFF0D47A1),
        requirement: 100,
      ),
    ];
  }

  int get xpForNextLevel => level * 100;
  double get levelProgress => xp / xpForNextLevel;

  void addXP(int points) {
    xp += points;
    while (xp >= xpForNextLevel) {
      xp -= xpForNextLevel;
      level++;
    }
  }

  void checkAchievements(int currentStreak, int currentScore, int currentQuestions) {
    for (var achievement in achievements) {
      if (!achievement.isUnlocked) {
        bool shouldUnlock = false;
        
        switch (achievement.id) {
          case 'first_correct':
            shouldUnlock = totalCorrect >= 1;
            break;
          case 'streak_5':
            shouldUnlock = currentStreak >= 5;
            break;
          case 'streak_10':
            shouldUnlock = currentStreak >= 10;
            break;
          case 'score_100':
            shouldUnlock = totalScore >= 100;
            break;
          case 'score_500':
            shouldUnlock = totalScore >= 500;
            break;
          case 'questions_50':
            shouldUnlock = totalQuestions >= 50;
            break;
          case 'questions_100':
            shouldUnlock = totalQuestions >= 100;
            break;
        }
        
        if (shouldUnlock) {
          achievement.isUnlocked = true;
        }
      }
    }
  }
}

class PowerMatApp extends StatelessWidget {
  const PowerMatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Power Mat - ÖSYM Matematik Hızı',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 3,
            shadowColor: Colors.black26,
            backgroundColor: const Color(0xFF1976D2),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shadowColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: GameWrapper(),
    );
  }
}

// Oyun verilerini yöneten wrapper
class GameWrapper extends StatefulWidget {
  @override
  State<GameWrapper> createState() => _GameWrapperState();
}

class _GameWrapperState extends State<GameWrapper> {
  late GameStats gameStats;

  @override
  void initState() {
    super.initState();
    gameStats = GameStats();
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(gameStats: gameStats);
  }
}

enum Difficulty { kolay, orta, zor }
enum Operation { toplama, cikarma, carpma, bolme }

class HomeScreen extends StatelessWidget {
  final GameStats gameStats;
  
  const HomeScreen({super.key, required this.gameStats});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1976D2),
              Color(0xFF1565C0),
              Color(0xFF0D47A1),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Oyuncu Profili ve Level
                  _buildPlayerProfile(),
                  
                  const SizedBox(height: 20),
                  
                  // Logo ve Başlık
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1976D2).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.calculate_rounded,
                            size: 60,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Power Mat',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1976D2),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1976D2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ÖSYM Matematik Hızı',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Hızlı ve doğru hesaplama için profesyonel pratik',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Günlük Hedefler
                  _buildDailyGoals(),
                  
                  const SizedBox(height: 20),
                  
                  // Zorluk Seviyeleri
                  Column(
                    children: [
                      const Text(
                        'Zorluk Seviyesi Seçin',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Column(
                        children: [
                          _buildDifficultyCard(
                            context,
                            'KOLAY',
                            'Tek basamaklı sayılar (1-9)',
                            'Temel işlemler',
                            const Color(0xFF42A5F5),
                            Icons.sentiment_satisfied_rounded,
                            Difficulty.kolay,
                            '+5 XP',
                          ),
                          const SizedBox(height: 16),
                          _buildDifficultyCard(
                            context,
                            'ORTA',
                            'İki basamaklı sayılar (10-99)',
                            'Orta seviye pratik',
                            const Color(0xFF1976D2),
                            Icons.sentiment_neutral_rounded,
                            Difficulty.orta,
                            '+10 XP',
                          ),
                          const SizedBox(height: 16),
                          _buildDifficultyCard(
                            context,
                            'ZOR',
                            'Üç basamaklı sayılar (100-999)',
                            'İleri seviye pratik',
                            const Color(0xFF0D47A1),
                            Icons.sentiment_very_dissatisfied_rounded,
                            Difficulty.zor,
                            '+15 XP',
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Rozetler ve İstatistikler
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatsButton(context, 'Rozetler', Icons.emoji_events, gameStats.achievements.where((a) => a.isUnlocked).length),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatsButton(context, 'İstatistikler', Icons.analytics, gameStats.totalQuestions),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Alt bilgi
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.timer, color: Colors.white70, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Günlük hedefini tamamla ve bonus XP kazan! 🎯',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerProfile() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${gameStats.level}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Matematik Ustası',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${gameStats.totalScore}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Toplam Puan',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // XP Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'XP: ${gameStats.xp}/${gameStats.xpForNextLevel}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Sonraki Level',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: gameStats.levelProgress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoals() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.flag, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Günlük Hedefler',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildGoalItem('20 soru çöz', gameStats.totalQuestions, 20),
          const SizedBox(height: 8),
          _buildGoalItem('100 puan topla', gameStats.totalScore, 100),
          const SizedBox(height: 8),
          _buildGoalItem('5 seri yap', gameStats.maxStreak, 5),
        ],
      ),
    );
  }

  Widget _buildGoalItem(String title, int current, int target) {
    double progress = (current / target).clamp(0.0, 1.0);
    bool isCompleted = current >= target;
    
    return Row(
      children: [
        Icon(
          isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isCompleted ? Colors.white : Colors.white.withOpacity(0.6),
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.9),
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.white : Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$current/$target',
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsButton(BuildContext context, String title, IconData icon, int value) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: () {
          if (title == 'Rozetler') {
            _showAchievements(context);
          } else {
            _showStats(context);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                const Color(0xFF1976D2).withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFF1976D2), size: 32),
              const SizedBox(height: 8),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAchievements(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1976D2),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  const Text(
                    'Rozetlerim',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${gameStats.achievements.where((a) => a.isUnlocked).length}/${gameStats.achievements.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: gameStats.achievements.length,
                itemBuilder: (context, index) {
                  final achievement = gameStats.achievements[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: achievement.isUnlocked 
                              ? achievement.color.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          achievement.icon,
                          color: achievement.isUnlocked ? achievement.color : Colors.grey,
                        ),
                      ),
                      title: Text(
                        achievement.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: achievement.isUnlocked ? Colors.black : Colors.grey,
                        ),
                      ),
                      subtitle: Text(
                        achievement.description,
                        style: TextStyle(
                          color: achievement.isUnlocked ? Colors.grey[600] : Colors.grey,
                        ),
                      ),
                      trailing: achievement.isUnlocked
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : const Icon(Icons.lock, color: Colors.grey),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStats(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF1976D2),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.analytics, color: Colors.white, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'İstatistiklerim',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildStatRow('Toplam Soru', '${gameStats.totalQuestions}', Icons.quiz),
                    _buildStatRow('Doğru Cevap', '${gameStats.totalCorrect}', Icons.check_circle),
                    _buildStatRow('Başarı Oranı', gameStats.totalQuestions > 0 
                        ? '${((gameStats.totalCorrect / gameStats.totalQuestions) * 100).toInt()}%' 
                        : '0%', Icons.trending_up),
                    _buildStatRow('En Yüksek Seri', '${gameStats.maxStreak}', Icons.local_fire_department),
                    _buildStatRow('Toplam Puan', '${gameStats.totalScore}', Icons.star),
                    _buildStatRow('Seviye', '${gameStats.level}', Icons.military_tech),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1976D2), size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyCard(
    BuildContext context,
    String title,
    String description,
    String subtitle,
    Color color,
    IconData icon,
    Difficulty difficulty,
    String xpReward,
  ) {
    return Card(
      elevation: 6,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  OperationSelectionScreen(difficulty: difficulty, gameStats: gameStats),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: animation.drive(
                    Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
                  ),
                  child: child,
                );
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                color.withOpacity(0.05),
              ],
            ),
            border: Border.all(color: color.withOpacity(0.3), width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            xpReward,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: color.withOpacity(0.6),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class OperationSelectionScreen extends StatelessWidget {
  final Difficulty difficulty;
  final GameStats gameStats;

  const OperationSelectionScreen({super.key, required this.difficulty, required this.gameStats});

  @override
  Widget build(BuildContext context) {
    String difficultyText = difficulty == Difficulty.kolay
        ? 'KOLAY'
        : difficulty == Difficulty.orta
            ? 'ORTA'
            : 'ZOR';

    Color difficultyColor = difficulty == Difficulty.kolay
        ? const Color(0xFF42A5F5)
        : difficulty == Difficulty.orta
            ? const Color(0xFF1976D2)
            : const Color(0xFF0D47A1);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('$difficultyText Seviye'),
        backgroundColor: difficultyColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          // Level göstergesi
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.military_tech, size: 16),
                const SizedBox(width: 4),
                Text(
                  'Lv.${gameStats.level}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Üst Başlık Alanı
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: difficultyColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.calculate_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'İşlem Türü Seçin',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hangi işlem türünde pratik yapmak istiyorsunuz?',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  
                  // İşlem Kartları
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                      children: [
                        _buildOperationCard(
                          context,
                          'TOPLAMA',
                          '+',
                          'Sayıları topla',
                          const Color(0xFF1976D2),
                          Icons.add_circle_outline,
                          Operation.toplama,
                        ),
                        _buildOperationCard(
                          context,
                          'ÇIKARMA',
                          '-',
                          'Sayıları çıkar',
                          const Color(0xFF1565C0),
                          Icons.remove_circle_outline,
                          Operation.cikarma,
                        ),
                        _buildOperationCard(
                          context,
                          'ÇARPMA',
                          '×',
                          'Sayıları çarp',
                          const Color(0xFF42A5F5),
                          Icons.close_rounded,
                          Operation.carpma,
                        ),
                        _buildOperationCard(
                          context,
                          'BÖLME',
                          '÷',
                          'Sayıları böl',
                          const Color(0xFF0D47A1),
                          Icons.horizontal_rule_rounded,
                          Operation.bolme,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Karışık Pratik Kartı
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black12,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                MixedPracticeScreen(difficulty: difficulty, gameStats: gameStats),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SlideTransition(
                                position: animation.drive(
                                  Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
                                ),
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF1976D2),
                              Color(0xFF1565C0),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.shuffle_rounded,
                                size: 32,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'KARIŞIK PRATİK',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Tüm işlemler rastgele karışık',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.star, color: Colors.white, size: 16),
                                      SizedBox(width: 4),
                                      Text(
                                        'Bonus XP ve puanlar!',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white70,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationCard(
    BuildContext context,
    String title,
    String symbol,
    String description,
    Color color,
    IconData icon,
    Operation operation,
  ) {
    return Card(
      elevation: 6,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  PracticeScreen(
                difficulty: difficulty,
                operation: operation,
                gameStats: gameStats,
              ),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: animation.drive(
                    Tween(begin: const Offset(1.0, 0.0), end: Offset.zero),
                  ),
                  child: child,
                );
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                color.withOpacity(0.05),
              ],
            ),
            border: Border.all(color: color.withOpacity(0.2), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  symbol,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class PracticeScreen extends StatefulWidget {
  final Difficulty difficulty;
  final Operation operation;
  final GameStats gameStats;

  const PracticeScreen({
    super.key,
    required this.difficulty,
    required this.operation,
    required this.gameStats,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with TickerProviderStateMixin {
  final Random _random = Random();
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  int _num1 = 0;
  int _num2 = 0;
  int _correctAnswer = 0;
  int _score = 0;
  int _totalQuestions = 0;
  int _correctAnswers = 0;
  int _streak = 0;
  int _maxStreak = 0;
  DateTime _startTime = DateTime.now();
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _showResult = false;
  String _resultMessage = '';
  Color _resultColor = Colors.black;
  
  late AnimationController _resultAnimationController;
  late AnimationController _scoreAnimationController;
  late Animation<double> _resultAnimation;
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scoreAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _resultAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultAnimationController, curve: Curves.elasticOut),
    );
    _scoreAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _scoreAnimationController, curve: Curves.elasticOut),
    );
    
    _generateQuestion();
    _startTimer();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  void _generateQuestion() {
    int min, max;
    
    switch (widget.difficulty) {
      case Difficulty.kolay:
        min = 1;
        max = 9;
        break;
      case Difficulty.orta:
        min = 10;
        max = 99;
        break;
      case Difficulty.zor:
        min = 100;
        max = 999;
        break;
    }

    _num1 = min + _random.nextInt(max - min + 1);
    _num2 = min + _random.nextInt(max - min + 1);

    switch (widget.operation) {
      case Operation.toplama:
        _correctAnswer = _num1 + _num2;
        break;
      case Operation.cikarma:
        if (_num1 < _num2) {
          int temp = _num1;
          _num1 = _num2;
          _num2 = temp;
        }
        _correctAnswer = _num1 - _num2;
        break;
      case Operation.carpma:
        if (widget.difficulty == Difficulty.kolay) {
          _num1 = 1 + _random.nextInt(9);
          _num2 = 1 + _random.nextInt(9);
        } else if (widget.difficulty == Difficulty.orta) {
          _num1 = 1 + _random.nextInt(20);
          _num2 = 1 + _random.nextInt(20);
        }
        _correctAnswer = _num1 * _num2;
        break;
      case Operation.bolme:
        _correctAnswer = _num1;
        _num1 = _correctAnswer * _num2;
        break;
    }

    setState(() {
      _showResult = false;
      _answerController.clear();
    });
    
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  void _checkAnswer() {
    if (_answerController.text.isEmpty) return;

    int userAnswer = int.tryParse(_answerController.text) ?? 0;
    _totalQuestions++;
    widget.gameStats.totalQuestions++;

    if (userAnswer == _correctAnswer) {
      _correctAnswers++;
      widget.gameStats.totalCorrect++;
      _streak++;
      if (_streak > _maxStreak) {
        _maxStreak = _streak;
        widget.gameStats.maxStreak = _maxStreak;
      }
      
      // XP ve puan hesaplama
      int basePoints = 10 + (_streak > 5 ? _streak * 2 : 0);
      int xpGain = widget.difficulty == Difficulty.kolay ? 5 : 
                   widget.difficulty == Difficulty.orta ? 10 : 15;
      
      // Seri bonusu
      if (_streak >= 5) {
        basePoints += _streak;
        xpGain += 2;
      }
      
      _score += basePoints;
      widget.gameStats.totalScore += basePoints;
      widget.gameStats.addXP(xpGain);
      
      // Motivasyon mesajları
      List<String> motivationMessages = [
        'Mükemmel! 🎉',
        'Harika! ⭐',
        'Süper! 🚀',
        'Bravo! 👏',
        'Muhteşem! 💫',
        'Fantastik! ✨',
      ];
      
      String baseMessage = motivationMessages[Random().nextInt(motivationMessages.length)];
      
      if (_streak >= 10) {
        _resultMessage = '$baseMessage Efsane seri! 🔥 $_streak seri! +$basePoints puan, +$xpGain XP';
      } else if (_streak >= 5) {
        _resultMessage = '$baseMessage Ateş topu! 🔥 $_streak seri! +$basePoints puan, +$xpGain XP';
      } else {
        _resultMessage = '$baseMessage +$basePoints puan, +$xpGain XP';
      }
      
      _resultColor = const Color(0xFF1976D2);
      
      // Başarı kontrolü
      widget.gameStats.checkAchievements(_streak, widget.gameStats.totalScore, widget.gameStats.totalQuestions);
      
      // Yeni rozet kazanıldı mı kontrol et
      _checkNewAchievements();
      
      HapticFeedback.lightImpact();
      _scoreAnimationController.forward().then((_) {
        _scoreAnimationController.reverse();
      });
    } else {
      _streak = 0;
      _resultMessage = 'Yanlış! Doğru cevap: $_correctAnswer 💪 Tekrar dene!';
      _resultColor = const Color(0xFF1565C0);
      HapticFeedback.mediumImpact();
    }

    setState(() {
      _showResult = true;
    });
    
    _resultAnimationController.forward();

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _resultAnimationController.reverse();
        _generateQuestion();
      }
    });
  }

  void _checkNewAchievements() {
    for (var achievement in widget.gameStats.achievements) {
      if (achievement.isUnlocked) {
        // Yeni kazanılan rozet varsa göster
        Future.delayed(const Duration(milliseconds: 2000), () {
          if (mounted) {
            _showAchievementDialog(achievement);
          }
        });
        break;
      }
    }
  }

  void _showAchievementDialog(Achievement achievement) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                achievement.color.withOpacity(0.1),
                Colors.white,
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: achievement.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  achievement.icon,
                  size: 48,
                  color: achievement.color,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Yeni Rozet Kazandın!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                achievement.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: achievement.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                achievement.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: achievement.color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Harika!'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getOperationSymbol() {
    switch (widget.operation) {
      case Operation.toplama:
        return '+';
      case Operation.cikarma:
        return '-';
      case Operation.carpma:
        return '×';
      case Operation.bolme:
        return '÷';
    }
  }

  String _getOperationName() {
    switch (widget.operation) {
      case Operation.toplama:
        return 'TOPLAMA';
      case Operation.cikarma:
        return 'ÇIKARMA';
      case Operation.carpma:
        return 'ÇARPMA';
      case Operation.bolme:
        return 'BÖLME';
    }
  }

  Color _getDifficultyColor() {
    switch (widget.difficulty) {
      case Difficulty.kolay:
        return const Color(0xFF42A5F5);
      case Difficulty.orta:
        return const Color(0xFF1976D2);
      case Difficulty.zor:
        return const Color(0xFF0D47A1);
    }
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    String difficultyText = widget.difficulty == Difficulty.kolay
        ? 'KOLAY'
        : widget.difficulty == Difficulty.orta
            ? 'ORTA'
            : 'ZOR';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('$difficultyText ${_getOperationName()}'),
        backgroundColor: _getDifficultyColor(),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 16),
                const SizedBox(width: 4),
                Text(
                  _formatTime(_elapsedSeconds),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Üst İstatistik Paneli
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _getDifficultyColor(),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard('Skor', '$_score', Icons.star, Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Doğru', '$_correctAnswers', Icons.check_circle, Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Toplam', '$_totalQuestions', Icons.quiz, Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Seri', '$_streak', Icons.local_fire_department, Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          _totalQuestions > 0
                              ? 'Başarı: ${((_correctAnswers / _totalQuestions) * 100).toInt()}% | En Yüksek Seri: $_maxStreak'
                              : 'Başarı: 0% | En Yüksek Seri: 0',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Soru Kartı
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black12,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            _getDifficultyColor().withOpacity(0.05),
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$_num1 ${_getOperationSymbol()} $_num2 = ?',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: _getDifficultyColor(),
                              letterSpacing: 2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          
                          // Sürekli Yazılabilir Cevap Formu
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _getDifficultyColor().withOpacity(0.3),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _getDifficultyColor().withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _answerController,
                              focusNode: _focusNode,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Cevabınızı yazın...',
                                hintStyle: TextStyle(
                                  color: Colors.grey.withOpacity(0.6),
                                  fontSize: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.all(24),
                                suffixIcon: _answerController.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: _checkAnswer,
                                        icon: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: _getDifficultyColor(),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.send_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                              onSubmitted: (_) => _checkAnswer(),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Kontrol Et Butonu
                          AnimatedBuilder(
                            animation: _scoreAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scoreAnimation.value,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _answerController.text.isNotEmpty ? _checkAnswer : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _getDifficultyColor(),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 4,
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.check_circle_outline, size: 24),
                                        SizedBox(width: 8),
                                        Text(
                                          'KONTROL ET',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Sonuç Mesajı
                  AnimatedBuilder(
                    animation: _resultAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _resultAnimation.value,
                        child: _showResult
                            ? Card(
                                elevation: 6,
                                color: _resultColor.withOpacity(0.1),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: _resultColor.withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    _resultMessage,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: _resultColor,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      );
                    },
                  ),
                  
                  const Spacer(),
                  
                  // Alt Butonlar
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _generateQuestion,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('YENİ SORU'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: _getDifficultyColor()),
                            foregroundColor: _getDifficultyColor(),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('ANA MENÜ'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey.shade400),
                            foregroundColor: Colors.grey.shade600,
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _answerController.dispose();
    _focusNode.dispose();
    _timer?.cancel();
    _resultAnimationController.dispose();
    _scoreAnimationController.dispose();
    super.dispose();
  }
}
class MixedPracticeScreen extends StatefulWidget {
  final Difficulty difficulty;
  final GameStats gameStats;

  const MixedPracticeScreen({super.key, required this.difficulty, required this.gameStats});

  @override
  State<MixedPracticeScreen> createState() => _MixedPracticeScreenState();
}

class _MixedPracticeScreenState extends State<MixedPracticeScreen>
    with TickerProviderStateMixin {
  final Random _random = Random();
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  int _num1 = 0;
  int _num2 = 0;
  int _correctAnswer = 0;
  Operation _currentOperation = Operation.toplama;
  int _score = 0;
  int _totalQuestions = 0;
  int _correctAnswers = 0;
  int _streak = 0;
  int _maxStreak = 0;
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _showResult = false;
  String _resultMessage = '';
  Color _resultColor = Colors.black;
  
  late AnimationController _resultAnimationController;
  late AnimationController _scoreAnimationController;
  late AnimationController _operationAnimationController;
  late Animation<double> _resultAnimation;
  late Animation<double> _scoreAnimation;
  late Animation<double> _operationAnimation;

  @override
  void initState() {
    super.initState();
    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scoreAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _operationAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _resultAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _resultAnimationController, curve: Curves.elasticOut),
    );
    _scoreAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _scoreAnimationController, curve: Curves.elasticOut),
    );
    _operationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _operationAnimationController, curve: Curves.bounceOut),
    );
    
    _generateQuestion();
    _startTimer();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  void _generateQuestion() {
    List<Operation> operations = [
      Operation.toplama,
      Operation.cikarma,
      Operation.carpma,
      Operation.bolme
    ];
    _currentOperation = operations[_random.nextInt(operations.length)];
    
    _operationAnimationController.reset();
    _operationAnimationController.forward();

    int min, max;
    
    switch (widget.difficulty) {
      case Difficulty.kolay:
        min = 1;
        max = 9;
        break;
      case Difficulty.orta:
        min = 10;
        max = 99;
        break;
      case Difficulty.zor:
        min = 100;
        max = 999;
        break;
    }

    _num1 = min + _random.nextInt(max - min + 1);
    _num2 = min + _random.nextInt(max - min + 1);

    switch (_currentOperation) {
      case Operation.toplama:
        _correctAnswer = _num1 + _num2;
        break;
      case Operation.cikarma:
        if (_num1 < _num2) {
          int temp = _num1;
          _num1 = _num2;
          _num2 = temp;
        }
        _correctAnswer = _num1 - _num2;
        break;
      case Operation.carpma:
        if (widget.difficulty == Difficulty.kolay) {
          _num1 = 1 + _random.nextInt(9);
          _num2 = 1 + _random.nextInt(9);
        } else if (widget.difficulty == Difficulty.orta) {
          _num1 = 1 + _random.nextInt(20);
          _num2 = 1 + _random.nextInt(20);
        }
        _correctAnswer = _num1 * _num2;
        break;
      case Operation.bolme:
        _correctAnswer = _num1;
        _num1 = _correctAnswer * _num2;
        break;
    }

    setState(() {
      _showResult = false;
      _answerController.clear();
    });
    
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  void _checkAnswer() {
    if (_answerController.text.isEmpty) return;

    int userAnswer = int.tryParse(_answerController.text) ?? 0;
    _totalQuestions++;
    widget.gameStats.totalQuestions++;

    if (userAnswer == _correctAnswer) {
      _correctAnswers++;
      widget.gameStats.totalCorrect++;
      _streak++;
      if (_streak > _maxStreak) {
        _maxStreak = _streak;
        widget.gameStats.maxStreak = _maxStreak;
      }
      
      // Karışık pratik için daha yüksek ödüller
      int basePoints = 15 + (_streak > 3 ? _streak * 3 : 0);
      int xpGain = (widget.difficulty == Difficulty.kolay ? 8 : 
                   widget.difficulty == Difficulty.orta ? 15 : 20) + 5; // +5 karışık bonus
      
      // Süper seri bonusu
      if (_streak >= 10) {
        basePoints += _streak * 2;
        xpGain += 5;
      }
      
      _score += basePoints;
      widget.gameStats.totalScore += basePoints;
      widget.gameStats.addXP(xpGain);
      
      // Özel karışık pratik mesajları
      List<String> mixedMessages = [
        'Karışık usta! 🎯',
        'Çok yeteneklisin! 🌟',
        'Matematik dehası! 🧠',
        'İnanılmaz! 🚀',
        'Süpersin! ⚡',
        'Efsane! 🔥',
      ];
      
      String baseMessage = mixedMessages[Random().nextInt(mixedMessages.length)];
      
      if (_streak >= 15) {
        _resultMessage = '$baseMessage Efsanevi seri! 🏆 $_streak seri! +$basePoints puan, +$xpGain XP';
      } else if (_streak >= 10) {
        _resultMessage = '$baseMessage Süper seri! 🔥 $_streak seri! +$basePoints puan, +$xpGain XP';
      } else if (_streak >= 5) {
        _resultMessage = '$baseMessage Harika seri! ⭐ $_streak seri! +$basePoints puan, +$xpGain XP';
      } else {
        _resultMessage = '$baseMessage +$basePoints puan, +$xpGain XP';
      }
      
      _resultColor = const Color(0xFF1976D2);
      
      // Başarı kontrolü
      widget.gameStats.checkAchievements(_streak, widget.gameStats.totalScore, widget.gameStats.totalQuestions);
      
      HapticFeedback.lightImpact();
      _scoreAnimationController.forward().then((_) {
        _scoreAnimationController.reverse();
      });
    } else {
      _streak = 0;
      _resultMessage = 'Yanlış! Doğru cevap: $_correctAnswer 🎯 Devam et!';
      _resultColor = const Color(0xFF1565C0);
      HapticFeedback.mediumImpact();
    }

    setState(() {
      _showResult = true;
    });
    
    _resultAnimationController.forward();

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _resultAnimationController.reverse();
        _generateQuestion();
      }
    });
  }

  String _getOperationSymbol() {
    switch (_currentOperation) {
      case Operation.toplama:
        return '+';
      case Operation.cikarma:
        return '-';
      case Operation.carpma:
        return '×';
      case Operation.bolme:
        return '÷';
    }
  }

  String _getOperationName() {
    switch (_currentOperation) {
      case Operation.toplama:
        return 'TOPLAMA';
      case Operation.cikarma:
        return 'ÇIKARMA';
      case Operation.carpma:
        return 'ÇARPMA';
      case Operation.bolme:
        return 'BÖLME';
    }
  }

  Color _getOperationColor() {
    switch (_currentOperation) {
      case Operation.toplama:
        return const Color(0xFF1976D2);
      case Operation.cikarma:
        return const Color(0xFF1565C0);
      case Operation.carpma:
        return const Color(0xFF42A5F5);
      case Operation.bolme:
        return const Color(0xFF0D47A1);
    }
  }

  Color _getDifficultyColor() {
    switch (widget.difficulty) {
      case Difficulty.kolay:
        return const Color(0xFF42A5F5);
      case Difficulty.orta:
        return const Color(0xFF1976D2);
      case Difficulty.zor:
        return const Color(0xFF0D47A1);
    }
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    String difficultyText = widget.difficulty == Difficulty.kolay
        ? 'KOLAY'
        : widget.difficulty == Difficulty.orta
            ? 'ORTA'
            : 'ZOR';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('$difficultyText KARIŞIK PRATİK'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 16),
                const SizedBox(width: 4),
                Text(
                  _formatTime(_elapsedSeconds),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Üst İstatistik Paneli
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1976D2),
                  Color(0xFF1565C0),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard('Skor', '$_score', Icons.star, Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Doğru', '$_correctAnswers', Icons.check_circle, Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Toplam', '$_totalQuestions', Icons.quiz, Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard('Seri', '$_streak', Icons.local_fire_department, Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.trending_up, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          _totalQuestions > 0
                              ? 'Başarı: ${((_correctAnswers / _totalQuestions) * 100).toInt()}% | En Yüksek Seri: $_maxStreak'
                              : 'Başarı: 0% | En Yüksek Seri: 0',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // İşlem Türü Göstergesi
                  AnimatedBuilder(
                    animation: _operationAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _operationAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _getOperationColor(),
                                _getOperationColor().withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: _getOperationColor().withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _getOperationSymbol(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getOperationName(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Soru Kartı
                  Card(
                    elevation: 8,
                    shadowColor: Colors.black12,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            _getOperationColor().withOpacity(0.05),
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$_num1 ${_getOperationSymbol()} $_num2 = ?',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: _getOperationColor(),
                              letterSpacing: 2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),
                          
                          // Sürekli Yazılabilir Cevap Formu
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _getOperationColor().withOpacity(0.3),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _getOperationColor().withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _answerController,
                              focusNode: _focusNode,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Cevabınızı yazın...',
                                hintStyle: TextStyle(
                                  color: Colors.grey.withOpacity(0.6),
                                  fontSize: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.all(24),
                                suffixIcon: _answerController.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: _checkAnswer,
                                        icon: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: _getOperationColor(),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.send_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                              onSubmitted: (_) => _checkAnswer(),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Kontrol Et Butonu
                          AnimatedBuilder(
                            animation: _scoreAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _scoreAnimation.value,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: _answerController.text.isNotEmpty ? _checkAnswer : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _getOperationColor(),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 4,
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.check_circle_outline, size: 24),
                                        SizedBox(width: 8),
                                        Text(
                                          'KONTROL ET',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Sonuç Mesajı
                  AnimatedBuilder(
                    animation: _resultAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _resultAnimation.value,
                        child: _showResult
                            ? Card(
                                elevation: 6,
                                color: _resultColor.withOpacity(0.1),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: _resultColor.withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    _resultMessage,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: _resultColor,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      );
                    },
                  ),
                  
                  const Spacer(),
                  
                  // Alt Butonlar
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _generateQuestion,
                          icon: const Icon(Icons.shuffle_rounded),
                          label: const Text('YENİ SORU'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: Color(0xFF1976D2)),
                            foregroundColor: const Color(0xFF1976D2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('ANA MENÜ'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey.shade400),
                            foregroundColor: Colors.grey.shade600,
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _answerController.dispose();
    _focusNode.dispose();
    _timer?.cancel();
    _resultAnimationController.dispose();
    _scoreAnimationController.dispose();
    _operationAnimationController.dispose();
    super.dispose();
  }
}