import 'package:bungkus_lagi/ai/ai_bloc.dart';
import 'package:bungkus_lagi/screens/beranda_screen.dart';
import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/location/location_bloc.dart';
import 'package:bungkus_lagi/screens/bagikan_screen.dart';
import 'package:bungkus_lagi/screens/eksplorasi_screen.dart';
import 'package:bungkus_lagi/screens/food_detail_screen.dart';
import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

Widget _wrapWithBlocs(Widget child, {FakeFoodRepository? repo}) {
  final foodRepo = repo ?? FakeFoodRepository();
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => FoodBloc(repository: foodRepo)..add(const LoadFoods()),
      ),
      BlocProvider(
        create: (_) => LocationBloc(locationService: FakeLocationService()),
      ),
      BlocProvider(
        create: (_) => AiBloc(geminiService: FakeGeminiService()),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('BerandaScreen displays Gambar 2 mockup content', (tester) async {
    await tester.pumpWidget(_wrapWithBlocs(const BerandaScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Selamat pagi,'), findsOneWidget);
    expect(find.text('Halo, Dira!'), findsOneWidget);
    expect(find.text('Surabaya, Jawa Timur'), findsOneWidget);
    expect(find.text('Setiap bungkus berarti.'), findsOneWidget);
    expect(find.text('1.284'), findsOneWidget);
    expect(find.text('642 kg'), findsOneWidget);
    expect(find.text('Makanan tersedia'), findsOneWidget);
    expect(find.text('Lihat semua'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Nasi Campur Rumahan'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nasi Campur Rumahan'), findsOneWidget);
    expect(find.text('Dapur Bu Rini'), findsOneWidget);
    expect(find.text('GRATIS'), findsWidgets);
    expect(find.text('4 porsi tersedia'), findsOneWidget);
    expect(find.text('Ambil sebelum 20.00'), findsOneWidget);
  });

  testWidgets('Tapping category chip filters displayed food cards', (
    tester,
  ) async {
    await tester.pumpWidget(_wrapWithBlocs(const BerandaScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Roti & Kue'));
    await tester.pumpAndSettle();

    expect(find.text('Paket Roti Sourdough & Croissant'), findsOneWidget);
    expect(find.text('Nasi Campur Rumahan'), findsNothing);
  });

  testWidgets('No RenderFlex overflow on narrow 320x640 viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final screen in <Widget>[
      const BerandaScreen(),
      const EksplorasiScreen(),
      const BagikanScreen(),
      const FoodDetailScreen(foodId: 'seed-1'),
    ]) {
      await tester.pumpWidget(_wrapWithBlocs(screen));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
