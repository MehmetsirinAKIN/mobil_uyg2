import 'dart:ui';
import 'package:flutter/material.dart';
import 'prayer_step_screen.dart';

class PrayerDetailScreen extends StatelessWidget {
  final String prayerName;

  const PrayerDetailScreen({super.key, required this.prayerName});

  List<Map<String, dynamic>> getPrayerUnits(String name) {
    switch (name) {
      case 'Sabah':
        return [
          {'unit': 'Sünnet', 'rekat': 2},
          {'unit': 'Farz', 'rekat': 2},
        ];
      case 'Öğle':
        return [
          {'unit': 'Sünnet', 'rekat': 4},
          {'unit': 'Farz', 'rekat': 4},
          {'unit': 'Son Sünnet', 'rekat': 2},
        ];
      case 'İkindi':
        return [
          {'unit': 'Sünnet', 'rekat': 4},
          {'unit': 'Farz', 'rekat': 4},
        ];
      case 'Akşam':
        return [
          {'unit': 'Farz', 'rekat': 3},
          {'unit': 'Son Sünnet', 'rekat': 2},
        ];
      case 'Yatsı':
        return [
          {'unit': 'Sünnet', 'rekat': 4},
          {'unit': 'Farz', 'rekat': 4},
          {'unit': 'Son Sünnet', 'rekat': 2},
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> units = getPrayerUnits(prayerName);

    return Scaffold(
      appBar: AppBar(
        title: Text("$prayerName Namazı"),
        backgroundColor: Colors.teal,
      ),
      body: Stack(
        children: [
          /// 🔻 Arka plan
          Positioned.fill(
            child: Image.asset(
              'assets/images/kabe.jpg',
              fit: BoxFit.cover,
            ),
          ),
          /// 🔹 Blur efekti
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
          /// 🔹 İçerik
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$prayerName Namazının Bölümleri",
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: units.length,
                    itemBuilder: (context, index) {
                      final unit = units[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PrayerStepScreen(
                                prayerName: prayerName,
                                unitName: unit['unit'],
                                rekatCount: unit['rekat'],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white30),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black45,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: Colors.yellowAccent),
                              const SizedBox(width: 16),
                              Text(
                                "${unit['unit']} - ${unit['rekat']} Rekat",
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_ios,
                                  color: Colors.white70, size: 16),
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
}
