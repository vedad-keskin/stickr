class PublicPages {
  PublicPages._();
  static const supportEmail = 'nightfall.project.info@gmail.com';
  static const baseUrl = String.fromEnvironment(
    'STICKR_PUBLIC_URL',
    defaultValue: 'https://stickrweb.vercel.app',
  );

  static Uri? page(String path, String language) {
    final base = Uri.tryParse(baseUrl);
    if (base == null ||
        base.scheme != 'https' ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment) {
      return null;
    }
    return base.resolve(language == 'bs' ? '/bs/$path' : '/$path');
  }

  static Uri deletionEmail(String uid) => Uri(
    scheme: 'mailto',
    path: supportEmail,
    query:
        'subject=${Uri.encodeComponent('Stickr account deletion request')}'
        '&body=${Uri.encodeComponent('Please delete my Stickr account and associated cloud collection data.\n\nAccount reference: $uid\nI confirmed this request inside Stickr.\n\nI understand deletion applies to this shared account on all devices and does not delete my Google account.\n')}',
  );
}
