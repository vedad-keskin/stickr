# Daily closed testing: Stickr and Rummy Tracker

Use this log for future sessions: install/update from Google Play, read the last
entry, retest open issues, exercise real workflows, and append observed results.
Keep the existing emulator, enrolled Play account, and test data between days.
Rotate edge cases instead of repeating launches. Record failures even when they
cannot be reproduced. Do not report unperformed checks as passed.

Local evidence is stored under `output/closed-testing/` and excluded from Git
because screenshots can contain account details. No feedback, ratings, production
application, or release upload was submitted during this session.

## 13 December 2026

**Result:** No app defect reproduced in the workflows below. This is one
emulator session, not complete device coverage or a guarantee of Play approval.

### Environment and installation

- Existing AVD: `Medium_Phone_API_36.1`, ADB serial `emulator-5554`.
- Android 16, API 36, x86_64, 1080 x 2400 display.
- Both apps installed through their Google Play Early Access listings;
  Android reports `installer=com.android.vending` for both packages.
- Stickr: `app.stickr`, version **1.0.3**, version code **2**.
- Rummy Tracker: `com.rummy.tracker`, version **3.1.3**, version code **2**.
- Google Play was already signed in to the owner's enrolled test account.
  Console enrollment and engagement metrics were not inspected.
- Setup began around 14:36; functional testing ran approximately 14:39–15:00
  Europe/Warsaw. These are observation times, not continuous foreground duration.
- Desktop UI helper was unavailable. Android ADB screen captures, UI hierarchy,
  touch input, and diagnostics were used instead.
- Play initially blocked Rummy installation for low storage. Android cache
  trimming increased available storage from about 475 MiB to 941 MiB; installation
  then completed. No apps or user collections were deleted. About 920 MiB remained
  at the final storage check.

### Stickr checks

| Check | Observed result |
| --- | --- |
| Fresh launch and guest access | Splash completed; guest reached both albums. |
| Mark collected stickers | Panini `00`, `FWC1`, `FWC2` produced category 3/9 and album 3/992 (0.3%). |
| Offline changes | With both Wi-Fi and mobile data disabled, unmarked `FWC1` and marked `FWC3`; total remained 3/992. |
| Offline force-stop/restart | Guest session, total, and exact sticker states survived. Collected: `00`, `FWC2`, `FWC3`; `FWC1` remained missing. |
| Missing-list copy | Reported 989 missing stickers, consistent with 992 minus 3; Android clipboard preview appeared. Full clipboard payload was not independently parsed. |
| Reconnect and page navigation | Re-enabled Wi-Fi and mobile data; swiped through Panini pages 1, 2, and 3. |
| Category totals across pages | Marked `MEX1` on page 2; page 3 showed Mexico 1/20 and album 4/992 (0.4%). |
| Album isolation | Other album initially remained 0/432. Marking its sticker 1 yielded 1/432 while Panini stayed 4/992. |
| Google account flow | Connect Google reached the existing-collection warning; subsequently observed the connected `vedad` account and its existing 5/992 and 0/432 collections. The account confirmation transition was not isolated step by step. Guest test progress was not merged into the existing collection. |
| Account screen | Confirmed Connected to Google and the intended enrolled account. |
| Privacy policy | App opened `https://stickrweb.vercel.app/privacy`; page rendered and returning retained the account. Chrome first-run screens were completed without adding a Chrome account. |
| Deletion information | Inspected the warning and opened `https://stickrweb.vercel.app/delete-account`; instructions rendered. No deletion request or email was submitted. |
| Username validation | Submitting `ab` displayed “Min 3 characters.” Left the form; account remained `vedad`. |
| Language and signed-in restart | Bosnian labels appeared; after force-stop/restart, Bosnian, Google session, and 5/992 / 0/432 totals persisted. Restored English. |

### Rummy Tracker checks

| Check | Observed result |
| --- | --- |
| Fresh launch and roster | Default Vedo present; added dedicated `QA_Ana` and `QA_Ben` players. |
| Player selection validation | One selected player visibly disabled Start Game; selecting two enabled it. Game used the two QA players. |
| First-round scoring | Ana −40, Ben +50; totals matched and Ana ranked first. |
| Force-stop/restart and resume | Play Now restored the same players, round, scores, and rankings. |
| Historical score correction | Holding Ben's completed score for about 2.3 seconds opened Edit Score. Changed +50 to −140; total updated and Ben moved to first. A shorter hold did not open the dialog. |
| Second-round totals | Ben +100, Ana RUMMY (−500); final totals Ana −540 and Ben −40, correctly reordered. |
| Game completion | Finish confirmation led to winner Ana and matching session standings. |
| Career wins | Ana had exactly 1 win; Ben and Vedo had 0. Counts persisted after another force-stop/restart. |
| Language and rules | Bosnian menu labels and rules appeared. Rules Next advanced from page 1/8 to 2/8. |
| Backgrounds and preferences | Game Night, Burgundy Club, Emerald Felt, and Modern Midnight rendered. Bosnian and Burgundy persisted through restart. Restored English and Game Night. |

### Diagnostics and evidence

- Neither app's process-exit history showed a crash or ANR. Each showed only
  the two deliberate force-stops used for restart testing.
- Android's crash buffer did contain a **system `dex2oat64` compiler abort while
  compiling Google Play services at 14:38:38**, during setup before the app
  workflows. This was not a Stickr or Rummy process crash; its cause was not
  established. Preserve it as an emulator/environment finding.
- Raw screenshots and device diagnostics:
  `output/closed-testing/2026-12-13/`.
- Useful screenshots: `2026-12-13-stickr-offline-stickers-restored.png`,
  `2026-12-13-stickr-album-isolation.png`,
  `2026-12-13-stickr-username-validation.png`,
  `2026-12-13-rummy-score-correction.png`,
  `2026-12-13-rummy-round-two.png`, and
  `2026-12-13-rummy-ranking-after-restart.png`.
- Diagnostics: `2026-12-13-android-diagnostics.txt`.
- No application source changes, fixes, or release builds were needed.

### State left for the next session

- Both Play-installed apps remain installed on the running emulator.
- Stickr remains Google-connected as `vedad`, English, Panini 5/992 and World Cup
  0/432. Existing Google collection totals were unchanged by the test.
- Rummy remains English with Game Night background. QA_Ana has 1 career win;
  QA_Ben and Vedo have 0. QA roster entries remain for reuse; game is completed.
- Wi-Fi and mobile data are enabled again.

### Next session priorities / not yet verified

- Stickr: signed-in offline edits and independent cloud read-back/second-device
  sync; recovery through sign-out/sign-in; upper username boundary; more album
  categories. Today's offline editing checks used the guest session.
- Rummy: custom numeric entry, unfinished-round cancellation, add/remove players
  mid-game, roster rename/removal, and tie behavior.
- Both: update-in-place from a future Play release, physical-device coverage,
  accessibility/text scaling, and Play pre-launch reports.
- Destructive account deletion was deliberately not exercised on the owner's
  account. Use a separate disposable account for its end-to-end test.
