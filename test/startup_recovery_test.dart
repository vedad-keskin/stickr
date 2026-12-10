import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:stickr/features/splash/stickr_splash.dart';
import 'package:stickr/main.dart';

// Font metrics are irrelevant to these routing tests. Use the SDK's bundled
// font for Google Fonts requests so the tests work without a network/cache.
class _FontManifest extends Fake implements AssetManifest {
  @override
  List<String> listAssets() => [
    for (final family in ['Inter', 'Outfit', 'Orbitron'])
      for (final weight in [
        'Thin',
        'ExtraLight',
        'Light',
        'Regular',
        'Medium',
        'SemiBold',
        'Bold',
        'ExtraBold',
        'Black',
      ]) ...[
        '$family-$weight.ttf',
        '$family-${weight == 'Regular' ? '' : weight}Italic.ttf',
      ],
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    final sdkFont = File.fromUri(
      File(
        Platform.resolvedExecutable,
      ).parent.uri.resolve('../../material_fonts/roboto-regular.ttf'),
    ).readAsBytesSync();
    fonts.assetManifest = _FontManifest();
    GoogleFonts.config.allowRuntimeFetching = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler('flutter/assets', (message) async {
          final asset = utf8.decode(
            message!.buffer.asUint8List(
              message.offsetInBytes,
              message.lengthInBytes,
            ),
          );
          if (asset.endsWith('.ttf')) return ByteData.sublistView(sdkFont);
          final file = File('build/unit_test_assets/$asset');
          return file.existsSync()
              ? ByteData.sublistView(file.readAsBytesSync())
              : null;
        });
  });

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
      await tester.pumpWidget(
        StickrApp(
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
      await finishSplash(tester);
      expect(attempts, 2);
      expect(find.text('Unable to start Stickr'), findsOneWidget);
      expect(Firebase.apps, isEmpty);
      expect(tester.takeException(), isNull);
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
