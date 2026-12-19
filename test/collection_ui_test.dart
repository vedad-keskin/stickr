import 'dart:async';
import 'dart:ui' show SemanticsAction, SemanticsActionEvent;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/data/models/sticker.dart';
import 'package:stickr/features/albums/album_select_screen.dart';
import 'package:stickr/features/credits/credits_screen.dart';
import 'package:stickr/features/categories/category_select_screen.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/features/auth/account_screen.dart';
import 'package:stickr/features/auth/profile_gate.dart';
import 'package:stickr/features/stickers/widgets/collection_stats.dart';
import 'package:stickr/features/stickers/sticker_page_screen.dart';
import 'package:stickr/features/stickers/widgets/sticker_tile.dart';
import 'package:stickr/features/stickers/widgets/category_header.dart';
import 'package:stickr/features/stickers/widgets/figurine_grid.dart';
import 'package:stickr/features/stickers/widgets/page_indicator.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/services/language_service.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'support/test_fonts.dart';

class _Auth extends ChangeNotifier implements AuthService {
  String displayName = 'A long existing username that must remain supported';
  int logoutCalls = 0;
  bool loggedIn = true;
  bool guest = false;
  bool conflict = false;
  String currentUid = 'test';
  int googleCalls = 0;
  int switches = 0;
  Object? logoutFailure;
  @override
  bool get isLoggedIn => loggedIn;
  @override
  bool get isLoading => false;
  @override
  String? get error => null;
  @override
  String get uid => currentUid;
  @override
  String get username => displayName;
  @override
  bool get isGuest => guest;
  @override
  String? get profileError => null;
  @override
  bool get isProfileLoading => false;
  @override
  Future<void> loadProfile() async {}
  @override
  User? get user => null;
  @override
  bool get hasGoogleConflict => conflict;
  @override
  void clearError() { conflict = false; notifyListeners(); }
  @override
  Future<bool> signInWithGoogle() async {
    googleCalls++;
    conflict = true;
    notifyListeners();
    return false;
  }
  @override
  Future<bool> openGoogleCollection() async {
    switches++;
    currentUid = 'google';
    guest = false;
    conflict = false;
    notifyListeners();
    return true;
  }
  @override
  Future<void> logout() async {
    logoutCalls++;
    if (logoutFailure != null) throw logoutFailure!;
    loggedIn = false;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection extends ChangeNotifier implements CollectionService {
  int toggleCalls = 0;
  final collectedPages = <List<String>>[];
  int stops = 0;
  bool ready = false;
  String albumId = 'wc2026';
  int itemCount = 432;
  final values = <String, bool>{};
  Completer<Map<String, int>>? progressGate;
  @override
  String get activeAlbumId => albumId;
  @override
  bool get isLoading => false;
  @override
  bool get canExportMissing => ready;
  @override
  Map<String, bool> get stickers => values;
  @override
  int get totalStickers => itemCount;
  @override
  int get collectedCount => values.values.where((v) => v).length;
  @override
  String? get syncError => null;
  @override
  bool isCollected(String id) => values[id] ?? false;
  @override
  Future<void> toggleSticker(String id) async {
    toggleCalls++;
    values[id] = !isCollected(id);
    notifyListeners();
  }
  @override
  Future<void> collectPage(String albumId, Iterable<String> stickerIds) async {
    if (albumId != this.albumId) return;
    final ids = stickerIds.toList();
    collectedPages.add(ids);
    values.addAll({for (final id in ids) id: true});
    notifyListeners();
  }
  @override
  void startListening(String uid, String albumId, int totalStickers) {}
  @override
  void stopListening() {
    stops++;
  }

  @override
  Future<Map<String, int>> loadAlbumProgress(
    String uid,
    String albumId,
    int totalStickers,
  ) async => progressGate == null
      ? {'collected': 0, 'total': totalStickers}
      : await progressGate!.future;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _screen(
  _Collection collection,
  Widget child, {
  _Auth? auth,
  LanguageService? language,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) =>
          language ?? LanguageService(deviceLocale: const Locale('en')),
    ),
    ChangeNotifierProvider<AuthService>(create: (_) => auth ?? _Auth()),
    ChangeNotifierProvider<CollectionService>.value(value: collection),
  ],
  child: Consumer<LanguageService>(
    builder: (context, language, _) => MaterialApp(
      locale: language.locale,
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: const [
        AppStrings.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    CreditsScreen.deviceEffects = false;
    installTestFonts();
    PackageInfo.setMockInitialValues(
      appName: 'Stickr',
      packageName: 'test.stickr',
      version: '2.3.4',
      buildNumber: '12',
      buildSignature: '',
    );
  });

  testWidgets('a short username keeps its natural width beside a filling copy control', (tester) async {
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: Scaffold(body: SizedBox(width: 360, child: CollectionStats(
        username: 'nami', collectedCount: 432, totalStickers: 432,
        onProfile: () {},
        onBack: () {},
        trailing: LayoutBuilder(builder: (context, constraints) => SizedBox(
          width: constraints.maxWidth,
          child: const Text('COPY MISSING', textAlign: TextAlign.right),
        )),
      ))),
    )));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(tester.renderObject<RenderParagraph>(find.text('nami')).didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });
  Future<void> advanceProfile(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('manual album order drags both ways, persists and stays account-specific', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    await tester.runAsync(() => Future.wait(
      AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
    ));
    final original = AlbumRepository.albums.map((album) => album.id).toList();
    final collection = _Collection();
    var auth = _Auth();
    final prefs = await SharedPreferences.getInstance();
    Future<void> showHome() async {
      await tester.pumpWidget(_screen(collection, const ProfileGate(), auth: auth));
      await advanceProfile(tester);
    }
    Future<void> drag(String id, double distance, {bool useGrip = false}) async {
      final row = find.byKey(ValueKey('album-$id'));
      expect(tester.widget<ReorderableDelayedDragStartListener>(find.descendant(
        of: row, matching: find.byType(ReorderableDelayedDragStartListener),
      )).enabled, isTrue);
      final grip = find.descendant(of: row, matching: find.byIcon(Icons.drag_indicator));
      expect(IconTheme.of(tester.element(grip)).color, AppColors.textMuted.withValues(alpha: .8));
      final gesture = await tester.startGesture(useGrip
          ? tester.getTopRight(row) + const Offset(-6, 20)
          : tester.getTopLeft(row) + const Offset(45, 60));
      final initialMove = useGrip ? 30 * distance.sign : 0.0;
      if (useGrip) {
        await gesture.moveBy(Offset(0, initialMove));
        await tester.pump(const Duration(milliseconds: 16));
      } else {
        await tester.pump(const Duration(milliseconds: 600));
      }
      await tester.pump();
      expect(IconTheme.of(tester.element(grip)).color, AppColors.pitchGreenGlow);
      for (var step = 0; step < 15; step++) {
        await gesture.moveBy(Offset(0, (distance - initialMove) / 15));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await advanceProfile(tester);
      expect(IconTheme.of(tester.element(grip)).color, AppColors.textMuted.withValues(alpha: .8));
      expect(find.byType(CategorySelectScreen), findsNothing);
      expect(tester.takeException(), isNull);
    }
    void before(String first, String second) => expect(
      tester.getTopLeft(find.byKey(ValueKey('album-$first'))).dy,
      lessThan(tester.getTopLeft(find.byKey(ValueKey('album-$second'))).dy),
    );
    await showHome();
    expect(find.byIcon(Icons.drag_indicator), findsWidgets);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    await tester.dragFrom(tester.getTopLeft(find.byKey(ValueKey('album-${original[0]}'))) +
      const Offset(45, 60), const Offset(0, -70));
    await advanceProfile(tester);
    expect(scroll.position.pixels, greaterThan(0));
    expect(prefs.getStringList('album_order_test'), isNull);
    scroll.position.jumpTo(0);
    await tester.pump();
    await drag(original[0], 150);
    final swapped = [original[1], original[0], ...original.skip(2)];
    expect(prefs.getStringList('album_order_test'), swapped);
    before(original[1], original[0]);
    await drag(original[0], -150, useGrip: true);
    expect(prefs.getStringList('album_order_test'), original);
    before(original[0], original[1]);

    // Native screen-reader actions use the same reorder and save path.
    final action = find.byWidgetPredicate((widget) => widget is Semantics &&
      (widget.properties.customSemanticsActions?.keys.any(
        (action) => action.label == 'Move down',
      ) ?? false)).first;
    final node = tester.getSemantics(action);
    final customAction = tester.widget<Semantics>(action).properties
        .customSemanticsActions!.keys.firstWhere((action) => action.label == 'Move down');
    tester.binding.performSemanticsAction(SemanticsActionEvent(
      type: SemanticsAction.customAction, nodeId: node.id, viewId: tester.view.viewId,
      arguments: CustomSemanticsAction.getIdentifier(customAction),
    ));
    await advanceProfile(tester);
    expect(prefs.getStringList('album_order_test'), swapped);

    // A partial saved order simulates an update adding more collections.
    await prefs.setStringList('album_order_test', [original[1], 'removed', original[1], original[0]]);
    await tester.pumpWidget(const SizedBox.shrink());
    auth = _Auth();
    await showHome();
    before(original[1], original[0]);
    before(original[0], original[2]);
    auth.currentUid = 'another-account';
    auth.notifyListeners();
    await advanceProfile(tester);
    before(original[0], original[1]);
    expect(prefs.getStringList('album_order_another-account'), isNull);
    await drag(original[0], 150, useGrip: true);
    expect(prefs.getStringList('album_order_another-account'), swapped);
    expect(prefs.getStringList('album_order_test'), [original[1], 'removed', original[1], original[0]]);
    auth.currentUid = 'test';
    auth.notifyListeners();
    await advanceProfile(tester);
    before(original[1], original[0]);
    await tester.pumpWidget(const SizedBox.shrink());
    semantics.dispose();
    collection.dispose();
    StickerRepository.clear();
  });

  testWidgets('One Piece opens directly, toggles figures and copies missing names', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    final album = AlbumRepository.albums.singleWhere((a) => a.id == 'onepiece');
    await tester.runAsync(() => Future.wait(
      AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
    ));
    final collection = _Collection()
      ..albumId = album.id
      ..itemCount = 23
      ..ready = true;
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(_screen(collection, const AlbumSelectScreen()));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => StickerRepository.loadAlbum(album));
    expect(album.name, 'Kinder Joy One Piece');
    expect(find.text('FUNKO POP!'), findsNothing);
    await tester.scrollUntilVisible(find.text(album.name.toUpperCase()), 150,
      scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(find.text(album.name.toUpperCase()));
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StickerTile), findsWidgets);
    await tester.runAsync(() => Future.wait(
      StickerRepository.stickersForCategory(1).map((s) => precacheImage(
        AssetImage(s.imageAsset!), tester.element(find.byType(FigurineGrid)),
      )),
    ));
    await tester.pump();
    expect(find.byType(PageView), findsNothing);
    expect(find.text(album.name), findsNothing);
    expect(find.textContaining('Tap a figure'), findsNothing);
    final first = find.byKey(const ValueKey('VS326'));
    expect(find.descendant(of: first, matching: find.text('#VS326')), findsOneWidget);
    final picture = find.descendant(of: first, matching: find.byType(Image));
    final check = find.descendant(of: first, matching: find.byIcon(Icons.radio_button_unchecked));
    expect(tester.getRect(find.text('#VS326')).bottom, lessThan(tester.getRect(picture).top));
    expect(tester.getRect(picture).bottom, lessThanOrEqualTo(tester.getRect(check).top));
    expect(tester.getSemantics(first).label, 'Figurine VS326, Buggy');
    semantics.dispose();
    expect(tester.widget<StickerTile>(first).isCollected, isFalse);
    await tester.tap(first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<StickerTile>(first).isCollected, isTrue);
    expect(collection.toggleCalls, 1);
    await tester.tap(find.widgetWithIcon(TextButton, Icons.copy_rounded));
    await tester.pump();
    expect(clipboard!.split('\n'), hasLength(22));
    expect(clipboard, contains('VS329 — Luffy (Wanted)'));
    expect(clipboard, contains('VS504 — Luffy (Gold)'));
    expect(clipboard, isNot(contains('VS326')));
    collection.albumId = 'wc2026';
    collection.notifyListeners();
    await tester.pump();
    await tester.tap(first);
    expect(collection.toggleCalls, 1);
    collection.albumId = album.id;
    await tester.drag(find.byType(FigurineGrid), const Offset(0, -2000));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('VS504')).hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StickerTile), findsNothing);
    expect(find.text('1/23'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
    StickerRepository.clear();
  });

  testWidgets('figurine grids show three columns on phone widths', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final album = AlbumRepository.albums.singleWhere((a) => a.id == 'onepiece');
    await tester.runAsync(() => StickerRepository.loadAlbum(album));
    final collection = _Collection()..albumId = album.id..itemCount = 23;
    for (final width in [320.0, 432.0, 540.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(_screen(collection, CategorySelectScreen(album: album)));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump(const Duration(seconds: 1));
      final first = tester.getRect(find.byType(StickerTile).at(0));
      final third = tester.getRect(find.byType(StickerTile).at(2));
      final fourth = tester.getRect(find.byType(StickerTile).at(3));
      expect(third.top, first.top);
      expect(fourth.top, greaterThan(first.bottom));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
    StickerRepository.clear();
  });

  testWidgets('figurine header filters animate, update ownership and restore the latest choice', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final album = AlbumRepository.albums.singleWhere((a) => a.id == 'onepiece');
    await tester.runAsync(() => StickerRepository.loadAlbum(album));
    final items = StickerRepository.categories
        .expand((cat) => StickerRepository.stickersForCategory(cat.id)).toList();
    final collection = _Collection()..albumId = album.id..itemCount = items.length;
    collection.values[items[3].id] = true;
    final header = find.byKey(const ValueKey('figurine-header'));
    final control = find.byKey(const ValueKey('collection-header-action'));
    int visibleCount() => tester.widget<FigurineGrid>(find.byType(FigurineGrid)).items.length;
    Future<void> cycle() async {
      await tester.tap(control);
      await tester.pumpAndSettle();
    }
    Future<void> open() async {
      await tester.pumpWidget(_screen(collection, CategorySelectScreen(album: album)));
      await advanceProfile(tester);
    }
    await open();
    expect(visibleCount(), items.length);
    expect(find.descendant(of: header, matching: control), findsOneWidget);
    expect(find.descendant(of: control, matching: find.byIcon(Icons.grid_view_rounded)), findsOneWidget);
    expect(tester.getSize(header).height, 70);
    final artwork = tester.getSize(find.byKey(const ValueKey('figurine-artwork')));
    expect(artwork.width, lessThan(artwork.height));
    expect(find.descendant(of: header, matching: find.text('1/${items.length}')), findsOneWidget);
    expect(find.textContaining('Page 1 of'), findsNothing);

    final survivor = find.byKey(ValueKey(items[3].id));
    final originalState = tester.state(survivor);
    final before = tester.getRect(survivor);
    await tester.tap(control);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byType(FigurineGrid), findsOneWidget);
    final during = tester.getRect(survivor);
    expect(during.top, lessThan(before.top));
    expect(find.byKey(ValueKey(items[1].id)).hitTestable(), findsNothing);
    await tester.pumpAndSettle();
    expect(during.top, greaterThan(tester.getRect(survivor).top));
    expect(tester.state(survivor), same(originalState));
    expect(visibleCount(), 1);
    expect(find.descendant(of: control, matching: find.byIcon(Icons.check_circle_outline_rounded)), findsOneWidget);
    await tester.tap(survivor);
    await tester.pumpAndSettle();
    expect(find.text('No owned figurines yet'), findsOneWidget);
    expect(find.descendant(of: header, matching: find.text('0/${items.length}')), findsOneWidget);
    await tester.tap(find.text('Show all'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final returningOpacity = tester.widget<Opacity>(find.ancestor(
      of: find.byKey(ValueKey(items.first.id)), matching: find.byType(Opacity),
    ).first).opacity;
    expect(returningOpacity, greaterThan(0));
    expect(returningOpacity, lessThan(1));
    await tester.pumpAndSettle();
    expect(visibleCount(), items.length);

    await cycle();
    await cycle();
    expect(find.descendant(of: control, matching: find.byIcon(Icons.radio_button_unchecked_rounded)), findsOneWidget);
    await tester.tap(find.byKey(ValueKey(items.first.id)));
    await tester.pumpAndSettle();
    expect(visibleCount(), items.length - 1);
    expect(find.byKey(ValueKey(items.first.id)), findsNothing);
    expect(find.descendant(of: header, matching: find.text('1/${items.length}')), findsOneWidget);
    for (final label in ['All', 'Owned', 'Not owned']) {
      await tester.tap(control);
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.descendant(of: control, matching: find.text(label)), findsOneWidget);
    }
    for (var taps = 0; taps < 3; taps++) {
      await tester.tap(control);
    }
    await tester.pumpAndSettle();
    expect(find.descendant(of: control, matching: find.text('Not owned')), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('figurine_filter_test_onepiece'), 'notOwned');
    await tester.pumpWidget(const SizedBox.shrink());
    await open();
    expect(visibleCount(), items.length - 1);
    final headerTop = tester.getTopLeft(header);
    await tester.drag(find.byType(FigurineGrid), const Offset(0, -400));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(find.byType(Scrollable).last).position.pixels;
    expect(offset, greaterThan(0));
    expect(tester.getTopLeft(header), headerTop);
    await tester.tap(find.byType(StickerTile).hitTestable().first);
    await tester.pumpAndSettle();
    expect(visibleCount(), items.length - 2);
    expect(tester.state<ScrollableState>(find.byType(Scrollable).last).position.pixels, closeTo(offset, 1));

    collection.values.addAll({for (final item in items) item.id: true});
    collection.notifyListeners();
    await tester.pumpAndSettle();
    expect(find.text('You own every figurine'), findsOneWidget);
    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(visibleCount(), items.length);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
    StickerRepository.clear();
  });

  testWidgets('figurine preferences are account and collection specific with safe defaults and reduced motion', (tester) async {
    SharedPreferences.setMockInitialValues({
      'figurine_filter_test_onepiece': 'owned',
      'figurine_filter_other_onepiece': 'notOwned',
      'figurine_filter_test_dc': 'unknown',
      'figurine_filter_invalid_onepiece': 42,
    });
    final prefs = await SharedPreferences.getInstance();
    for (final scenario in [
      ('test', 'onepiece', true),
      ('other', 'onepiece', false),
      ('test', 'dc', false),
      ('new', 'onepiece', false),
      ('invalid', 'onepiece', false),
    ]) {
      final (uid, albumId, empty) = scenario;
      final album = AlbumRepository.albums.singleWhere((a) => a.id == albumId);
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final collection = _Collection()..albumId = albumId..itemCount = StickerRepository.totalStickers;
      await tester.pumpWidget(_screen(collection, MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: CategorySelectScreen(album: album),
      ), auth: _Auth()..currentUid = uid));
      await advanceProfile(tester);
      if (empty) {
        expect(find.text('No owned figurines yet'), findsOneWidget);
      } else {
        expect(tester.widget<FigurineGrid>(find.byType(FigurineGrid)).items.length,
          StickerRepository.totalStickers);
      }
      final switcher = tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher).first);
      expect(switcher.duration, Duration.zero);
      for (final position in tester.widgetList<AnimatedPositioned>(find.byType(AnimatedPositioned))) {
        expect(position.duration, Duration.zero);
      }
      for (var taps = 0; taps < 3 &&
          find.descendant(of: find.byKey(const ValueKey('collection-header-action')),
              matching: find.text('Owned')).evaluate().isEmpty; taps++) {
        await tester.tap(find.byKey(const ValueKey('collection-header-action')));
        await tester.pumpAndSettle();
      }
      expect(find.text('No owned figurines yet'), findsOneWidget);
      expect(prefs.getString('figurine_filter_${uid}_$albumId'), 'owned');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
      StickerRepository.clear();
    }
  });

  testWidgets('short collection names fit the compact header on a small phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const names = {
      'onepiece': ('One Piece', 'Kinder Joy One Piece'),
      'harrypotter2024': ('Harry Potter', 'Kinder Joy Harry Potter'),
      'harrypotterquidditch2024': ('Harry Potter Quidditch', 'Kinder Joy Harry Potter Quidditch'),
      'dc': ('DC Heroes', 'Kinder Joy DC heroes'),
    };
    for (final entry in names.entries) {
      final (short, full) = entry.value;
      final album = AlbumRepository.albums.singleWhere((a) => a.id == entry.key);
      expect(album.name, full);
      expect(album.shortName, short);
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final collection = _Collection()..albumId = album.id..itemCount = StickerRepository.totalStickers;
      collection.values.addAll({
        for (final category in StickerRepository.categories)
          for (final item in StickerRepository.stickersForCategory(category.id)) item.id: true,
      });
      await tester.pumpWidget(_screen(collection, CategorySelectScreen(album: album)));
      await advanceProfile(tester);
      final name = find.byKey(const ValueKey('collection-header-name'));
      final header = find.byKey(const ValueKey('figurine-header'));
      expect(tester.widget<Text>(name).data, short);
      expect(tester.renderObject<RenderParagraph>(name).didExceedMaxLines, isFalse);
      expect(tester.getRect(name).height, lessThanOrEqualTo(32.01));
      expect(tester.getSize(header).height, lessThanOrEqualTo(78));
      expect(find.byTooltip(full), findsOneWidget);
      expect(find.descendant(of: header, matching: find.byIcon(Icons.star)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
      StickerRepository.clear();
    }
  });

  for (final albumId in ['onepiece', 'harrypotter2024', 'harrypotterquidditch2024', 'dc']) {
  for (final locale in ['en', 'bs']) {
    testWidgets('$albumId $locale fits narrow and landscape screens at large text', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final album = AlbumRepository.albums.singleWhere((a) => a.id == albumId);
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final total = StickerRepository.totalStickers;
      final collection = _Collection()..albumId = album.id..itemCount = total;
      for (final size in [const Size(320, 640), const Size(640, 320)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(_screen(collection, MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: CategorySelectScreen(album: album),
        ), language: LanguageService(deviceLocale: Locale(locale))));
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pump(const Duration(seconds: 1));
        final grid = tester.widget<FigurineGrid>(find.byType(FigurineGrid));
        expect(grid.items.length, total);
        final tile = find.byType(StickerTile).first;
        expect(tester.getSize(tile).width, greaterThanOrEqualTo(96));
        expect(find.byType(PageView), findsNothing);
        final control = find.byKey(const ValueKey('collection-header-action'));
        expect(control.hitTestable(), findsOneWidget);
        expect(tester.getSize(control).height, greaterThanOrEqualTo(44));
        expect(tester.getSize(find.byKey(const ValueKey('figurine-header'))).height, lessThanOrEqualTo(124));
        for (var taps = 0; taps < 3; taps++) {
          await tester.tap(control);
          await tester.pumpAndSettle();
        }
        expect(tester.widget<FigurineGrid>(find.byType(FigurineGrid)).items.length, total);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
      StickerRepository.clear();
    });
  }
  }

  for (final page in ['home', 'categories', 'stickers']) {
    testWidgets('$page username opens Account and returns to the same page', (tester) async {
      final album = AlbumRepository.albums.firstWhere((a) => !a.isFigurineCollection);
      await tester.runAsync(() async {
        await Future.wait(AlbumRepository.albums.map(StickerRepository.loadAlbumCounts));
        await StickerRepository.loadAlbum(album);
      });
      final collection = _Collection();
      final auth = _Auth()..displayName = 'Collector';
      final screen = switch (page) {
        'home' => const AlbumSelectScreen(),
        'categories' => CategorySelectScreen(album: album),
        _ => StickerPageScreen(album: album, initialPage: 2),
      };
      await tester.pumpWidget(_screen(collection, screen, auth: auth));
      await advanceProfile(tester);
      await tester.tap(find.text('Collector'));
      await advanceProfile(tester);
      expect(find.byType(AccountScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await advanceProfile(tester);
      expect(find.byType(AccountScreen), findsNothing);
      expect(find.text('Collector'), findsOneWidget);
      if (page == 'stickers') {
        expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 2);
      }
      expect(collection.stops, 0);
      expect(collection.toggleCalls, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      collection.dispose();
      StickerRepository.clear();
    });
  }

  testWidgets('switching accounts from a category returns home without stale collection pages', (tester) async {
    await tester.runAsync(() => Future.wait(
      AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
    ));
    final collection = _Collection();
    final auth = _Auth()..guest = true;
    await tester.pumpWidget(_screen(collection, const ProfileGate(), auth: auth));
    await advanceProfile(tester);
    await tester.scrollUntilVisible(find.text('WORLD CUP 2026'), 150,
      scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(find.text('WORLD CUP 2026'));
    await advanceProfile(tester);
    expect(find.byType(CategorySelectScreen), findsOneWidget);
    await tester.tap(find.text(auth.displayName));
    await advanceProfile(tester);
    await tester.tap(find.text('Connect Google'));
    await advanceProfile(tester);
    await tester.tap(find.text('Open Google collection'));
    await advanceProfile(tester);
    await tester.tap(find.text('Open collection'));
    await advanceProfile(tester);
    expect(find.byType(CategorySelectScreen), findsNothing);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.byType(AlbumSelectScreen), findsOneWidget);
    expect(collection.stops, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    collection.dispose();
    StickerRepository.clear();
  });

  testWidgets('guest account controls require confirmation before switching collections', (tester) async {
    Future<void> advance() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }
    await tester.runAsync(() => Future.wait(
      AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
    ));
    final auth = _Auth()..guest = true;
    final collection = _Collection();
    await tester.pumpWidget(_screen(collection, const AlbumSelectScreen(), auth: auth));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(find.byTooltip('Logout'), findsNothing);
    expect(find.text('Connect Google to protect your collection'), findsNothing);
    await tester.tap(find.byTooltip('Account'));
    await advance();
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(find.textContaining('Guest progress belongs'), findsOneWidget);
    await tester.tap(find.text('Connect Google'));
    await advance();
    expect(auth.googleCalls, 1);
    expect(auth.currentUid, 'test');
    await tester.tap(find.text('Open Google collection'));
    await advance();
    await tester.tap(find.text('CANCEL'));
    await advance();
    expect(auth.switches, 0);
    await tester.tap(find.text('Open Google collection'));
    await advance();
    await tester.tap(find.text('Open collection'));
    await advance();
    expect(auth.switches, 1);
    expect(collection.stops, 1);
    expect(find.byType(AccountScreen), findsNothing);
    expect(find.byTooltip('Logout'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    collection.dispose();
  });

  testWidgets('welcome offers guest and Google entry without password fields at large text', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final collection = _Collection();
    await tester.pumpWidget(_screen(collection, const MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(2)),
      child: LoginScreen(),
    )));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(find.text('Continue as guest'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('YOUR COLLECTIONS'), findsOneWidget);
    expect(tester.widget<FootballBackground>(find.byType(FootballBackground)).showPitchLine, isFalse);
    expect(find.byType(TextFormField), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
  });

  for (final album in AlbumRepository.albums.where((a) => !a.isFigurineCollection)) {
    testWidgets('${album.id} names fit small screens at enlarged text', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final collection = _Collection()..albumId = album.id;
      for (final width in [320.0, 360.0]) {
        tester.view.physicalSize = Size(width, 780);
        for (final scale in [1.0, 1.5, 2.0]) {
          await tester.pumpWidget(_screen(collection, MediaQuery(
            data: MediaQueryData(
              textScaler: TextScaler.linear(scale),
              padding: const EdgeInsets.only(top: 24, bottom: 24),
            ),
            child: StickerPageScreen(
              key: ValueKey('$width-$scale'),
              album: album,
              initialPage: album.id == 'wc2026' ? 4 : 2,
            ),
          ), language: LanguageService(deviceLocale: const Locale('bs'))));
          await tester.runAsync(() => GoogleFonts.pendingFonts());
          await tester.pump(const Duration(seconds: 1));
          for (final element in find.byType(StickerTile).evaluate()) {
            final tile = element.widget as StickerTile;
            if (tile.sticker.name.isEmpty) continue;
            final name = find.descendant(
              of: find.byWidget(tile), matching: find.text(tile.sticker.name),
            );
            final paragraph = tester.renderObject<RenderParagraph>(name);
            expect(paragraph.didExceedMaxLines, isFalse, reason: tile.sticker.name);
            final boxes = paragraph.getBoxesForSelection(TextSelection(
              baseOffset: 0, extentOffset: tile.sticker.name.length,
            ));
            for (final box in boxes) {
              expect(box.bottom, lessThanOrEqualTo(paragraph.size.height + .01),
                reason: '${tile.sticker.name} clips at $width / $scale');
            }
            final icon = find.descendant(
              of: find.byWidget(tile), matching: find.byIcon(Icons.radio_button_unchecked),
            );
            expect(tester.getRect(name).bottom, lessThanOrEqualTo(tester.getRect(icon).top));
          }
          expect(tester.getRect(find.byType(PageIndicator)).bottom, lessThanOrEqualTo(756));
          expect(find.widgetWithIcon(TextButton, Icons.done_all).hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
      StickerRepository.clear();
    });
    for (final locale in ['en', 'bs']) {
      testWidgets('${album.id} $locale compact page completion on a narrow screen', (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() => StickerRepository.loadAlbum(album));
        final collection = _Collection()..albumId = album.id;
        final page = StickerRepository.stickersForPage(2);
        final category = StickerRepository.stickersForCategory(page.first.categoryId);
        expect(category.length, greaterThan(page.length));
        collection.values[page.first.id] = true;
        await tester.pumpWidget(_screen(collection, MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: StickerPageScreen(album: album, initialPage: 1),
        ), language: LanguageService(deviceLocale: Locale(locale))));
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pump();
        final strings = AppStrings(Locale(locale));
        final button = find.widgetWithIcon(TextButton, Icons.done_all);
        final label = find.descendant(of: button, matching: find.text(strings.text('Check all').toUpperCase()));
        expect(label, findsOneWidget);
        expect(tester.renderObject<RenderParagraph>(label).didExceedMaxLines, isFalse,
          reason: 'The full label should fit at double text size');
        expect(find.descendant(of: find.byType(CollectionStats), matching: button), findsOneWidget);
        expect(find.descendant(of: find.byType(CategoryHeader), matching: button), findsNothing);
        expect(find.byTooltip(strings.text('Collect all stickers on this page')), findsOneWidget);
        final header = find.byType(CategoryHeader).hitTestable();
        final categoryName = StickerRepository.categoryById(page.first.categoryId).name;
        expect(find.descendant(of: header, matching: find.text(strings.text(categoryName))), findsOneWidget);
        expect(find.descendant(of: header, matching: find.text(strings.text('Page {page} of {total}', {
          'page': 2, 'total': StickerRepository.totalPages,
        }))), findsOneWidget);
        final star = find.descendant(of: header, matching: find.byIcon(Icons.star));
        expect(star, findsNothing);
        expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull);
        await tester.tap(button);
        await tester.pump();
        expect(collection.collectedPages.single, page.map((s) => s.id).toList());
        expect(collection.collectedCount, page.length);
        expect(find.descendant(of: header, matching: find.text('${page.length}/${category.length}')), findsOneWidget);
        expect(star, findsOneWidget);
        expect(tester.widget<Icon>(star).semanticLabel, strings.text('Page complete'));
        expect(tester.widget<TextButton>(button).onPressed, isNull);
        expect(tester.takeException(), isNull);
        await tester.tap(button);
        expect(collection.collectedPages, hasLength(1));
        await collection.toggleSticker(page.first.id);
        await tester.pump();
        expect(star, findsNothing);
        expect(tester.widget<TextButton>(button).onPressed, isNotNull);
        expect(tester.takeException(), isNull);
        await collection.collectPage(album.id, category.map((s) => s.id));
        await tester.pump();
        expect(star, findsNWidgets(2));
        expect(tester.takeException(), isNull);
        await collection.collectPage(album.id, StickerRepository.stickersForPage(3).map((s) => s.id));
        await tester.pump();
        final pager = find.byType(PageView);
        await tester.timedDrag(pager, const Offset(-100, 0), const Duration(milliseconds: 300));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.widget<PageView>(pager).controller!.page, 2);
        expect(tester.widget<TextButton>(button).onPressed, isNull);
        await tester.timedDrag(pager, const Offset(-100, 0), const Duration(milliseconds: 300));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.widget<PageView>(pager).controller!.page, 3);
        expect(tester.widget<TextButton>(button).onPressed, isNotNull);
        final nextPage = StickerRepository.stickersForPage(4);
        await tester.tap(button);
        await tester.pump();
        expect(collection.collectedPages.last, nextPage.map((s) => s.id).toList());
        expect(tester.widget<TextButton>(button).onPressed, isNull);
        expect(tester.takeException(), isNull);
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        collection.dispose();
      });
    }

    testWidgets('${album.id} first tap on an arriving page registers', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final collection = _Collection();
      await tester.pumpWidget(_screen(collection, StickerPageScreen(album: album, initialPage: 2)));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump(const Duration(seconds: 1));
      final pager = find.byType(PageView);
      final controller = tester.widget<PageView>(pager).controller!;
      for (final dx in [-100.0, 100.0]) {
        final togglesBeforeSwipe = collection.toggleCalls;
        await tester.timedDrag(pager, Offset(dx, 0), const Duration(milliseconds: 300));
        await tester.pump();
        // Tap as soon as the page arrives, without the old one-second wait.
        await tester.pump(const Duration(milliseconds: 300));
        expect(controller.page, dx < 0 ? 3 : 2);
        expect(collection.toggleCalls, togglesBeforeSwipe);
        final tile = find.byType(StickerTile).hitTestable().first;
        final id = tester.widget<StickerTile>(tile).sticker.id;
        final wasCollected = collection.isCollected(id);
        await tester.tap(tile);
        await tester.pump();
        expect(collection.toggleCalls, togglesBeforeSwipe + 1);
        expect(collection.isCollected(id), !wasCollected);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
    });

    testWidgets('${album.id} short slow swipes turn pages without toggling stickers', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final collection = _Collection();
      await tester.pumpWidget(_screen(collection, StickerPageScreen(album: album, initialPage: 2)));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump(const Duration(seconds: 1));
      final pager = find.byType(PageView);
      final controller = tester.widget<PageView>(pager).controller!;
      expect(controller.page, 2);
      await tester.timedDrag(pager, const Offset(-40, 0), const Duration(milliseconds: 800));
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 3);
      await tester.timedDrag(pager, const Offset(40, 0), const Duration(milliseconds: 800));
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 2);
      expect(collection.toggleCalls, 0);
      final heldSwipe = await tester.startGesture(tester.getCenter(pager));
      await heldSwipe.moveBy(const Offset(-25, 0));
      await tester.pump(const Duration(milliseconds: 100));
      await heldSwipe.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 400));
      await heldSwipe.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 3);
      await tester.fling(pager, const Offset(100, 0), 1200);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 2);
      await tester.fling(pager, const Offset(-100, 0), 1200);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 3);
      controller.jumpToPage(2);
      await tester.pump(const Duration(seconds: 1));
      // Vertical movement in the page content must not turn a page.
      await tester.drag(find.byType(StickerTile).first, const Offset(0, -50));
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 2);
      await tester.tap(find.byType(StickerTile).first);
      await tester.pump(const Duration(seconds: 1));
      expect(collection.toggleCalls, 1);
      expect(controller.page, 2);
      // Outward swipes stop at the first/last album pages.
      controller.jumpToPage(0);
      await tester.pump(const Duration(seconds: 1));
      await tester.timedDrag(pager, const Offset(40, 0), const Duration(milliseconds: 800));
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, 0);
      controller.jumpToPage(StickerRepository.totalPages - 1);
      await tester.pump(const Duration(seconds: 1));
      await tester.timedDrag(pager, const Offset(-40, 0), const Duration(milliseconds: 800));
      await tester.pump(const Duration(seconds: 1));
      expect(controller.page, StickerRepository.totalPages - 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'home credits sit below the footer and open only after a five-second hold',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      await tester.runAsync(
        () => Future.wait(
          AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
        ),
      );
      await tester.pumpWidget(
        _screen(_Collection(), const AlbumSelectScreen()),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/nightfall-wordmark.png'),
          tester.element(find.byType(AlbumSelectScreen)),
        ),
      );
      await tester.pump();
      final button = find.byKey(const ValueKey('home-credits'));
      expect(tester.getBottomRight(button).dx, 344);
      expect(tester.getBottomRight(button).dy, 800);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      final wordmark = find.descendant(
        of: button,
        matching: find.byType(Image),
      );
      final line = find.byKey(const ValueKey('home-footer-line'));
      expect(tester.getSize(wordmark).height, 20);
      expect(tester.getTopLeft(line).dy, 755);
      expect(tester.getBottomLeft(find.byType(ReorderableListView)).dy, 800);
      for (final bottomInset in [0.0, 48.0, 24.0]) {
        tester.view.padding = FakeViewPadding(right: 12, bottom: bottomInset);
        await tester.pump();
        expect(tester.getBottomRight(wordmark).dx, 360 - 12 - 16);
        expect(tester.getSize(wordmark).height, 20);
        final topGap =
            tester.getTopLeft(wordmark).dy - tester.getBottomLeft(line).dy;
        final bottomGap = 800 - bottomInset - tester.getBottomLeft(wordmark).dy;
        expect(topGap, 12);
        expect(topGap, bottomGap);
        expect(tester.getBottomRight(button).dy, 800 - bottomInset);
      }
      expect(tester.getBottomLeft(find.byType(ReorderableListView)).dy, 776);
      await tester.drag(find.byType(ReorderableListView), const Offset(0, -300));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getBottomRight(button).dy, 776);
      await tester.tap(button);
      await tester.pump();
      expect(find.byType(CreditsScreen), findsNothing);
      expect(find.byTooltip('Credits'), findsNothing);
      final shortHold = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 4999));
      expect(find.byType(CreditsScreen), findsNothing);
      expect(find.text('Credits'), findsNothing);
      await shortHold.up();
      await tester.pump(const Duration(seconds: 6));
      expect(find.byType(CreditsScreen), findsNothing);
      final movedHold = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(seconds: 2));
      await movedHold.moveBy(const Offset(-100, 0));
      await tester.pump(const Duration(seconds: 6));
      await movedHold.up();
      expect(find.byType(CreditsScreen), findsNothing);
      final hold = await tester.startGesture(tester.getCenter(wordmark));
      await tester.pump(const Duration(milliseconds: 4999));
      expect(find.byType(CreditsScreen), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await hold.up();
      await tester.pump();
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CreditsScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.tapAt(const Offset(16, 400));
      await tester.pump();
      expect(find.byType(CreditsScreen), findsOneWidget);
      for (var i = 0; i < 300; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byKey(const ValueKey('credits-stamp')), findsOneWidget);
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('credit-sticker')));
      await tester.pump();
      expect(find.byType(CreditsScreen), findsOneWidget);
      await tester.tapAt(const Offset(16, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      final exit = ModalRoute.of(
        tester.element(find.byType(CreditsScreen)),
      )!.animation!.value;
      expect(exit, greaterThan(0));
      expect(exit, lessThan(1));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.byType(CreditsScreen), findsNothing);
      expect(button, findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  Future<void> advanceCredits(WidgetTester tester, int milliseconds) async {
    for (var elapsed = 0; elapsed < milliseconds; elapsed += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('credits album, pack and card play through on their own', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(_Collection(), const CreditsScreen()));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    final album = find.byKey(const ValueKey('credits-album'));
    final pack = find.byKey(const ValueKey('credits-pack'));
    final sticker = find.byKey(const ValueKey('credit-sticker'));
    final stamp = find.byKey(const ValueKey('credits-stamp'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(album, findsOneWidget);
    expect(pack, findsNothing);
    expect(sticker, findsNothing);
    await advanceCredits(tester, 1000);
    expect(find.text('TAP TO OPEN'), findsOneWidget);
    await advanceCredits(tester, 2500 + 1300 + 100);
    expect(pack, findsOneWidget);
    await advanceCredits(tester, 900);
    expect(find.text('SWIPE TO RIP'), findsOneWidget);
    expect(sticker, findsNothing);
    await advanceCredits(tester, 3000 + 750 + 100);
    expect(sticker, findsOneWidget);
    await advanceCredits(tester, 1600 + 200);
    expect(find.text('TAP TO STICK'), findsOneWidget);
    expect(pack, findsNothing);
    expect(stamp, findsNothing);
    await advanceCredits(tester, 2500 + 1400 + 200);
    expect(stamp, findsOneWidget);
    expect(find.text('ALBUM COMPLETE'), findsOneWidget);
    expect(find.text('VEDAD KESKIN'), findsOneWidget);
    expect(find.text('LEAD DEVELOPER'), findsOneWidget);
    expect(find.bySemanticsLabel('Nightfall Studio'), findsOneWidget);
    expect(find.text('v2.3.4'), findsOneWidget);
    expect(find.byTooltip('Replay'), findsOneWidget);
    final albumRect = tester.getRect(album);
    final card = tester.getRect(sticker);
    expect(albumRect.contains(card.center), isTrue);
    expect(card.width, closeTo(albumRect.width * .6, 1));
    expect(
      tester.getTopLeft(find.text('v2.3.4')).dy,
      greaterThan(tester.getBottomLeft(stamp).dy),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('credits steps respond to tap, swipe and tap before auto-advance', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(_Collection(), const CreditsScreen()));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    final pack = find.byKey(const ValueKey('credits-pack'));
    final sticker = find.byKey(const ValueKey('credit-sticker'));
    await advanceCredits(tester, 1000);
    await tester.tapAt(const Offset(400, 300));
    await advanceCredits(tester, 1300 + 900 + 300);
    expect(find.text('SWIPE TO RIP'), findsOneWidget);
    await tester.drag(pack, const Offset(260, 0));
    await tester.pump();
    expect(find.text('SWIPE TO RIP'), findsNothing);
    await advanceCredits(tester, 750 + 1600 + 300);
    expect(find.text('TAP TO STICK'), findsOneWidget);
    await tester.tap(sticker);
    await advanceCredits(tester, 1500);
    expect(find.byKey(const ValueKey('credits-stamp')), findsOneWidget);
    await tester.tap(find.byTooltip('Replay'));
    await advanceCredits(tester, 200);
    expect(sticker, findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'credits fit small screens and large Bosnian text without motion',
    (tester) async {
      tester.view.physicalSize = const Size(320, 400);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        _screen(
          _Collection(),
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CreditsScreen()),
              ),
              child: const Text('Open'),
            ),
          ),
          language: LanguageService(deviceLocale: const Locale('bs')),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Nightfall Studio'), findsOneWidget);
      expect(find.text('GLAVNI DEVELOPER'), findsOneWidget);
      final sticker = find.byKey(const ValueKey('credit-sticker'));
      expect(find.byKey(const ValueKey('credits-pack')), findsNothing);
      expect(find.text('ALBUM KOMPLETIRAN'), findsOneWidget);
      expect(find.byTooltip('Ponovi'), findsNothing);
      expect(find.text('v2.3.4'), findsOneWidget);
      final position = tester.getTopLeft(sticker);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.getTopLeft(sticker), position);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.ensureVisible(find.bySemanticsLabel('Nightfall Studio'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'home language selector sits beside logout and persists across navigation and logout',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Future<void> advance() async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      }

      await tester.runAsync(
        () => Future.wait(
          AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
        ),
      );
      await tester.runAsync(
        () => StickerRepository.loadAlbum(AlbumRepository.albums.first),
      );
      final language = LanguageService(deviceLocale: const Locale('en'));
      final collection = _Collection()..ready = true;
      final auth = _Auth();
      await tester.pumpWidget(
        _screen(
          collection,
          const AlbumSelectScreen(),
          auth: auth,
          language: language,
        ),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      final selector = find.byKey(const ValueKey('language-selector'));
      expect(
        tester.getCenter(selector).dx,
        lessThan(tester.getCenter(find.byTooltip('Logout')).dx),
      );
      expect(find.byTooltip('Refresh progress'), findsNothing);
      await tester.tap(selector);
      await advance();
      expect(find.text('English'), findsOneWidget);
      await tester.tap(find.byType(CheckedPopupMenuItem<String>).last);
      await advance();
      expect(find.text('MOJE KOLEKCIJE'), findsOneWidget);
      expect(find.text('BS'), findsOneWidget);
      expect(language.locale, const Locale('bs'));
      expect(auth.logoutCalls, 0);
      expect(collection.stops, 0);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.text('WORLD CUP 2026'), 150,
        scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('WORLD CUP 2026'), findsOneWidget);
      await tester.tap(find.text('WORLD CUP 2026'));
      await tester.pump();
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await advance();
      expect(find.byType(CategorySelectScreen), findsOneWidget);
      expect(selector, findsNothing);
      expect(find.text('Meksiko'), findsOneWidget);
      await tester.tap(find.byTooltip('Nazad'));
      await advance();
      expect(find.text('BS'), findsOneWidget);
      await tester.tap(find.byTooltip('Odjava'));
      await advance();
      await tester.tap(find.text('ODJAVI SE'));
      await advance();
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(selector, findsNothing);
      expect(find.text('Nastavi kao gost'), findsOneWidget);
      final restarted = LanguageService(deviceLocale: const Locale('en'));
      await restarted.load();
      expect(restarted.locale, const Locale('bs'));
      expect(tester.takeException(), isNull);
      restarted.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
      StickerRepository.clear();
    },
  );

  testWidgets(
    'copy is disabled for partial/wrong albums and exports the known collection',
    (tester) async {
      final album = AlbumRepository.albums.singleWhere((a) => a.id == 'wc2026');
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final ids = StickerRepository.categories
          .expand(
            (category) => StickerRepository.stickersForCategory(
              category.id,
            ).map((s) => s.id),
          )
          .toList();
      final collection = _Collection()..values[ids.first] = true;
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await tester.pumpWidget(
        _screen(collection, CategorySelectScreen(album: album)),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      TextButton button() => tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'COPY MISSING'),
      );
      expect(button().onPressed, isNull);
      collection.ready = true;
      collection.albumId = 'paniniwc2026';
      collection.notifyListeners();
      await tester.pump();
      expect(button().onPressed, isNull);
      collection.albumId = album.id;
      collection.notifyListeners();
      await tester.pump();
      expect(button().onPressed, isNotNull);
      expect(
        tester.getCenter(find.text('COPY MISSING')).dy,
        closeTo(
          tester
              .getCenter(
                find.text(
                  'A long existing username that must remain supported',
                ),
              )
              .dy,
          1,
        ),
      );
      await tester.tap(find.text('COPY MISSING'));
      await tester.pump();
      expect(clipboard, ids.skip(1).join(', '));
      expect(
        find.text('Copied ${ids.length - 1} missing stickers'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pump();
      expect(find.text('COPY'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _screen(
          collection,
          CategorySelectScreen(album: album),
          auth: _Auth()..displayName = 'nami',
          language: LanguageService(deviceLocale: const Locale('bs')),
        ),
      );
      await tester.pump();
      expect(find.text('KOPIRAJ NEDOSTAJUĆE'), findsOneWidget);
      expect(tester.renderObject<RenderParagraph>(find.text('nami')).didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      collection.dispose();
      StickerRepository.clear();
    },
  );

  testWidgets(
    'clipboard failures do not claim success or access disposed screens',
    (tester) async {
      final album = AlbumRepository.albums.singleWhere((a) => a.id == 'wc2026');
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      final collection = _Collection()..ready = true;
      final write = Completer<void>();
      var failImmediately = true;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            if (failImmediately) {
              throw PlatformException(code: 'clipboard-unavailable');
            }
            await write.future;
          }
          return null;
        },
      );
      await tester.pumpWidget(
        _screen(collection, CategorySelectScreen(album: album)),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await tester.tap(find.text('COPY MISSING'));
      await tester.pump();
      expect(
        find.text('Could not copy the missing stickers. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('Copied '), findsNothing);
      failImmediately = false;
      await tester.tap(find.text('COPY MISSING'));
      await tester.pumpWidget(const SizedBox.shrink());
      write.completeError(PlatformException(code: 'clipboard-unavailable'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      collection.dispose();
      StickerRepository.clear();
    },
  );

  testWidgets(
    'overview shows saved counts while refreshing and ignores disposed completions',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'stickers_test_paniniwc2026': '{"p1":true}',
      });
      final collection = _Collection()
        ..progressGate = Completer<Map<String, int>>();
      await tester.pumpWidget(_screen(collection, const AlbumSelectScreen()));
      await tester.pump();
      await tester.runAsync(() async {
        await GoogleFonts.pendingFonts();
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump();
      expect(find.byTooltip('Refresh progress'), findsNothing);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      await tester.scrollUntilVisible(find.text('PANINI WORLD CUP 2026'), 150,
        scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('1/992'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final albumsTop = tester.getTopLeft(find.byType(RefreshIndicator)).dy;
      collection.progressGate!.complete({'collected': 10, 'total': 432});
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(find.byType(RefreshIndicator)).dy, albumsTop);
      collection.progressGate = Completer<Map<String, int>>();
      final refresh = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      collection.progressGate!.complete({'collected': 10, 'total': 432});
      await refresh;
      await tester.pump();
      expect(tester.takeException(), isNull);
      collection.dispose();
      StickerRepository.clear();
    },
  );

  testWidgets(
    'logout cancel preserves the session; confirmation logs out once',
    (tester) async {
      final collection = _Collection();
      final auth = _Auth();
      await tester.pumpWidget(
        _screen(collection, const AlbumSelectScreen(), auth: auth),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await tester.tap(find.byTooltip('Logout'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('LOG OUT?'), findsOneWidget);
      expect(auth.logoutCalls, 0);
      expect(collection.stops, 0);
      await tester.tap(find.text('CANCEL'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(auth.isLoggedIn, isTrue);
      expect(auth.logoutCalls, 0);
      expect(collection.stops, 0);
      await tester.tap(find.byTooltip('Logout'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('LOG OUT'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(auth.logoutCalls, 1);
      expect(collection.stops, 1);
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      collection.dispose();
    },
  );

  testWidgets('failed logout keeps the collection and reports an error', (
    tester,
  ) async {
    final collection = _Collection();
    final auth = _Auth()..logoutFailure = StateError('sign-out failed');
    await tester.pumpWidget(
      _screen(collection, const AlbumSelectScreen(), auth: auth),
    );
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await tester.tap(find.byTooltip('Logout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('LOG OUT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(auth.isLoggedIn, isTrue);
    expect(collection.stops, 0);
    expect(find.text('Could not log out. Please try again.'), findsOneWidget);
    expect(find.byType(AlbumSelectScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    collection.dispose();
  });

  testWidgets(
    'long usernames keep navigation and export controls reachable at large text',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: CollectionStats(
                collectedCount: 3,
                totalStickers: 432,
                username:
                    'A very long existing username that must remain supported',
                onBack: () {},
                onLogout: () {},
                onProfile: () {},
                trailing: TextButton(
                  onPressed: () {},
                  child: const Text('COPY MISSING'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byTooltip('Logout'), findsOneWidget);
      expect(find.text('COPY MISSING'), findsOneWidget);
    },
  );

  testWidgets(
    'a sticker exposes its name and collected state and toggles through accessibility',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        var collected = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: StatefulBuilder(
                  builder: (context, setState) => SizedBox(
                    width: 150,
                    height: 200,
                    child: StickerTile(
                      sticker: Sticker(
                        id: 'TEST1',
                        name: 'Example',
                        page: 1,
                        categoryId: 1,
                      ),
                      isCollected: collected,
                      onToggle: () => setState(() => collected = !collected),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pump();
        expect(
          tester.getSemantics(find.byType(StickerTile)),
          matchesSemantics(
            label: 'Sticker TEST1, Example',
            isButton: true,
            hasToggledState: true,
            isToggled: false,
            hasTapAction: true,
            textDirection: TextDirection.ltr,
          ),
        );
        final tile = tester.getSemantics(find.byType(StickerTile));
        tester.binding.performSemanticsAction(
          SemanticsActionEvent(
            type: SemanticsAction.tap,
            nodeId: tile.id,
            viewId: tester.view.viewId,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.byType(StickerTile)),
          matchesSemantics(
            label: 'Sticker TEST1, Example',
            isButton: true,
            hasToggledState: true,
            isToggled: true,
            hasTapAction: true,
            textDirection: TextDirection.ltr,
          ),
        );
      } finally {
        semantics.dispose();
      }
    },
  );
}
