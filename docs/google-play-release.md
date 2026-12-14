# Prepare a Stickr Google Play release

The current source uses collection wording and refreshed branding for stickers
and figurines. Use [the current listing](google-play-listing.json) and
[copyable English/Bosnian text](google-play-listing-copy.md) for store updates.
These changes are included in the latest prepared bundle below.

Latest prepared release: **1.3.0 (code 5)** — DC, Harry Potter and Quidditch
figurine collections, refreshed artwork and broader collection branding.
See [the release record](../output/google-play/Stickr-1.3.0-5.md)
for the verified bundle, translated release notes and remaining delivery checks.

Give this file to Codex and say: **Prepare a new Google Play release using this document.**
Optionally include a version, the highest version code already uploaded to Play,
and anything specific to mention in the release notes.

## Instructions for Codex

Complete the release preparation in this repository. Build the current app,
including the user's existing changes. Preserve unrelated work.

1. Read `pubspec.yaml`, `android/app/build.gradle.kts`,
   `scripts/verify_play_release.py`, and the previous release notes in
   `output/google-play/`. Use the user's supplied changes when available;
   otherwise compare commits and diffs against the previous release tag,
   recorded source commit, or release notes. Include uncommitted changes going
   into the bundle. Do not assume the latest commit was the last release.
   Describe only changes actually included; state any uncertainty about the
   previous release baseline instead of inventing a changelog.
2. Choose the version from the actual changes: increment patch for fixes and
   small refinements, minor for new functionality, and major for breaking
   changes. Follow an explicit version override if supplied. Update
   `pubspec.yaml`. Set the build number above every known previous version code
   in the project, exported bundles, and any Play information supplied by the
   user. Never reuse an uploaded version code. If Play cannot be checked, state
   that the chosen code is based on the available local history.
3. Update `pubspec.yaml` with that version and build number. Keep the Android
   package `app.stickr`, Firebase identity, and existing release upload key.
   Never print or copy signing passwords or private keys into release files.
   Check the splash screen and credits show the installed package version.
   Reuse their `PackageInfo.fromPlatform()` behavior instead of hardcoding
   another version string; verify both with the existing widget tests.
   The `pubspec.yaml` version flows into the rebuilt package, so the splash and
   credits update automatically for every release. Do not edit their labels by
   hand. Record this version-display check in the release document and confirm
   the built package's version matches the intended displayed version.
4. Run `flutter pub get`, `flutter test --no-pub`, and
   `flutter analyze --no-pub --no-fatal-infos`. Fix failures caused by the
   release changes. Report remaining informational analyzer notices briefly.
5. Build with `flutter build appbundle --release --no-pub`, then run
   `python scripts/verify_play_release.py`. Reuse the existing official
   bundletool JAR in `build/`; if it is missing, obtain the official tool.
   Confirm the actual bundle version and code match `pubspec.yaml`.
6. Only export a successfully built and verified bundle. Copy it to
   `output/google-play/Stickr-VERSION-BUILDCODE.aab`. Preserve older exports.
   Record its SHA-256, version, code, date, included changes, and validation
   results in `output/google-play/Stickr-VERSION-BUILDCODE.md`.
7. In that release document and the final reply, provide a descriptive release
   name based on those changes, followed by the version, in its own copyable
   code block. Example: `Faster Swipes and Sticker Taps - 1.0.3`.
   Do not use the generic `Whats New - VERSION` as the release name.
   Provide the "What's new" descriptions in ONE copyable block, in this order:

   ```text
   <en-US>
   English release notes
   </en-US>
   <sr>
   Serbian release notes
   </sr>
   <hr>
   Croatian release notes
   </hr>
   ```

   Use Serbian Latin script unless requested otherwise. Keep each language
   below 500 characters. Describe supported behavior accurately; translations
   of release notes do not mean those languages were added inside the app.
   Use the locale tags actually shown by the user's Console if they differ.
   Do not split the translations into separate untagged blocks unless asked.
8. Open Explorer with the exported AAB selected. Give the user a clickable
   absolute link to the AAB and to the release document. Point out the root
   `Open latest Play bundle.cmd` shortcut, which selects the newest export.
   Include a short Windows Run command as a fallback:
   `explorer.exe /select,"ABSOLUTE_BUNDLE_PATH"`.

Prepare the local release files. Uploading or rolling out a release requires
a separate instruction from the user. Do not claim an upload or device test
unless it actually happened. If signing, building, or validation is blocked,
report the blocker and do not present an old bundle as a new release.

## Finding the bundle

Double-click **Open latest Play bundle.cmd** in the project root to select the
newest exported AAB in Explorer. In the IDE, you can also right-click the AAB
under **output > google-play** and choose **Reveal in File Explorer**.

## Verify in-app update delivery

Android checks Google Play after the album overview first appears and on resume.
Automatic consent prompts are limited to once every 24 hours per offered version
code; a higher offered code can prompt immediately. Explicit download retry
bypasses that cooldown. Downloads run in the background; Restart saves pending
local collection edits before asking Play to finish installation.

Keep `app.stickr` and the existing signing identity. Increase the version code
for every uploaded release; no updater code or preference reset is needed.
Draft uploads are not available updates: verify publication and eligibility for
the intended track/account, including rollout and device/country restrictions.

Run the updater regression check with `flutter test test/app_updates_test.dart`.
Then use an older updater-enabled build and a higher-code build on the same Play
test track, or follow [Google's internal app sharing test](https://developer.android.com/guide/playcore/in-app-updates/test):
install the older sharing build, open the newer sharing link without installing
from its page, then reopen Stickr. Verify consent, progress, Later/relaunch,
Restart, installed version, and collection retention, including offline edits.
Record both codes, distribution path and results. If no real-device Play test
was performed, report delivery as unverified. A debug/sideloaded install or mocked
channel test does not establish Play availability.

The first updater-enabled release must itself be installed through an existing
distribution path before it can offer subsequent in-app updates.

## Play Console fields

The release name identifies the release in Play Console. Put the translated
descriptions in "What's new in this release?". Add the corresponding store
listing translations if the language tags are not offered by the Console.
Each language allows up to 500 Unicode characters.

Reference: [Google Play release instructions](https://support.google.com/googleplay/android-developer/answer/9859348?hl=en).
