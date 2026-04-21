import 'package:flutter/material.dart';
import 'screens/ana_ekran.dart'; // kendi dosya yoluna göre ayarla


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tarla Analiz Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),

      // Burayı değiştiriyoruz:
      home: AnaEkran(),

    );
  }
}
