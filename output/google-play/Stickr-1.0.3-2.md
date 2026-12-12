# Stickr Google Play release 1.0.3

Prepared 12 December 2026. Patch release for page transition responsiveness
and consistent version display. Package `app.stickr`, version `1.0.3`,
version code `2`. The code follows local build `1`; Play Console's highest
uploaded code was not available for inspection.

## Release name

```text
Faster Swipes and Sticker Taps - 1.0.3
```

## What is new

Use the matching language tags offered by Play Console. Add the corresponding
listing translations first if Serbian or Croatian is not offered.
Each description is below the [500 character limit](https://support.google.com/googleplay/android-developer/answer/9859348?hl=en).

```text
<en-US>
Faster page transitions and more responsive sticker taps after swiping.
The splash screen now shows the installed app version automatically.
</en-US>
<sr>
Ubrzano je završavanje prelaza između stranica albuma, pa dodiri sličica brže reaguju nakon listanja.
Verzija aplikacije na početnom ekranu sada se automatski usklađuje sa instaliranom verzijom.
</sr>
<hr>
Ubrzan je prijelaz između stranica albuma i poboljšan odziv na dodire sličica nakon listanja.
Verzija aplikacije na početnom zaslonu sada se automatski usklađuje s instaliranom verzijom.
</hr>
```

## Included changes

- Faster page settling after a swipe, with first taps at 300 ms verified in
  both directions for both albums.
- Splash and credits read the installed package version. The splash version
  is no longer hardcoded.

## Bundle and verification

Bundle: [Stickr-1.0.3-2.aab](Stickr-1.0.3-2.aab), 64,965,360 bytes.

SHA-256:

```text
5c7adc2db12c98f39f5725803bce4160aafadeed84a85d267bbaf7b6deafc495
```

- `flutter test --no-pub`: all 86 tests pass, including splash and credits
  installed-version checks and swipe responsiveness regressions.
- `flutter analyze --no-pub --no-fatal-infos`: no errors or warnings;
  50 existing informational notices.
- `flutter build appbundle --release --no-pub`: signed release build succeeds.
  The build reports future Gradle, Android Gradle Plugin, and Kotlin upgrade
  warnings; no toolchain upgrades are included in this patch.
- `python scripts/verify_play_release.py`: official bundletool validation,
  expected upload certificate, release identity, eight 64-bit native libraries,
  16 KB alignment, listing limits, and graphic dimensions pass.
- Actual bundle metadata confirms `app.stickr`, version `1.0.3`, code `2`.
  The exported copy's SHA-256 matches the verified build.
- Release notes: Serbian 194, Croatian 186, English 140 characters.

This is a local release bundle. It has not been uploaded, rolled out, or
verified on a phone as part of this release preparation.

## Find this bundle

Double-click **Open latest Play bundle.cmd** in the project root to select the
latest exported AAB in Explorer, or right-click the bundle in the IDE and choose
**Reveal in File Explorer**.

Or press **Win+R** and paste:

```text
explorer.exe /select,"C:\Users\Administrator\Desktop\Stickr\output\google-play\Stickr-1.0.3-2.aab"
```

For the next release, give Codex [the reusable release instructions](../../docs/google-play-release.md).
