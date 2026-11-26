import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trazo/main.dart';

void main() {
  testWidgets('TrazoApp starts on SplashScreen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TrazoApp(),
      ),
    );
    await tester.pump();

    expect(find.text('TRAZO'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
