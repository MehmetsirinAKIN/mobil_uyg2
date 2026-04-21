import 'package:flutter/material.dart';

class PrayerInfoScreen extends StatelessWidget {
  final String prayerName;

  const PrayerInfoScreen({super.key, required this.prayerName});

  @override
  Widget build(BuildContext context) {
    final Map<String, String> infoMap = {
      'Sabah': 'Sabah namazı 2 sünnet ve 2 farzdan oluşur. Güne huzurla başlamak için önemlidir.',
      'Öğle': 'Öğle namazı gün ortasında nefes alma ve kulluk bilincini tazeleme fırsatıdır.',
      'İkindi': 'İkindi namazı, öğleden sonra kılınır ve gafletten korunmayı hatırlatır.',
      'Akşam': 'Akşam namazı güneş battıktan sonra kılınır. Günü ibadetle sonlandırmak için mühimdir.',
      'Yatsı': 'Yatsı namazı gecenin bereketine ulaşmak ve manevi huzur bulmak içindir.',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('$prayerName Namazı'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          infoMap[prayerName] ?? 'Bilgi bulunamadı.',
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
