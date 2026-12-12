import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stickr/firebase_options.dart';

void main() {
  test('Stickr Android identity matches its Firebase registration', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(const LineSplitter().convert(pubspec).first, 'name: stickr');

    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final packageId = RegExp(
      r'applicationId\s*=\s*"([^"]+)"',
    ).firstMatch(gradle)!.group(1)!;
    expect(packageId, 'app.stickr');
    expect(gradle, contains('namespace = "$packageId"'));
    expect(
      File(
        'android/app/src/main/kotlin/app/stickr/MainActivity.kt',
      ).readAsStringSync(),
      startsWith('package $packageId'),
    );

    final config =
        jsonDecode(File('android/app/google-services.json').readAsStringSync())
            as Map<String, dynamic>;
    final clients = config['client'] as List<dynamic>;
    final matchingClients = clients.where((client) {
      final info = client['client_info'];
      return info['android_client_info']['package_name'] == packageId;
    }).toList();
    expect(
      matchingClients,
      hasLength(1),
      reason:
          'Download the SDK config for the registered app.stickr app; '
          'do not edit the old Firebase client package name by hand.',
    );

    final options = DefaultFirebaseOptions.android;
    expect(config['project_info']['project_id'], 'pack-vault-be672');
    expect(options.projectId, config['project_info']['project_id']);
    expect(options.messagingSenderId, config['project_info']['project_number']);
    expect(options.storageBucket, config['project_info']['storage_bucket']);
    expect(options.apiKey, matchingClients.single['api_key'][0]['current_key']);
    expect(
      options.appId,
      matchingClients.single['client_info']['mobilesdk_app_id'],
    );
    expect(options.databaseURL, config['project_info']['firebase_url']);
    final firebase = jsonDecode(File('firebase.json').readAsStringSync());
    expect(
      firebase['flutter']['platforms']['android']['default']['appId'],
      options.appId,
    );
    expect(
      firebase['flutter']['platforms']['dart']['lib/firebase_options.dart']['configurations']['android'],
      options.appId,
    );
    expect(jsonDecode(File('google-services.json').readAsStringSync()), config);
  });
}
