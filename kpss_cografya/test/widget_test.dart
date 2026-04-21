// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kpss_cografya/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TurkiyeCografyaApp());

    // Verify that the app title is displayed
    expect(find.text('Türkiye Coğrafya Oyunu'), findsOneWidget);
    
    // Verify that game mode cards are displayed
    expect(find.text('Şehirler'), findsOneWidget);
    expect(find.text('Dağlar'), findsOneWidget);
    expect(find.text('Akarsular'), findsOneWidget);
  });
}
