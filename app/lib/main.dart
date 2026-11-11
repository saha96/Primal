import 'package:flutter/material.dart';
import 'src/theme/primal_theme.dart';
import 'src/ui/screens/primal_game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrimalApp());
}

/// Primal: Factor Chain Root Application
class PrimalApp extends StatelessWidget {
  const PrimalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Primal: Factor Chain',
      debugShowCheckedModeBanner: false,
      theme: PrimalTheme.darkTheme,
      home: const PrimalGameScreen(),
    );
  }
}
