# Stickr Google Play release 1.2.0

Prepared 13 December 2026 (Europe/Warsaw). Package `app.stickr`, version
`1.2.0`, version code `4`. New functionality warrants a minor release.
Code 4 exceeds known local exports (highest: 3); Play Console was not checked.
Confirm it exceeds every uploaded code before uploading.

## Release name

```text
One Piece Figurine Collection - 1.2.0
```

## What's new

```text
<en-US>
New: Kinder Joy One Piece Funko Pop collection! Track all 23 figures and accessories with pictures available offline. Tap to mark items collected and copy your missing items with their codes and names. Enjoy a dedicated figurine grid and refreshed collection cards.
</en-US>
<sr>
Novo: Kinder Joy One Piece Funko Pop kolekcija! Pratite sve 23 figurice i dodatke uz slike dostupne bez interneta. Dodirom označite sakupljene predmete i kopirajte spisak onih koji nedostaju, sa šiframa i nazivima. Uživajte u posebnom prikazu figurica i osveženim karticama kolekcija.
</sr>
<hr>
Novo: Kinder Joy One Piece Funko Pop kolekcija! Pratite sve 23 figurice i dodatke uz slike dostupne bez interneta. Dodirom označite sakupljene predmete i kopirajte popis onih koji nedostaju, sa šiframa i nazivima. Uživajte u posebnom prikazu figurica i osvježenim karticama kolekcija.
</hr>
```

Each language is below 500 characters. Serbian uses Latin script. In-app locales
remain English/Bosnian; these are store release-note translations.

## Included changes and baseline

Compared with the previous local release record `Stickr-1.1.0-3.md`:

- New 23-item Kinder Joy One Piece Funko Pop collection, including accessories.
- Direct scrolling figurine grid, bundled offline pictures, collected states,
  and Copy Missing with codes and names.
- Figurine cards show #code and name above the image and a checkmark below.
  The image glow and extra collection heading/instructions were removed.
- User-selected collection cover and updated home title, My Collections.
- Firebase rules allow only the 23 supported One Piece IDs with boolean values.

Source: HEAD `be73f9be9bed303ee5d46904d4515720c858b7b9` plus working-tree changes,
including the new collection, visual refinements and version bump. The previous
release record establishes the baseline; no latest-commit assumption is used.

## Bundle and verification

Bundle: [Stickr-1.2.0-4.aab](Stickr-1.2.0-4.aab), 65,424,526 bytes.

SHA-256:

```text
e151bc5e101f2d84c32894a802e70dc4ed186bc79b98488c4168d3599ceba8ad
```

- `flutter pub get`: passed; existing dependency constraints retained.
- `flutter test --no-pub`: all 102 tests passed, including splash/credits version
  display and figurine UI checks. Splash and credits use PackageInfo; the built
  version is 1.2.0/code 4, matching pubspec and the intended installed display.
- Analyzer: 55 existing informational notices, no errors/warnings. PowerShell
  reported a nonzero native-command result despite `--no-fatal-infos`; not
  recorded as a clean analyzer exit.
- Signed release AAB built successfully. Existing Gradle/AGP/Kotlin future
  compatibility warnings remain.
- `verify_play_release.py`: passed official bundletool validation, existing
  upload certificate, release identity, eight 64-bit libraries, 16 KB alignment,
  listing limits and store graphic dimensions. Actual version/code match pubspec.
- Earlier local Firebase audit: 235 current-rule cases passed. Live Firebase
  rules were not inspected or published during this release preparation.

## Delivery

Prepared locally; not uploaded or rolled out. Real-device Play update delivery
is unverified. Confirm the updated `database.rules` are published before shipping
so One Piece collection writes are accepted. Existing Firebase identity, Android
package and upload key are retained.

Use **Open latest Play bundle.cmd** in the project root to select this export.

```text
explorer.exe /select,"C:\Users\Administrator\Desktop\Stickr\output\google-play\Stickr-1.2.0-4.aab"
```
