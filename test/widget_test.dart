import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apk_pemesanan_tiket/main.dart';

void main() {
  testWidgets('Aplikasi TravelHub bisa dijalankan', (WidgetTester tester) async {
    // Build aplikasi
    await tester.pumpWidget(const MyApp());

    // Cek apakah ada teks 'TravelHub' di splash screen
    expect(find.text('TravelHub'), findsOneWidget);
  });
}