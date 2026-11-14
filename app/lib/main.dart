import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'src/state/settings_controller.dart';
import 'src/theme/primal_theme.dart';
import 'src/ui/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrimalApp());
}

/// Primal: Factor Chain Root Application
class PrimalApp extends StatefulWidget {
  const PrimalApp({super.key});

  @override
  State<PrimalApp> createState() => _PrimalAppState();
}

class _PrimalAppState extends State<PrimalApp> {
  final SettingsController _settings = SettingsController();

  @override
  void initState() {
    super.initState();
    _settings.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Primal: Factor Chain',
          debugShowCheckedModeBanner: false,
          theme: PrimalTheme.darkTheme,
          locale: _settings.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('fa'),
          ],
          home: HomeScreen(settings: _settings),
        );
      },
    );
  }
}
