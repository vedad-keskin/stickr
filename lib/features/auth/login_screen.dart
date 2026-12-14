import 'package:stickr/core/localization/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/features/auth/profile_gate.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _navigateToAlbum(BuildContext context) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (_, a, b) => const ProfileGate(),
        transitionsBuilder: (_, animation, a2, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  Future<void> _enter(
    BuildContext context,
    Future<bool> Function() signIn,
  ) async {
    if (await signIn() && context.mounted) _navigateToAlbum(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Shared collection background
          const Positioned.fill(child: FootballBackground(showPitchLine: false)),

          // Vignette overlay
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brandGreen.withValues(alpha: 0.15),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                          BoxShadow(
                            color: AppColors.brandOrange.withValues(
                              alpha: 0.08,
                            ),
                            blurRadius: 50,
                            spreadRadius: 8,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/logo.png',
                          semanticLabel: context.tr('Stickr logo'),
                          width: 130,
                          height: 130,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Consumer<AuthService>(
                      builder: (context, auth, _) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  context.tr('YOUR COLLECTIONS'),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.orbitron(
                                    color: AppColors.textPrimary,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                FilledButton(
                                  onPressed: auth.isLoading
                                      ? null
                                      : () => _enter(
                                          context,
                                          auth.continueAsGuest,
                                        ),
                                  child: Text(context.tr('Continue as guest')),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: auth.isLoading
                                      ? null
                                      : () => _enter(
                                          context,
                                          auth.signInWithGoogle,
                                        ),
                                  child: Text(
                                    context.tr('Continue with Google'),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  context.tr(
                                    'Continue with Google to keep your collections and access them on another phone.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.orbitron(
                                    color: AppColors.brandCream.withValues(
                                      alpha: 0.75,
                                    ),
                                    fontSize: 12,
                                    height: 1.6,
                                  ),
                                ),
                                if (auth.isLoading)
                                  const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  ),
                                if (auth.error != null)
                                  Semantics(
                                    liveRegion: true,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: Text(
                                        context.tr(auth.error!),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.error,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
