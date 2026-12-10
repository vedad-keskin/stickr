import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;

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

void installTestFonts() {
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
}
