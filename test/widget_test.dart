import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/main.dart';

void main() {
  testWidgets('Portal smoke test loads AppScaffold', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: BridgeClubApp(),
      ),
    );

    expect(find.byType(BridgeClubApp), findsOneWidget);
  });
}
