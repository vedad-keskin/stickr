# Stickr

A collection tracker for sticker albums and figurines, built with Flutter and Firebase.

## Release identity

- Public app name: **Stickr**.
- Dart package name: `stickr`; root widget: `StickrApp`; splash: `StickrSplash`.
- Android application ID: **`app.stickr`**, selected by the owner after Play
  reported `com.stickr.app` unavailable. Android namespace, activity and Firebase
  registration use this ID. Play availability is confirmed on upload.
- Approved logo master: [design/brand/stickr-master.png](design/brand/stickr-master.png).
  Use this exact 1254 x 1254 attached artwork, not an exploration variant.
- Master SHA-256: `AFEA4BDEB15801F29E10D85A58877C893211693FF2255F4451DEBD3DA68EB99E`.

The approved design uses a forest-green wrapper and shield, an orange player
card, cream borders, and a dark navy background. Reference colors sampled
from the raster are forest green `#145234`, orange `#EA750A`, cream `#FEE0A8`,
and navy `#020B22`; the artwork is the visual source of truth.

## First-release baseline

Current upload instructions, EN/BS listing text, Data safety draft and remaining
Console steps are in [the Google Play submission pack](docs/google-play-submission.md).

- Google Play / Android first, with the current English interface.
- Existing albums: World Cup 2026 (`wc2026`) and Panini World Cup 2026
  (`paniniwc2026`), plus the [One Piece Kinder Joy collection](docs/one-piece-collection.md)
  (`onepiece`). Content and artwork usage rights remain a release review task.
- Guest access uses Firebase Anonymous Authentication; Google sign-in is optional
  for recovery and simultaneous access from multiple devices.
- Keep the existing Firebase project and data. Changing the Android ID requires
  matching Firebase app configuration, not a new database or new user accounts.
- Username/password login and registration are discontinued by the owner's
  decision on 2026-12-11. Existing authenticated installations can connect Google;
  no bulk account/data deletion is part of this change.
- Intended audience is 13+; public support is nightfall.project.info@gmail.com.
  Guest/Google recovery and public privacy/deletion pages are implemented.
  Distribution countries and the final Console declarations still need review.

## Release sequence

1. Lock identity and approved artwork (recorded above).
2. Configure Android/Firebase identity (current ID `app.stickr`; the earlier
   `com.stickr.app` build was the one launched on the connected S24 Ultra).
3. Generate platform icons and update native/Flutter splash and auth branding
   (complete; launch sequence and system icon visually checked on Galaxy S21).
4. Audit app logic, offline synchronization, migrations, and regression checks
   (4A album/session isolation and 4B offline/migration fixes implemented;
   4C account/startup recovery implemented; restart/hardware verification
   and final device verification remain; 4D UI/data fixes implemented).
5. Complete account management, privacy, deletion, and backend readiness.
6. Configure release signing and build a verified Android App Bundle.
7. Prepare the store listing, declarations, and reviewer access.
8. Complete Play testing and any production-access requirements.
9. Submit, launch, and verify the published app.

Concept exports in `design/icon-concepts/` and `output/logo-concepts/` are
ignored by Git. The approved master in `design/brand/` remains versioned.

## Rename verification and compatibility

- Flutter/Dart, web, Windows, Linux, and macOS product names now use Stickr.
- The existing iOS app already displays Stickr. Its registered bundle ID
  `com.packvault.app` is retained with its matching Firebase iOS configuration;
  an iOS bundle-ID migration is outside this Android release step.
- Firebase project ID `pack-vault-be672` and database/storage URLs are unchanged.
  The retired `@packvault.local` login mapping is no longer used by the app.
- The current `app.stickr` Android registration uses the existing Firebase
  project. Both issued `google-services.json` copies, `lib/firebase_options.dart`
  and `firebase.json` use Firebase app ID
  `1:696407003370:android:bb8b907da221c785c04793`. Debug and upload certificate
  SHA-1/SHA-256 hashes are registered. All three Play signing certificates'
  SHA-1/SHA-256 fingerprints were registered on 2026-12-12; see the submission
  pack for values and device-verification status.
- Android ID change (2026-12-12): the previous Firebase Android registration is
  retained. Database paths/rules, Auth accounts, iOS and desktop IDs are unchanged.
  The new Android package installs separately: connect an old guest installation
  to Google before uninstalling it, then use the same Google account in the new
  app. Unlinked guest sessions/local caches do not move between packages.
  Rollback before publishing: restore the earlier Android namespace/activity,
  SDK configs, Firebase app IDs and identity checks together; keep cloud data.
- Run `flutter pub get`, `flutter test`, and `flutter analyze --no-fatal-infos`.
  The release-identity test rejects a mismatched Android/Firebase pair.
- Android build tools meet Flutter 3.50's minimums: Gradle 9.3.1, Android Gradle
  Plugin 9.1.1, Kotlin Gradle Plugin 2.4.10, and Java 17. The app uses the typed
  Android application extension and Kotlin compiler-options DSL. Legacy Kotlin
  compatibility remains enabled for `shared_preferences_android`; migrate the
  app and plugins before upgrading to Flutter versions that remove it.
- Development installations with the old Android package are separate from the
  new package. Sync collection progress before removing an old installation;
  signing in to the same Firebase account restores cloud-backed progress.
- Rollback: restore the pre-rename source/configuration together and run
  `flutter pub get`. Keep the existing Firebase apps, users, database records,
  and local-storage keys intact during this transition.

Verified on 2026-12-08:

- `flutter test --no-pub` passes the Android/Firebase identity and branding checks.
- `flutter analyze --no-pub --no-fatal-infos` reports no errors or warnings,
  with 43 pre-existing informational notices after updating splash color APIs.
- `flutter build apk --debug --no-pub` succeeds. APK metadata confirms package
  `com.stickr.app`, label Stickr, minimum API 24, and target/compile API 36.
- Installed and cold-launched on the connected Samsung S24 Ultra (SM-S928B,
  Android 17/API 37). Firebase initialization succeeded, the login screen opened,
  and the process remained running without an observed startup crash.
- The old `com.packvault.app` installation remains installed alongside Stickr.
- These were startup smoke tests; collection/synchronization flows still need
  the step-4 logic audit.

## Guest access and Google sign-in (2026-12-11)

- Welcome offers **Continue as guest** or **Continue with Google**. Initial
  guest creation requires internet; restored sessions reuse the installation's
  Firebase UID and the existing collection cache/offline queue.
- Album screen > Account connects Google to the current UID, preserving all
  albums. Guests cannot log out accidentally. Google users can sign out and
  sign back in on any number of devices; same-sticker conflicts keep the last
  server-accepted value.
- If Google already belongs to another UID, linking leaves the guest intact.
  Opening the existing Google collection requires an explicit warning and
  confirmation. Guest progress is not merged or copied; the old guest UID is
  left behind. Cancel/retry keeps the current collection.
- Firebase Anonymous and Google providers are enabled. Email/password sign-in
  is disabled. Android SHA-1 and SHA-256 fingerprints for this machine's debug
  key are registered, and both Android SDK config copies include Google OAuth.
- Before Play testing, register **Play Console > App integrity > App signing >
  App signing key certificate** SHA-1 and SHA-256 in the Firebase Android app.
  Register the release/upload key too if installing builds signed with it
  directly. Download the updated `google-services.json` after adding keys.
- Google native sign-in still needs a real Android device check. No Android
  device was attached during this change. iOS Google client/URL-scheme setup
  remains outside this Android release.
- Manual deletion requests and public privacy/deletion pages are implemented.
  Data safety draft answers are in the submission pack; final SDK classification
  and owner certification remain. Anonymous guest data is cloud-backed.
- Automated checks: `flutter test`; `flutter analyze --no-fatal-infos`;
  `flutter build apk --debug`. Auth tests cover UID preservation, restored
  sessions, collisions, cancellation, failures/retries and duplicate requests.
  UI checks cover guest controls and confirmation before collection switching.

## Usernames and account presentation (2026-12-11)

- Google users choose a Stickr username when their profile has no valid name;
  guests remain Guest. Account includes username editing. The app uses
  `users/{uid}/username`, not the Google display name, throughout collections.
- Names are 3–64 UTF-16 code units after trimming, support Unicode and interior
  spaces, and need not be unique. Controls and line separators are rejected.
  Firebase enforces canonical trimmed names, including Unicode whitespace.
- Confirmed names are cached per UID. Failed/slow lookups show retry rather
  than creating an empty profile. Cached names work offline; saves require
  server confirmation and show a retry message after eight seconds without it.
  Late responses cannot overwrite an edit or a different account's UI/cache.
- Account, username and startup recovery share the stadium background, cream
  Orbitron text, outlined panels and green actions. Dialog styling is shared.
- Username-only rules were published and read back after emulator verification;
  backups are in ignored `build/rules-before-username.json`. Existing isolation
  and collection validation rules are unchanged. The current CLI requires
  a `.json` rules filename for deployment: copy `database.rules` to a JSON file
  and reference it from a temporary config, as done in
  `build/firebase-username-deploy.json`.

## Logic hardening: step 4A

Implemented on 2026-12-09:

- Overview count loading no longer activates albums. Explicit album selection
  rejects delayed loads superseded by another selection or by logout/clear.
- Album navigation rejects repeated opens and obsolete refresh completions.
- Collection startup, cache reads, streams, and delayed toggles belong to a
  specific account/album session. Switching, logout, and disposal invalidate
  obsolete work; duplicate startup requests reuse the current startup.
- An empty collection snapshot clears stale state. Accepted cache saves retain
  their original account, album, and data snapshot while storage completes.
- Local collection caches load before migration checks. Existing Firebase disk
  persistence and local-storage keys are preserved; no data migration is run
  by this implementation step.
- Regression coverage: `flutter test --no-pub` includes delayed repository
  loads, empty albums, cache ownership, logout/re-login, account switching,
  disposal, duplicate startup, and a toggle interrupted by a session change.
- The offline and migration work following 4A is recorded below.

## Logic hardening: step 4B

Implemented and checked on 2026-12-10:

- New and sparse albums accept edits after the local cache read, even if no
  complete Firebase snapshot is available offline. Album editing and listeners
  no longer wait for legacy migration.
- Removed whole-album initialization/replacement. Each tap immediately changes
  the local display/cache and writes only that sticker's explicit boolean value.
  Firebase's existing persistent write queue handles temporary disconnection.
- Different-sticker edits from independent clients preserve each other. For the
  same sticker, the last write accepted by the server wins; this is server
  arrival order, not the time an offline user originally tapped.
- Legacy import uses a destination transaction to fill only missing entries.
  Existing values, including explicit false values, always win. Repeated imports
  are harmless, concurrent changes are retried, and the legacy source is retained.
  Transactions themselves are not persisted across restarts; source retention
  allows a later album start to retry an interrupted import safely.
- Rejected writes expose an accessible error in both collection screens instead
  of claiming an automatic retry. Firebase's rollback snapshot updates the local
  display/cache. Temporary offline writes remain queued rather than rejected.
- Rollback: revert the source changes together; storage keys and album paths are
  unchanged, and legacy data is retained. An old application version still has
  the earlier overwrite risk; retaining the source is not a reason to run that
  version against production data.

Verification:

- `flutter test --no-pub`: 23 tests pass, covering first offline edits, rapid
  toggles, rejection/rollback, session isolation and migration preservation.
- `flutter analyze --no-pub --no-fatal-infos`: no errors/warnings, with the same
  43 informational notices.
- An isolated Android test app imports the actual collection/datasource classes
  and uses the real Firebase SDK with a local demo database. Emulator checks
  passed for first offline edits, local SDK queue values, reconnect, two
  independent Firebase clients, same-sticker conflict ordering, repeated and
  concurrent imports, retained legacy source, and permission-denied rollback.
  Disposable probe files/logs are under ignored `build/sync_probe/` and
  `build/audit/`. Production Firebase configuration and user data were untouched.
- Pending: process-kill/restart persistence and verification on a physical phone.
  Automatic approval review rejected the emulator restart command without a
  specific reason. The S24 Ultra disconnected during both installation attempts;
  reconnect checks therefore used the emulator, not the phone. Two clients in
  the emulator are not a substitute for two physical devices and live auth rules.

## Logic hardening: step 4C

Implemented and checked on 2026-12-10:

- Account creation/sign-in success is separate from profile synchronization.
  A queued or rejected username write no longer blocks entry or reports that a
  successfully created account failed. Profile errors expose a retry on the
  album screen, using the same UID without registering another account.
- Login and restored sessions recover a missing profile from the cached name
  or compatible account email. Profile completion writes only the username
  child, preserving existing album progress on retries.
- Username reads, local cache writes and profile completion retain their session
  ownership. Logout, re-login (even to the same UID), and disposal invalidate
  obsolete responses. Keyboard/button submissions share one in-flight auth
  operation; a login superseded by logout cannot restore a signed-in session.
- Startup failure renders an independent error screen before any Firebase-backed
  provider is accessed, with a Retry button that restarts initialization. Album
  asset loading is covered by the startup error path too. Startup checks mounted
  state before provider access/navigation after awaits. Initialization failure
  is no longer labelled as ordinary loss of internet access.
- Account UIDs, profile/album storage paths, username cache keys and the
  `@packvault.local` sign-in mapping remain compatible.

Verification:

- `flutter test --no-pub`: 35 tests pass. New regressions exercise partial
  registration, queued profile writes, profile retry/restoration, stale names
  across account/same-UID sessions, duplicate submissions, logout during login,
  child-only profile writes, initialization failure/retry without a Firebase app,
  success routing, and disposal during startup.
- `flutter analyze --no-pub --no-fatal-infos`: no errors/warnings and 43
  informational notices. `flutter build apk --debug --no-pub` succeeds with
  the previously recorded Android toolchain compatibility warnings.
- Auth tests use the real service with fake Firebase Auth/database boundaries;
  startup tests inject initialization outcomes into the actual app/splash widgets.
  No live Firebase account was created or changed. Native auth/network testing
  and the previously pending 4B hardware/restart checks remain release gates.

## Logic hardening: step 4D

Implemented on 2026-12-10:

- The album overview displays saved counts first, then refreshes against Firebase
  without opening/switching albums. Pull to refresh, returning
  from an album, and resuming the overview request fresh data. Failed/stalled
  reads fall back to saved counts; reads are bounded to eight seconds. Late
  results cannot replace an active album's accepted edits or update disposed UI.
- Offline editing remains available without waiting for a complete collection.
  Missing-list export has a separate readiness check: the correct album must
  have a confirmed whole-collection view, legacy import must have finished, and
  no sync error may be outstanding. Completeness is saved per account/album in
  local metadata, preserving the existing sticker cache and Firebase schema.
  Older caches remain editable but require a complete load before first export.
- Copy Missing uses a stable snapshot in album order, awaits clipboard success,
  and reports a clipboard failure accurately. Leaving the screen during the
  clipboard operation does not access a disposed context.
- Long existing usernames truncate within available space on both headers.
  Copy Missing stays beside the username with compact text, shortening to Copy
  on narrow screens or at enlarged text sizes. No account name is changed.
- The home loading strip reserves its height when idle, keeping albums in the
  same position before/after refresh. Logout uses a branded confirmation dialog;
  cancel preserves the session, and sign-out failure preserves the collection.
- Sticker tiles expose one accessible button with the sticker ID/name, a tap
  action, and toggled collected/uncollected state. Existing tap animations and
  collection behavior are preserved.

Verification:

- `flutter test --no-pub`: 49 tests pass. New checks cover remote/empty/offline
  overview refresh, timeout/late results, export readiness across sessions and
  migration, actual clipboard contents/failures, disposal during async work,
  long names at 360 logical pixels and 2x text, and accessibility-action toggling.
  Follow-up checks cover inline/compact copy, stable loading layout, and logout
  cancellation/confirmation/failure.
- Analysis reports no errors/warnings and 44 informational notices (including
  the Flutter material deprecation in the new UI test). The Android debug APK
  builds successfully with the existing toolchain compatibility warnings.
- Widget tests share an offline font fixture using the SDK font; they verify
  behavior and overflow, not production-font pixel matching or spoken TalkBack
  output. Physical-device TalkBack/visual checks, native auth/network checks,
  restart persistence, and the full two-device release matrix remain pending.
- No production accounts or collections were modified during verification.

## Backend security: step 5A

Audited and implemented locally on 2026-12-11. `database.rules` now contains the
tested validation rules. The owner-supplied previous rules remain embedded in
the audit as a comparison baseline. Independent live retrieval was unavailable
(permission errors); no production rules, accounts or collections were changed.

- Local tests with two Firebase Auth emulator accounts confirmed account
  isolation: unsigned access, cross-account reads/writes/deletes, parent reads,
  parent replacement and mixed-account atomic updates are denied.
- The previous rules allowed all tested malformed own-account writes, including
  boolean/object/blank usernames, non-boolean sticker values, scalar records,
  unexpected profile fields and unsupported albums. UID isolation alone does
  not validate data.
- `database.rules` rejects all 155 tested invalid writes, preserves normal writes and legacy cards,
  and allows missing-profile recovery without losing existing stickers.
  Both rule sets ran 189 scenarios each, plus profile-recovery checks. Tests write
  all 432 + 992 bundled sticker IDs and reject invalid prefixes, ranges, leading
  zeros, cross-album IDs and attempts through parent/atomic writes.
- Username setup now validates 3–64 trimmed characters in the app and canonical
  values in Firebase, with Unicode support and rejection of control characters
  and line separators (see the current username section above). The original
  registration flow has been retired. Own-data deletion stays allowed;
  Firebase skips `.validate` for deleted values. New albums require a rules
  update. Legacy cards accept only IDs 1 through 432. The importer skips unknown
  source IDs (including the zero index) while retaining the original legacy data
  and newer target states. Existing live records were not inspected or cleaned;
  invalid target records may need repair before a full-record write succeeds.
- Publishing is manual: copy all of `database.rules` into Firebase Realtime
  Database > Rules, then Publish. Keep the previous rules for rollback. Existing
  malformed records may require repair before further writes are accepted.
  `docs/security/database.rules.proposed.json` is the original proposal snapshot;
  `database.rules` is the source of truth. No deploy command is part of this audit.

Re-run locally with Node 18+, Firebase CLI and a compatible Java runtime
(current Firebase CLI requires Java 21). From the repository root, start the
isolated demo emulators in one terminal:

```powershell
firebase.cmd emulators:start --only "auth,database" --project demo-stickr-security-audit --config firebase.audit.json
```

Then, in another terminal:

```powershell
node scripts/audit_database_rules.cjs
```

The script uses only loopback addresses and the demo namespace. It replaces
fixtures/rules there, creates two disposable emulated accounts, and saves
token-free results under ignored `build/audit/step5a-security-results.json`.
Baseline validation gaps are reproduced intentionally; current-rule
validation regressions, isolation failures and normal-flow failures fail the
run. This audit used the cached Database emulator v4.11.2 with Java 17, started
directly, and the Firebase CLI Auth emulator; re-run against the current
emulators before publishing. Focused Flutter checks cover the registration
boundaries, longer existing-account sign-in, valid legacy import, unknown IDs,
retry/concurrent-update preservation and the translated validation message.

References: [Realtime Database rule conditions and validation](https://firebase.google.com/docs/database/security/rules-conditions),
[rule scope and cascading permissions](https://firebase.google.com/docs/database/security/core-syntax).

## Branding assets

- `assets/logo.png` is an exact copy of the approved master. Splash, login,
  and registration screens use it with an accessible label.
- Regenerate derived assets on Windows with
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/generate_brand_assets.ps1`.
  The script uses Windows image tooling and the installed `flutter_launcher_icons`.
- Generated assets cover Android legacy/adaptive/themed icons, Android native
  splash artwork, iOS icons and launch images, web/favicon/maskable icons,
  Windows ICO, and macOS icons. Linux loads the bundled logo for its GTK window.
- Native Android light/dark launch themes, Android 12+ splash themes, iOS launch
  background, and the web manifest use brand navy `#020B22`. The Flutter splash
  uses the approved forest-green, orange, and cream accents.
- The Play listing icon is `design/brand/stickr-play-icon.png` (512 x 512).
- The Android debug APK was installed and visually checked on the owner-approved
  Galaxy S21 (SM-G991B): native splash, animated Flutter splash, and system icon
  show the new crest without visible clipping. The existing signed-in session
  returned to the album screen. Screenshots are under `build/branding-check/`.
- iOS/macOS/Windows assets were generated and native resource XML was checked;
  platform runtime checks beyond Android remain for their respective releases.
