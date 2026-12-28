import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pemantau_listrik_app/main.dart';

void main() {
  testWidgets('Menampilkan halaman utama dan menolak meteran mundur', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PemantauListrikApp());
    await tester.pumpAndSettle();

    expect(find.text('Pemantau Listrik Rumah'), findsOneWidget);
    expect(find.text('Aksi Cepat'), findsOneWidget);

    // Pindah ke tab Catat melalui bottom navigation bar.
    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();

    // Input angka lebih kecil dari stand awal (1000) harus ditolak.
    await tester.enterText(find.byKey(const Key('meteranIniField')), '900');
    await tester.ensureVisible(find.text('Catat & Hitung Tagihan'));
    await tester.tap(find.text('Catat & Hitung Tagihan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ditolak'), findsOneWidget);
  });
}
