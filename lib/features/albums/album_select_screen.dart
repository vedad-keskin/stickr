import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/core/widgets/studio_mark.dart';
import 'package:stickr/features/credits/credits_screen.dart';
import 'package:stickr/data/models/album.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/features/auth/account_screen.dart';
import 'package:stickr/features/categories/category_select_screen.dart';
import 'package:stickr/services/language_service.dart';
import 'package:stickr/core/localization/app_strings.dart';

/// Album selection screen — one album per row, horizontal card layout.
class AlbumSelectScreen extends StatefulWidget {
  const AlbumSelectScreen({super.key});

  @override
  State<AlbumSelectScreen> createState() => _AlbumSelectScreenState();
}

class _AlbumSelectScreenState extends State<AlbumSelectScreen>
    with WidgetsBindingObserver {
  /// Per-album progress: albumId → {collected, total}
  final Map<String, Map<String, int>> _albumProgress = {};
  bool _loadingProgress = true;
  bool _openingAlbum = false;
  bool _refreshingProgress = false;
  bool _changingLanguage = false;
  int _progressGeneration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadAllAlbumProgress(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_openingAlbum) {
      _loadAllAlbumProgress();
    }
  }

  @override
  void dispose() {
    _progressGeneration++;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Show saved counts, then refresh without changing the selected album.
  Future<void> _loadAllAlbumProgress() async {
    if (!mounted || _refreshingProgress) return;
    final auth = context.read<AuthService>();
    if (!auth.isLoggedIn) return;
    final uid = auth.uid;
    final generation = ++_progressGeneration;
    bool isCurrent() =>
        mounted &&
        generation == _progressGeneration &&
        auth.isLoggedIn &&
        auth.uid == uid;

    setState(() => _refreshingProgress = true);

    final collection = context.read<CollectionService>();
    try {
      // Read overview metadata without activating any album.
      await Future.wait(
        AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
      );

      if (!isCurrent()) return;

      final cached = await Future.wait(
        AlbumRepository.albums.map(
          (album) async => MapEntry(
            album.id,
            await CollectionService.getCachedAlbumProgress(
              uid,
              album.id,
              StickerRepository.totalStickersForAlbum(album.id) ?? 0,
            ),
          ),
        ),
      );
      if (!isCurrent()) return;
      setState(() {
        _albumProgress.addEntries(cached);
        _loadingProgress = false;
      });

      final results = await Future.wait(
        AlbumRepository.albums.map((album) async {
          final total = StickerRepository.totalStickersForAlbum(album.id) ?? 0;
          final progress = await collection.loadAlbumProgress(
            uid,
            album.id,
            total,
          );
          return MapEntry(album.id, progress);
        }),
      );

      if (!isCurrent()) return;
      setState(() {
        for (final entry in results) {
          _albumProgress[entry.key] = entry.value;
        }
        if (collection.activeAlbumId != null && !collection.isLoading) {
          _albumProgress[collection.activeAlbumId!] = {
            'collected': collection.collectedCount,
            'total': collection.totalStickers,
          };
        }
        _loadingProgress = false;
      });
    } catch (e) {
      debugPrint('Album overview refresh failed: $e');
      if (mounted && isCurrent()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Could not refresh progress. Showing saved data.'),
            ),
          ),
        );
      }
    } finally {
      if (isCurrent()) setState(() => _refreshingProgress = false);
    }
  }

  Future<void> _changeLanguage(String code) async {
    if (_changingLanguage) return;
    setState(() => _changingLanguage = true);
    try {
      await context.read<LanguageService>().setLanguage(code);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Could not save language. Please try again.'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _changingLanguage = false);
    }
  }

  Future<void> _onLogout(BuildContext context) async {
    final auth = context.read<AuthService>();
    if (!auth.isLoggedIn) return;
    final uid = auth.uid;
    final collection = context.read<CollectionService>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          side: const BorderSide(color: AppColors.cardBorderUncollected),
        ),
        icon: const Icon(Icons.logout, color: AppColors.pitchGreenGlow),
        title: Text(
          context.tr('LOG OUT?'),
          style: GoogleFonts.orbitron(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        content: Text(
          context.tr('YOU’LL NEED TO SIGN IN AGAIN TO ACCESS YOUR COLLECTION.'),
          style: GoogleFonts.orbitron(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              textStyle: GoogleFonts.orbitron(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            child: Text(context.tr('CANCEL')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.pitchGreenLight,
              foregroundColor: AppColors.textPrimary,
              textStyle: GoogleFonts.orbitron(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
            ),
            child: Text(context.tr('LOG OUT')),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !context.mounted ||
        !auth.isLoggedIn ||
        auth.uid != uid)
      return;
    try {
      await auth.logout();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Could not log out. Please try again.')),
        ),
      );
      return;
    }
    _progressGeneration++;
    collection.stopListening();
    StickerRepository.clear();
    if (!context.mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, a, b) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _openAccount() async {
    final auth = context.read<AuthService>();
    final previousUid = auth.uid;
    auth.clearError();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AccountScreen()));
    if (!mounted || !auth.isLoggedIn || auth.uid == previousUid) return;
    _progressGeneration++;
    context.read<CollectionService>().stopListening();
    StickerRepository.clear();
    setState(() {
      _albumProgress.clear();
      _loadingProgress = true;
      _refreshingProgress = false;
    });
    await _loadAllAlbumProgress();
  }

  Future<void> _openAlbum(BuildContext context, Album album) async {
    if (_openingAlbum) return;
    final auth = context.read<AuthService>();
    if (!auth.isLoggedIn) return;
    final uid = auth.uid;
    _openingAlbum = true;
    try {
      // Load album data (no-op if already loaded)
      final loaded = await StickerRepository.loadAlbum(album);
      if (!loaded || !context.mounted || !auth.isLoggedIn || auth.uid != uid) {
        return;
      }

      // Switch collection service to this album
      final collection = context.read<CollectionService>();
      collection.startListening(uid, album.id, StickerRepository.totalStickers);

      await Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          reverseTransitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, __, ___) => CategorySelectScreen(album: album),
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );

      // Refresh all album progress when returning
      if (mounted && auth.isLoggedIn && auth.uid == uid) {
        _loadAllAlbumProgress();
      }
    } finally {
      _openingAlbum = false;
    }
  }

  void _showCredits() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        reverseTransitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => const CreditsScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final albums = AlbumRepository.albums;
    final safePadding = MediaQuery.paddingOf(context);
    const footerPadding = 12.0;
    const wordmarkHeight = 20.0;
    const footerLineHeight = 1.0;
    const footerHeight = wordmarkHeight + 2 * footerPadding + footerLineHeight;
    const creditsTargetHeight = 48.0;

    // Keep live progress in sync for the active album
    final collection = context.watch<CollectionService>();
    final activeAlbumId = collection.activeAlbumId;
    final progressGeneration = _progressGeneration;
    if (activeAlbumId != null && !collection.isLoading) {
      // Update cached progress for the active album with live data
      final liveProgress = {
        'collected': collection.collectedCount,
        'total': collection.totalStickers,
      };
      // Only update if different to avoid infinite rebuilds
      final current = _albumProgress[activeAlbumId];
      if (current == null ||
          current['collected'] != liveProgress['collected'] ||
          current['total'] != liveProgress['total']) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              progressGeneration == _progressGeneration &&
              collection.activeAlbumId == activeAlbumId &&
              !collection.isLoading) {
            setState(() {
              _albumProgress[activeAlbumId] = liveProgress;
            });
          }
        });
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: FootballBackground(showPitchLine: false),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sports_soccer,
                        color: AppColors.pitchGreenGlow,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          auth.username ??
                              context.tr(auth.isGuest ? 'Guest' : 'Player'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.orbitron(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      Consumer<LanguageService>(
                        builder: (context, language, _) {
                          final code = language.locale.languageCode;
                          return PopupMenuButton<String>(
                            key: const ValueKey('language-selector'),
                            tooltip: context.tr('Language'),
                            enabled: !_changingLanguage,
                            initialValue: code,
                            onSelected: _changeLanguage,
                            icon: Text(
                              code.toUpperCase(),
                              style: GoogleFonts.orbitron(
                                color: AppColors.pitchGreenGlow,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            itemBuilder: (_) => [
                              CheckedPopupMenuItem(
                                value: 'en',
                                checked: code == 'en',
                                child: const Text('English'),
                              ),
                              CheckedPopupMenuItem(
                                value: 'bs',
                                checked: code == 'bs',
                                child: const Text('Bosanski'),
                              ),
                            ],
                          );
                        },
                      ),
                      IconButton(
                        onPressed: auth.isLoading ? null : _openAccount,
                        icon: Icon(
                          auth.isGuest
                              ? Icons.cloud_outlined
                              : Icons.cloud_done,
                          color: AppColors.pitchGreenGlow,
                          size: 20,
                        ),
                        tooltip: context.tr('Account'),
                      ),
                      if (!auth.isGuest)
                        IconButton(
                          onPressed: auth.isLoading
                              ? null
                              : () => _onLogout(context),
                          icon: const Icon(
                            Icons.logout,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          tooltip: context.tr('Logout'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                if (auth.isGuest)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: TextButton.icon(
                      onPressed: auth.isLoading ? null : _openAccount,
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: Text(
                        context.tr('Connect Google to protect your collection'),
                      ),
                    ),
                  ),

                // Title
                Text(
                  context.tr('MY ALBUMS'),
                  style: GoogleFonts.orbitron(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 60,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.firePrimary, AppColors.goalGold],
                    ),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  height: 4,
                  child: _refreshingProgress
                      ? const LinearProgressIndicator(minHeight: 4)
                      : null,
                ),
                const SizedBox(height: 12),

                // Album list
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadAllAlbumProgress,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      children: [
                        for (final album in albums)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _AlbumRow(
                              album: album,
                              collected:
                                  _albumProgress[album.id]?['collected'] ?? 0,
                              total:
                                  _albumProgress[album.id]?['total'] ??
                                  StickerRepository.totalStickersForAlbum(
                                    album.id,
                                  ) ??
                                  0,
                              totalCategories:
                                  StickerRepository.totalCategoriesForAlbum(
                                    album.id,
                                  ) ??
                                  0,
                              totalPages:
                                  StickerRepository.totalPagesForAlbum(
                                    album.id,
                                  ) ??
                                  0,
                              isLoadingProgress: _loadingProgress,
                              onTap: () => _openAlbum(context, album),
                            ),
                          ),
                        const SizedBox(height: 12),
                        const _ComingSoonSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: safePadding.bottom + footerHeight - footerLineHeight,
            child: IgnorePointer(
              child: Divider(
                key: const ValueKey('home-footer-line'),
                height: footerLineHeight,
                thickness: footerLineHeight,
                color: AppColors.pitchGreen.withValues(alpha: .08),
              ),
            ),
          ),
          Positioned(
            right: safePadding.right + 16,
            bottom: safePadding.bottom,
            child: Semantics(
              button: true,
              label: context.tr('Credits'),
              hint: context.tr('Hold for 5 seconds to view credits'),
              child: RawGestureDetector(
                key: const ValueKey('home-credits'),
                behavior: HitTestBehavior.opaque,
                gestures: {
                  LongPressGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        LongPressGestureRecognizer
                      >(
                        () => LongPressGestureRecognizer(
                          duration: const Duration(seconds: 5),
                        ),
                        (recognizer) => recognizer.onLongPress = _showCredits,
                      ),
                },
                child: SizedBox(
                  width: 96,
                  height: creditsTargetHeight,
                  child: IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top:
                            creditsTargetHeight -
                            footerHeight +
                            footerLineHeight +
                            footerPadding,
                        bottom: footerPadding,
                      ),
                      child: const Align(
                        alignment: Alignment.centerRight,
                        child: StudioMark(height: wordmarkHeight),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Horizontal album card: cover left | info right
// ═══════════════════════════════════════════════════════════════

class _AlbumRow extends StatefulWidget {
  final Album album;
  final int collected;
  final int total;
  final int totalCategories;
  final int totalPages;
  final bool isLoadingProgress;
  final VoidCallback onTap;

  const _AlbumRow({
    required this.album,
    required this.collected,
    required this.total,
    required this.totalCategories,
    required this.totalPages,
    this.isLoadingProgress = false,
    required this.onTap,
  });

  @override
  State<_AlbumRow> createState() => _AlbumRowState();
}

class _AlbumRowState extends State<_AlbumRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.97), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 0.97, end: 1.01), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.01, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.isLoadingProgress;
    final progress = !loading && widget.total > 0
        ? widget.collected / widget.total
        : 0.0;
    final pct = (progress * 100).toStringAsFixed(1);
    final isComplete = !loading && progress >= 1.0;

    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (_, child) =>
          Transform.scale(scale: _scaleAnim.value, child: child),
      child: GestureDetector(
        onTap: () {
          _controller.forward(from: 0);
          widget.onTap();
        },
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(
              color: isComplete
                  ? AppColors.goalGold.withValues(alpha: 0.4)
                  : AppColors.cardBorderUncollected,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              if (isComplete)
                BoxShadow(
                  color: AppColors.goalGoldGlow.withValues(alpha: 0.2),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: Row(
            children: [
              // ── Left: cover image ──
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppSizes.radiusLg),
                ),
                child: SizedBox(
                  width: 110,
                  height: 130,
                  child: Image.asset(
                    widget.album.coverAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.pitchDark,
                      child: const Icon(
                        Icons.collections_bookmark,
                        color: AppColors.textMuted,
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Right: info ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Album name
                      Text(
                        widget.album.name.toUpperCase(),
                        style: GoogleFonts.orbitron(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Stats row
                      Row(
                        children: [
                          _StatLabel(
                            icon: Icons.style,
                            text: '${widget.total}',
                            color: AppColors.pitchGreenGlow,
                          ),
                          const SizedBox(width: 14),
                          _StatLabel(
                            icon: Icons.flag,
                            text: '${widget.totalCategories}',
                            color: AppColors.goalGold,
                          ),
                          const SizedBox(width: 14),
                          _StatLabel(
                            icon: Icons.auto_stories,
                            text: '${widget.totalPages}',
                            color: AppColors.fireSecondary,
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: loading ? null : progress,
                          backgroundColor: AppColors.cardBorderUncollected,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isComplete
                                ? AppColors.goalGold
                                : AppColors.pitchGreenGlow,
                          ),
                          minHeight: 5,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Progress text
                      Row(
                        children: [
                          Text(
                            loading
                                ? '--/${widget.total}'
                                : '${widget.collected}/${widget.total}',
                            style: GoogleFonts.orbitron(
                              color: isComplete
                                  ? AppColors.goalGold
                                  : AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            loading ? '--' : '$pct%',
                            style: GoogleFonts.orbitron(
                              color: isComplete
                                  ? AppColors.goalGold
                                  : AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Arrow
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted.withValues(alpha: 0.6),
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact stat label: icon + number.
class _StatLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _StatLabel({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.orbitron(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  "More Albums Coming Soon" footer
// ═══════════════════════════════════════════════════════════════

class _ComingSoonSection extends StatelessWidget {
  const _ComingSoonSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Container(
                  width: 48,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.pitchDark.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: AppColors.textMuted.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Icon(
                    i == 0
                        ? Icons.emoji_events
                        : i == 1
                        ? Icons.stadium
                        : Icons.sports_soccer,
                    color: AppColors.textMuted.withValues(alpha: 0.25),
                    size: 22,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Text(
            context.tr('MORE ALBUMS COMING SOON'),
            style: GoogleFonts.orbitron(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Champions League, Euro, and more'),
            style: GoogleFonts.inter(
              color: AppColors.textMuted.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
