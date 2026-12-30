import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/data/models/album.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/features/stickers/sticker_page_screen.dart';
import 'package:stickr/features/stickers/widgets/page_indicator.dart';
import 'package:stickr/features/stickers/widgets/sticker_tile.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'support/test_fonts.dart';

class _Auth extends ChangeNotifier implements AuthService {
  @override
  bool get isLoggedIn => true;
  @override
  bool get isLoading => false;
  @override
  bool get isGuest => false;
  @override
  String get uid => 'test';
  @override
  String get username => 'Vedo';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection extends ChangeNotifier implements CollectionService {
  _Collection(this.activeAlbumId);

  int toggleCalls = 0;
  @override
  final String activeAlbumId;
  @override
  bool get isLoading => false;
  @override
  int get totalStickers => StickerRepository.totalStickers;
  @override
  int get collectedCount => 0;
  @override
  String? get syncError => null;
  @override
  bool isCollected(String id) => false;
  @override
  Future<void> toggleSticker(String id) async => toggleCalls++;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _screen(_Collection collection, Album album, int page) => MultiProvider(
  providers: [
    ChangeNotifierProvider<AuthService>(create: (_) => _Auth()),
    ChangeNotifierProvider<CollectionService>.value(value: collection),
  ],
  child: MaterialApp(
    supportedLocales: AppStrings.supportedLocales,
    localizationsDelegates: const [
      AppStrings.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: StickerPageScreen(album: album, initialPage: page - 1),
  ),
);

/// Swipes [dx] sideways at an even speed, one move event per frame. The last
/// event then moves [liftOff] pixels, like a finger rolling as it lifts.
Future<void> _swipe(
  WidgetTester tester,
  double dx,
  int milliseconds, {
  double liftOff = 0,
}) async {
  final start =
      tester.getCenter(find.byType(PageView)) - Offset(dx.sign * 130, 0);
  final gesture = await tester.startGesture(start);
  final moves = milliseconds ~/ 16;
  var time = Duration.zero;
  for (var move = 1; move <= moves; move++) {
    time = Duration(milliseconds: move * 16);
    await tester.pump(const Duration(milliseconds: 16));
    await gesture.moveTo(start + Offset(dx * move / moves, 0), timeStamp: time);
  }
  if (liftOff != 0) {
    await gesture.moveBy(Offset(liftOff, 0), timeStamp: time);
  }
  await gesture.up(timeStamp: time);
  await tester.pump();
}

/// Plays every frame until the album is still. One long pump would stop at the
/// first landing and miss a page that then slides on by itself.
Future<void> _settle(WidgetTester tester) async {
  final position = tester.widget<PageView>(find.byType(PageView)).controller!.position;
  for (var frame = 0; position.isScrollingNotifier.value; frame++) {
    expect(frame, lessThan(120), reason: 'the album never settled');
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// The page number shown under the album, starting at 1.
int _shownPage(WidgetTester tester) =>
    tester.widget<PageIndicator>(find.byType(PageIndicator)).currentPage + 1;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    installTestFonts();
    // A weight first used on a later page would otherwise finish loading after
    // the test has ended.
    await GoogleFonts.pendingFonts([
      for (final weight in FontWeight.values) ...[
        GoogleFonts.inter(fontWeight: weight),
        GoogleFonts.orbitron(fontWeight: weight),
      ],
    ]);
  });

  Future<_Collection> openAlbum(
    WidgetTester tester, {
    required int page,
    (double, double) phone = const (1080.0, 2.625),
  }) async {
    tester.view.physicalSize = Size(phone.$1, 2400);
    tester.view.devicePixelRatio = phone.$2;
    addTearDown(tester.view.reset);
    final album = AlbumRepository.albums.singleWhere((a) => a.id == 'paniniwc2026');
    await tester.runAsync(() => StickerRepository.loadAlbum(album));
    final collection = _Collection(album.id);
    await tester.pumpWidget(_screen(collection, album, page));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(seconds: 1));
    expect(_shownPage(tester), page);
    return collection;
  }

  // Real phones rarely have round widths. At 411.43 (both test emulators) and
  // 392.73, page * width / width is not a whole number for every page. Tests
  // at a round width such as 360 cannot see the rounding errors that causes.
  for (final (phone, milliseconds, first, last) in const [
    ((1080.0, 2.625), 120, 1, 9),
    ((1080.0, 2.625), 250, 1, 9),
    ((1080.0, 2.625), 500, 1, 9),
    ((1080.0, 2.625), 900, 1, 9),
    ((1080.0, 2.625), 120, 30, 34),
    ((1080.0, 2.75), 120, 6, 9),
    ((1440.0, 3.75), 120, 1, 9),
  ]) {
    final width = (phone.$1 / phone.$2).toStringAsFixed(2);
    testWidgets('swipes turn one page each way from $first to $last at $milliseconds ms, $width wide', (tester) async {
      await openAlbum(tester, page: first, phone: phone);
      final shown = <int>[];
      for (var swipe = 0; swipe < (last - first) * 2; swipe++) {
        await _swipe(tester, swipe < last - first ? -267 : 267, milliseconds);
        await _settle(tester);
        shown.add(_shownPage(tester));
      }
      expect(shown, [
        for (var page = first + 1; page <= last; page++) page,
        for (var page = last - 1; page >= first; page--) page,
      ]);
    });
  }

  // A finger, and adb, can end a swipe with a tiny move the other way.
  for (final (milliseconds, distance, liftOff) in [
    (120, 267.0, 1.0),
    (120, 267.0, 25.0),
    (250, 267.0, 10.0),
    (500, 267.0, 5.0),
    (900, 267.0, 2.0),
    (800, 60.0, 4.0),
  ]) {
    testWidgets('swipes survive a $liftOff px roll back after $distance px in $milliseconds ms', (tester) async {
      await openAlbum(tester, page: 5);
      await _swipe(tester, -distance, milliseconds, liftOff: liftOff);
      await _settle(tester);
      expect(_shownPage(tester), 6);
      await _swipe(tester, distance, milliseconds, liftOff: -liftOff);
      await _settle(tester);
      expect(_shownPage(tester), 5);
    });
  }

  for (final gap in [0, 32, 80, 160]) {
    testWidgets('swipes count when the next one starts $gap ms after the last', (tester) async {
      await openAlbum(tester, page: 5);
      for (var swipe = 0; swipe < 3; swipe++) {
        await _swipe(tester, -100, 64);
        await tester.pump(Duration(milliseconds: gap));
      }
      await _settle(tester);
      expect(_shownPage(tester), 8);
      for (var swipe = 0; swipe < 3; swipe++) {
        await _swipe(tester, 100, 64);
        await tester.pump(Duration(milliseconds: gap));
      }
      await _settle(tester);
      expect(_shownPage(tester), 5);
      // Forward and straight back again ends where it started.
      await _swipe(tester, -100, 64);
      await tester.pump(Duration(milliseconds: gap));
      await _swipe(tester, 100, 64);
      await _settle(tester);
      expect(_shownPage(tester), 5);
    });
  }

  testWidgets('swipes still finish when the page is touched before it settles', (tester) async {
    await openAlbum(tester, page: 5);
    await _swipe(tester, -60, 200);
    await tester.pump(const Duration(milliseconds: 16));
    final touch = await tester.startGesture(tester.getCenter(find.byType(PageView)));
    await tester.pump(const Duration(milliseconds: 50));
    await touch.up();
    await tester.pump();
    await _settle(tester);
    expect(_shownPage(tester), 6);
  });

  testWidgets('a swipe can be cancelled by dragging the page back', (tester) async {
    await openAlbum(tester, page: 5);
    final gesture = await tester.startGesture(tester.getCenter(find.byType(PageView)));
    for (final dx in [-40.0, -60.0, -60.0, 50.0, 50.0]) {
      await gesture.moveBy(Offset(dx, 0));
      await tester.pump(const Duration(milliseconds: 200));
    }
    await gesture.up();
    await tester.pump();
    await _settle(tester);
    expect(_shownPage(tester), 5);
  });

  testWidgets('swipes stop at the first and last page', (tester) async {
    await openAlbum(tester, page: 1);
    final last = StickerRepository.totalPages;
    for (final milliseconds in [120, 900]) {
      await _swipe(tester, 267, milliseconds);
      await _settle(tester);
      expect(_shownPage(tester), 1);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await openAlbum(tester, page: last);
    for (final milliseconds in [120, 900]) {
      await _swipe(tester, -267, milliseconds);
      await _settle(tester);
      expect(_shownPage(tester), last);
    }
    await _swipe(tester, 267, 120);
    await _settle(tester);
    expect(_shownPage(tester), last - 1);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('swipes still finish when the screen changes size', (tester) async {
    await openAlbum(tester, page: 5);
    await _swipe(tester, 60, 200);
    await tester.pump(const Duration(milliseconds: 16));
    tester.view.physicalSize = const Size(2400, 1080);
    await tester.pump();
    await _settle(tester);
    expect(_shownPage(tester), 4);
  });

  testWidgets('swipes leave stickers tappable 350 ms later', (tester) async {
    final collection = await openAlbum(tester, page: 5);
    Future<void> tapSticker() async {
      final toggles = collection.toggleCalls;
      for (var frame = 0; frame < 22; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.tap(find.byType(StickerTile).hitTestable().first);
      await tester.pump();
      expect(collection.toggleCalls, toggles + 1);
    }

    // Back onto page 4, where the old rounding slid on to page 3.
    await _swipe(tester, 60, 800);
    await tapSticker();
    expect(_shownPage(tester), 4);
    await _swipe(tester, -267, 120);
    await tapSticker();
    expect(_shownPage(tester), 5);
    // Two quick swipes have further to settle.
    await _swipe(tester, -100, 64);
    await _swipe(tester, -100, 64);
    await tapSticker();
    expect(_shownPage(tester), 7);
  });
}
