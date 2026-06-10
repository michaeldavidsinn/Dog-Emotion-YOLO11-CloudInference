import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dog_app_ta/main.dart';

void main() {
  testWidgets('Dog App Smoke Test', (WidgetTester tester) async {
    // Ganti MyApp() menjadi DogApp()
    await tester.pumpWidget(const MaterialApp(home: DogApp()));

    // Karena aplikasi kamu butuh inisialisasi kamera yang kompleks, 
    // biasanya widget test akan butuh setup tambahan (mocking).
    // Untuk sekarang, pastikan saja judul aplikasinya muncul.
    expect(find.text('Dog Emotion Detector'), findsOneWidget);
  });
}