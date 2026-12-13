# Stickr Google Play updater plan

Status: implemented locally; real-device Google Play delivery verification is
still required. Updated 13 December 2026.

Local validation: all 98 tests pass; analyzer passes with informational notices
only. The signed release AAB builds and passes the existing bundle/signature/
16 KB alignment checks. Version remains `1.0.3+2`; this was a validation build,
not a new release export or upload.

Build the same flexible Google Play update flow used by Vaktija, presented in
Stickr's design language. Check on every app launch after startup and on every
foreground resume. **Limit automatic consent prompts to once every 24 hours per
offered version code; a newer release can prompt immediately.**

## Reference and existing integration points

Vaktija's working reference is in `../Vaktija/vaktija_mobile/`:

- `android/app/src/main/kotlin/com/vaktija/app/PlayUpdates.kt`: Play API bridge.
- `lib/app/app_shell.dart`: startup/resume checks, state handling and retries.
- `lib/app/play_update_card.dart`: progress, restart and failure presentation.
- `test/app_updates_test.dart`: mocked lifecycle and UI regression coverage.

Stickr currently has no updater. Its splash replaces its route, and album,
category, sticker and account pages use separate routes. The updater must live
above that navigator so navigation does not dispose its listener or lose state.
Reuse `AppColors`, `AppSizes`, Google Fonts, `context.tr()` and the existing
SharedPreferences/Firebase storage; do not introduce a Flutter updater package.

## User flow

1. Finish the splash and reach the album overview as a guest or a user with a
   resolved profile. Start checking after its first frame; do not wait for the
   overview's remote progress refresh. Login, required username setup and startup
   errors must stay free of update prompts.
2. Query Google Play on launch and every foreground resume. A newer version
   eligible for this account/device/track starts Play's flexible consent flow.
   Match Vaktija's prompt cooldown: persist the last automatic prompt timestamp
   per offered version code before opening consent. Suppress another automatic
   prompt for that same version for 24 hours, including across app relaunches.
   A higher offered version code has its own timestamp and can prompt immediately.
3. If consent is declined, keep Stickr usable. Do not immediately reopen consent
   because dismissing Play's own UI caused a resume callback. Subsequent foreground
   entries still check Play, but respect the same-version prompt cooldown.
4. After consent, download in the background. Show real progress while the
   user continues collecting stickers; use an indeterminate bar until total
   bytes are known. Hide dismisses the card, not the download.
5. On download completion, show **Update ready** with **Restart** and **Later**.
   Becoming ready reveals the card even if downloading was hidden. Later hides
   this ready card for the current app session, as in Vaktija; resume still
   queries Play, and the next launch restores the ready card.
6. Restart finishes pending local collection saves, then calls Play's completion
   API. Play handles installation and reopening. Never restart automatically.
7. A download failure offers **Try again**; an installation failure offers
   **Restart** again. Explicit retry bypasses the automatic prompt cooldown and
   obtains fresh Play update information. An ordinary availability-check failure
   stays quiet, including offline/debug installs.
8. Recover pending downloads and downloaded updates after relaunch. Skip this
   integration entirely on web, iOS and other desktop platforms.

Only one check, consent flow or completion request may run at a time. Check
visibility again after asynchronous work; defer prompts while authentication,
profile editing, account deletion or a modal route is active. Recheck when that
flow finishes. Ignore stale check responses and late download callbacks that
would replace a ready/installing state.

## Stickr presentation

Use one compact bottom card across album, category and sticker screens, docking
beside the content in landscape. Reserve space outside the navigator instead of
covering sticker controls or page numbers.
Hide its presentation on startup, login, setup and sensitive account flows while
retaining download state.

| Element | Treatment |
| --- | --- |
| Card | `AppColors.surface`, existing subtle border, 16 px radius, 16 px padding |
| Title | Orbitron, `brandCream`, matching existing account/dialog typography |
| Supporting copy | Existing readable body text style, `textSecondary` |
| Icon and progress | `goalGold`; existing update/restart Material icons |
| Primary action | Green button, cream label, existing 12 px button radius |
| Secondary action | Quiet text button; accessible close tooltip during download |
| Failure | `AppColors.error` accent and an explicit retry action |

Example ready state:

```text
[update icon] Update ready
Restart Stickr to finish updating.

                         Later   [ Restart ]
```

Use SafeArea, a constrained width and height, wrapping actions and scrollable
card content for small landscape screens and large text. Include live-region
state announcements, labeled progress and normal accessible touch targets.
Translate all copy through `AppStrings` for the existing English/Bosnian locales;
language changes must update the card without resetting its download state.
Google Play owns the consent and installation screens; their appearance remains
the native Play UI. Stickr styles the progress, ready and recovery card.

## Implementation sequence

1. **Native bridge:** adapt Vaktija's `PlayUpdates.kt` into
   `android/app/src/main/kotlin/app/stickr/PlayUpdates.kt`, using the channel
   `stickr/updates`. Preserve `check`, `start`, `complete` and streamed state with
   status, bytes and offered version code. Wire engine setup/cleanup and activity
   results in `MainActivity.kt`. Add the official
   `com.google.android.play:app-update:2.1.0` dependency to the existing app Gradle
   dependencies. Retain package `app.stickr` and its signing identity.
2. **One Flutter host:** add `lib/core/widgets/play_update_host.dart`, containing
   the lifecycle/state logic and private card. Wire it through `MaterialApp.builder`
   in `lib/main.dart` so it survives route changes. Signal initial readiness from
   the first album overview frame; reset readiness when the authenticated user
   changes. Use the existing auth loading/profile state and navigator route
   observation to defer prompts during sensitive flows. Keep readiness signaling
   small; do not add another app shell or separate update state framework. Reuse
   SharedPreferences for `playUpdatePromptAt.<versionCode>` timestamps; the cooldown
   limits automatic consent prompts, never availability checks or state recovery.
3. **Restart safety:** `CollectionService._saveToLocal()` is currently called
   without awaiting it by single edits, page collection and Firebase snapshots.
   Add a small awaitable drain at that shared save path so Restart waits for
   accepted local writes and refuses completion if saving fails. Keep snapshots
   tied to their captured UID/album, and preserve write order. Temporarily block
   further edits while draining/installing. Reuse Firebase's existing disk
   persistence; do not wait indefinitely for remote acknowledgements offline.
4. **Copy and checks:** add localized strings in `app_strings.dart` and adapt
   Vaktija's meaningful regressions into `test/app_updates_test.dart`. Extend
   existing collection tests for the restart save barrier.
5. **Release guidance:** update `docs/google-play-release.md` with the updater
   checks and two-build Play test. Review the new SDK against
   `docs/privacy-inventory.md` and `docs/google-play-submission.md`. No build
   number bump or release export is needed merely to implement the feature.

## Acceptance and validation

- Every independent launch/resume queries Play, including during prompt cooldown.
  Play consent returning cannot create a prompt loop.
- Dismissing consent suppresses automatic re-prompts for the same version for
  24 hours, including after relaunch; it may prompt again once that period ends.
- A higher offered version code can prompt immediately during the previous
  version's cooldown, without code changes or clearing preferences.
- Explicit retry bypasses the prompt cooldown; downloaded-state recovery and
  Restart remain available throughout it.
- No duplicate consent/download starts during repeated resume events; deferred
  prompts run once the blocking flow finishes.
- Progress, hide, ready, Later, retry and installation failure behave as above;
  stale checks and late progress cannot regress a completed download.
- Navigation and language changes preserve state. Startup failure/login/setup
  never access Firebase-dependent updater state or display a prompt.
- Card actions remain reachable at 320 px width, in landscape and with large text.
  Non-Android platforms make no update-channel calls.
- Restart waits for a delayed local write; a failed save prevents completion.
  Verify single and page edits survive an offline restart without switching UID
  or album ownership.
- Run `flutter test --no-pub` and
  `flutter analyze --no-pub --no-fatal-infos` after dependency resolution, then
  build a release AAB to verify the Kotlin/Gradle integration.
- Verify actual delivery with two updater-enabled builds through internal app
  sharing or an eligible Play testing track: install the older build through
  Play, offer a higher version code, accept/download, restart and verify the
  installed version and collection. Mocked tests cannot prove Play delivery.

The first release containing this feature enables future in-app updates; older
Stickr builds without this code cannot show the new card. Each offered release
needs a higher version code, matching app/signing identity and actual availability
to the tester/user. Uploading a draft alone does not make an update available.

## Scope and references

This is an in-app updater. Release uploads remain the existing release workflow.
Skip forced updates, background polling timers, custom APK downloads, version
servers, remote configuration and a manual update settings page for this scope.

Google's current guidance confirms the flexible API, completion flow and the
dependency above: [Android integration](https://developer.android.com/guide/playcore/in-app-updates/kotlin-java).
The required two-build setup and account/signing/version constraints are in
[Google's update test guide](https://developer.android.com/guide/playcore/in-app-updates/test).
SDK data handling is documented in [the in-app updates overview](https://developer.android.com/guide/playcore/in-app-updates).
