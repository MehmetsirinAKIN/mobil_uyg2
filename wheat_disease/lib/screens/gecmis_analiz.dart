import 'package:flutter/material.dart';
import 'analiz_sonuc.dart'; // mevcut analiz ekranın varsa

class GecmisAnalizEkrani extends StatelessWidget {
  const GecmisAnalizEkrani({super.key});

  final List<Map<String, dynamic>> analizListesi = const [
    {
      "tarih": "1 Mayıs 2025",
      "konum": "İzmir / Menemen",
      "oran": "%23",
      "musteri": "Mehmet Şirin AKIN",
    },
    {
      "tarih": "25 Nisan 2025",
      "konum": "İzmir / Çiğli",
      "oran": "%15",
      "musteri": "Bedirhan Selim YEŞİLYURT",
    },
    {
      "tarih": "14 Mart 2025",
      "konum": "İstanbul / Merkez",
      "oran": "%8",
      "musteri": "Ayşe Durmaz",
    },
    {
      "tarih": "19 Mart 2025",
      "konum": "Ankara / Merkez",
      "oran": "%17",
      "musteri": "Ayşe Durmaz",
    },
    {
      "tarih": "2 Nisan 2025",
      "konum": "Diyarbakır / Merkez",
      "oran": "%35",
      "musteri": "Ayşe Durmaz",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Geçmiş Analizler")),
      body: ListView.builder(
        itemCount: analizListesi.length,
        itemBuilder: (context, index) {
          final analiz = analizListesi[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(analiz['konum'], style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("📅 ${analiz['tarih']}\n💡 Hastalık Oranı: ${analiz['oran']}\n Müşteri: ${analiz['musteri']} "),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AnalizSonucuEkrani(), // örnek sonuç ekranı
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
