import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/services/auth_service.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _connect(BuildContext context, AuthService auth) async {
    if (await auth.signInWithGoogle() && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openExisting(BuildContext context, AuthService auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Open Google collection?')),
        content: Text(
          context.tr(
            'Your guest progress will not be copied. You will leave this guest collection and open the collection already connected to Google.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('CANCEL')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Open collection')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      if (await auth.openGoogleCollection() && context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    return PopScope(
      canPop: !auth.isLoading,
      child: Scaffold(
        appBar: AppBar(title: Text(context.tr('Account'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                auth.isGuest ? Icons.cloud_outlined : Icons.cloud_done,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                context.tr(
                  auth.isGuest ? 'Guest collection' : 'Connected to Google',
                ),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  auth.isGuest
                      ? 'Guest progress belongs to this installation. Connect Google to restore it or use it on other devices.'
                      : 'Sign in with the same Google account on any device to use this collection.',
                ),
              ),
              if (auth.isGuest) ...[
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: auth.isLoading
                      ? null
                      : () => _connect(context, auth),
                  child: Text(context.tr('Connect Google')),
                ),
              ] else if (auth.user?.email != null) ...[
                const SizedBox(height: 16),
                Text(auth.user!.email!),
              ],
              if (auth.isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (auth.error != null)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      context.tr(auth.error!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              if (auth.hasGoogleConflict) ...[
                TextButton(
                  onPressed: auth.isLoading
                      ? null
                      : () => _openExisting(context, auth),
                  child: Text(context.tr('Open Google collection')),
                ),
                TextButton(
                  onPressed: auth.isLoading ? null : auth.clearError,
                  child: Text(context.tr('Keep guest collection')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
