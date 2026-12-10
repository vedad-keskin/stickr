import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/core/localization/app_strings.dart';

class LanguageService extends ChangeNotifier {
  static const preferenceKey = 'stickr.language';
  final Locale _deviceLocale;
  late Locale _locale;

  LanguageService({Locale? deviceLocale})
    : _deviceLocale = deviceLocale ?? PlatformDispatcher.instance.locale {
    _locale = resolveLocale(_deviceLocale);
  }

  static Locale resolveLocale(Locale deviceLocale, [String? saved]) {
    if (saved == 'en' || saved == 'bs') return Locale(saved!);
    return Locale(
      const {'bs', 'hr', 'sr'}.contains(deviceLocale.languageCode.toLowerCase())
          ? 'bs'
          : 'en',
    );
  }

  Locale get locale => _locale;
  AppStrings get strings => AppStrings(_locale);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _locale = resolveLocale(_deviceLocale, prefs.getString(preferenceKey));
      notifyListeners();
    } catch (error) {
      debugPrint('Language preference load failed: $error');
    }
  }

  Future<void> setLanguage(String code) async {
    if (code != 'en' && code != 'bs') return;
    // Save even the automatic selection: explicitly choosing it pins the choice.
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(preferenceKey, code)) {
      throw StateError('Language preference was not saved.');
    }
    if (_locale.languageCode == code) return;
    _locale = Locale(code);
    notifyListeners();
  }
}
