import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:citta/l10n/app_localizations.dart';
import 'package:citta/l10n/fallback_localizations_delegate.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'theme/app_palette.dart';
import 'providers/app_state.dart';
import 'services/storage_service.dart';
import 'services/quote_service.dart';
import 'services/audio_service.dart';
import 'services/stats_service.dart';
import 'screens/app_root.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CittaApp());
}

class CittaApp extends StatelessWidget {
  const CittaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();
    final quoteService = QuoteService(storageService);
    final audioService = AudioService();
    const statsService = StatsService();

    return ChangeNotifierProvider(
      create: (_) => AppState(
        storageService: storageService,
        quoteService: quoteService,
        audioService: audioService,
        statsService: statsService,
      )..initialize(),
      child: const CittaMaterialApp(),
    );
  }
}

/// The [MaterialApp], themed and localized from the [AppState] above it.
class CittaMaterialApp extends StatelessWidget {
  const CittaMaterialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        // Until the saved config is loaded, appState.config holds the
        // defaults for new installs, whose palette may not be the user's.
        final palette = appState.isLoading
            ? AppPalette.sage
            : AppPaletteStorage.fromStorageString(
                appState.config.colorPalette);
        return MaterialApp(
          // A new app once loaded, so the first screen opens in the right
          // palette instead of fading in from the loading one.
          key: ValueKey(appState.isLoading),
          title: 'Citta',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(palette),
          darkTheme: AppTheme.darkTheme(palette),
          themeMode: AppTheme.themeMode(appState.config.themeMode),
          locale: appState.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            GlobalWidgetsLocalizations.delegate,
            FallbackCupertinoLocalizationsDelegate(),
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AppRoot(),
        );
      },
    );
  }
}
