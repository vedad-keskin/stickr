# Stickr data inventory — 12 December 2026

Source/configuration inventory for the privacy pages and later Play Data safety.
No private collection records were needed. Final Console answers still need the
runtime network/SDK classification review and audience declarations. Release
dependency and merged-manifest inspection was completed on 12 December 2026;
see [the submission pack](google-play-submission.md) for draft Console answers.

## Cloud records owned by the app

- `users/{uid}/username`: chosen display name, used throughout collection headers.
- `users/{uid}/albums/{albumId}/{stickerId}`: collected/not-collected booleans.
  The existing path names also cover figurine collections; no storage migration
  is required for the broader collection wording.
- `users/{uid}/cards`: retained legacy source for conservative imports.
- Firebase Authentication: anonymous UID for guests; optional Google identity
  and basic profile, including email/name/photo URL where provided. No current
  password-registration UI. Legacy Auth users are not automatically bulk-deleted.
- `deletionRequests/{uid}/requestedAt`: immutable authenticated request time,
  readable only by that owner and administrators.
- `deletedAccounts/{uid}`: private former UID, status and time used to block
  recreation and recover interrupted deletion work.

Purposes: account management, collection synchronisation, security and deletion
fulfilment. All devices/people signed into the same account share its collection.

## Device data and explicit actions

`AuthService` caches `username_{uid}`. `CollectionService` stores
`stickers_{uid}_{album}` and completeness flags in SharedPreferences.
`LanguageService` stores `stickr.language`. Firebase keeps authentication state
and a 10 MB persistent database cache with pending updates. OS backups may also
depend on the device/platform settings.

Manual collection ordering stores album IDs in `album_order_{uid}` in
SharedPreferences, separately for each account on the device. This preference
is not written to Firebase or synced through Google sign-in.

The Android updater also stores `playUpdatePromptAt.<versionCode>` locally to
limit repeat consent prompts for the same release. These timestamps are not
written to Firebase.

Copy Missing writes a user-requested list to the clipboard; it does not read the
clipboard for tracking. Artwork and catalogue data are bundled. Debug messages
report local sync/startup errors; no remote app log/crash collector was found.

## Providers and network processing

- Added 13 December 2026: Google's Play In-App Update library 2.1.0 queries the
  Play Store for eligible updates and handles consent, download and installation.
  Google's SDK disclosure lists device metadata, application version and the
  installed modules/asset packs for availability and update-size calculations.
  Data is encrypted; Google's disclosure states no third-party transfer and a
  fixed retention period. This is additional SDK processing to review for the
  next release's Data safety answers, not an app analytics integration. See
  [Google's disclosure](https://developer.android.com/guide/playcore/in-app-updates#data-safety).
- Firebase Core initialises services. Authentication and Realtime Database
  exchange identifiers, account/collection data and credentials. They also
  process IP addresses and user agents for operation/security. Guest access does
  not mean "no data collected". Provider references:
  https://firebase.google.com/support/privacy and
  https://firebase.google.com/docs/android/play-data-disclosure.
- The configured database is Europe-west. Firebase states Auth processing is
  US-based; do not promise all personal data stays in Europe.
- `google_sign_in` obtains a Google identity token for Firebase sign-in/linking.
  Stickr does not receive the Google password.
- `google_fonts` is used by the app; no font files were bundled in it in this
  review. Uncached fonts may be downloaded from Google. The new website bundles
  its own Orbitron/Inter fonts and their OFL licences.
- No ads, Firebase Analytics or Crashlytics integration was found. The source
  manifest requests Internet, not location, camera, contacts or microphone.
  The resolved release classpath also contains no Firebase Performance,
  Messaging, Installations or advertising SDK. Auth is 24.0.1, Database 22.0.1
  and Firebase Common 22.0.1. Credential Manager 1.6.0 and Google ID 1.2.0
  implement the Google flow. Dependency presence alone is not collection proof.
- The signed AAB's merged manifest additionally requests ACCESS_NETWORK_STATE,
  USE_BIOMETRIC, USE_FINGERPRINT, READ_GSERVICES and the app's signature-only
  dynamic receiver permission. Biometric permissions originate in AndroidX
  Biometric; READ_GSERVICES comes from Firebase Auth's transitive reCAPTCHA SDK.
  No app biometric/phone-auth/reCAPTCHA Enterprise flow is invoked in the source.
  No AD_ID, location, camera, microphone or contacts permission is present.
- `url_launcher` opens browser pages and user-chosen email drafts. It never sends
  email. No UID or email is attached to a public website URL.

## Website and support

`stickr_web` is static pre-rendered Angular for manual Vercel hosting. It contains
no Firebase SDK, admin endpoint, analytics script, tracking cookie or external
contact form. Vercel processes normal request/technical information under its
hosting policies, so do not claim the host receives no information.

Support mail is received at nightfall.project.info@gmail.com and processed by the
publisher and email providers. Opening a draft is not sending it. The app can
record an authenticated request even when the user cannot open an email client.

## Retention/deletion

There is no automatic inactive-guest cleanup schedule. Cloud records remain
until deleted. The operator workflow blocks writes, removes profile/current and
legacy collections, deletes Auth last and retains the minimal security marker.
It can resume after interruption. Support correspondence stays only as needed
to resolve/document the request and meet applicable obligations.

Users should clear app storage/uninstall on each device for remaining local
copies. No remote wipe of disconnected phones is claimed. Provider logs/backups
follow provider schedules; Firebase documents up to 180 days for deleted Auth
data to leave live/backup systems.

## Release decisions

- Public origin: https://stickrweb.vercel.app/. The app uses this by default.
  Play Console privacy URL: https://stickrweb.vercel.app/privacy; deletion URL:
  https://stickrweb.vercel.app/delete-account. Check external browser navigation
  on a device with the updated app before release.
- Publisher chose a 13+ audience for this release, excluding under-13s from the
  intended audience. For all people aged 13 and over, the corresponding Play
  Console target groups are 13–15, 16–17 and 18+. Distribution countries still
  need selection. Content rating is a separate questionnaire, not this setting.
- There is no age screening or parental consent flow; the policy does not claim
  either. Google evaluates the actual design, content and store listing when
  assessing the audience. Keep those consistent with the 13+ audience. Local
  definitions of children can differ; 13+ is not a universal exemption from
  child-privacy obligations. Reassess safeguards before targeting younger users.
- Final runtime SDK/network classification and owner review of Data safety.
  No Android device was connected during the final release check. Do not
  substitute dependency absence for a complete network audit.
- Support-inbox/request-queue review and mailbox-verification routine.
- Content and artwork usage rights.

Primary references reviewed 11 December 2026:
https://support.google.com/googleplay/android-developer/answer/9893335?hl=en
https://support.google.com/googleplay/android-developer/answer/9867159?hl=en
