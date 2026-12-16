import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/theme/app_theme.dart';
import 'package:stickr/core/widgets/play_update_host.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/features/stickers/sticker_page_screen.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'support/test_fonts.dart';

class _Auth extends ChangeNotifier implements AuthService {
  bool loggedIn = true;
  bool busy = false;
  String userId = 'guest';
  @override
  bool get isLoggedIn => loggedIn;
  @override
  bool get isLoading => busy;
  @override
  bool get isProfileLoading => false;
  @override
  bool get isGuest => true;
  @override
  String get uid => userId;
  @override
  String? get username => null;
  void changed() => notifyListeners();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection extends ChangeNotifier implements CollectionService {
  Completer<void>? save;
  bool failSave = false;
  int saves = 0;
  @override
  bool get isLoading => false;
  @override
  String get activeAlbumId => AlbumRepository.albums.first.id;
  @override
  int get collectedCount => 0;
  @override
  int get totalStickers => StickerRepository.totalStickers;
  @override
  String? get syncError => null;
  @override
  bool isCollected(String id) => false;
  @override
  Future<void> flushLocalWrites() async {
    saves++;
    await save?.future;
    if (failSave) throw StateError('Disk full');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('stickr/updates');
  setUpAll(installTestFonts);

  testWidgets(
    'Play lifecycle, per-version cooldown, navigation and safe restart',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = const Size(384, 832);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final auth = _Auth();
      final collection = _Collection();
      addTearDown(auth.dispose);
      addTearDown(collection.dispose);
      var navigation = PlayUpdateNavigation();
      var navigator = GlobalKey<NavigatorState>();
      BuildContext? homeContext;
      final calls = <String>[];
      var status = 'available';
      var code = 3;
      var accepted = false;
      var failCheck = false;
      var failInstall = false;
      var locale = const Locale('en');
      var textScale = 1.0;
      Widget? page;
      Completer<Map<String, Object?>>? delayedCheck;
      Completer<bool>? consent;
      final messages = tester.binding.defaultBinaryMessenger;
      messages.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'check') {
          if (failCheck) throw PlatformException(code: 'play_unavailable');
          return delayedCheck != null
              ? delayedCheck.future
              : {
                  'status': status,
                  'versionCode': code,
                  'downloaded': 0,
                  'total': 0,
                };
        }
        if (call.method == 'start') {
          return consent != null ? consent.future : accepted;
        }
        if (call.method == 'complete' && failInstall) {
          throw PlatformException(code: 'install_failed');
        }
        return null;
      });
      addTearDown(() => messages.setMockMethodCallHandler(channel, null));

      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
      }

      Future<void> open() async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthService>.value(value: auth),
              ChangeNotifierProvider<CollectionService>.value(
                value: collection,
              ),
            ],
            child: MaterialApp(
              navigatorKey: navigator,
              navigatorObservers: [navigation],
              locale: locale,
              supportedLocales: AppStrings.supportedLocales,
              localizationsDelegates: const [
                AppStrings.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: AppTheme.darkTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: PlayUpdateHost(navigation: navigation, child: child!),
              ),
              home: Builder(
                builder: (context) {
                  homeContext = context;
                  return page ?? const Scaffold(body: Text('Collection'));
                },
              ),
            ),
          ),
        );
        await settle();
        await tester.runAsync(() => GoogleFonts.pendingFonts());
        await tester.pump();
      }

      Future<void> notify(
        String value, {
        int downloaded = 0,
        int total = 0,
      }) async {
        await messages.handlePlatformMessage(
          channel.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('state', {
              'status': value,
              'versionCode': code,
              'downloaded': downloaded,
              'total': total,
            }),
          ),
          (_) {},
        );
        await settle();
      }

      Future<void> resume() async {
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await settle();
      }

      Future<void> restartHost() async {
        await tester.pumpWidget(const SizedBox.shrink());
        navigation = PlayUpdateNavigation();
        navigator = GlobalKey<NavigatorState>();
        await open();
        PlayUpdateHost.ready(homeContext!);
        await settle();
      }

      await open();
      await resume();
      expect(
        calls,
        isEmpty,
        reason: 'No channel calls before startup/profile readiness',
      );
      PlayUpdateHost.ready(homeContext!);
      await settle();
      expect(calls, ['check', 'start']);
      expect(prefs.getInt('playUpdatePromptAt.$code'), isNotNull);
      expect(find.text('Update ready'), findsNothing);
      await resume();
      await restartHost();
      expect(calls.where((call) => call == 'start'), hasLength(1));
      code++;
      await resume();
      expect(
        calls.where((call) => call == 'start'),
        hasLength(2),
        reason: 'A newer version bypasses the previous version cooldown',
      );
      await prefs.setInt(
        'playUpdatePromptAt.$code',
        DateTime.now()
            .subtract(const Duration(hours: 25))
            .millisecondsSinceEpoch,
      );
      consent = Completer<bool>();
      await resume();
      await resume();
      expect(
        calls.where((call) => call == 'start'),
        hasLength(3),
        reason: 'No overlapping consent',
      );
      consent.complete(true);
      consent = null;
      status = 'downloading';
      await settle();
      expect(find.text('Downloading update…'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        isNull,
      );
      await notify('downloading', downloaded: 50, total: 100);
      expect(find.text('50%'), findsOneWidget);
      TextStyle renderedStyle(String text) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(
        renderedStyle('Downloading update\u2026').decoration,
        TextDecoration.none,
      );
      expect(renderedStyle('50%').decoration, TextDecoration.none);
      expect(
        renderedStyle('50%').fontFamily,
        renderedStyle('Downloading update\u2026').fontFamily,
      );
      expect(tester.widget<Text>(find.text('50%')).textAlign, TextAlign.center);
      expect(
        tester.getCenter(find.text('50%')).dx,
        tester.getCenter(find.byType(LinearProgressIndicator)).dx,
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.5,
      );
      final card = find.byKey(const ValueKey('play-update-card'));
      final compact = tester.getRect(card);
      await messages.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('state', {'status': 'downloaded', 'versionCode': code}),
        ),
        (_) {},
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final middle = tester.getRect(card);
      await settle();
      final expanded = tester.getRect(card);
      expect(middle.height, inExclusiveRange(compact.height, expanded.height));
      expect(middle.bottom, compact.bottom);
      expect(find.text('100%'), findsOneWidget);
      expect(
        renderedStyle('Later').fontFamily,
        renderedStyle('Restart').fontFamily,
      );
      expect(
        renderedStyle('Later').fontSize,
        renderedStyle('Restart').fontSize,
      );
      code++;
      await notify('downloading', downloaded: 50, total: 100);
      final startsDuringDownload = calls
          .where((call) => call == 'start')
          .length;
      await prefs.setInt('playUpdatePromptAt.$code', 0);
      status = 'available';
      await resume();
      expect(
        calls.where((call) => call == 'start'),
        hasLength(startsDuringDownload),
        reason: 'An availability snapshot cannot start another active download',
      );
      expect(find.text('Downloading update…'), findsOneWidget);
      status = 'downloading';
      await tester.tap(find.byTooltip('Hide update'));
      await settle();
      await notify('downloading', downloaded: 60, total: 100);
      expect(find.text('Downloading update…'), findsNothing);

      // A modal blocks consent and presentation; unblocking rechecks automatically.
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/account'),
          builder: (_) => const Scaffold(body: Text('Account flow')),
        ),
      );
      await settle();
      final beforeBlocked = calls.length;
      code++;
      status = 'available';
      await resume();
      expect(calls.length, beforeBlocked);
      await notify('downloaded');
      expect(find.text('Update ready'), findsNothing);
      status = 'downloaded';
      navigator.currentState!.pop();
      await settle();
      expect(find.text('Update ready'), findsOneWidget);
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Sticker page')),
        ),
      );
      await settle();
      expect(
        find.text('Update ready'),
        findsOneWidget,
        reason: 'State survives navigation',
      );
      final dialog = showDialog<void>(
        context: navigator.currentContext!,
        builder: (_) => const AlertDialog(content: Text('Confirmation')),
      );
      await settle();
      expect(find.text('Update ready'), findsNothing);
      navigator.currentState!.pop();
      await dialog;
      await settle();
      expect(find.text('Update ready'), findsOneWidget);

      delayedCheck = Completer<Map<String, Object?>>();
      await resume();
      await notify('downloaded');
      delayedCheck.complete({'status': 'available', 'versionCode': code});
      delayedCheck = null;
      await settle();
      await notify('downloading', downloaded: 99, total: 100);
      expect(
        find.text('Update ready'),
        findsOneWidget,
        reason: 'Ignore stale check/progress',
      );
      await tester.tap(find.text('Later'));
      await settle();
      await resume();
      expect(
        find.text('Update ready'),
        findsNothing,
        reason: 'Later survives resume',
      );
      await restartHost();
      expect(
        find.text('Update ready'),
        findsOneWidget,
        reason: 'Relaunch recovers ready update',
      );

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      for (final size in [const Size(320, 640), const Size(640, 320)]) {
        tester.view.physicalSize = size;
        textScale = 1.8;
        locale = const Locale('bs');
        await open();
        expect(tester.takeException(), isNull);
        expect(find.text('Ažuriranje je spremno'), findsOneWidget);
        await tester.ensureVisible(find.text('Ponovo pokreni'));
        await settle();
        expect(find.text('Ponovo pokreni').hitTestable(), findsOneWidget);
      }
      tester.view.physicalSize = const Size(384, 832);
      textScale = 1;
      locale = const Locale('en');
      await open();

      final album = AlbumRepository.albums.firstWhere(
        (a) => !a.isFigurineCollection,
      );
      await tester.runAsync(() => StickerRepository.loadAlbum(album));
      addTearDown(StickerRepository.clear);
      page = StickerPageScreen(album: album);
      for (final size in [const Size(320, 640), const Size(640, 320)]) {
        tester.view.physicalSize = size;
        textScale = 1.8;
        await open();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Sticker page and update card at $size',
        );
        expect(find.byType(PageView), findsOneWidget);
      }
      page = null;
      tester.view.physicalSize = const Size(384, 832);
      textScale = 1;
      await open();
      auth.busy = true;
      auth.changed();
      await settle();
      expect(find.text('Update ready'), findsNothing);
      auth.busy = false;
      auth.changed();
      await settle();

      collection.save = Completer<void>();
      await tester.tap(find.text('Restart'));
      await settle();
      expect(
        calls.where((call) => call == 'complete'),
        isEmpty,
        reason: 'Completion waits for local saves',
      );
      expect(
        tester
            .widget<AbsorbPointer>(find.byType(AbsorbPointer).first)
            .absorbing,
        isTrue,
      );
      collection.failSave = true;
      collection.save!.complete();
      collection.save = null;
      await settle();
      expect(find.text('Could not save your collection'), findsOneWidget);
      expect(calls.where((call) => call == 'complete'), isEmpty);
      collection.failSave = false;
      failInstall = true;
      await tester.tap(find.text('Try again'));
      await settle();
      expect(find.text('Could not install update'), findsOneWidget);
      failInstall = false;
      await tester.tap(find.text('Restart'));
      await settle();
      expect(find.text('Installing update…'), findsOneWidget);
      await notify('failed');
      expect(find.text('Could not install update'), findsOneWidget);

      await notify('downloading');
      await notify('failed');
      // Recover a failed background download in a fresh app session.
      status = 'failed';
      await restartHost();
      expect(find.text('Download interrupted'), findsOneWidget);
      accepted = true;
      final starts = calls.where((call) => call == 'start').length;
      delayedCheck = Completer<Map<String, Object?>>();
      await resume();
      await tester.tap(find.text('Try again'));
      await settle();
      expect(calls.where((call) => call == 'start'), hasLength(starts));
      final pending = delayedCheck;
      delayedCheck = null;
      pending.complete({'status': 'failed', 'versionCode': code});
      await settle();
      expect(
        calls.where((call) => call == 'start'),
        hasLength(starts + 1),
        reason: 'Queued explicit retry bypasses cooldown',
      );
      auth.loggedIn = false;
      auth.changed();
      await settle();
      expect(find.text('Downloading update…'), findsNothing);
      final beforeLogoutResume = calls.length;
      await resume();
      expect(calls.length, beforeLogoutResume);
      auth.loggedIn = true;
      auth.userId = 'other';
      auth.changed();
      await settle();
      await resume();
      expect(
        calls.length,
        beforeLogoutResume,
        reason: 'New user must reach album overview again',
      );

      delayedCheck = Completer<Map<String, Object?>>();
      await restartHost();
      await tester.pump(const Duration(seconds: 16));
      final stalled = delayedCheck;
      delayedCheck = null;
      final checks = calls.where((call) => call == 'check').length;
      status = 'unavailable';
      await resume();
      expect(
        calls.where((call) => call == 'check').length,
        greaterThan(checks),
        reason: 'A stalled availability check must release its lock',
      );
      stalled.complete({'status': 'available', 'versionCode': code});
      await settle();
      expect(find.text('Downloading update?'), findsNothing);
      failCheck = true;
      await restartHost();
      expect(find.text('Download interrupted'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      calls.clear();
      await restartHost();
      await resume();
      expect(calls, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
