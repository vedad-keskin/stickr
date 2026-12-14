import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Approved artwork reaches the app and safe platform variants', () async {
    expect(
      listEquals(
        File('assets/logo.png').readAsBytesSync(),
        File('design/brand/stickr-master.png').readAsBytesSync(),
      ),
      isTrue,
      reason: 'The app must use the approved master without redrawing it.',
    );

    for (final entry in {
      'design/brand/stickr-monochrome.png': 1024,
      'design/brand/stickr-play-icon.png': 512,
      'stickr_web/public/brand/stickr.png': 512,
      'web/icons/Icon-maskable-512.png': 512,
      'android/app/src/main/res/drawable-nodpi/brand_splash.png': 864,
      'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png': 192,
    }.entries) {
      final codec = await ui.instantiateImageCodec(
        File(entry.key).readAsBytesSync(),
      );
      final image = (await codec.getNextFrame()).image;
      expect(image.width, entry.value, reason: entry.key);
      expect(image.height, entry.value, reason: entry.key);
      if (entry.key.contains('monochrome')) {
        final pixels = (await image.toByteData())!;
        expect(
          pixels.getUint8(3),
          0,
          reason: 'Themed icon background is clear.',
        );
        expect(
          pixels.getUint8((140 * image.width + 512) * 4 + 3),
          greaterThan(0),
        );
      }
      image.dispose();
      codec.dispose();
    }

    for (final qualifier in ['values-v31', 'values-night-v31']) {
      final theme = File(
        'android/app/src/main/res/$qualifier/styles.xml',
      ).readAsStringSync();
      expect(theme, contains('@drawable/brand_splash'));
      expect(theme, contains('@color/brand_background'));
    }
  });

  test('English and Bosnian store copy fits Play fields and graphics', () async {
    final listing = jsonDecode(File('docs/google-play-listing.json').readAsStringSync()) as Map;
    expect(listing.keys, unorderedEquals(['en-US', 'bs']));
    for (final fields in listing.values) {
      for (final entry in {'title': 30, 'shortDescription': 80, 'fullDescription': 4000, 'releaseNotes': 500}.entries) {
        expect((fields[entry.key] as String).runes.length, inInclusiveRange(1, entry.value));
      }
    }
    for (final name in ['stickr-play-feature.png', 'stickr-play-feature-bs.png']) {
      final codec = await ui.instantiateImageCodec(File('design/brand/$name').readAsBytesSync());
      final image = (await codec.getNextFrame()).image;
      expect(image.width, 1024);
      expect(image.height, 500);
      image.dispose();
      codec.dispose();
    }
    expect(File('stickr_web/public/brand/stickr.png').readAsBytesSync(), File('design/brand/stickr-play-icon.png').readAsBytesSync());
  });
}
