import 'package:flutter/material.dart';

class GorselDetayEkrani extends StatelessWidget {
  final String imagePath;

  const GorselDetayEkrani({required this.imagePath, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Tam Ekran Görsel"),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.asset(imagePath),
        ),
      ),
    );
  }
}
Widget _buildGorsel(BuildContext context, String imagePath) {
  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GorselDetayEkrani(imagePath: imagePath),
        ),
      );
    },
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(imagePath, width: 250, fit: BoxFit.cover),
    ),
  );
}



class AnalizSonucuEkrani extends StatelessWidget {
  const AnalizSonucuEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    final TextStyle titleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    final TextStyle bodyStyle = TextStyle(fontSize: 16);

    return Scaffold(
      appBar: AppBar(title: const Text("Analiz Sonuçları")),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            // 1. Analiz Bilgisi Kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("🗓️ Analiz Bilgileri", style: titleStyle),
                    SizedBox(height: 8),
                    Text(" Müşteri Adı : Mehmet Şirin  ", style: bodyStyle),
                    Text(" Müşteri Soyadı: AKIN", style: bodyStyle),
                    Text("📍 Tarla: Muş / Merkez", style: bodyStyle),
                    Text("📐 Alan: 2.3 hektar", style: bodyStyle),
                    Text("🕒 Tarih: 1 Mayıs 2025", style: bodyStyle),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // 2. Görseller Kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("📸 Çekilen Görseller", style: titleStyle),
                    SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildGorsel(context, "assets/images/ornek1.jpg"),
                          SizedBox(width: 10),
                          _buildGorsel(context, "assets/images/ornek2.jpg"),
                          SizedBox(width: 10),
                          _buildGorsel(context, "assets/images/ornek1.jpg"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // 3. AI Segmentasyon Kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("🤖 Yapay Zeka Segmentasyonu", style: titleStyle),
                    SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Image.asset("assets/images/heatmap.jpg", width: 250),
                          SizedBox(width: 10),
                          Image.asset("assets/images/heatmap.jpg", width: 250), // tekrar
                          SizedBox(width: 10),
                          Image.asset("assets/images/ornek2.jpg", width: 250), // örnek
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Model, hastalıklı bölgeleri kırmızı olarak işaretledi. Bu alanlar fungal enfeksiyon şüphesi taşımaktadır.",
                      style: bodyStyle,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // 4. Öneriler Kartı
            Card(
              color: Colors.yellow.shade50,
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("💡 Öneriler", style: titleStyle),
                    SizedBox(height: 8),
                    Text("• Hastalık oranı: %23", style: bodyStyle),
                    Text("• İlaçlama önerilir.", style: bodyStyle),
                    Text("• 3 gün içinde kontrol yeniden yapılmalı.", style: bodyStyle),
                  ],
                ),
              ),
            ),

            SizedBox(height: 24),

            // 5. Paylaş Butonu (isteğe bağlı)
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  // paylaş / pdf / vs
                },
                icon: Icon(Icons.share),
                label: Text("Raporu Paylaş"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
