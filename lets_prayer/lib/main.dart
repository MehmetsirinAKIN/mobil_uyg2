import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Bildirim servisini başlat
  await NotificationService.initialize();
  
  // İzinleri iste ve bildirimleri zamanla
  await NotificationService.requestPermissions();
  await NotificationService.schedulePrayerNotifications();
  
  runApp(const LetsPrayerApp());
}

class LetsPrayerApp extends StatelessWidget {
  const LetsPrayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lets Prayer',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system, // sistem teması ile uyumlu olur
      home: const SplashScreen(),
    );
  }
}
