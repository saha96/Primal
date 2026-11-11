import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/main.dart';

void main() {
  testWidgets('PrimalApp prototype renders game UI smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PrimalApp());

    // Verify title and main UI components are present
    expect(find.text('PRIMAL · FACTOR CHAIN'), findsOneWidget);
    expect(find.text('Math Mode'), findsOneWidget);
    expect(find.text('ACTIVE SHOT:'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
  });
}
