import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/account_layout.dart';
import 'package:stickr/features/albums/album_select_screen.dart';
import 'package:stickr/features/auth/username_screen.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/services/auth_service.dart';

/// All entry paths resolve the same profile before showing a collection.
class ProfileGate extends StatelessWidget {
  const ProfileGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (!auth.isLoggedIn) return const LoginScreen();
    if (auth.isGuest || auth.username != null) {
      return AlbumSelectScreen(key: ValueKey(auth.uid));
    }
    if (auth.needsUsername) {
      return UsernameScreen(key: ValueKey(auth.uid), requiredSetup: true);
    }
    return AccountLayout(
      title: context.tr('YOUR PROFILE'),
      showBack: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (auth.isProfileLoading) ...[
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 20),
            Text(
              context.tr('Loading your username...'),
              textAlign: TextAlign.center,
            ),
          ] else ...[
            Semantics(
              liveRegion: true,
              child: Text(
                context.tr(
                  auth.profileError ??
                      'Could not load your username. Check your connection and retry.',
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: auth.loadProfile,
              child: Text(context.tr('Retry')),
            ),
          ],
        ],
      ),
    );
  }
}
