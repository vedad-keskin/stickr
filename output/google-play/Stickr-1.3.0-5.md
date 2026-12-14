# Stickr Google Play release 1.3.0

Prepared 14 December 2026 (Europe/Warsaw). Package `app.stickr`, version
`1.3.0`, version code `5`. A minor release adds three figurine collections.
Code 5 exceeds the highest known local export, 4. Play Console was not
checked; confirm this code exceeds every uploaded version before upload.

## Release name

```text
More Figurines and Fresh Branding - 1.3.0
```

## What's new

```text
<en-US>
New Kinder Joy DC, Harry Potter and Harry Potter Quidditch collections! Track figurines and accessories with offline pictures and copy missing codes and names. Enjoy refreshed collection covers, a new logo and clearer wording for stickers and figurines.
</en-US>
<sr>
Nove Kinder Joy DC, Harry Potter i Harry Potter Quidditch kolekcije! Pratite figurice i dodatke uz slike dostupne bez interneta i kopirajte šifre i nazive predmeta koji nedostaju. Osvežene naslovnice kolekcija, novi logo i jasniji tekstovi za sličice i figurice.
</sr>
<hr>
Nove Kinder Joy DC, Harry Potter i Harry Potter Quidditch kolekcije! Pratite figurice i dodatke uz slike dostupne bez interneta i kopirajte šifre i nazive predmeta koji nedostaju. Osvježene naslovnice kolekcija, novi logo i jasniji tekstovi za sličice i figurice.
</hr>
```

Each language is below 500 characters (en-US: 253, sr: 262, hr: 263).
Serbian uses Latin script. In-app languages remain English and Bosnian.

## Included changes and baseline

Compared against the actual exported `Stickr-1.2.0-4.aab` and its release record,
not just the latest commit. That bundle contains only World Cup, Panini World Cup
and One Piece catalogues; this one contains all six.

- New Kinder Joy DC heroes collection: 17 figurines and accessories.
- New Kinder Joy Harry Potter original collection: 24 figurines and accessories.
- New Kinder Joy Harry Potter Quidditch collection: 26 figurines and accessories.
- Reuse the direct figurine grid, offline bundled artwork, collected-state
  tracking and Copy Missing with item codes and names for the new collections.
- Refreshed collection covers and figurine artwork, including One Piece.
- Collection wording in shared screens and English/Bosnian messages; neutral
  shared icons/backgrounds while football album screens retain football styling.
- New app, launcher and splash logo: player in the centre, figurines on both
  sides and a white football on the front sticker pack.
- Existing collection IDs and item IDs are preserved. No progress-path or cache
  migration, account-provider change or new app dependency is introduced.

Built source: commit `f2c21c7857a70b504cf1834679de2088643e0e22`. The version bump and image-budget test correction
were included before the build. Store listing copy, feature graphics and the
support website were also refreshed locally; these require separate publication
and are not automatically deployed by uploading the AAB.

## Bundle and verification

Bundle: [Stickr-1.3.0-5.aab](Stickr-1.3.0-5.aab), 67,284,614 bytes.

SHA-256:

```text
963a7ebbd718dc5813b96057e1d45702c17bbe5a257be030ebc84a1dbea2e3cd
```

- `flutter pub get`: passed; existing dependency constraints retained.
- `flutter test --no-pub`: all **114 tests passed**, including updater lifecycle,
  collection persistence, new figurine catalogues and UI, and splash/credits
  installed-version checks. The previous 400 KiB combined image budget was
  outdated after the approved cover refresh; it is now 512 KiB per collection.
  The chosen artwork and the per-item 320-pixel limit are preserved.
- Splash and credits continue to use `PackageInfo.fromPlatform()`. Existing
  widget checks verify both use the supplied installed version. Actual bundle
  metadata is `1.3.0`/code `5`, matching `pubspec.yaml`; both installed
  version labels therefore follow this rebuilt package.
- `flutter analyze --no-pub --no-fatal-infos`: exit 0, no errors or warnings,
  **55 existing informational notices**. PowerShell wraps the analyzer summary
  in NativeCommandError metadata despite the successful native exit code.
- `flutter build appbundle --release --no-pub`: signed release build passed.
  Flutter reports existing future Kotlin/Gradle/plugin compatibility warnings;
  no toolchain migration is included.
- `python scripts/verify_play_release.py`: passed official bundletool validation,
  release identity, existing upload-certificate match, eight 64-bit native
  libraries, 16 KB alignment, listing limits and store-graphic dimensions.
- Verified build hash matches the exported copy. All six packaged catalogue
  JSON files, figurine images, collection covers and app logo match current source.

## Delivery

Prepared locally; **not uploaded or rolled out**. No real-device install or
Google Play update-delivery test was performed. Code selection is based on
local history rather than a Play Console query.

The current `database.rules` source allows all six collections. Live rules
were not inspected or published during this release preparation. Confirm the
rules for DC, Harry Potter and Quidditch are deployed before distributing
the release so their progress writes are accepted. Existing Firebase project,
Android package and upload key are retained.

Use **Open latest Play bundle.cmd** in the project root to select this export.

```text
explorer.exe /select,"C:\Users\Administrator\Desktop\Stickr\output\google-play\Stickr-1.3.0-5.aab"
```
