import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/theme/app_theme.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/features/splash/stickr_splash.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/features/auth/profile_gate.dart';
import 'package:stickr/core/widgets/account_layout.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/services/language_service.dart';
import 'package:stickr/core/widgets/play_update_host.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final language = LanguageService();
  await language.load();
  runApp(StickrApp(language: language));
}

class StickrApp extends StatefulWidget {
  final Future<void> Function()? initialize;
  final LanguageService? language;
  const StickrApp({super.key, this.initialize, this.language});

  @override
  State<StickrApp> createState() => _StickrAppState();
}

class _StickrAppState extends State<StickrApp> {
  final _updateNavigation = PlayUpdateNavigation();

  Widget _splash() => StickrSplash(
    initialize: widget.initialize,
    nextBuilder: (ready) => _HomeRouter(firebaseReady: ready, onRetry: _splash),
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => widget.language ?? LanguageService(),
        ),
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
          navigatorObservers: [_updateNavigation],
          builder: (context, child) =>
              PlayUpdateHost(navigation: _updateNavigation, child: child!),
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
          return const ProfileGate();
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
    return AccountLayout(
      title: context.tr('Unable to start Stickr'),
      showBack: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.refresh, size: 48, color: AppColors.pitchGreenGlow),
          const SizedBox(height: 24),
          Text(
            context.tr(
              'Something went wrong while starting the app. Please try again.',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: onRetry, child: Text(context.tr('Retry'))),
        ],
      ),
    );
  }
}
