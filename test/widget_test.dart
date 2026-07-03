// Smoke test dasar aplikasi absensi.
//
// Memverifikasi bahwa splash screen tampil saat aplikasi pertama dijalankan.

import 'package:attendio/absensi/features/auth/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen menampilkan judul Attendio',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen()),
    );

    // Frame pertama: judul & indikator loading tampil.
    expect(find.text('Attendio'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
