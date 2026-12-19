import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// English source strings are the keys, with English as the fallback.
class AppStrings {
  final Locale locale;
  const AppStrings(this.locale);

  static const english = AppStrings(Locale('en'));
  static const supportedLocales = [Locale('en'), Locale('bs')];
  static const delegate = _StringsDelegate();

  String text(String source, [Map<String, Object> arguments = const {}]) {
    var result = locale.languageCode == 'bs'
        ? _bosnian[source] ?? source
        : source;
    for (final entry in arguments.entries) {
      result = result.replaceAll('{${entry.key}}', '${entry.value}');
    }
    return result;
  }

  static const _bosnian = {
    'MY COLLECTIONS': 'MOJE KOLEKCIJE',
    'Drag to reorder': 'Povucite za promjenu redoslijeda',
    'Could not load your album order. Please retry.':
        'Redoslijed albuma nije učitan. Pokušajte ponovo.',
    'Could not save your album order. Please try again.':
        'Redoslijed albuma nije sačuvan. Pokušajte ponovo.',
    'MORE COLLECTIONS COMING SOON': 'USKORO NOVE KOLEKCIJE',
    'Figurine {id}{name}': 'Figurica {id}{name}',
    'All': 'Sve',
    'Owned': 'Sakupljene',
    'Not owned': 'Nedostajuće',
    'Filter figurines: {filter}': 'Filter figurica: {filter}',
    'Tap to show {filter}': 'Dodirnite za prikaz: {filter}',
    'Show all': 'Prikaži sve',
    'No owned figurines yet': 'Još nemate figurica',
    'You own every figurine': 'Imate sve figurice',
    'Could not save your filter. Please try again.':
        'Filter nije sačuvan. Pokušajte ponovo.',
    'Copy the missing figurines from this collection':
        'Kopiraj figurice koje nedostaju u ovoj kolekciji',
    'You have all figurines! 🎉': 'Imate sve figurice! 🎉',
    'Could not copy the missing figurines. Please try again.':
        'Figurice koje nedostaju nisu kopirane. Pokušajte ponovo.',
    'Copied {count} missing figurines':
        'Kopirano je {count} figurica koje nedostaju',
    'Downloading update…': 'Preuzimanje ažuriranja…',
    'Update ready': 'Ažuriranje je spremno',
    'Installing update…': 'Instaliranje ažuriranja…',
    'Download interrupted': 'Preuzimanje je prekinuto',
    'Could not install update': 'Ažuriranje nije uspjelo',
    'Could not save your collection': 'Kolekcija nije sačuvana',
    'You can keep collecting.': 'Možete nastaviti sakupljati.',
    'Restart Stickr to finish updating.':
        'Ponovo pokrenite Stickr da završite ažuriranje.',
    'Saving your collection and finishing the update.':
        'Čuvanje kolekcije i završavanje ažuriranja.',
    'Check your connection and try again.':
        'Provjerite vezu i pokušajte ponovo.',
    'Try restarting the app again.': 'Pokušajte ponovo pokrenuti aplikaciju.',
    'Your update is ready. Retry saving before restarting.':
        'Ažuriranje je spremno. Pokušajte sačuvati kolekciju prije ponovnog pokretanja.',
    'Hide update': 'Sakrij ažuriranje',
    'Later': 'Kasnije',
    'Restart': 'Ponovo pokreni',
    'Try again': 'Pokušaj ponovo',
    'Privacy policy': 'Politika privatnosti',
    'Account deletion': 'Brisanje računa',
    'Request deletion': 'Zatraži brisanje',
    'View deletion instructions': 'Upute za brisanje',
    'Account reference': 'Referenca računa',
    'Request recorded': 'Zahtjev je zabilježen',
    'Open email draft': 'Otvori nacrt emaila',
    'Close': 'Zatvori',
    'Contact Nightfall Studio': 'Kontaktirajte Nightfall Studio',
    'The public website is not configured yet.':
        'Javna web stranica još nije konfigurirana.',
    'Could not open the link. Copy the address below.':
        'Link nije otvoren. Kopirajte adresu ispod.',
    'Deletion is handled manually by Nightfall Studio. Confirm to record your request, then send the email draft. No email is sent automatically.':
        'Nightfall Studio ručno obrađuje brisanje. Potvrdite da zabilježite zahtjev, zatim pošaljite nacrt emaila. Email se ne šalje automatski.',
    'Your cloud profile and all collections will be deleted for every device using this account. Your Google account will not be deleted.':
        'Profil i sve kolekcije u oblaku bit će izbrisani za svaki uređaj koji koristi ovaj račun. Vaš Google račun se ne briše.',
    'Your authenticated request is recorded. Email support so we can contact you and confirm completion. Recording a request does not delete the account immediately.':
        'Vaš autentificirani zahtjev je zabilježen. Pošaljite email podršci da vas možemo kontaktirati i potvrditi izvršenje. Bilježenje zahtjeva ne briše račun odmah.',
    'Could not confirm the deletion request. Check your connection and retry.':
        'Zahtjev za brisanje nije potvrđen. Provjerite vezu i pokušajte ponovo.',
    'CHOOSE YOUR USERNAME': 'ODABERITE KORISNIČKO IME',
    'EDIT USERNAME': 'UREDI KORISNIČKO IME',
    'SAVE & CONTINUE': 'SAČUVAJ I NASTAVI',
    'SAVE USERNAME': 'SAČUVAJ IME',
    'Edit username': 'Uredi korisničko ime',
    'YOUR PROFILE': 'VAŠ PROFIL',
    'Loading your username...': 'Učitavanje korisničkog imena...',
    'Your name in Stickr. You can change it in Account.':
        'Vaše ime u Stickru. Možete ga promijeniti u postavkama računa.',
    '3–64 characters. Duplicate names are allowed.':
        '3–64 znaka. Imena ne moraju biti jedinstvena.',
    'Username cannot contain control characters.':
        'Ime ne smije sadržavati kontrolne znakove.',
    'Could not load your username. Check your connection and retry.':
        'Ime nije učitano. Provjerite vezu i pokušajte ponovo.',
    'Could not confirm username save. Check your connection and retry.':
        'Čuvanje imena nije potvrđeno. Provjerite vezu i pokušajte ponovo.',
    'Guest': 'Gost',
    'Account': 'Račun',
    'Continue as guest': 'Nastavi kao gost',
    'Continue with Google': 'Nastavi putem Googlea',
    'Continue with Google to keep your collections and access them on another phone.':
        'Nastavite putem Googlea da sačuvate svoje kolekcije i pristupite im na drugom telefonu.',
    'Connect Google': 'Poveži Google',
    'Guest collection': 'Kolekcija gosta',
    'Connected to Google': 'Povezano s Googleom',
    'Guest progress belongs to this installation. Connect Google to restore it or use it on other devices.':
        'Napredak gosta vezan je za ovu instalaciju. Povežite Google da ga vratite ili koristite na drugim uređajima.',
    'Sign in with the same Google account on any device to use this collection.':
        'Prijavite se istim Google računom na bilo kojem uređaju da koristite ovu kolekciju.',
    'Open Google collection?': 'Otvoriti Google kolekciju?',
    'Your guest progress will not be copied. You will leave this guest collection and open the collection already connected to Google.':
        'Napredak gosta neće biti kopiran. Napustit ćete ovu kolekciju gosta i otvoriti kolekciju koja je već povezana s Googleom.',
    'Open collection': 'Otvori kolekciju',
    'Open Google collection': 'Otvori Google kolekciju',
    'Keep guest collection': 'Zadrži kolekciju gosta',
    'This Google account already has a collection.':
        'Ovaj Google račun već ima kolekciju.',
    'This sign-in method is not enabled yet.':
        'Ovaj način prijave još nije omogućen.',
    'Could not sign in. Please try again.':
        'Prijava nije uspjela. Pokušajte ponovo.',
    'Google sign-in was canceled.': 'Google prijava je otkazana.',
    'Google sign-in is not configured yet.':
        'Google prijava još nije podešena.',
    'Credits': 'Autori',
    'Hold for 5 seconds to view credits': 'Držite 5 sekundi za prikaz autora',
    'CREDITS': 'AUTORI',
    'Lead Developer': 'Glavni developer',
    'Tap to open': 'Dodirnite za otvaranje',
    'Swipe to rip': 'Prevucite da otvorite',
    'Tap to stick': 'Dodirnite da zalijepite',
    'LEGENDARY': 'LEGENDARNA',
    'ALBUM COMPLETE': 'ALBUM KOMPLETIRAN',
    'Replay': 'Ponovi',
    'CREDITS EDITION': 'IZDANJE AUTORA',
    '1 CARD': '1 KARTICA',
    'ALBUMS · STICKERS · FIGURINES': 'ALBUMI · SLIČICE · FIGURICE',
    'Language': 'Jezik',
    'Collector': 'Kolekcionar',
    'Logout': 'Odjava',
    'LOG OUT?': 'ODJAVA?',
    'YOU’LL NEED TO SIGN IN AGAIN TO ACCESS YOUR COLLECTION.':
        'ZA PRISTUP SVOJOJ KOLEKCIJI MORAT ĆETE SE PONOVO PRIJAVITI.',
    'CANCEL': 'OTKAŽI',
    'LOG OUT': 'ODJAVI SE',
    'MY ALBUMS': 'MOJI ALBUMI',
    'Retry profile save': 'Ponovo sačuvaj profil',
    'Could not refresh progress. Showing saved data.':
        'Napredak nije osvježen. Prikazani su sačuvani podaci.',
    'Could not log out. Please try again.':
        'Odjava nije uspjela. Pokušajte ponovo.',
    'MORE ALBUMS COMING SOON': 'USKORO STIŽE JOŠ ALBUMA',
    'Champions League, Euro, and more': 'Liga prvaka, Euro i još mnogo toga',
    'ENTER THE PITCH': 'IZAĐI NA TEREN',
    'USERNAME': 'KORISNIČKO IME',
    'PASSWORD': 'LOZINKA',
    'CONFIRM PASSWORD': 'POTVRDI LOZINKU',
    'Enter a username': 'Unesite korisničko ime',
    'Enter a password': 'Unesite lozinku',
    'Min 3 characters': 'Najmanje 3 znaka',
    'Max 64 characters': 'Najviše 64 znaka',
    'Min 4 characters': 'Najmanje 4 znaka',
    'Min 6 characters': 'Najmanje 6 znakova',
    "Passwords don't match": 'Lozinke se ne podudaraju',
    'KICK OFF': 'ZAPOČNI',
    "Don't have an account? ": 'Nemate račun? ',
    'SIGN UP': 'REGISTRACIJA',
    'NEW PLAYER': 'NOVI IGRAČ',
    'CREATE ACCOUNT': 'KREIRAJ RAČUN',
    'BACK TO LOGIN': 'NAZAD NA PRIJAVU',
    'Stickr logo': 'Stickr logotip',
    'Show password': 'Prikaži lozinku',
    'Hide password': 'Sakrij lozinku',
    'Username already taken.': 'Korisničko ime je već zauzeto.',
    'Password too weak (min 6 characters).':
        'Lozinka je preslaba (najmanje 6 znakova).',
    'User not found or wrong password.':
        'Korisnik nije pronađen ili je lozinka pogrešna.',
    'Registration failed. Please try again.':
        'Registracija nije uspjela. Pokušajte ponovo.',
    'Login failed. Please try again.':
        'Prijava nije uspjela. Pokušajte ponovo.',
    'Connection error. Check your internet.':
        'Greška u povezivanju. Provjerite internet vezu.',
    'Your account is ready, but your profile could not be saved.':
        'Vaš račun je spreman, ali profil nije sačuvan.',
    'Back': 'Nazad',
    'COPY': 'KOPIRAJ',
    'COPY MISSING': 'KOPIRAJ NEDOSTAJUĆE',
    'Copy the missing stickers from this collection':
        'Kopiraj sličice koje nedostaju u ovoj kolekciji',
    'Copy is available after the complete collection loads and sync errors are resolved.':
        'Kopiranje je dostupno nakon učitavanja cijele kolekcije i rješavanja grešaka sinhronizacije.',
    'You have all stickers! 🎉': 'Imate sve sličice! 🎉',
    'Could not copy the missing stickers. Please try again.':
        'Sličice koje nedostaju nisu kopirane. Pokušajte ponovo.',
    'Copied {count} missing stickers':
        'Kopirano je {count} sličica koje nedostaju',
    'Could not load the latest collection. Reopen the collection to retry.':
        'Najnovija kolekcija nije učitana. Ponovo otvorite kolekciju.',
    'Older progress could not be imported. Restart the app to retry.':
        'Raniji napredak nije uvezen. Ponovo pokrenite aplikaciju.',
    'Could not save item {id}. Please try again.':
        'Predmet {id} nije sačuvan. Pokušajte ponovo.',
    'Sticker {id}{name}': 'Sličica {id}{name}',
    'Page {page} of {total}': 'Stranica {page} od {total}',
    'Page complete': 'Stranica je popunjena',
    'Check all': 'Označi sve',
    'Collect all stickers on this page': 'Označi sve sličice na ovoj stranici',
    'Could not save this page. Please try again.':
        'Stranica nije sačuvana. Pokušajte ponovo.',
    'Loading...': 'Učitavanje...',
    'Loading your collection...': 'Učitavanje vaše kolekcije...',
    'YOUR COLLECTIONS': 'VAŠE KOLEKCIJE',
    'Warming up...': 'Zagrijavanje...',
    'Ready!': 'Spremno!',
    'Unable to start': 'Pokretanje nije uspjelo',
    'Loading collections': 'Učitavanje kolekcija',
    'Initializing Firebase': 'Povezivanje s Firebaseom',
    'Loading collection': 'Učitavanje kolekcije',
    'Unable to start Stickr': 'Stickr se ne može pokrenuti',
    'Something went wrong while starting the app. Please try again.':
        'Došlo je do greške pri pokretanju aplikacije. Pokušajte ponovo.',
    'Retry': 'Pokušaj ponovo',
    'Could not save language. Please try again.':
        'Jezik nije sačuvan. Pokušajte ponovo.',
    'Algeria': 'Alžir',
    'Algerie': 'Alžir',
    'Argentina': 'Argentina',
    'Australia': 'Australija',
    'Austria': 'Austrija',
    'Belgium': 'Belgija',
    'Bosnia and Herzegovina': 'Bosna i Hercegovina',
    'Brazil': 'Brazil',
    'Canada': 'Kanada',
    'Cape Verde': 'Zelenortska Ostrva',
    'Coca-Cola': 'Coca-Cola',
    'Colombia': 'Kolumbija',
    'Congo DR': 'DR Kongo',
    'Croatia': 'Hrvatska',
    'Curacao': 'Curaçao',
    'Czech Republic': 'Češka',
    'Ecuador': 'Ekvador',
    'Egypt': 'Egipat',
    'England': 'Engleska',
    'France': 'Francuska',
    'Germany': 'Njemačka',
    'Ghana': 'Gana',
    'Haiti': 'Haiti',
    'Iran': 'Iran',
    'Iraq': 'Irak',
    'Italy': 'Italija',
    'Ivory Coast': 'Obala Slonovače',
    'Japan': 'Japan',
    'Jordan': 'Jordan',
    'Legends': 'Legende',
    'Mexico': 'Meksiko',
    'Morocco': 'Maroko',
    'Netherlands': 'Nizozemska',
    'New Zealand': 'Novi Zeland',
    'Norway': 'Norveška',
    'Panama': 'Panama',
    'Paraguay': 'Paragvaj',
    'Portugal': 'Portugal',
    'Qatar': 'Katar',
    'Saudi Arabia': 'Saudijska Arabija',
    'Scotland': 'Škotska',
    'Senegal': 'Senegal',
    'South Africa': 'Južna Afrika',
    'South Korea': 'Južna Koreja',
    'Spain': 'Španija',
    'Sweden': 'Švedska',
    'Switzerland': 'Švicarska',
    'Tunisia': 'Tunis',
    'Turkey': 'Turska',
    'Uruguay': 'Urugvaj',
    'USA': 'SAD',
    'Uzbekistan': 'Uzbekistan',
    'World Cup History': 'Historija svjetskih prvenstava',
    'World Cup Host': 'Domaćin svjetskog prvenstva',
  };
}

class _StringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _StringsDelegate();

  @override
  bool isSupported(Locale locale) => AppStrings.supportedLocales.any(
    (item) => item.languageCode == locale.languageCode,
  );

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(AppStrings(locale));

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

extension StringsContext on BuildContext {
  AppStrings get strings =>
      Localizations.of<AppStrings>(this, AppStrings) ?? AppStrings.english;
  String tr(String source, [Map<String, Object> arguments = const {}]) =>
      strings.text(source, arguments);
}
