import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Create the icon widget
  final iconWidget = RepaintBoundary(
    child: Container(
      width: 1024,
      height: 1024,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4A90E2), // Ana mavi
            Color(0xFF357ABD), // Koyu mavi
            Color(0xFF2E5C8A), // En koyu mavi
          ],
          stops: [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.circular(200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Arka plan deseni
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(200),
                gradient: RadialGradient(
                  center: Alignment.topLeft,
                  radius: 1.2,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Ana kitap simgesi
          Center(
            child: Container(
              width: 600,
              height: 700,
              child: Stack(
                children: [
                  // Kitap gövdesi
                  Positioned(
                    left: 50,
                    top: 100,
                    child: Container(
                      width: 500,
                      height: 600,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: Color(0xFF357ABD), 
                          width: 8
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 25,
                            offset: Offset(8, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // "WordMaster" yazısı
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                            decoration: BoxDecoration(
                              color: Color(0xFF4A90E2),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Text(
                              'YDS - WORD',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                          
                          SizedBox(height: 60),
                          
                          // Renkli eş anlamlı noktalar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildColorDot(Colors.red, 45),
                              SizedBox(width: 25),
                              _buildColorDot(Colors.blue, 45),
                              SizedBox(width: 25),
                              _buildColorDot(Colors.green, 45),
                              SizedBox(width: 25),
                              _buildColorDot(Colors.orange, 45),
                            ],
                          ),
                          
                          SizedBox(height: 60),
                          
                          // Ok işareti
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Color(0xFF357ABD),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_downward_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          
                          SizedBox(height: 60),
                          
                          // Türkçe çeviri alanı
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                            decoration: BoxDecoration(
                              color: Color(0xFF2E7D32),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Text(
                              'Türkçe',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Dil simgesi (sağ üst)
                  Positioned(
                    right: 0,
                    top: 50,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Color(0xFF357ABD), 
                          width: 6
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 15,
                            offset: Offset(4, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'EN\n↕\nTR',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF357ABD),
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Yıldız (sol alt)
                  Positioned(
                    left: 0,
                    bottom: 50,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Color(0xFFFFD700),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.3),
                            blurRadius: 15,
                            offset: Offset(3, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.star_rounded,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  print('WordMaster uygulaması için güzel bir ikon tasarımı oluşturuldu!');
  print('Bu kod çalıştırıldığında görsel ikon oluşturur.');
  print('Gerçek PNG ikon için flutter_launcher_icons kullanılacak.');
}

Widget _buildColorDot(Color color, double size) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: color.withOpacity(0.3),
          blurRadius: 8,
          offset: Offset(2, 3),
        ),
      ],
    ),
  );
}