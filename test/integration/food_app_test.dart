import 'package:bungkus_lagi/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('Navigates across 5+ screens and claims/shares food', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MyApp(
        repository: FakeFoodRepository(),
        locationService: FakeLocationService(),
        geminiService: FakeGeminiService(),
        autoFetchLocation: false,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Beranda -> Detail Makanan -> Klaim -> AI Assistant
    expect(find.text('Halo, Dira!'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Nasi Campur Rumahan'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Nasi Campur Rumahan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nasi Campur Rumahan'));
    await tester.pumpAndSettle();

    expect(find.text('Klaim Sekarang'), findsOneWidget);
    await tester.tap(find.text('Klaim Sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('3 porsi tersedia'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Tanya Tips Penyimpanan (Gemini AI)'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(
      find.text('Tanya Tips Penyimpanan (Gemini AI)'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tanya Tips Penyimpanan (Gemini AI)'));
    await tester.pumpAndSettle();
    expect(find.text('Asisten Gemini AI'), findsOneWidget);
    expect(
      find.textContaining('Simpan di wadah tertutup'),
      findsOneWidget,
    );

    // Kembali ke Beranda
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();

    // 2. Notifikasi (scroll kembali ke atas header Beranda)
    final berandaScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byIcon(Icons.notifications_none_rounded),
      -300,
      scrollable: berandaScrollable,
    );
    await tester.ensureVisible(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Makanan tersedia'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 3. Eksplorasi
    await tester.tap(find.text('Eksplorasi'));
    await tester.pumpAndSettle();
    expect(find.text('Hanya Gratis'), findsOneWidget);

    // 4. Bagikan
    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();
    expect(find.text('Bagikan Makanan'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contoh: Nasi Kotak Sisa Rapat'),
      'Ayam Bakar Sisa Acara',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contoh: Dapur Bu Rini'),
      'Dapur Bersama',
    );
    await tester.scrollUntilVisible(
      find.text('Bagikan Sekarang'),
      250,
      scrollable: find.descendant(
        of: find.byType(Form),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.ensureVisible(find.text('Bagikan Sekarang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagikan Sekarang'));
    await tester.pumpAndSettle();

    // 5. Profil -> lihat riwayat klaim
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Klaim Saya'), findsOneWidget);
    expect(find.text('Nasi Campur Rumahan'), findsOneWidget);
  });
}
