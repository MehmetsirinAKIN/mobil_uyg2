import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'map.dart';
import 'analiz_sonuc.dart';
import 'gecmis_analiz.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset("assets/videos/dron_tarla.mp4")
      ..initialize().then((_) {
        setState(() {});
        _controller.setLooping(true);
        _controller.setVolume(0);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_controller.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),

          // Üzerine gelen içerik
          Container(
            color: Colors.black.withOpacity(0.5), // karartma efekti
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.flight, size: 60, color: Colors.greenAccent),
                    SizedBox(height: 16),
                    Text(
                      "Drone ile Buğday Tespiti",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Drone görüntüleri ile tarladaki hastalıkları tespit edin ve raporlayın. \n\n Mehmet Şirin AKIN && Bedirhan Selim YEŞİLYURT",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                    SizedBox(height: 40),

                    // Tarla seç
                    ElevatedButton.icon(
                      icon: Icon(Icons.map),
                      label: Text("Tarla Seç ve Analiz Et"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: Size.fromHeight(50),
                        shape: StadiumBorder(),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const TarlaSecimiOsmEkrani()),
                        );
                      },
                    ),
                    SizedBox(height: 16),

                    // Geçmiş analizler
                    ElevatedButton.icon(
                      icon: Icon(Icons.history),
                      label: Text("Geçmiş Analizler"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.8),
                        foregroundColor: Colors.deepPurple,
                        minimumSize: Size.fromHeight(50),
                        shape: StadiumBorder(),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GecmisAnalizEkrani()),
                        );
                      },
                    ),
                    SizedBox(height: 12),

                    // Demo
                    ElevatedButton.icon(
                      icon: Icon(Icons.bar_chart),
                      label: Text("Analiz Sonuçlarını Gör (Demo)"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.8),
                        foregroundColor: Colors.deepPurple,
                        minimumSize: Size.fromHeight(50),
                        shape: StadiumBorder(),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AnalizSonucuEkrani()),
                        );
                      },
                    ),
                    SizedBox(height: 182),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
