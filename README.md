# Stickr

A football sticker album collection tracker built with Flutter and Firebase.

## Release identity

- Public app name: **Stickr**.
- Dart package name for the rename step: `stickr` (currently `pack_vault`).
- Final Android application ID: **`com.stickr.app`**. The owner confirmed that
  this app has never been uploaded to Google Play. Apply the ID and register
  the matching Firebase Android app during the rename step, before any upload.
- Approved logo master: [design/brand/stickr-master.png](design/brand/stickr-master.png).
  Use this exact 1254 x 1254 attached artwork, not an exploration variant.
- Master SHA-256: `AFEA4BDEB15801F29E10D85A58877C893211693FF2255F4451DEBD3DA68EB99E`.

The approved design uses a forest-green wrapper and shield, an orange player
card, cream borders, and a dark navy background. Reference colors sampled
from the raster are forest green `#145234`, orange `#EA750A`, cream `#FEE0A8`,
and navy `#020B22`; the artwork is the visual source of truth.

## First-release baseline

- Google Play / Android first, with the current English interface.
- Existing albums: World Cup 2026 (`wc2026`) and Panini World Cup 2026
  (`paniniwc2026`). Content and artwork usage rights remain a release review task.
- Preserve existing accounts, user IDs, album IDs, and collection progress.
- Keep the existing Firebase project and data. Changing the Android ID requires
  matching Firebase app configuration, not a new database or new user accounts.
- Preserve compatibility with the current `@packvault.local` login mapping until
  a tested account migration is explicitly implemented.
- Confirm distribution countries, target audience, support contact, and account
  recovery approach before completing the store setup.

## Release sequence

1. Lock identity and approved artwork (recorded above).
2. Rename the application and configure `com.stickr.app` in Android/Firebase.
3. Generate platform icons and update native/Flutter splash and auth branding.
4. Audit app logic, offline synchronization, migrations, and regression checks.
5. Complete account management, privacy, deletion, and backend readiness.
6. Configure release signing and build a verified Android App Bundle.
7. Prepare the store listing, declarations, and reviewer access.
8. Complete Play testing and any production-access requirements.
9. Submit, launch, and verify the published app.

Concept exports in `design/icon-concepts/` and `output/logo-concepts/` are
ignored by Git. The approved master in `design/brand/` remains versioned.
