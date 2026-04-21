import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ikon widget'ını oluştur
  final iconWidget = Container(
    width: 1024,
    height: 1024,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF4A90E2),
          Color(0xFF357ABD),
        ],
      ),
      borderRadius: BorderRadius.circular(180),
    ),
    child: Stack(
      children: [
        // Kitap
        Positioned(
          left: 200,
          top: 250,
          child: Container(
            width: 400,
            height: 500,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Color(0xFF357ABD), width: 6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 20,
                  offset: Offset(10, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                SizedBox(height: 60),
                // İngilizce kelime
                Container(
                  width: 300,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color(0xFF4A90E2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                SizedBox(height: 20),
                // Eş anlamlılar
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                    SizedBox(width: 15),
                    Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle)),
                    SizedBox(width: 15),
                    Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                    SizedBox(width: 15),
                    Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle)),
                  ],
                ),
                SizedBox(height: 40),
                // Ok
                Icon(Icons.arrow_downward, size: 60, color: Color(0xFF357ABD)),
                SizedBox(height: 40),
                // Türkçe çeviri
                Container(
                  width: 250,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Dil simgesi
        Positioned(
          right: 100,
          top: 150,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Color(0xFF357ABD), width: 4),
            ),
            child: Center(
              child: Text(
                'EN\nTR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF357ABD),
                ),
              ),
            ),
          ),
        ),
        // Yıldız
        Positioned(
          right: 80,
          bottom: 150,
          child: Icon(
            Icons.star,
            size: 80,
            color: Color(0xFFFFD700),
          ),
        ),
      ],
    ),
  );

  print('Ikon oluşturuldu! Manuel olarak PNG ikon ekleyin.');
}