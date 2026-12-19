import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/core/widgets/sfx.dart';
import 'package:stickr/features/splash/stickr_splash.dart';
import 'package:stickr/main.dart';
import 'package:stickr/services/language_service.dart';
import 'support/test_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    Sfx.enabled = false;
    installTestFonts();
    PackageInfo.setMockInitialValues(
      appName: 'Stickr',
      packageName: 'app.stickr',
      version: '2.3.4',
      buildNumber: '12',
      buildSignature: '',
    );
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> finishSplash(WidgetTester tester) async {
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets(
    'initialization failure and retry render without any Firebase app',
    (tester) async {
      var attempts = 0;
      final language = LanguageService(deviceLocale: const Locale('en'));
      await tester.pumpWidget(
        StickrApp(
          language: language,
          initialize: () async {
            attempts++;
            throw StateError('Injected core initialization failure');
          },
        ),
      );
      await finishSplash(tester);
      expect(find.text('Unable to start Stickr'), findsOneWidget);
      expect(Firebase.apps, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Retry'));
      await finishSplash(tester);      expect(attempts, 2);
      expect(find.text('Unable to start Stickr'), findsOneWidget);
      expect(Firebase.apps, isEmpty);
      expect(tester.takeException(), isNull);
      await language.setLanguage('bs');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Stickr se ne može pokrenuti'), findsOneWidget);
      expect(find.text('Pokušaj ponovo'), findsOneWidget);
      expect(find.byType(StickrSplash), findsNothing);
      expect(attempts, 2);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'successful initialization advances once and never before ready',
    (tester) async {
      final initialize = Completer<void>();
      var routed = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: StickrSplash(
            minDuration: const Duration(milliseconds: 10),
            initialize: () => initialize.future,
            nextBuilder: (ready) {
              expect(ready, isTrue);
              routed++;
              return const Scaffold(body: Text('Collection ready'));
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(routed, 0);
      expect(find.text('Stickr  v2.3.4'), findsOneWidget);
      initialize.complete();
      await finishSplash(tester);
      expect(find.text('Collection ready'), findsOneWidget);
      expect(routed, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('leaving startup invalidates delayed initialization navigation', (
    tester,
  ) async {
    final initialize = Completer<void>();
    var routed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StickrSplash(
          initialize: () => initialize.future,
          nextBuilder: (_) {
            routed = true;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    initialize.complete();
    await tester.pump(const Duration(seconds: 6));
    expect(routed, isFalse);
    expect(tester.takeException(), isNull);
  });
}
