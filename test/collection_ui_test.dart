import 'dart:async';
import 'dart:ui' show SemanticsAction, SemanticsActionEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/data/models/sticker.dart';
import 'package:stickr/features/albums/album_select_screen.dart';
import 'package:stickr/features/categories/category_select_screen.dart';
import 'package:stickr/features/auth/login_screen.dart';
import 'package:stickr/features/stickers/widgets/collection_stats.dart';
import 'package:stickr/features/stickers/widgets/sticker_tile.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'support/test_fonts.dart';

class _Auth extends ChangeNotifier implements AuthService {
  int logoutCalls = 0;
  bool loggedIn = true;
  Object? logoutFailure;
  @override
  bool get isLoggedIn => loggedIn;
  @override
  bool get isLoading => false;
  @override
  String? get error => null;
  @override
  String get uid => 'test';
  @override
  String get username => 'A long existing username that must remain supported';
  @override
  String? get profileError => null;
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
  int stops = 0;
  bool ready = false;
  String albumId = 'wc2026';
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
  int get totalStickers => 432;
  @override
  int get collectedCount => values.values.where((v) => v).length;
  @override
  String? get syncError => null;
  @override
  bool isCollected(String id) => values[id] ?? false;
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

Widget _screen(_Collection collection, Widget child, {_Auth? auth}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>(create: (_) => auth ?? _Auth()),
        ChangeNotifierProvider<CollectionService>.value(value: collection),
      ],
      child: MaterialApp(home: child),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(installTestFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'copy is disabled for partial/wrong albums and exports the known collection',
    (tester) async {
      final album = AlbumRepository.albums.first;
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
      collection.dispose();
      StickerRepository.clear();
    },
  );

  testWidgets(
    'clipboard failures do not claim success or access disposed screens',
    (tester) async {
      final album = AlbumRepository.albums.first;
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
      await tester.runAsync(() async {
        await GoogleFonts.pendingFonts();
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump();
      expect(find.byTooltip('Refresh progress'), findsNothing);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.text('1/992'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final albumsTop = tester.getTopLeft(find.byType(RefreshIndicator)).dy;
      collection.progressGate!.complete({'collected': 10, 'total': 432});
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(find.byType(RefreshIndicator)).dy, albumsTop);
      collection.progressGate = Completer<Map<String, int>>();
      final refresh = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).onRefresh();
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
