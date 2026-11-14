import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primal_app/main.dart';
import 'package:primal_app/src/theme/primal_theme.dart';
import 'package:primal_app/src/ui/components/bottom_action_bar.dart';
import 'package:primal_app/src/ui/components/game_board_view.dart';
import 'package:primal_app/src/ui/components/next_shots_panel.dart';
import 'package:primal_app/src/ui/components/top_chrome_bar.dart';
import 'package:primal_app/src/ui/components/victory_dialog.dart';
import 'package:primal_app/src/ui/screens/home_screen.dart';
import 'package:primal_app/src/ui/screens/primal_game_screen.dart';

void main() {
  testWidgets('PrimalApp launches into HomeScreen with mode cards',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PrimalApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    // Verify key HomeScreen elements
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('PRIMAL'), findsOneWidget);
    expect(find.text('Journey to Infinite Primes'), findsOneWidget);
    expect(find.text('Endless Survival 2.0'), findsOneWidget);
    expect(find.text('Daily UTC'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
  });

  testWidgets('PrimalGameScreen renders complete sensory presentation UI',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: PrimalTheme.darkTheme,
        home: const PrimalGameScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // Verify key UI chrome elements
    expect(find.byType(TopChromeBar), findsOneWidget);
    expect(find.byType(GameBoardView), findsOneWidget);
    expect(find.byType(NextShotsPanel), findsOneWidget);
    expect(find.byType(BottomActionBar), findsOneWidget);

    // Verify stage text and score
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Your Score'), findsOneWidget);
  });

  testWidgets('Tapping Stage 1 target triggers domino reaction and victory',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: PrimalTheme.darkTheme,
        home: const PrimalGameScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // In Stage 1: Board has tiles at (2, 3) and (3, 3).
    // Armed prime is 3 (amber). Target (2, 3) has {2, 3}.
    // Find GestureDetector for cell (2, 3)
    final boardFinder = find.byType(GameBoardView);
    expect(boardFinder, findsOneWidget);

    // Find and tap tile in board
    final gestureDetectors = find.descendant(
      of: boardFinder,
      matching: find.byType(GestureDetector),
    );
    expect(gestureDetectors, findsWidgets);

    // Index of (2, 3) on a 6-wide board is 3 * 6 + 2 = 20
    final targetCellFinder = gestureDetectors.at(20);
    await tester.tap(targetCellFinder);

    // Advance frames through the animation queue
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Victory Dialog appears!
    expect(find.byType(VictoryDialog), findsOneWidget);
    expect(find.text('STAGE CLEARED'), findsOneWidget);
  });
}
