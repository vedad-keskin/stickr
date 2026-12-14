import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/theme/app_theme.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/features/albums/album_select_screen.dart';
import 'package:stickr/features/auth/account_screen.dart';
import 'package:stickr/features/auth/profile_gate.dart';
import 'package:stickr/features/auth/username_screen.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';
import 'package:stickr/services/language_service.dart';
import 'support/test_fonts.dart';

class _Provider extends Fake implements UserInfo {
  @override
  String get providerId => 'google.com';
}

class _User extends Fake implements User {
  @override
  String get uid => 'google';
  @override
  String get email => 'collector@example.test';
  @override
  List<UserInfo> get providerData => [_Provider()];
}

class _Auth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => _User();
}

class _Profiles extends Fake implements FirebaseDatasource {
  int deletionRequests = 0;
  @override
  Future<void> requestAccountDeletion(String uid) async {
    deletionRequests++;
  }

  String? name;
  Object? failure;
  @override
  Future<String?> getUsername(String uid) async {
    if (failure != null) throw failure!;
    return name;
  }

  @override
  Future<void> initializeUser(String uid, String username) async {
    if (failure != null) throw failure!;
    name = username;
  }

  @override
  Future<Map<String, bool>> getAlbumStickers(
    String uid,
    String albumId,
  ) async => {};
  @override
  Future<void> migrateLegacyCards(String uid) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(installTestFonts);
  late _Profiles profiles;
  late AuthService auth;
  late CollectionService collection;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    profiles = _Profiles();
    auth = AuthService(auth: _Auth(), datasource: profiles);
    collection = CollectionService(datasource: profiles);
  });
  tearDown(() {
    auth.dispose();
    collection.dispose();
    StickerRepository.clear();
  });

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    bool bosnian = false,
    bool large = false,
  }) async {
    await tester.runAsync(() async {
      await Future.wait(
        AlbumRepository.albums.map(StickerRepository.loadAlbumCounts),
      );
      for (var i = 0; i < 8; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    });
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          ChangeNotifierProvider<CollectionService>.value(value: collection),
          ChangeNotifierProvider(
            create: (_) =>
                LanguageService(deviceLocale: Locale(bosnian ? 'bs' : 'en')),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: Locale(bosnian ? 'bs' : 'en'),
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(large ? 2 : 1)),
            child: child,
          ),
        ),
      ),
    );
    await advance(tester);
  }

  Future<void> cleanup(WidgetTester tester) async {
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  testWidgets(
    'profile has both public controls and deletion only records after confirmation',
    (tester) async {
      profiles.name = 'Collector';
      auth.dispose();
      auth = AuthService(auth: _Auth(), datasource: profiles);
      await show(tester, const AccountScreen());
      expect(find.byKey(const ValueKey('privacy-policy')), findsOneWidget);
      final deletion = find.byKey(const ValueKey('account-deletion'));
      await tester.ensureVisible(deletion);
      await tester.tap(deletion);
      await advance(tester);
      await tester.tap(find.text('CANCEL'));
      await advance(tester);
      expect(profiles.deletionRequests, 0);
      await tester.tap(deletion);
      await advance(tester);
      await tester.tap(find.text('Request deletion'));
      await advance(tester);
      expect(profiles.deletionRequests, 1);
      expect(find.text('Request recorded'), findsOneWidget);
      expect(
        find.textContaining('does not delete the account immediately'),
        findsOneWidget,
      );
      await tester.tap(find.text('Close'));
      await advance(tester);
      expect(auth.isLoggedIn, isTrue);
      await cleanup(tester);
    },
  );

  testWidgets(
    'missing username opens setup, validates and shows the saved name in albums',
    (tester) async {
      await show(tester, const ProfileGate());
      expect(find.text('CHOOSE YOUR USERNAME'), findsOneWidget);
      expect(find.byType(AlbumSelectScreen), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'ab');
      await tester.tap(find.text('SAVE & CONTINUE'));
      await advance(tester);
      expect(find.text('Min 3 characters'), findsOneWidget);
      expect(profiles.name, isNull);
      await tester.enterText(find.byType(TextFormField), '  Čiča Šime  ');
      await tester.tap(find.text('SAVE & CONTINUE'));
      await advance(tester);
      expect(profiles.name, 'Čiča Šime');
      expect(find.byType(AlbumSelectScreen), findsOneWidget);
      expect(find.text('Čiča Šime'), findsOneWidget);
      expect(find.text('Collector'), findsNothing);
      await cleanup(tester);
    },
  );

  testWidgets(
    'unknown profile shows retry instead of setup and recovers the existing name',
    (tester) async {
      profiles.failure = StateError('offline');
      auth.dispose();
      auth = AuthService(auth: _Auth(), datasource: profiles);
      await show(tester, const ProfileGate());
      expect(find.byType(UsernameScreen), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
      profiles.failure = null;
      profiles.name = 'Existing collector';
      await tester.tap(find.text('Retry'));
      await advance(tester);
      expect(find.text('Existing collector'), findsOneWidget);
      expect(find.byType(UsernameScreen), findsNothing);
      await cleanup(tester);
    },
  );

  testWidgets(
    'account and username editing fit small screens with enlarged Bosnian text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      profiles.name = 'Čiča Šime';
      auth.dispose();
      auth = AuthService(auth: _Auth(), datasource: profiles);
      await show(tester, const AccountScreen(), bosnian: true, large: true);
      expect(find.byType(FootballBackground), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      await tester.ensureVisible(find.text('Uredi korisničko ime'));
      await tester.tap(find.text('Uredi korisničko ime'));
      await advance(tester);
      await tester.enterText(find.byType(TextFormField), 'Novo ime');
      await tester.ensureVisible(find.text('SAČUVAJ IME'));
      await tester.tap(find.text('SAČUVAJ IME'));
      await advance(tester);
      expect(auth.username, 'Novo ime');
      expect(find.byType(UsernameScreen), findsNothing);
      expect(tester.takeException(), isNull);
      await cleanup(tester);
    },
  );
}

Future<void> advance(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(() async {
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  });
  await tester.pump();
}
