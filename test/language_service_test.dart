import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/services/language_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('device language selects Bosnian only for bs, hr and sr', () {
    for (final locale in [
      const Locale('bs'),
      const Locale('hr', 'HR'),
      const Locale('sr', 'RS'),
      const Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Latn'),
      const Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl'),
    ]) {
      expect(LanguageService.resolveLocale(locale).languageCode, 'bs');
    }
    for (final locale in [
      const Locale('en'),
      const Locale('en', 'BA'),
      const Locale('de'),
      const Locale('pl'),
      const Locale('und'),
    ]) {
      expect(LanguageService.resolveLocale(locale).languageCode, 'en');
    }
    expect(
      LanguageService.resolveLocale(const Locale('hr'), 'en'),
      const Locale('en'),
    );
    expect(
      LanguageService.resolveLocale(const Locale('en'), 'bs'),
      const Locale('bs'),
    );
    expect(
      LanguageService.resolveLocale(const Locale('hr'), 'invalid'),
      const Locale('bs'),
    );
  });

  test(
    'manual choice survives restart and overrides a changed device language',
    () async {
      final first = LanguageService(deviceLocale: const Locale('hr'));
      await first.load();
      expect(first.locale, const Locale('bs'));
      await first.setLanguage('en');
      final restarted = LanguageService(deviceLocale: const Locale('sr'));
      await restarted.load();
      expect(restarted.locale, const Locale('en'));
      await restarted.setLanguage('bs');
      final englishPhone = LanguageService(deviceLocale: const Locale('en'));
      await englishPhone.load();
      expect(englishPhone.locale, const Locale('bs'));
      first.dispose();
      restarted.dispose();
      englishPhone.dispose();
    },
  );

  test(
    'explicitly choosing the automatic language also saves a preference',
    () async {
      final service = LanguageService(deviceLocale: const Locale('hr'));
      await service.setLanguage('bs');
      await service.setLanguage('invalid');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LanguageService.preferenceKey), 'bs');
      expect(service.locale, const Locale('bs'));
      service.dispose();
    },
  );

  test('localized messages preserve values and fall back to English', () {
    const bs = AppStrings(Locale('bs'));
    expect(bs.text('YOUR COLLECTIONS'), 'VAŠE KOLEKCIJE');
    expect(bs.text('Loading collections'), 'Učitavanje kolekcija');
    expect(bs.text('Collector'), 'Kolekcionar');
    expect(bs.text('You can keep collecting.'), 'Možete nastaviti sakupljati.');
    expect(bs.text('World Cup 2026'), 'World Cup 2026');
    expect(bs.text('Panini World Cup 2026'), 'Panini World Cup 2026');
    expect(bs.text('Bosnia and Herzegovina'), 'Bosna i Hercegovina');
    expect(
      bs.text('Could not save item {id}. Please try again.', {'id': 'MEX1'}),
      'Predmet MEX1 nije sačuvan. Pokušajte ponovo.',
    );
    expect(
      bs.text('Page {page} of {total}', {'page': 2, 'total': 10}),
      'Stranica 2 od 10',
    );
    expect(bs.text('Unknown name'), 'Unknown name');
    expect(AppStrings.english.text('MY ALBUMS'), 'MY ALBUMS');
    expect(bs.text('Max 64 characters'), 'Najviše 64 znaka');
  });
}
