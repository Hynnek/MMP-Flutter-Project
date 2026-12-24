import 'package:bungkus_lagi/main.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('BungkusLagi smoke test renders home screen', (tester) async {
    await tester.pumpWidget(
      MyApp(
        repository: FakeFoodRepository(),
        locationService: FakeLocationService(),
        geminiService: FakeGeminiService(),
        autoFetchLocation: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Dira!'), findsOneWidget);
    expect(find.text('Setiap bungkus berarti.'), findsOneWidget);
    expect(find.text('Bagikan'), findsOneWidget);
  });
}
