import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/theme/app_theme.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/features/splash/stickr_splash.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/features/albums/album_select_screen.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/services/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final language = LanguageService();
  await language.load();
  runApp(StickrApp(language: language));
}

class StickrApp extends StatelessWidget {
  final Future<void> Function()? initialize;
  final LanguageService? language;
  const StickrApp({super.key, this.initialize, this.language});

  Widget _splash() => StickrSplash(
    initialize: initialize,
    nextBuilder: (ready) => _HomeRouter(firebaseReady: ready, onRetry: _splash),
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => language ?? LanguageService()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(
          create: (context) => CollectionService(
            strings: () => context.read<LanguageService>().strings,
          ),
        ),
      ],
      child: Consumer<LanguageService>(
        builder: (context, language, _) => MaterialApp(
          title: 'Stickr',
          locale: language.locale,
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.darkTheme,
          debugShowCheckedModeBanner: false,
          home: _splash(),
        ),
      ),
    );
  }
}

/// Routes to AlbumSelectScreen if logged in, LoginScreen if not.
class _HomeRouter extends StatelessWidget {
  final bool firebaseReady;
  final Widget Function() onRetry;
  const _HomeRouter({required this.firebaseReady, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Providers stay lazy: failed initialization must not access Firebase APIs.
    if (!firebaseReady) {
      return _StartupErrorScreen(
        onRetry: () {
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute(builder: (_) => onRetry()));
        },
      );
    }
    return Consumer<AuthService>(
      builder: (context, auth, _) {
        if (auth.isLoggedIn) {
          return const AlbumSelectScreen();
        }
        return const LoginScreen();
      },
    );
  }
}

/// Initialization failure is distinct from ordinary loss of connectivity.
class _StartupErrorScreen extends StatelessWidget {
  final VoidCallback onRetry;
  const _StartupErrorScreen({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.refresh, size: 64, color: Colors.white38),
              const SizedBox(height: 24),
              Text(
                context.tr('Unable to start Stickr'),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                context.tr(
                  'Something went wrong while starting the app. Please try again.',
                ),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onRetry,
                child: Text(context.tr('Retry')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
