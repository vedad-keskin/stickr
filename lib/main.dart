import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/theme/app_theme.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/features/splash/stickr_splash.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/features/albums/album_select_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StickrApp());
}

class StickrApp extends StatelessWidget {
  final Future<void> Function()? initialize;
  const StickrApp({super.key, this.initialize});

  Widget _splash() => StickrSplash(
    initialize: initialize,
    nextBuilder: (ready) => _HomeRouter(firebaseReady: ready, onRetry: _splash),
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => CollectionService()),
      ],
      child: MaterialApp(
        title: 'Stickr',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: _splash(),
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
                'Unable to start Stickr',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Something went wrong while starting the app. Please try again.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      ),
    );
  }
}
