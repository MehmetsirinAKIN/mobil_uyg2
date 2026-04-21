import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Türkiye Coğrafya Oyunu'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Logo ve başlık alanı
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.map,
                    size: 80,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Türkiye Coğrafyasını Keşfet!',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Şehirler, dağlar, akarsular ve daha fazlasını öğren',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Oyun modları
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildGameModeCard(
                    context,
                    'Şehirler',
                    Icons.location_city,
                    Colors.blue,
                    () => _navigateToGameMode(context, 'cities'),
                  ),
                  _buildGameModeCard(
                    context,
                    'Dağlar',
                    Icons.terrain,
                    Colors.brown,
                    () => _navigateToGameMode(context, 'mountains'),
                  ),
                  _buildGameModeCard(
                    context,
                    'Akarsular',
                    Icons.water,
                    Colors.cyan,
                    () => _navigateToGameMode(context, 'rivers'),
                  ),
                  _buildGameModeCard(
                    context,
                    'Göller',
                    Icons.water_drop,
                    Colors.indigo,
                    () => _navigateToGameMode(context, 'lakes'),
                  ),
                  _buildGameModeCard(
                    context,
                    'Platolar',
                    Icons.landscape,
                    Colors.orange,
                    () => _navigateToGameMode(context, 'plateaus'),
                  ),
                  _buildGameModeCard(
                    context,
                    'Ovalar',
                    Icons.grass,
                    Colors.green,
                    () => _navigateToGameMode(context, 'plains'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameModeCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToGameMode(BuildContext context, String mode) {
    String title = '';
    switch (mode) {
      case 'cities':
        title = 'Şehirler Oyunu';
        break;
      case 'mountains':
        title = 'Dağlar Oyunu';
        break;
      case 'rivers':
        title = 'Akarsular Oyunu';
        break;
      case 'lakes':
        title = 'Göller Oyunu';
        break;
      case 'plateaus':
        title = 'Platolar Oyunu';
        break;
      case 'plains':
        title = 'Ovalar Oyunu';
        break;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GameScreen(
          gameMode: mode,
          title: title,
        ),
      ),
    );
  }
}