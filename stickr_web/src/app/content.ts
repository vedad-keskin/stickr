export const SUPPORT = 'nightfall.project.info@gmail.com';
export type Language = 'en' | 'bs';
export type Page = 'home' | 'privacy' | 'delete-account';
export interface Section { id: string; title: string; paragraphs: string[] }

export const copy = {
  en: {
    home: 'Home', privacy: 'Privacy policy', deletion: 'Account deletion', contact: 'Contact support',
    eyebrow: 'NIGHTFALL STUDIO', title: 'Your collection. Your control.',
    intro: 'Privacy and account support for Stickr, your sticker and figurine collection tracker.',
    privacyIntro: 'What Stickr stores, why it is used, and the choices available to you.',
    deletionIntro: 'Request the removal of your Stickr account and its cloud collections.',
    privacyCard: 'Understand your data', privacyCardBody: 'Read about accounts, collections, local storage and the services that keep Stickr running.',
    deletionCard: 'Request account deletion', deletionCardBody: 'Find out what is deleted and how to send a verified request to Nightfall Studio.',
    updated: 'Last updated 14 December 2026', contents: 'On this page', top: 'Back to top',
    contactTitle: 'A real person, a clear request.', contactBody: 'Account deletion is handled manually by Nightfall Studio. Opening an email draft does not send a request. Please send it to the address below.',
    draft: 'Open deletion email draft', copyEmail: 'Copy email address', copied: 'Email address copied', copyFailed: 'Could not copy. Select and copy the address above.',
    allDevices: 'Deletion affects this Stickr account on every device. It does not delete your Google account.',
    subject: 'Stickr account deletion request', emailBody: 'Please delete my Stickr account and its associated cloud collection data.\n\nGoogle sign-in email (if linked):\nStickr account reference (if available):\n\nI understand this affects every device using the same Stickr account and does not delete my Google account.\n',
    footer: 'Made by Nightfall Studio',
  },
  bs: {
    home: 'Početna', privacy: 'Politika privatnosti', deletion: 'Brisanje računa', contact: 'Kontaktirajte podršku',
    eyebrow: 'NIGHTFALL STUDIO', title: 'Vaša kolekcija. Vaša kontrola.',
    intro: 'Privatnost i podrška za Stickr, aplikaciju za praćenje kolekcija sličica i figurica.',
    privacyIntro: 'Koje podatke Stickr čuva, zašto ih koristi i koje mogućnosti imate.',
    deletionIntro: 'Zatražite uklanjanje Stickr računa i njegovih kolekcija iz oblaka.',
    privacyCard: 'Upoznajte svoje podatke', privacyCardBody: 'Pročitajte o računima, kolekcijama, lokalnoj pohrani i uslugama koje omogućavaju rad Stickra.',
    deletionCard: 'Zatražite brisanje računa', deletionCardBody: 'Saznajte šta se briše i kako poslati potvrđen zahtjev studiju Nightfall Studio.',
    updated: 'Posljednje ažuriranje 14. decembar 2026.', contents: 'Na ovoj stranici', top: 'Na vrh stranice',
    contactTitle: 'Stvarna osoba, jasan zahtjev.', contactBody: 'Nightfall Studio ručno obrađuje zahtjeve za brisanje. Otvaranje nacrta emaila ne šalje zahtjev. Pošaljite ga na adresu ispod.',
    draft: 'Otvori nacrt emaila za brisanje', copyEmail: 'Kopiraj email adresu', copied: 'Email adresa je kopirana', copyFailed: 'Kopiranje nije uspjelo. Označite i kopirajte adresu iznad.',
    allDevices: 'Brisanje utiče na ovaj Stickr račun na svim uređajima. Vaš Google račun se ne briše.',
    subject: 'Zahtjev za brisanje Stickr računa', emailBody: 'Molim da izbrišete moj Stickr račun i povezane kolekcije u oblaku.\n\nEmail za Google prijavu (ako je povezan):\nReferenca Stickr računa (ako je dostupna):\n\nRazumijem da se zahtjev odnosi na sve uređaje koji koriste isti Stickr račun i da se moj Google račun ne briše.\n',
    footer: 'Izradio Nightfall Studio',
  },
};

export const privacy: Record<Language, Section[]> = {
  en: [
    {id: 'publisher', title: 'Who is responsible', paragraphs: [
      `Stickr is published by Nightfall Studio. This policy covers the Stickr phone app and this privacy and account-support website. Contact us at ${SUPPORT} about privacy, access, correction or deletion.`,
    ]},
    {id: 'accounts', title: 'Your account and profile', paragraphs: [
      'Guest access creates an anonymous Firebase Authentication account with a unique user ID. Guest collections are cloud-backed even though no email or password is required. Losing an unlinked installation can mean losing access to its collection.',
      'If you connect Google, Firebase Authentication processes the Google identity and basic profile supplied by Google, which may include your name, email address and profile-photo URL. Stickr uses the linked account to restore collections and use the same collection on multiple devices. We do not receive your Google password.',
      'You choose a Stickr username. It is stored with your Firebase user ID and used as your name in the app. It does not have to be unique. The current app does not offer username/password registration; any older account records remain until they are deleted.',
    ]},
    {id: 'collections', title: 'Collection progress', paragraphs: [
      'Firebase Realtime Database stores your chosen username and each item’s collected/not-collected state under your user ID and collection ID. Older collection records may also exist in a legacy format. This data enables progress tracking, offline synchronisation and access from linked devices.',
      'An account’s collections are shared by every device signed into that account. Other signed-in devices can change the same collection. Private account data is restricted by Firebase access rules.',
    ]},
    {id: 'device', title: 'What stays on your device', paragraphs: [
      'The app stores cached collection progress, cached usernames and your language choice locally. Firebase also maintains authentication state, an offline database cache and pending updates. These make the app usable during temporary disconnection.',
      'Copy Missing writes the list of missing items to your device clipboard when you choose that action. The app does not read your clipboard to track you. Collection artwork and catalogue data are bundled with the app.',
    ]},
    {id: 'services', title: 'Services and technical data', paragraphs: [
      'Google provides Firebase Authentication, Google sign-in and Firebase Realtime Database. These services process network and technical information such as IP addresses and user-agent information to operate the service and prevent abuse. Firebase Authentication is processed in the United States; the configured Realtime Database is in Europe. Other provider processing can take place internationally.',
      'The phone app uses Google Fonts and may download fonts from Google when they are not already cached. This website serves its font files from its own host.',
      'Vercel hosts this website and processes ordinary web-request information such as IP addresses and request metadata to deliver pages and secure its infrastructure. This website does not include an analytics or advertising integration, tracking cookies, or a third-party contact form. Your email provider processes messages you choose to send to support.',
      'The current Stickr app does not integrate advertising, Firebase Analytics or Crashlytics. It does not request location, contacts, camera or microphone access. Service providers can still process operational data as described above. We do not sell your personal information.',
    ]},
    {id: 'requests', title: 'Support and deletion requests', paragraphs: [
      'When you confirm a deletion request inside the app, we record its timestamp under your authenticated user ID. That lets us verify requests from guest accounts without asking for passwords or sign-in tokens. Sending an email is a separate action you complete yourself.',
      'If you contact support, we process your email address, your message, account references you provide and any correspondence needed to resolve your request. Only provide information needed for the request. Never send a password or authentication token.',
    ]},
    {id: 'retention', title: 'Retention and deletion', paragraphs: [
      'Account and collection records remain while the account exists, unless removed through a verified deletion request. Uninstalling the app does not by itself delete cloud data. We do not currently run an automatic deletion schedule for inactive guest collections.',
      'Once a verified request is fulfilled, we remove the user profile, current and legacy collections, the pending deletion request and the Firebase Authentication account. We retain a minimal private deletion marker containing the former user ID, processing status and time so old sessions cannot recreate deleted records and interrupted work can be retried. It contains no username, email address or collection content.',
      'Support correspondence is retained as needed to resolve and document the request and meet applicable obligations. Service-provider security logs and backups follow the provider’s retention processes; for example, Firebase documents that deleted authentication data is removed from live and backup systems within 180 days.',
      'We cannot remotely erase copies already stored on every phone. Clear Stickr’s app storage or uninstall it on your devices to remove remaining local caches. A device that stays offline cannot receive server-side changes.',
    ]},
    {id: 'choices', title: 'Your choices and rights', paragraphs: [
      `You can edit your username in Account and choose whether to connect Google. Contact ${SUPPORT} to ask about access, correction or deletion of your information. We may need to verify ownership before acting. Depending on where you live, you may have additional rights, including contacting your local data-protection authority.`,
      'We update this policy when the app or our data practices change. The date above identifies this version.',
    ]},
    {id: 'children', title: 'Age and children’s privacy', paragraphs: [
      'Stickr is intended for people aged 13 and over and is not directed to children under 13. The app does not ask for your age or verify it. Guest accounts still transmit a persistent user ID and collection data, and Google sign-in can transmit basic account information as described above.',
      `A parent or guardian can contact ${SUPPORT} to ask what information is held about their child, request correction or deletion, or ask us to stop further collection. We need to verify the relevant account and parental authority before disclosing information or acting on a parental request. Please start with a brief description; do not send identity documents, passwords or sign-in tokens.`,
    ]},
  ],
  bs: [
    {id: 'publisher', title: 'Ko je odgovoran', paragraphs: [`Stickr objavljuje Nightfall Studio. Ova politika obuhvata aplikaciju Stickr i ovu stranicu za privatnost i podršku. Za pitanja o privatnosti, pristupu, ispravci ili brisanju kontaktirajte ${SUPPORT}.`]},
    {id: 'accounts', title: 'Vaš račun i profil', paragraphs: [
      'Korištenje kao gost kreira anonimni Firebase Authentication račun s jedinstvenim korisničkim ID-em. Kolekcije gosta su u oblaku iako nisu potrebni email ni lozinka. Gubitak nepovezane instalacije može značiti gubitak pristupa kolekciji.',
      'Ako povežete Google, Firebase Authentication obrađuje Google identitet i osnovni profil koji Google dostavi, što može uključivati ime, email adresu i URL profilne slike. Povezani račun služi za vraćanje kolekcija i pristup s više uređaja. Ne primamo vašu Google lozinku.',
      'Birate Stickr korisničko ime. Čuva se uz Firebase korisnički ID i prikazuje u aplikaciji. Ne mora biti jedinstveno. Trenutna aplikacija ne nudi registraciju imenom i lozinkom; stariji zapisi računa ostaju dok se ne izbrišu.',
    ]},
    {id: 'collections', title: 'Napredak kolekcije', paragraphs: [
      'Firebase Realtime Database čuva odabrano ime i stanje svakog predmeta (sakupljen ili ne) pod vašim korisničkim ID-em i ID-em kolekcije. Mogu postojati i stariji zapisi u prethodnom formatu. Podaci omogućavaju praćenje napretka, sinhronizaciju i pristup s povezanih uređaja.',
      'Kolekcije dijele svi uređaji prijavljeni na isti račun. Drugi prijavljeni uređaji mogu mijenjati istu kolekciju. Pristup privatnim podacima ograničen je Firebase pravilima.',
    ]},
    {id: 'device', title: 'Podaci na vašem uređaju', paragraphs: [
      'Aplikacija lokalno čuva kopije napretka, korisničkih imena i izbor jezika. Firebase čuva stanje prijave, lokalnu kopiju baze i izmjene koje čekaju slanje. To omogućava rad tokom privremenog prekida veze.',
      'Kopiranje nedostajućih predmeta zapisuje listu u međuspremnik uređaja samo kada to odaberete. Aplikacija ne čita međuspremnik radi praćenja. Slike kolekcija i katalog su uključeni u aplikaciju.',
    ]},
    {id: 'services', title: 'Usluge i tehnički podaci', paragraphs: [
      'Google pruža Firebase Authentication, Google prijavu i Firebase Realtime Database. Te usluge obrađuju mrežne i tehničke podatke, poput IP adresa i informacija o klijentu, za rad i sprečavanje zloupotrebe. Firebase Authentication obrađuje se u SAD-u, a konfigurirana Realtime Database nalazi se u Evropi. Ostala obrada pružalaca usluga može biti međunarodna.',
      'Aplikacija koristi Google Fonts i može preuzeti fontove s Googlea ako nisu već pohranjeni. Ova web stranica isporučuje fontove sa svog hosta.',
      'Vercel hosta ovu stranicu i obrađuje uobičajene podatke web zahtjeva, poput IP adrese i metapodataka, radi isporuke i zaštite infrastrukture. Stranica nema integraciju analitike ili oglasa, kolačiće za praćenje ni vanjski kontakt obrazac. Vaš email pružalac obrađuje poruke koje odlučite poslati podršci.',
      'Trenutna aplikacija nema oglase, Firebase Analytics ni Crashlytics. Ne traži pristup lokaciji, kontaktima, kameri ili mikrofonu. Pružaoci usluga ipak mogu obrađivati navedene operativne podatke. Ne prodajemo vaše lične podatke.',
    ]},
    {id: 'requests', title: 'Podrška i zahtjevi za brisanje', paragraphs: [
      'Kada u aplikaciji potvrdite zahtjev za brisanje, bilježimo vrijeme pod vašim autentificiranim korisničkim ID-em. Tako možemo potvrditi zahtjev gosta bez traženja lozinke ili tokena za prijavu. Email šaljete zasebno, vlastitom radnjom.',
      'Ako kontaktirate podršku, obrađujemo email adresu, poruku, reference računa koje dostavite i prepisku potrebnu za rješavanje zahtjeva. Dostavite samo potrebne informacije. Nikada ne šaljite lozinku ili token za prijavu.',
    ]},
    {id: 'retention', title: 'Čuvanje i brisanje', paragraphs: [
      'Podaci računa i kolekcija ostaju dok račun postoji, osim ako se uklone potvrđenim zahtjevom. Deinstalacija sama ne briše podatke iz oblaka. Trenutno nema automatskog rasporeda brisanja neaktivnih kolekcija gosta.',
      'Po izvršenju potvrđenog zahtjeva uklanjamo profil, sadašnje i starije kolekcije, zahtjev za brisanje i Firebase Authentication račun. Zadržavamo minimalnu privatnu oznaku s prethodnim korisničkim ID-em, statusom i vremenom kako stare sesije ne bi ponovo kreirale izbrisane zapise i kako bismo mogli ponoviti prekinut postupak. Oznaka ne sadrži ime, email ni sadržaj kolekcije.',
      'Prepisku podrške zadržavamo koliko je potrebno za rješavanje i dokumentovanje zahtjeva te ispunjavanje primjenjivih obaveza. Sigurnosni zapisi i rezervne kopije pružalaca usluga prate njihove postupke čuvanja; Firebase, naprimjer, navodi uklanjanje izbrisanih autentifikacijskih podataka iz aktivnih sistema i kopija u roku od 180 dana.',
      'Ne možemo daljinski obrisati sve kopije na telefonima. Obrišite pohranu aplikacije Stickr ili je deinstalirajte na svojim uređajima da uklonite preostale lokalne kopije. Uređaj bez veze ne može primiti izmjene sa servera.',
    ]},
    {id: 'choices', title: 'Vaši izbori i prava', paragraphs: [
      `Ime možete mijenjati u postavkama računa i odlučiti želite li povezati Google. Za pristup, ispravku ili brisanje podataka pišite na ${SUPPORT}. Možemo tražiti potvrdu vlasništva. Zavisno od mjesta stanovanja možete imati dodatna prava, uključujući obraćanje nadležnom tijelu za zaštitu podataka.`,
      'Politiku ažuriramo kada se promijeni aplikacija ili obrada podataka. Datum iznad označava ovu verziju.',
    ]},
    {id: 'children', title: 'Dob i privatnost djece', paragraphs: [
      'Stickr je namijenjen osobama od 13 godina i starijim i nije usmjeren na djecu mlađu od 13 godina. Aplikacija ne traži niti provjerava vašu dob. Računi gosta ipak šalju trajni korisnički ID i podatke kolekcije, a Google prijava može poslati osnovne podatke računa kako je gore opisano.',
      `Roditelj ili staratelj može pisati na ${SUPPORT} i pitati koje podatke čuvamo o djetetu, zatražiti ispravku ili brisanje te prestanak daljnjeg prikupljanja. Prije otkrivanja podataka ili postupanja po roditeljskom zahtjevu moramo potvrditi odgovarajući račun i roditeljsko ovlaštenje. Počnite kratkim opisom; ne šaljite lične dokumente, lozinke ni tokene za prijavu.`,
    ]},
  ],
};

export const deletion: Record<Language, Section[]> = {
  en: [
    {id: 'request', title: 'Send a deletion request', paragraphs: [
      `Email ${SUPPORT} with the subject “Stickr account deletion request”. Include the Google email linked to Stickr, or your Stickr account reference if available. You can use the email-draft button below, or write from any email service. You do not have to reinstall the app to contact us.`,
      'This is a manual request process. We review requests, verify ownership when needed and reply with the next steps and completion information. We handle verified requests without undue delay and within applicable legal deadlines. An email draft is not a submitted request until you send it.',
    ]},
    {id: 'verify', title: 'Confirm account ownership', paragraphs: [
      'If Stickr is still installed, open Account by tapping your name or the cloud icon. Choose Account deletion and confirm Request deletion. This records a request from your authenticated session. It works for both guest and Google-connected accounts. Then send the support email draft, including your account reference.',
      'If you no longer have the app, contact us from the Google email linked to Stickr. We may send a verification reply to the linked mailbox before deleting the account. Never send your Google password, a Firebase sign-in token or identity documents.',
      'A username or account reference alone is not proof of ownership. If you lost an unlinked guest installation, we may not be able to identify or verify that anonymous account. Contact support with the information you still have so we can review the request.',
    ]},
    {id: 'removed', title: 'What is deleted', paragraphs: [
      'We remove your Stickr profile and username, collected-item progress for every collection, any legacy collection records, the pending deletion request and the Firebase Authentication account.',
      'Deletion affects every device and person using that same Stickr account. It does not delete your Google account or other people’s separate Stickr accounts. Contact us before processing if you need to withdraw the request.',
    ]},
    {id: 'retained', title: 'What may remain', paragraphs: [
      'A minimal private reference containing the former user ID, processing status and time remains to prevent old sessions from recreating deleted data and to allow interrupted deletion work to be completed. It contains no email, username or collection content. Support correspondence may remain as needed to resolve and document the request and meet applicable obligations.',
      'Service-provider security logs and backups follow their own retention processes, explained in the privacy policy. Deletion is not a promise to instantly erase every provider backup.',
    ]},
    {id: 'device', title: 'Remove local copies too', paragraphs: [
      'Uninstall Stickr or clear its app storage on each device to remove remaining local collection caches and sign-in state. Uninstalling alone does not request deletion of cloud data. We cannot remotely wipe a device that is offline.',
    ]},
  ],
  bs: [
    {id: 'request', title: 'Pošaljite zahtjev za brisanje', paragraphs: [
      `Pišite na ${SUPPORT} s naslovom „Zahtjev za brisanje Stickr računa”. Navedite Google email povezan sa Stickrom ili referencu Stickr računa ako je imate. Možete koristiti dugme za nacrt emaila ispod ili bilo koju email uslugu. Ne morate ponovo instalirati aplikaciju da nas kontaktirate.`,
      'Zahtjevi se obrađuju ručno. Pregledamo ih, po potrebi potvrdimo vlasništvo i odgovorimo s narednim koracima i informacijama o izvršenju. Potvrđene zahtjeve rješavamo bez nepotrebnog odlaganja i u primjenjivim zakonskim rokovima. Nacrt nije poslan zahtjev dok sami ne pošaljete email.',
    ]},
    {id: 'verify', title: 'Potvrdite vlasništvo', paragraphs: [
      'Ako je Stickr instaliran, otvorite račun dodirom imena ili ikone oblaka. Odaberite Brisanje računa i potvrdite Zatraži brisanje. Time se zahtjev bilježi iz vaše autentificirane sesije, i za gosta i za Google račun. Zatim pošaljite nacrt emaila podršci s referencom računa.',
      'Ako više nemate aplikaciju, javite se s Google emaila povezanog sa Stickrom. Prije brisanja možemo poslati odgovor na povezanu adresu radi potvrde. Nikada ne šaljite Google lozinku, Firebase token za prijavu ili lične dokumente.',
      'Ime ili referenca računa sami nisu dokaz vlasništva. Ako ste izgubili nepovezanu instalaciju gosta, možda nećemo moći prepoznati ili potvrditi taj anonimni račun. Javite podršci informacije koje imate kako bismo razmotrili zahtjev.',
    ]},
    {id: 'removed', title: 'Šta se briše', paragraphs: [
      'Uklanjamo Stickr profil i ime, napredak svih kolekcija, starije zapise kolekcije, zahtjev za brisanje i Firebase Authentication račun.',
      'Brisanje utiče na sve uređaje i osobe koje koriste isti Stickr račun. Ne briše Google račun ni tuđe zasebne Stickr račune. Javite nam prije obrade ako želite povući zahtjev.',
    ]},
    {id: 'retained', title: 'Šta može ostati', paragraphs: [
      'Minimalna privatna referenca s prethodnim korisničkim ID-em, statusom i vremenom ostaje radi sprečavanja ponovnog kreiranja podataka iz starih sesija i dovršavanja prekinutih postupaka. Ne sadrži email, ime ni sadržaj kolekcije. Prepiska podrške može ostati koliko je potrebno za rješavanje i dokumentovanje zahtjeva te primjenjive obaveze.',
      'Sigurnosni zapisi i rezervne kopije pružalaca usluga prate njihove postupke, opisane u politici privatnosti. Brisanje ne znači trenutno uklanjanje svake rezervne kopije pružaoca.',
    ]},
    {id: 'device', title: 'Uklonite i lokalne kopije', paragraphs: [
      'Deinstalirajte Stickr ili obrišite pohranu aplikacije na svakom uređaju da uklonite preostale kopije kolekcije i stanje prijave. Sama deinstalacija ne šalje zahtjev za brisanje podataka u oblaku. Ne možemo daljinski obrisati uređaj bez veze.',
    ]},
  ],
};
