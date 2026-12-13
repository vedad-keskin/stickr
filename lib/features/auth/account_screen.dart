import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/widgets/account_layout.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/features/auth/username_screen.dart';
import 'package:stickr/core/constants/public_pages.dart';
import 'package:stickr/services/language_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _openLink(BuildContext context, Uri? uri) async {
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        /* Show a usable fallback below. */
      }
    }
    if (opened || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Contact Nightfall Studio')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(
                uri == null
                    ? 'The public website is not configured yet.'
                    : 'Could not open the link. Copy the address below.',
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(uri?.toString() ?? PublicPages.supportEmail),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Close')),
          ),
        ],
      ),
    );
  }

  Future<void> _deletion(BuildContext context, AuthService auth) async {
    final uid = auth.uid;
    final language = context.read<LanguageService>().locale.languageCode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: AppColors.brandOrange),
        title: Text(context.tr('Account deletion')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(
                  'Deletion is handled manually by Nightfall Studio. Confirm to record your request, then send the email draft. No email is sent automatically.',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  'Your cloud profile and all collections will be deleted for every device using this account. Your Google account will not be deleted.',
                ),
              ),
              const SizedBox(height: 12),
              Text(context.tr('Account reference')),
              SelectableText(uid),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('CANCEL')),
          ),
          if (PublicPages.page('delete-account', language) != null)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
                _openLink(
                  context,
                  PublicPages.page('delete-account', language),
                );
              },
              child: Text(context.tr('View deletion instructions')),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('Request deletion')),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !context.mounted ||
        !auth.isLoggedIn ||
        auth.uid != uid) {
      return;
    }
    if (!await auth.requestAccountDeletion() || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Request recorded')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(
                'Your authenticated request is recorded. Email support so we can contact you and confirm completion. Recording a request does not delete the account immediately.',
              ),
            ),
            const SizedBox(height: 12),
            const SelectableText(PublicPages.supportEmail),
            SelectableText(uid),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('Close')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _openLink(context, PublicPages.deletionEmail(uid));
            },
            child: Text(context.tr('Open email draft')),
          ),
        ],
      ),
    );
  }

  static Future<void> open(BuildContext context) async {
    final auth = context.read<AuthService>();
    if (!auth.isLoggedIn || auth.isLoading) return;
    final uid = auth.uid;
    final wasGuest = auth.isGuest;
    final navigator = Navigator.of(context);
    auth.clearError();
    auth.loadProfile();
    await navigator.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/account'),
        builder: (_) => const AccountScreen(),
      ),
    );
    if (navigator.mounted &&
        auth.isLoggedIn &&
        (auth.uid != uid || (wasGuest && !auth.isGuest))) {
      // Resolve the new profile at home before reopening a collection.
      navigator.popUntil((route) => route.isFirst);
    }
  }

  Future<void> _connect(BuildContext context, AuthService auth) async {
    if (await auth.signInWithGoogle() && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openExisting(BuildContext context, AuthService auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.cloud_outlined, color: AppColors.pitchGreenGlow),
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
        context.read<CollectionService>().stopListening();
        StickerRepository.clear();
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    return AccountLayout(
      title: context.tr('Account').toUpperCase(),
      busy: auth.isLoading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            auth.isGuest ? Icons.cloud_outlined : Icons.cloud_done,
            color: AppColors.pitchGreenGlow,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            auth.username ??
                context.tr(
                  auth.isGuest ? 'Guest collection' : 'Connected to Google',
                ),
            style: GoogleFonts.orbitron(
              color: AppColors.brandCream,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!auth.isGuest && auth.username != null) ...[
            TextButton.icon(
              onPressed: auth.isLoading
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        settings: const RouteSettings(name: '/username'),
                        builder: (_) => const UsernameScreen(),
                      ),
                    ),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(context.tr('Edit username')),
            ),
            const SizedBox(height: 12),
            Text(context.tr('Connected to Google')),
          ],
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
              onPressed: auth.isLoading ? null : () => _connect(context, auth),
              child: Text(context.tr('Connect Google')),
            ),
          ] else if (auth.user?.email != null) ...[
            const SizedBox(height: 16),
            Text(
              auth.user!.email!,
              style: GoogleFonts.orbitron(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
          if (!auth.isGuest && auth.profileError != null) ...[
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                context.tr(auth.profileError!),
                style: GoogleFonts.orbitron(
                  color: AppColors.error,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            ),
            TextButton(
              onPressed: auth.isProfileLoading ? null : auth.loadProfile,
              child: Text(context.tr('Retry')),
            ),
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
                  style: GoogleFonts.orbitron(
                    color: AppColors.error,
                    fontSize: 12,
                    height: 1.6,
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
          const SizedBox(height: 24),
          const Divider(color: AppColors.cardBorderUncollected),
          TextButton.icon(
            key: const ValueKey('privacy-policy'),
            onPressed: auth.isLoading
                ? null
                : () => _openLink(
                    context,
                    PublicPages.page(
                      'privacy',
                      context.read<LanguageService>().locale.languageCode,
                    ),
                  ),
            icon: const Icon(Icons.privacy_tip_outlined, size: 20),
            label: Text(context.tr('Privacy policy')),
          ),
          TextButton.icon(
            key: const ValueKey('account-deletion'),
            onPressed: auth.isLoading ? null : () => _deletion(context, auth),
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.brandOrange,
              size: 20,
            ),
            label: Text(
              context.tr('Account deletion'),
              style: const TextStyle(color: AppColors.brandOrange),
            ),
          ),
        ],
      ),
    );
  }
}
