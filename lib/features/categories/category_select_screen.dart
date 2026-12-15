import 'package:stickr/core/localization/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/core/widgets/loading_indicator.dart';
import 'package:stickr/data/models/album.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/features/auth/account_screen.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/features/stickers/sticker_page_screen.dart';
import 'package:stickr/features/stickers/widgets/collection_stats.dart';
import 'package:stickr/features/stickers/widgets/category_header.dart';
import 'package:stickr/features/stickers/widgets/figurine_grid.dart';
import 'package:stickr/features/stickers/widgets/sticker_tile.dart';

enum _FigurineFilter {
  all('All', Icons.grid_view_rounded),
  owned('Owned', Icons.check_circle_outline_rounded),
  notOwned('Not owned', Icons.radio_button_unchecked_rounded);

  const _FigurineFilter(this.label, this.icon);
  final String label;
  final IconData icon;

  _FigurineFilter get next => values[(index + 1) % values.length];
}

/// Category grid for albums, or a direct item grid for figurine collections.
class CategorySelectScreen extends StatefulWidget {
  final Album album;
  const CategorySelectScreen({super.key, required this.album});

  @override
  State<CategorySelectScreen> createState() => _CategorySelectScreenState();
}

class _CategorySelectScreenState extends State<CategorySelectScreen> {
  late final _sessionUid = context.read<AuthService>().uid;
  _FigurineFilter _figurineFilter = _FigurineFilter.all;
  bool _filterReady = false;
  Future<void> _filterWrites = Future.value();

  String get _filterKey => 'figurine_filter_${_sessionUid}_${widget.album.id}';

  @override
  void initState() {
    super.initState();
    if (widget.album.isFigurineCollection) _loadFigurineFilter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthService>();
      final collection = context.read<CollectionService>();
      if (auth.isLoggedIn && auth.uid == _sessionUid) {
        collection.startListening(
          auth.uid,
          widget.album.id,
          StickerRepository.totalStickers,
        );
      }
    });
  }

  Future<void> _loadFigurineFilter() async {
    var filter = _FigurineFilter.all;
    try {
      final prefs = await SharedPreferences.getInstance();
      filter = switch (prefs.getString(_filterKey)) {
        'owned' => _FigurineFilter.owned,
        'notOwned' => _FigurineFilter.notOwned,
        _ => _FigurineFilter.all,
      };
    } catch (error) {
      debugPrint('Figurine filter load failed: $error');
    }
    if (!mounted) return;
    setState(() {
      _figurineFilter = filter;
      _filterReady = true;
    });
  }

  void _selectFigurineFilter(_FigurineFilter filter) {
    if (_figurineFilter != filter) setState(() => _figurineFilter = filter);
    final key = _filterKey;
    // Keep rapid selections in order so the last choice survives a restart.
    _filterWrites = _filterWrites.then((_) async {
      SharedPreferences? prefs;
      try {
        prefs = await SharedPreferences.getInstance();
        if (!await prefs.setString(key, filter.name)) {
          throw StateError('Figurine filter was not saved.');
        }
      } catch (error) {
        debugPrint('Figurine filter save failed: $error');
        try {
          await prefs?.reload();
        } catch (error) {
          debugPrint('Figurine filter cache reload failed: $error');
        }
        if (!mounted ||
            context.read<AuthService>().uid != _sessionUid ||
            _figurineFilter != filter) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Could not save your filter. Please try again.'),
            ),
          ),
        );
      }
    });
  }

  Widget _figurineFilters(BuildContext context) {
    return Semantics(
      hint: context.tr('Tap to show {filter}', {
        'filter': context.tr(_figurineFilter.next.label),
      }),
      child: Tooltip(
        message: context.tr('Filter figurines: {filter}', {
          'filter': context.tr(_figurineFilter.label),
        }),
        child: Row(
          children: [
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              child: Icon(
                _figurineFilter.icon,
                key: ValueKey(_figurineFilter),
                size: 16,
                color: AppColors.pitchGreenGlow,
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                context.tr(_figurineFilter.label).toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCategory(int categoryId) {
    final pageIndex = StickerRepository.firstPageIndexForCategory(categoryId);
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) =>
            StickerPageScreen(album: widget.album, initialPage: pageIndex),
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
  }

  bool _canCopyMissing(CollectionService collection) =>
      collection.canExportMissing &&
      collection.activeAlbumId == widget.album.id &&
      StickerRepository.activeAlbum?.id == widget.album.id;

  Future<void> _copyMissing(CollectionService collection) async {
    if (!_canCopyMissing(collection)) return;
    final figurines = widget.album.isFigurineCollection;
    final allStickers = StickerRepository.categories.expand(
      (cat) => StickerRepository.stickersForCategory(cat.id),
    );

    // Filter uncollected (isCollected returns false for uninitialized too)
    final snapshot = Map<String, bool>.of(collection.stickers);
    final missing = allStickers.where((s) => snapshot[s.id] != true).toList();

    if (missing.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              figurines
                  ? 'You have all figurines! 🎉'
                  : 'You have all stickers! 🎉',
            ),
            style: GoogleFonts.orbitron(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.pitchGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final text = figurines
        ? missing.map((s) => '${s.id} — ${s.name}').join('\n')
        : missing.map((s) => s.id).join(', ');
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              figurines
                  ? 'Could not copy the missing figurines. Please try again.'
                  : 'Could not copy the missing stickers. Please try again.',
            ),
          ),
        ),
      );
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            figurines
                ? 'Copied {count} missing figurines'
                : 'Copied {count} missing stickers',
            {'count': missing.length},
          ),
          style: GoogleFonts.orbitron(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (!auth.isLoggedIn || auth.uid != _sessionUid) {
      return const SizedBox.shrink();
    }
    final categories = StickerRepository.categories;
    final figurines = widget.album.isFigurineCollection;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: figurines
                ? const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.pitchDark, AppColors.pitchDarker],
                      ),
                    ),
                  )
                : const FootballBackground(),
          ),
          Column(
            children: [
              Consumer<CollectionService>(
                builder: (context, collection, _) {
                  return CollectionStats(
                    icon: figurines ? Icons.toys : Icons.sports_soccer,
                    collectedCount: collection.collectedCount,
                    totalStickers: collection.totalStickers,
                    username:
                        auth.username ??
                        context.tr(auth.isGuest ? 'Guest' : 'Collector'),
                    syncError: collection.syncError,
                    onProfile: auth.isLoading
                        ? null
                        : () => AccountScreen.open(context),
                    onLogout: null,
                    onBack: () => Navigator.of(context).pop(),
                    trailing: Tooltip(
                      message: _canCopyMissing(collection)
                          ? context.tr(
                              figurines
                                  ? 'Copy the missing figurines from this collection'
                                  : 'Copy the missing stickers from this collection',
                            )
                          : context.tr(
                              'Copy is available after the complete collection loads and sync errors are resolved.',
                            ),
                      child: TextButton(
                        onPressed: _canCopyMissing(collection)
                            ? () => _copyMissing(collection)
                            : null,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textMuted,
                          disabledForegroundColor: AppColors.textMuted
                              .withValues(alpha: 0.45),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                          alignment: Alignment.centerRight,
                          textStyle: GoogleFonts.orbitron(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final full = context.tr('COPY MISSING');
                            final text = TextPainter(
                              text: TextSpan(
                                text: full,
                                style: DefaultTextStyle.of(context).style,
                              ),
                              textDirection: Directionality.of(context),
                              textScaler: MediaQuery.textScalerOf(context),
                            )..layout();
                            final fits =
                                text.width <= constraints.maxWidth - 18;
                            final label = fits ? full : context.tr('COPY');
                            if (!fits) {
                              text.text = TextSpan(
                                text: label,
                                style: DefaultTextStyle.of(context).style,
                              );
                              text.layout();
                            }
                            final width = (text.width + 18).clamp(
                              0.0,
                              constraints.maxWidth,
                            );
                            text.dispose();
                            return SizedBox(
                              width: width,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  const Icon(Icons.copy_rounded, size: 13),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              Expanded(
                child: Consumer<CollectionService>(
                  builder: (context, collection, _) {
                    if (collection.isLoading || (figurines && !_filterReady)) {
                      return LoadingIndicator(
                        message: context.tr('Loading your collection...'),
                      );
                    }

                    if (figurines) {
                      final filter = _figurineFilter;
                      final items = categories
                          .expand(
                            (cat) =>
                                StickerRepository.stickersForCategory(cat.id),
                          )
                          .where(
                            (item) => switch (filter) {
                              _FigurineFilter.all => true,
                              _FigurineFilter.owned => collection.isCollected(
                                item.id,
                              ),
                              _FigurineFilter.notOwned =>
                                !collection.isCollected(item.id),
                            },
                          )
                          .toList();
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                            child: CategoryHeader(
                              key: const ValueKey('figurine-header'),
                              name: widget.album.name,
                              shortName: widget.album.shortName,
                              badgeAsset: widget.album.coverAsset,
                              collectedCount: collection.collectedCount,
                              totalCount: collection.totalStickers,
                              leading: ClipRRect(
                                key: const ValueKey('figurine-artwork'),
                                borderRadius: BorderRadius.circular(4),
                                child: Image.asset(
                                  widget.album.coverAsset,
                                  width: 36,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  semanticLabel: widget.album.name,
                                  errorBuilder: (_, _, _) => const SizedBox(
                                    width: 36,
                                    height: 44,
                                    child: Icon(
                                      Icons.toys,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                              subtitle: _figurineFilters(context),
                              onTap: () =>
                                  _selectFigurineFilter(_figurineFilter.next),
                            ),
                          ),
                          Expanded(
                            child: FigurineGrid(
                              key: ValueKey(widget.album.id),
                              items: items,
                              emptyState: Center(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        context.tr(
                                          filter == _FigurineFilter.owned
                                              ? 'No owned figurines yet'
                                              : 'You own every figurine',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.outfit(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () => _selectFigurineFilter(
                                          _FigurineFilter.all,
                                        ),
                                        child: Text(context.tr('Show all')),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              itemBuilder: (item) {
                                return StickerTile(
                                  key: ValueKey(item.id),
                                  sticker: item,
                                  isCollected: collection.isCollected(item.id),
                                  onToggle: () {
                                    if (collection.activeAlbumId ==
                                            widget.album.id &&
                                        StickerRepository.activeAlbum?.id ==
                                            widget.album.id) {
                                      collection.toggleSticker(item.id);
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.85,
                          ),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final catStickers =
                            StickerRepository.stickersForCategory(category.id);
                        final collected = catStickers
                            .where((s) => collection.isCollected(s.id))
                            .length;

                        return _CategoryCard(
                          name: category.name,
                          badgeAsset: category.badgeAsset,
                          collectedCount: collected,
                          totalCount: catStickers.length,
                          onTap: () => _navigateToCategory(category.id),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A single category card in the grid.
class _CategoryCard extends StatefulWidget {
  final String name;
  final String badgeAsset;
  final int collectedCount;
  final int totalCount;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.name,
    required this.badgeAsset,
    required this.collectedCount,
    required this.totalCount,
    required this.onTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.95), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.03), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 1.03, end: 1.0), weight: 25),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final isComplete =
        widget.collectedCount == widget.totalCount && widget.totalCount > 0;
    final progress = widget.totalCount > 0
        ? widget.collectedCount / widget.totalCount
        : 0.0;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(
              color: isComplete
                  ? AppColors.goalGold.withValues(alpha: 0.5)
                  : AppColors.cardBorderUncollected,
              width: isComplete ? 1.5 : 1,
            ),
            boxShadow: [
              if (isComplete)
                BoxShadow(
                  color: AppColors.goalGoldGlow.withValues(alpha: 0.25),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              if (isComplete)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.goalGold.withValues(alpha: 0.06),
                          Colors.transparent,
                          AppColors.goalGold.withValues(alpha: 0.08),
                        ],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Badge
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.pitchDark.withValues(alpha: 0.6),
                        border: Border.all(
                          color: isComplete
                              ? AppColors.goalGold.withValues(alpha: 0.4)
                              : AppColors.divider,
                          width: 1.5,
                        ),
                        boxShadow: [
                          if (isComplete)
                            BoxShadow(
                              color: AppColors.goalGoldGlow.withValues(
                                alpha: 0.3,
                              ),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                        ],
                      ),
                      child: ClipOval(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            widget.badgeAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.category,
                              color: AppColors.textMuted,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Name
                    Text(
                      context.tr(widget.name),
                      style: GoogleFonts.outfit(
                        color: isComplete
                            ? AppColors.goalGold
                            : AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.cardBorderUncollected,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isComplete
                              ? AppColors.goalGold
                              : AppColors.pitchGreenGlow,
                        ),
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Count
                    Text(
                      '${widget.collectedCount}/${widget.totalCount}',
                      style: GoogleFonts.orbitron(
                        color: isComplete
                            ? AppColors.goalGold
                            : AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
