import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ParselEkrani extends StatefulWidget {
  const ParselEkrani({super.key});

  @override
  State<ParselEkrani> createState() => _ParselEkraniState();
}

class _ParselEkraniState extends State<ParselEkrani> {
  String? secilenIl;
  String? secilenIlce;
  String? secilenMahalle;
  LatLng? secilenKonum;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Parsel Sorgu (Demo)")),
      body: Row(
        children: [
          // Sol panel
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView(
                children: [
                  DropdownButton<String>(
                    hint: Text("İl Seçin"),
                    value: secilenIl,
                    isExpanded: true,
                    items: ['İzmir', 'Ankara', 'Bursa'].map((il) {
                      return DropdownMenuItem(value: il, child: Text(il));
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        secilenIl = val;
                        // demo: il seçilince harita konumu değişsin
                        if (val == 'İzmir') secilenKonum = LatLng(38.42, 27.14);
                        if (val == 'Ankara') secilenKonum = LatLng(39.93, 32.85);
                        if (val == 'Bursa') secilenKonum = LatLng(40.18, 29.06);
                      });
                    },
                  ),
                  SizedBox(height: 8),
                  DropdownButton<String>(
                    hint: Text("İlçe Seçin"),
                    value: secilenIlce,
                    isExpanded: true,
                    items: ['Merkez', 'Bornova', 'Çankaya'].map((ilce) {
                      return DropdownMenuItem(value: ilce, child: Text(ilce));
                    }).toList(),
                    onChanged: (val) => setState(() => secilenIlce = val),
                  ),
                  SizedBox(height: 8),
                  DropdownButton<String>(
                    hint: Text("Mahalle Seçin"),
                    value: secilenMahalle,
                    isExpanded: true,
                    items: ['Mahalle 1', 'Mahalle 2'].map((m) {
                      return DropdownMenuItem(value: m, child: Text(m));
                    }).toList(),
                    onChanged: (val) => setState(() => secilenMahalle = val),
                  ),
                  SizedBox(height: 8),
                  TextField(decoration: InputDecoration(labelText: "Ada")),
                  SizedBox(height: 8),
                  TextField(decoration: InputDecoration(labelText: "Parsel")),
                ],
              ),
            ),
          ),

          // Sağ harita paneli
          Expanded(
            flex: 2,
            child: FlutterMap(
              options: MapOptions(
                center: secilenKonum ?? LatLng(39.93, 32.85), // Ankara default
                zoom: 10,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: ['a', 'b', 'c'],
                ),
                if (secilenKonum != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        width: 80,
                        height: 80,
                        point: secilenKonum!,
                        child: Icon(Icons.location_pin, color: Colors.red, size: 40),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
