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

## 14 December 2026 — emulator retest and Play update

**Result:** No app defect reproduced in today's checks. The existing Play-enabled `Medium_Phone_API_36.1` emulator (`emulator-5554`, Android 16/API 36, x86_64, 1080 × 2400) was used; the physical phone was not used.

### Play updates

- Stickr listing offered an update. Installed the update from its Play Early Access listing and confirmed package `app.stickr`, version **1.2.0**, version code **4**, installer `com.android.vending`. Play's change text describes a new 23-item Kinder Joy One Piece Funko Pop collection and refreshed collection cards.
- Rummy Tracker listing showed **Open**, no Update button, and its existing Nov 18 change text. It remains `com.rummy.tracker`, version **3.1.3**, version code **2**, installed by Play.
- No update was available for Rummy on this emulator at test time.

### Stickr 1.2.0

| Check | Result |
| --- | --- |
| Existing account and collection after update | Signed-in `vedad` account loaded. Existing Panini progress remained 5/992 and World Cup progress 0/432. |
| New Kinder Joy collection | Opened the 23-item collection; all figurines rendered, including VS326 Buggy, VS329 Luffy (Wanted), Going Merry, and others. Initial progress 0/23. |
| Update collection interaction | Marked Buggy collected; progress changed to 1/23 (4.3%). |
| Missing-item copy | Tapped Copy Missing; album progress remained intact. Exact clipboard text was not independently read back. |
| Restart/persistence | Force-stopped and relaunched Stickr. The existing account retained Kinder Joy 1/23, Panini 5/992, and World Cup 0/432. |

### Rummy Tracker 3.1.3

| Check | Result |
| --- | --- |
| Relaunch and career leaderboard | App opened normally; QA_Ana retained 1 win, QA_Ben and Vedo 0. |
| Start follow-up game | Existing saved roster selected Vedo and QA_Ana; added QA_Ben for the session. |
| Score presets and ordering | Ana −40 and Ben 0 produced expected totals and first/second order. |
| Second round and finish | Ana received +100, Ben stayed at 0; finish confirmation showed Ana first with −40 and Ben second with 0. |
| Overall wins | Ana was the declared winner, consistent with the scores. Career total was left as before because it was not reopened after this final session. |

### Environment and evidence

- Both packages still report `installer=com.android.vending`.
- Emulator Wi-Fi and mobile data were enabled; free storage fell from about 1.0 GiB to 809 MiB after the Stickr update.
- Screenshot evidence: `output/closed-testing/2026-12-14/` (`stickr-update-play-page.png`, `stickr-new-collection.png`, `stickr-home.png`, `rummy-play-page.png`, `rummy-winner.png`).
- No feedback or review was submitted. No app source or release files changed.
- Final emulator screen is Stickr with the existing Google-connected account; both Play-installed apps remain installed.

### Next session

- Stickr 1.2.0: test figurine page boundaries, duplicate taps, and missing-list contents; continue signed-in offline edit and cloud read-back checks.
- Rummy: verify career win increments after today's winner, custom numeric scoring, cancellation, and mid-game player changes.
- Physical-device coverage, accessibility/text scaling, and Play pre-launch reports remain separate checks.

## 14 December 2026 — afternoon session, newer Play releases

Emulator only: existing Medium_Phone_API_36.1, serial emulator-5554. Both updates installed through Google Play, preserving app data. This is an additional session on the same calendar date as the preceding entry.

- Rummy: upgraded 3.1.3 (2) to **3.2.0 (3)**. Play notes describe flexible in-app updates, an animated progress card, Restart/Later, and saving before restart.
- Stickr: upgraded 1.2.0 (4) to **1.3.0 (5)**. Play notes describe DC, Harry Potter and Quidditch collections and refreshed artwork/wording.

### Rummy observed checks

- Career data after upgrade: QA_Ana 2 wins, QA_Ben 0, Vedo 0. This also confirms the previous session's winner had persisted.
- New game used QA_Ana and QA_Ben. Entered a custom +37 for Ana and preset -40 for Ben. Completed round correctly reordered Ben first (-40), Ana second (+37).
- Force-stop/relaunch and Play Now restored the completed round and its exact scores.
- Started then closed a new empty round; no extra round or score changes remained.
- Finish confirmation declared Ben winner with -40 versus +37. Career leaderboard then showed Ana 2, Ben 1, Vedo 0.
- No available newer build existed after installing 3.2.0. Its new in-app consent/download/progress/Restart/Later path cannot be verified end to end until a later Play version is offered. Ordinary startup, game and modal navigation worked without an update prompt interfering.

### Stickr observed checks

- Restarted 1.3.0: existing Google-connected vedad session remained, One Piece 1/23, Panini 5/992, World Cup 0/432.
- New Quidditch collection opened at 0/26. Marked VD390A Severus Snape: Copy Missing reported **25 missing figurines**. Exact clipboard payload not independently parsed.
- Disabled emulator Wi-Fi and mobile data, marked VD391A Albus Dumbledore, then force-stopped/relaunched offline. Signed-in collection restored at **2/26 (7.7%)**; other collection counts stayed unchanged.
- Opened DC Heroes offline at 0/17. Screenshot confirms bundled figurine pictures rendered offline. Scrolled to the final row containing VT287 Catwoman and VT289 Penguin; all 17 entries were reachable.
- Restored Wi-Fi and mobile data and returned to the collection list. Independent server/second-device read-back was not performed.

### Result and evidence

No app defect reproduced in these checks. Android process-exit records for both apps contained deliberate force-stops and Rummy's package-update exit, with no recorded app crash/ANR. No source changes or release uploads were needed.

Accurate screenshots captured at their respective observed screens are in the Git-ignored directory `output/closed-testing/2026-12-14-afternoon/`: `rummy-winner.png`, `quidditch-collected.png`, `dc-offline.png`. These were captured during the corresponding checks.

State left: both newer Play builds installed; emulator online; Stickr signed in with Quidditch 2/26, One Piece 1/23, Panini 5/992, World Cup 0/432, DC 0/17. Rummy career wins Ana 2, Ben 1, Vedo 0; no unfinished game.

## 15 December 2026 — emulator daily session

Device: existing Medium_Phone_API_36.1 / emulator-5554. The ADB server and emulator were started; no physical phone was used.

### Play availability

- Rummy: Play Early Access listing showed Open, no newer update. Tested **3.2.0 (code 3)**.
- Stickr: Play offered Update; downloaded and installed **1.4.0 (code 6)** over 1.3.0. Release text describes collection drag reordering and a compact heading.
- Both apps report installer com.android.vending.

### Rummy

- Saved roster and career totals survived: QA_Ana 2 wins, QA_Ben 1, Vedo 0.
- Started game with the two QA players, opened Add Player, selected existing Vedo, and confirmed he appeared in the session at zero points.
- Removed Vedo from the session through the confirmation dialog. Removing another player was blocked with Minimum 2 players required; both QA players remained.
- Completed round with Ana -140 and Ben 0. Force-stopped and relaunched, then resumed: exact scores and ranking restored.
- Finished game; Ana was declared winner with -140 against 0. Career leaderboard updated once to Ana 3, Ben 1, Vedo 0.
- A later Play build remains necessary to exercise 3.2.0's in-app download/restart flow end to end.

### Stickr

- After Play update, Google session and collection totals remained: Quidditch 2/26, One Piece 1/23, Panini 5/992, World Cup 0/432, DC 0/17, Harry Potter 0/24.
- Dragged the Quidditch collection's six-dot grip from fourth position to first. Force-stop/relaunch retained the new order and unchanged progress totals.
- Opened Quidditch from its new first position. Toggled Snape off and back on; total returned to 2/26 (7.7%). Copy Missing reported exactly 24 missing figurines. Full clipboard text was not read back.
- An initial attempt using separate hold and swipe gestures did not reorder; one continuous swipe from the grip did. Long-press dragging elsewhere on the card was not conclusively tested.
- Account-specific order isolation across multiple accounts and independent server read-back remain unverified.

### Result / state

No app defect reproduced. App process-exit histories showed deliberate force-stops and no crash/ANR entries. No code changes or release uploads.

Evidence captured at the corresponding screens is in output/closed-testing/2026-12-15/: rummy-winner.png, stickr-home-before.png, stickr-order-restored.png, stickr-missing-count.png.

Left emulator running, Wi-Fi enabled, Stickr at its collection list with Quidditch first; collection progress unchanged. Rummy has no unfinished game, with Ana 3 career wins and Ben 1.

### 15 December — additional edge-case session

Emulator only, same installed releases (Rummy 3.2.0, Stickr 1.4.0). No additional update check was repeated in this continuation.

- Rummy: completed a round with Ana 0 and Ben -40. Long-held Ana's completed score, changed it to -140, saved, and verified Ana became first with -140 versus Ben -40.
- Started another round and entered Ana +100 without confirming her entry. Force-stopped/relaunched and resumed: the partial round, focused player, input 100, and provisional totals (-40/-40) were restored. Closing that partial round discarded it and restored only completed R1 (-140/-40). No extra career win was recorded because the game remains unfinished for the next resume test.
- Stickr: disabled emulator Wi-Fi and mobile data. Moved One Piece from second to first via its grip, verified the order, then force-stopped/relaunched offline. One Piece remained first, Quidditch second; prior collection totals and signed-in session remained intact.
- Opened One Piece offline, marked VS329 Luffy (Wanted) collected: 2/23 (8.7%), Copy Missing reported 21 missing figurines. Toggled the temporary change off again; confirmed final home total 1/23. Restored Wi-Fi and mobile data.
- No app defect reproduced. Exit histories still contain only deliberate force-stops, with no app crash/ANR entry.
- Evidence added to output/closed-testing/2026-12-15/: rummy-partial-round-cancelled.png and stickr-offline-order-persisted.png. The latter shows the final reconnected home state after verifying offline persistence.
- Final state: Stickr home, One Piece first (1/23), Quidditch second (2/26); other collection progress unchanged. Rummy has one saved unfinished game with completed R1 Ana -140, Ben -40; career totals remain Ana 3, Ben 1, Vedo 0.
