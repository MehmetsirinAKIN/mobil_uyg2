import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import 'analiz_sonuc.dart';
import 'chat.dart';
import 'gecmis_analiz.dart';
import 'ana_ekran.dart';

class TarlaSecimiOsmEkrani extends StatefulWidget {
  const TarlaSecimiOsmEkrani({super.key});

  @override
  State<TarlaSecimiOsmEkrani> createState() => _TarlaSecimiOsmEkraniState();
}

class _TarlaSecimiOsmEkraniState extends State<TarlaSecimiOsmEkrani> {
  final MapController _mapController = MapController();
  LatLng? secilenKonum;

  final List<String> sehirListesi = ['İzmir', 'Ankara', 'Bursa', 'İstanbul'];
  final List<String> ilceListesi = ['Bornova', 'Çankaya', 'Merkez'];
  final List<String> mahalleListesi = ['Mahalle 1', 'Mahalle 2', 'Yeni Mahalle'];

  String? secilenIl;
  String? secilenIlce;
  String? secilenMahalle;
  bool analizGosterAktif = false;
  bool butonTitresin = false;

  Future<LatLng?> adresiKoordinataCevir(String adres) async {
    try {
      List<Location> locations = await locationFromAddress(adres);
      if (locations.isNotEmpty) {
        return LatLng(locations.first.latitude, locations.first.longitude);
      }
    } catch (e) {
      print("Geocoding hatası: $e");
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tarla Seçimi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: "Ana Sayfa",
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AnaEkran()),
                    (route) => false,
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Parsel Sorgu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            Autocomplete<String>(
              optionsBuilder: (text) => sehirListesi.where((il) => il.toLowerCase().contains(text.text.toLowerCase())),
              fieldViewBuilder: (context, controller, node, onEditingComplete) {
                controller.text = secilenIl ?? '';
                return TextFormField(
                  controller: controller,
                  focusNode: node,
                  onEditingComplete: onEditingComplete,
                  decoration: const InputDecoration(labelText: "İl Girin veya Seçin"),
                );
              },
              onSelected: (val) => setState(() => secilenIl = val),
            ),
            const SizedBox(height: 10),

            Autocomplete<String>(
              optionsBuilder: (text) => ilceListesi.where((ilce) => ilce.toLowerCase().contains(text.text.toLowerCase())),
              fieldViewBuilder: (context, controller, node, onEditingComplete) {
                controller.text = secilenIlce ?? '';
                return TextFormField(
                  controller: controller,
                  focusNode: node,
                  onEditingComplete: onEditingComplete,
                  decoration: const InputDecoration(labelText: "İlçe Girin veya Seçin"),
                );
              },
              onSelected: (val) => setState(() => secilenIlce = val),
            ),
            const SizedBox(height: 10),

            Autocomplete<String>(
              optionsBuilder: (text) => mahalleListesi.where((m) => m.toLowerCase().contains(text.text.toLowerCase())),
              fieldViewBuilder: (context, controller, node, onEditingComplete) {
                controller.text = secilenMahalle ?? '';
                return TextFormField(
                  controller: controller,
                  focusNode: node,
                  onEditingComplete: onEditingComplete,
                  decoration: const InputDecoration(labelText: "Mahalle Girin veya Seçin"),
                );
              },
              onSelected: (val) => setState(() => secilenMahalle = val),
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text("Ara"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: () async {
                final adres = '${secilenIlce ?? ''}, ${secilenIl ?? ''}';
                final yeniKonum = await adresiKoordinataCevir(adres);

                if (yeniKonum != null) {
                  setState(() => secilenKonum = yeniKonum);
                  _mapController.move(yeniKonum, 14);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Konum bulunamadı.")),
                  );
                }
              },
            ),

            ElevatedButton.icon(
              icon: const Icon(Icons.history),
              label: const Text("Geçmiş Analizler"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GecmisAnalizEkrani()),
                );
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: secilenKonum ?? LatLng(38.5799, 26.9663),
              zoom: 11.0,
              onTap: (tapPosition, point) => setState(() => secilenKonum = point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.wheat_disease',
              ),
              if (secilenKonum != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      width: 80,
                      height: 80,
                      point: secilenKonum!,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                  ],
                ),
            ],
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Card(
              color: Colors.white.withOpacity(0.95),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        final sabitKonum = LatLng(39.95, 32.85);
                        setState(() => secilenKonum = sabitKonum);
                        _mapController.move(sabitKonum, 14);
                      },
                      icon: const Icon(Icons.add_location),
                      label: const Text("Nokta Ekle (Sabit)"),
                    ),
                    const SizedBox(height: 10),
                    if (secilenKonum != null)
                      ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Analiz isteği gönderildi!")),
                          );
                          setState(() => analizGosterAktif = false);
                          Future.delayed(const Duration(seconds: 3), () {
                            setState(() {
                              analizGosterAktif = true;
                              butonTitresin = true;
                            });
                            Future.delayed(const Duration(seconds: 1), () {
                              setState(() => butonTitresin = false);
                            });
                          });
                        },
                        icon: const Icon(Icons.analytics),
                        label: const Text("Analiz İste"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: 80,
            right: 20,
            child: AnimatedScale(
              scale: butonTitresin ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 150),
              curve: Curves.elasticInOut,
              child: ElevatedButton.icon(
                onPressed: analizGosterAktif
                    ? () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GeneralChatBotScreen()),
                )
                    : null,
                icon: const Icon(Icons.image_search),
                label: const Text("AI"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.deepPurple.withOpacity(0.4),
                  disabledForegroundColor: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
          ),

          Positioned(
            top: 20,
            right: 20,
            child: AnimatedScale(
              scale: butonTitresin ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 150),
              curve: Curves.elasticInOut,
              child: ElevatedButton.icon(
                onPressed: analizGosterAktif
                    ? () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnalizSonucuEkrani()),
                )
                    : null,
                icon: const Icon(Icons.image_search),
                label: const Text("Analiz Sonuçlarını Gör"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.deepPurple.withOpacity(0.4),
                  disabledForegroundColor: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
