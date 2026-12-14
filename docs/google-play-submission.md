# Stickr: Google Play submission pack

For repeat releases, give Codex [google-play-release.md](google-play-release.md).
It covers version selection, signed bundles, splash and credits, translations,
and the **Open latest Play bundle.cmd** Explorer shortcut in the project root.

Updater addition (13 December 2026): subsequent builds integrate Google's Play
In-App Update library 2.1.0. Review its device metadata, app version and installed
module/asset-pack processing against the next release's Data safety answers;
see [the updated inventory](privacy-inventory.md). The historical bundle and
validation results below describe the earlier submission build.

Prepared 12 December 2026. This is a preparation pack, not a submission receipt.
The Android package is now `app.stickr`, selected after `com.stickr.app` was
reported unavailable. Confirm availability with the first accepted Play upload.

## Create the app in Play Console first

Open https://play.google.com/console/ and create an app, or use your existing
Stickr draft if it has no accepted artifact bound to a different package:

- Store listing title: **Stickr: Collection Tracker** (English) or
  **Stickr: Moje kolekcije** (Bosnian). The installed app remains **Stickr**.
- Default language: **English (United States), en-US**.
- Type: **App**, not Game. Review the store category for the broader collecting
  focus; the previous Sports suggestion reflected the football-only positioning.
- Package/application ID in the bundle: **app.stickr**.
- Suggested pricing: **Free**; no billing, purchases or subscriptions are implemented.
- Developer/publisher: **Nightfall Studio**. Keep the legal developer identity
  shown by Google accurate; the studio name does not replace account verification.
- Public support email: **nightfall.project.info@gmail.com**.
- Website: **https://stickrweb.vercel.app/**.
- Privacy policy: **https://stickrweb.vercel.app/privacy**.
- Account deletion: **https://stickrweb.vercel.app/delete-account**.
- Choose distribution countries deliberately. They have not been confirmed.
- Read and accept the required legal declarations yourself.

Use the first bundle on an **internal testing** track and let Google generate the
Play app signing key. Do not upload a debug APK or reuse the local debug key.

## Bundle and signing

Bundle: `build/app/outputs/bundle/release/app-release.aab`.
Version: **1.0.2**, version code **1**. Increase the code for the next upload.
Target API **36**, minimum API **24**. Release signing uses the existing upload
keystore and no longer silently falls back to the debug key.

Verified: official bundletool validation, upload-certificate match, all eight
64-bit ELF libraries' segment alignment and 16 KB bundle packaging, listing
character limits and store-graphic dimensions. All **84 Flutter tests** pass.
Bundle SHA-256:
`a4955840ddbf92986e859b194905c8515af5bc43faf53d9a1cd922adf5da4fed`.
Re-run after any rebuild with `python scripts/verify_play_release.py` (Java and
the official bundletool JAR in `build/` are required). Build with
`flutter build appbundle --release --no-pub`.

Back up **both** `android/upload-keystore.jks` and `android/key.properties` in a
secure password manager or encrypted offline backup. They are Git-ignored. Do
not send them in chat, commit them, or place them in the public website.

Upload certificate (public metadata, not a password):

- SHA-1: `19:7F:D2:88:F0:13:01:D5:F5:2E:D2:15:24:B3:E7:00:4C:60:D2:0E`
- SHA-256: `8F:7B:91:B5:22:69:0F:33:9C:52:07:0C:1B:28:FF:CA:60:91:8A:15:78:4A:C2:30:49:1F:D3:58:22:2F:72:E8`

After the first upload, find **Protected with Play > Play Store protection >
Manage Play app signing** and copy the
**app signing certificate** SHA-1 and SHA-256. These are different from the
upload certificate. Add them to Firebase's Android app `app.stickr` in
project `pack-vault-be672`, then refresh the Android SDK configuration if needed.
The upload certificate is also registered for directly installed release builds.
The new Firebase Android app ID is
`1:696407003370:android:bb8b907da221c785c04793`; use this registration when adding
Play certificates. The previous registration is retained for existing installs.
The issued SDK JSON can include both registrations; Gradle selects `app.stickr`.
Test Google sign-in using an app installed from the Play internal-testing link.
Internal app sharing can use another certificate; use the correct certificate
for the actual distribution path.

### Play sign-in certificate fix (12 December 2026)

The closed-testing build showed “Google sign-in was canceled” after choosing an
account. Firebase previously held only the debug/upload fingerprints, leaving
the Play signing certificates unregistered. All six owner-supplied Play
fingerprints have now been registered and read back successfully for `app.stickr`:

- SHA-1: `B5:D4:C3:15:59:28:14:BD:24:A7:C8:E6:D8:6F:9A:7F:80:6E:F5:BE`
- SHA-1: `67:19:E2:1E:53:CB:D2:4E:B8:17:96:A4:49:0B:23:DB:0D:38:80:46`
- SHA-1: `96:35:53:74:F5:03:1E:C6:6F:66:9E:A5:35:7C:8A:DA:05:12:00:41`
- SHA-256: `61:9C:75:4D:6F:42:66:CE:B2:6A:D8:77:1A:A1:93:DC:85:C5:18:DC:16:14:35:80:21:04:34:92:2A:1E:C5:A2`
- SHA-256: `D2:7A:3B:7D:79:B3:A5:28:F3:4E:91:91:C4:86:80:5B:10:79:77:14:0A:93:D1:C6:F5:DE:F0:F9:F1:3F:99:BE`
- SHA-256: `2C:0C:D3:AB:4B:74:4C:7F:6D:B4:6A:5A:AC:5A:A0:D0:12:02:91:2B:E7:0F:F9:60:E5:EA:6E:58:4F:EA:1A:7F`

These cover the three Play signing certificates used by the quantum-ready
configuration and older devices. The existing debug/upload registrations remain.
Firebase's issued SDK config now includes the corresponding Android OAuth
clients. Both JSON copies were refreshed; the project, Firebase app ID, API key
and compiled web OAuth client ID were verified unchanged. The identity check
passes. No database-rule or authentication-code change was made. A new app
upload is not needed for this server-side certificate registration; retry the
existing Play installation. Device confirmation is still pending.

When signing keys change, copy **all certificate fingerprints**, including
previous keys. Registering just the upload key or just the new hybrid keys is
insufficient for the other distribution/device signing paths. See
[Google's signing guidance](https://support.google.com/googleplay/android-developer/answer/9842756?hl=en).

## Store listing text and graphics

Copy the `title`, `shortDescription`, `fullDescription` and `releaseNotes`
values from [google-play-listing.json](google-play-listing.json), or use the
[copyable English and Bosnian fields](google-play-listing-copy.md). It includes
English and optional Bosnian. The text describes the current functionality;
it does not claim trading, duplicate quantities or official affiliation.

- Store icon: `design/brand/stickr-play-icon.png` (512 × 512).
- Feature graphic: `design/brand/stickr-play-feature.png` (English, 1024 × 500)
  or `design/brand/stickr-play-feature-bs.png` (Bosnian, 1024 × 500).
- Still needed: at least **two genuine phone screenshots** of the current app.
  Suggested views: collection overview, a figurine grid and a sticker page.
  Capture them from the tested build with realistic progress; omit personal
  email addresses and do not create fake product screens.
- No promotional video is required for this preparation pack.

## App content answers

These describe the current source/build. Match the exact wording shown by the
Console rather than accepting every declaration automatically.

- Ads: **No**. No advertising integration or paid placements are implemented.
- Advertising ID: **Not used**; the merged release manifest has no AD_ID permission.
- Target age groups: **13–15, 16–17, 18+**, matching the owner's 13+ audience.
  Do not select under-13 groups or claim a Families certification. Content
  ratings are separate and generated from the questionnaire.
- Content rating contact: **nightfall.project.info@gmail.com**. The app is a
  collection utility: no implemented violence, sexual content, gambling,
  purchases, public chat, public user-generated posts or user-to-user marketplace.
  Describe the bundled football images accurately if the form asks about them.
  Do not enter a guessed PEGI/ESRB rating.
- News/magazine, government affiliation, health features, financial features,
  loans, crypto and real-money gambling: **No**, where these questions apply.
- App is not a browser or search engine and has no generative-AI feature.
- No SMS/call-log, background location, camera, microphone, photo-library or
  contacts functionality is implemented. The release manifest additionally
  contains network-state, Credential Manager biometric/fingerprint,
  READ_GSERVICES and signature-protected receiver permissions from dependencies.
  A declared permission does not mean Stickr collects biometric templates.

## Reviewer access: copy into the instructions field

> Stickr can be reviewed without a developer-issued username or password.
> On a fresh installation, connect to the internet and choose Continue as guest.
> Open a collection. Sticker albums have categories and pages; figurine sets
> open directly in an image grid. Tap items to mark them collected or missing.
> Progress totals update as items are changed. Copy Missing copies missing
> sticker numbers or figurine codes and names. Tap the name or cloud icon
> to open Account, where Privacy policy and Account deletion are available.
> Google connection is optional for access to the same collection on another
> device. Google-connected users choose a Stickr username. No paid membership,
> invitation, location restriction or purchase is needed. Account deletion is
> requested in-app and fulfilled manually by Nightfall Studio; it is not an
> immediate automatic deletion.

Declare the optional Google-protected functionality in the access/sign-in
section instead of claiming that every feature is unauthenticated. The guest
route covers collection functionality; it does not bypass Google-connected
profile/sync review. If Google requests reusable credentials to inspect that
flow, provide a dedicated reviewer account through the secure Console fields,
never a personal Google account. No such reviewer credential has been prepared.

## Data safety: draft answers from the inventory

Does the app collect user data? **Yes**. Guest mode creates a Firebase account
and stores collection data in the cloud. Do not declare “no data collected.”

Encryption in transit: **Yes**, for the configured Firebase/Google HTTPS and
secure database connections. This is not an end-to-end encryption claim.
Independent security review / MASA certification: **No**.

Account creation methods: **OAuth** (Google). Guest accounts are also created
automatically; describe anonymous access under an “other” option if offered.
Do not select username/password: the chosen username is a display name.

Account and data deletion: **Yes**, by request. Use
**https://stickrweb.vercel.app/delete-account**. Requesting selected data deletion
without deleting an account is **not offered as a separate implemented flow**;
do not claim that option. No automatic inactive-account deletion is scheduled.

Suggested per-type entries:

- **Personal info > User IDs**: collected, required, not ephemeral. Firebase UID
  exists even for guests; chosen usernames and Google-linked account identifiers
  also belong to this flow. Purposes: functionality, account management, security
  and deletion compliance.
- **Personal info > Name**: collected, optional, not ephemeral. Google can provide
  a display name. Purpose: account management. Guest access needs no name.
- **Personal info > Email address**: collected, optional, not ephemeral. Received
  when Google is linked; also used for user-initiated support. Purposes: account
  management and support/functionality.
- **Personal info > Other info**: collected, optional, not ephemeral, for the
  Google profile-photo URL retained with the Auth profile. Purpose: account
  management. Stickr does not request a photo library, upload photos or fetch
  the profile-photo image itself. Recheck how the Console classifies that URL.
- **App activity > Other actions**: collected, required, not ephemeral. Item
  collection choices and the authenticated deletion-request timestamp are
  persisted under the UID. Purposes: functionality, account management and
  deletion compliance. These are not an advertising analytics event stream.

For these flows, **not shared** is the draft selection where Firebase acts as
the publisher's service provider and Google sign-in is initiated by the user,
under the applicable Play sharing exceptions. This does not mean no provider
receives data. Reconfirm the provider terms and any independently used SDK data
before certifying the form.

Do not infer extra data categories from the dependency names alone. Release
dependencies contain Firebase Auth 24.0.1, Database 22.0.1, Common 22.0.1,
Credential Manager 1.6.0, Google ID 1.2.0 and Play services Auth 22.0.0. No
Firebase Analytics, Crashlytics, Performance, Messaging, Installations or ads
SDK is resolved in this app's release classpath.

Firebase receives IP addresses and user agents for service operation/security.
The app does not use them to determine location. Google Fonts can download
uncached fonts. **Final SDK data classification and runtime network verification
remain open**, especially any device identifiers, diagnostics or provider-owned
telemetry. No connected Android device was available for that review. The
entries above are a draft, not a certified “none” for all other categories.
Do not blindly mark Photos, Location or Device IDs just because a permission or
provider exists, and do not blindly mark them absent without reviewing behavior.

No store-ready Data safety CSV is invented here. Export the current template
from Play Console after creating the app; answers can then be mapped to its
current schema, including the supported Data safety API if desired.

## Manual deletion operations

Review the support inbox **and** authenticated request queue regularly, even
when no email accompanies a request. Use the ownership checks and retry-safe
procedure in [account-deletion.md](account-deletion.md). Do not run deletion
commands on a real user's account merely to demonstrate submission readiness.

## What CLI/API can and cannot do

**Not currently connected:** the two Firebase CLI logins do not contain the
Android Publisher OAuth scope, and no application-default service-account
credential path is configured. Firebase project ownership is not Play access.

The first app creation and initial artifact upload use Play Console. Once the
app exists and has its initial upload, authorized API access can update listing
text/images, upload later bundles, manage tracks/releases and write Data safety
responses. Legal consents and initial publishing still need the Console.

For automation later:

1. Enable Google Play Android Developer API in a Google Cloud project.
2. Create a dedicated service account, or use a suitable authorized OAuth client.
3. In Play Console Users and permissions, grant that identity access to **this
   app** with the listing/testing permissions needed. Add production permissions
   only when production release work is intended.
4. Keep credentials outside Git and the website. Give the agent a local secure
   credential-file path rather than pasting a private key into chat.
5. Validate a draft/internal release before production submission.

No Play app, service account or production release was created by this task.

## Remaining gates before production

- Create the app, complete developer/device verification and choose countries.
- Upload the first bundle to internal testing; register Play signing fingerprints.
- Test fresh guest, Google link/restore, username editing, offline restart/sync,
  privacy/deletion links and a disposable deletion request from the Play build.
- Run the Play pre-launch report and address failures; no device smoke-test or
  real closed-test results are claimed by the automated unit/widget checks.
- Add screenshots and review all Data safety/SDK classifications.
- Artwork rights remain **unconfirmed**. Avoiding sticker scans does not settle
  rights to the bundled Panini/FIFA album cover, player photos or badges. Obtain
  permission or replace assets before asserting rights. An unofficial-app
  disclaimer does not itself grant distribution rights.
- Confirm whether this personal developer account needs a qualifying closed
  test. If applicable, Google currently requires at least 12 continuously opted-in
  testers for 14 days before applying for production access. Do not invent
  recruitment, engagement or feedback answers; record the real test first.

## Official references checked

- [Initial app setup](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en)
- [API edits and first-upload limitation](https://developers.google.com/android-publisher/edits)
- [API access setup](https://developers.google.com/android-publisher/getting_started)
- [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- [Firebase SDK disclosures](https://firebase.google.com/docs/android/play-data-disclosure)
- [Data safety API](https://developers.google.com/android-publisher/api-ref/rest/v3/applications/dataSafety)
- [Deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en)
- [Review/access declarations](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
- [Store graphics](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en)
- [Testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Target API requirements](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)
