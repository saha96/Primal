import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/src/theme/primal_theme.dart';
import 'package:primal_app/src/ui/components/share_dialog.dart';

void main() {
  testWidgets('ShareDialog renders skyline text and copy button',
      (WidgetTester tester) async {
    const shareText =
        'PRIMAL Daily #2026316 · 4/8 shots · peak ⛓️3\n ▂▃▄\nCleared ✅';
    const replayCode = 'PRIMAL-TEST-REPLAY-123';

    await tester.pumpWidget(
      MaterialApp(
        theme: PrimalTheme.darkTheme,
        home: const Scaffold(
          body: ShareDialog(
            shareText: shareText,
            replayCode: replayCode,
            maxChain: 3,
          ),
        ),
      ),
    );

    expect(find.text('OFFLINE SHARE'), findsOneWidget);
    expect(find.text(shareText), findsOneWidget);
    expect(find.text('COPY SHARE TEXT'), findsOneWidget);
    expect(find.text('CLOSE'), findsOneWidget);

    // Tap copy button
    await tester.tap(find.text('COPY SHARE TEXT'));
    await tester.pump();

    expect(find.text('COPIED TO CLIPBOARD!'), findsOneWidget);
  });
}
