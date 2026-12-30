import 'dart:math' as math;

import 'package:stickr/core/localization/app_strings.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/core/widgets/loading_indicator.dart';
import 'package:stickr/data/models/album.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/features/auth/account_screen.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/features/stickers/sticker_page_transition.dart';
import 'package:stickr/features/stickers/widgets/sticker_page.dart';
import 'package:stickr/features/stickers/widgets/collection_stats.dart';
import 'package:stickr/features/stickers/widgets/page_indicator.dart';

/// Swipeable sticker pages for a selected album.
class StickerPageScreen extends StatefulWidget {
  final Album album;
  final int initialPage;

  const StickerPageScreen({
    super.key,
    required this.album,
    this.initialPage = 0,
  });

  @override
  State<StickerPageScreen> createState() => _StickerPageScreenState();
}

class _StickerPageScreenState extends State<StickerPageScreen> {
  late final _sessionUid = context.read<AuthService>().uid;
  final _pagePhysics = _StickerPagePhysics();
  late PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (!auth.isLoggedIn || auth.uid != _sessionUid) {
      return const SizedBox.shrink();
    }
    final totalPages = StickerRepository.totalPages;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: FootballBackground()),
          Column(
            children: [
              Consumer<CollectionService>(
                builder: (context, collection, _) {
                  final stickers = StickerRepository.stickersForPage(
                    _currentPage + 1,
                  );
                  final canCollectPage =
                      !collection.isLoading &&
                      collection.activeAlbumId == widget.album.id &&
                      StickerRepository.activeAlbum?.id == widget.album.id &&
                      stickers.any((s) => !collection.isCollected(s.id));
                  return CollectionStats(
                    icon: Icons.sports_soccer,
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
                      message: context.tr('Collect all stickers on this page'),
                      child: TextButton.icon(
                        onPressed: canCollectPage
                            ? () => collection.collectPage(
                                widget.album.id,
                                stickers.map((s) => s.id),
                              )
                            : null,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.pitchGreenGlow,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(48, 48),
                          textStyle: GoogleFonts.orbitron(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        icon: const Icon(Icons.done_all, size: 20),
                        label: Text(
                          context.tr('Check all').toUpperCase(),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Expanded(
                child: Consumer<CollectionService>(
                  builder: (context, collection, _) {
                    if (collection.isLoading) {
                      return LoadingIndicator(
                        message: context.tr('Loading your collection...'),
                      );
                    }

                    return PageView.builder(
                      controller: _pageController,
                      pageSnapping: false,
                      physics: _pagePhysics,
                      itemCount: totalPages,
                      onPageChanged: (page) {
                        setState(() => _currentPage = page);
                      },
                      itemBuilder: (context, index) {
                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            double position = 0;
                            if (_pageController.position.haveDimensions) {
                              position = _pageController.page! - index;
                            }
                            return StickerPageTransformer.transform(
                              child!,
                              position,
                            );
                          },
                          child: StickerPage(
                            album: widget.album,
                            pageNumber: index + 1,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: PageIndicator(
                  currentPage: _currentPage,
                  totalPages: totalPages,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Turns exactly one page per swipe, however short, slow or rushed it is.
///
/// Keep one instance per album: it remembers the swipe in progress.
class _StickerPagePhysics extends PageScrollPhysics {
  _StickerPagePhysics({super.parent, _Swipe? swipe})
    : _swipe = swipe ?? _Swipe();

  final _Swipe _swipe;

  // Finish promptly: Flutter suppresses sticker taps until the spring settles.
  @override
  SpringDescription get spring => SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 200),
  );

  @override
  _StickerPagePhysics applyTo(ScrollPhysics? ancestor) =>
      _StickerPagePhysics(parent: buildParent(ancestor), swipe: _swipe);

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    _swipe.dragTo(position.pixels);
    return super.applyPhysicsToUserOffset(position, offset);
  }

  // Runs when a swipe ends, but also when the page arrives, is touched while
  // settling, or changes size. Only the first may choose another page.
  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final width = position.viewportDimension;
    if (position is! ScrollPosition || position.outOfRange || width == 0) {
      _swipe
        ..start = null
        ..targetPage = null;
      return super.createBallisticSimulation(position, velocity);
    }
    final pixels = position.pixels;
    final nearestPage = (pixels / width).round();
    if (position.userScrollDirection == ScrollDirection.idle) {
      _swipe.start = null;
    }
    if (_swipe.start != null) {
      final lastPage = (position.maxScrollExtent / width).round();
      _swipe.release(pixels, velocity, width, lastPage);
    } else if (nearestPage * width == pixels) {
      _swipe.targetPage = null;
    }
    final targetPage = _swipe.targetPage;
    if (targetPage == null) {
      return super.createBallisticSimulation(position, velocity);
    }
    final target = math.min(targetPage * width, position.maxScrollExtent);
    if (target == pixels) {
      _swipe.targetPage = null;
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      pixels,
      target,
      velocity,
      tolerance: toleranceFor(position),
    );
  }
}

/// The swipe in progress, in scroll pixels.
class _Swipe {
  /// Where the drag began, or null when no finger is dragging.
  double? start;

  /// The furthest the drag has been from [start], on the side it is on now.
  double _furthest = 0;

  /// The page being settled on, or null once the album rests.
  int? targetPage;

  void dragTo(double pixels) {
    final from = start;
    if (from == null) {
      start = _furthest = pixels;
      return;
    }
    final moved = pixels - from;
    final most = _furthest - from;
    if (moved * most <= 0 || moved.abs() > most.abs()) _furthest = pixels;
  }

  /// Picks the page next to the one the swipe began on. If that one was still
  /// settling, it counts as reached, so quick swipes add up.
  void release(double pixels, double velocity, double width, int lastPage) {
    dragTo(pixels);
    final from = start!;
    final direction = (pixels - from).sign;
    // Fingers often roll back a little as they lift. Only a longer pull back
    // that isn't still moving forward means the page should stay.
    final pulledBack =
        (_furthest - pixels).abs() > kTouchSlop && velocity.sign != direction;
    final fromPage = targetPage ?? (from / width).round();
    targetPage = (fromPage + (pulledBack ? 0 : direction.toInt())).clamp(
      0,
      lastPage,
    );
    start = null;
  }
}
