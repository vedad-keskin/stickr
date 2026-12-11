import 'package:flutter_test/flutter_test.dart';
import 'package:stickr/core/constants/public_pages.dart';

void main() {
  test(
    'website links require configured HTTPS and mail draft contains a reference only in email',
    () {
      if (PublicPages.baseUrl.isEmpty) {
        expect(PublicPages.page('privacy', 'en'), isNull);
      } else {
        expect(PublicPages.page('privacy', 'en')!.path, '/privacy');
        expect(
          PublicPages.page('delete-account', 'bs')!.path,
          '/bs/delete-account',
        );
        expect(PublicPages.page('privacy', 'en')!.query, isEmpty);
      }
      final email = PublicPages.deletionEmail('test_uid');
      expect(email.scheme, 'mailto');
      expect(email.path, 'nightfall.project.info@gmail.com');
      expect(
        email.queryParameters['body'],
        contains('Account reference: test_uid'),
      );
      expect(email.toString(), isNot(contains('+')));
    },
  );
}
