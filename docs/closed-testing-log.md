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

## 16 December 2026 — extended emulator session

Medium_Phone_API_36.1 / emulator-5554. No physical device used. Both installed packages report Google Play as installer.

### Update behavior

- Rummy started on 3.2.0 (code 3) and displayed its in-app `Downloading update…` card. It subsequently restarted and package inspection showed **3.2.6 (code 9)**. The actual consent and Restart/Later prompts were not observed, so this does not establish the full update interaction. The existing unfinished game survived with Ana -140 and Ben -40.
- Stickr remained **1.4.0 (code 6)**. Google Play showed Update and notes for improved update dialog appearance and transitions. The user observed the in-app update prompt; the tester missed it, so no assessment of that prompt is possible. Subsequent attempts to tap Update on the Play listing returned to the same listing, and version inspection still showed 1.4.0. Cause undetermined; the newer build was not verified installed.

### Functional checks

- Rummy: resumed the pre-update game, added a round with Ana RUMMY (-500) and Ben +100; totals correctly became Ana -640, Ben +60. Finish declared Ana winner with those scores; career ranking increased her wins from 3 to 4, with Ben 1 and Vedo 0. Rules advanced from 1/8 to 2/8; Bosnian menu displayed and English restored.
- Stickr 1.4.0: signed-in account and saved collection order/progress loaded; One Piece began 1/23 and Quidditch 2/26. Marked VS329 and Copy Missing reported 21 missing for 2/23; reverted VS329 to leave One Piece at 1/23. Scrolled to the last One Piece row, including VS379 and VS504. Switched to Bosnian and verified translated headings, then restored English. No independent clipboard content or cloud read-back checked.
- Exit records: Rummy showed package-updated and force-stop records, no recorded crash/ANR. Stickr had one Android LOW_MEMORY process termination while backgrounded (importance 400), plus a deliberate force-stop; no recorded crash/ANR. The low-memory cause was not determined and is not evidence of an app crash.
- No functional app defect reproduced in the flows tested. Emulator Wi-Fi was left enabled; Stickr is on its home collection list. Rummy has no unfinished game and career wins Ana 4, Ben 1, Vedo 0.
- Evidence in output/closed-testing/2026-12-16/: rummy-winner.png, stickr-play-update.png, stickr-last-figures.png. No Play feedback or release uploads were submitted.

### 16 December — additional emulator session

- Package inspection at session start showed Stickr **1.5.5 (code 12)** and Rummy **3.2.6 (code 9)**. Stickr's update completed after the previous session; Android recorded PACKAGE UPDATED at 12:26:59, but the exact completion mechanism and prompts were not observed. Do not infer an updater failure from the earlier missed prompt.
- Stickr 1.5.5 retained the signed-in account, list order, and previous counts (One Piece 1/23, Quidditch 2/26, Panini 5/992). Temporarily marked Cedric in Quidditch (3/26), cycled All → Owned → Not owned, confirmed owned displayed Snape, Dumbledore, Cedric and Not owned began with Draco, Ginny, Harry. Returned to All, unmarked Cedric, and Copy Missing reported 24 for 2/26. Full clipboard payload and remote read-back were not checked.
- Rummy 3.2.6: created a round tied at Ana -40 and Ben -40. The UI assigned 1st and 2nd in list order; winner behavior for a completed tie was not tested. Added Vedo after the completed round and verified his backfilled score 0, then removed him from the session. Edited Ben's R1 score to -500; leaderboard reordered, and force-stop/resume retained Ben -500 / Ana -40. Finishing declared Ben winner, then career ranking showed Ana 4, Ben 2, Vedo 0.
- No functional defect reproduced in these checks. Exit records showed Stickr's package update, the earlier background low-memory termination, and deliberate force-stops; Rummy showed a deliberate force-stop and package update. No recorded app crash/ANR.
- Evidence: output/closed-testing/2026-12-16/rummy-correction-winner.png. No Play feedback or release uploads. Rummy game completed, Stickr collection progress restored; no physical device used.

### 16 December — extended edge-case continuation

Emulator only; Stickr 1.5.5 (12), Rummy 3.2.6 (9). No Play update check in this continuation.

**Finding to review: tied games award one player a win.** Started a game with QA_Ana and QA_Ben and finished with both at -40. The winner screen declared QA_Ana alone, ranking her first and Ben second; career ranking increased Ana from 4 to 5 and left Ben at 2. Reproduction screenshot: `output/closed-testing/2026-12-16-edge/rummy-tie.png`. This may be intentional tie-breaking, but no tie policy was established in this session; confirm desired rule before treating as a defect. The win is test data on this emulator.

- Rummy: another game accepted custom -123 for Ana and +200 for Ben. Force-stop during Ben's unconfirmed entry and resume retained both values and Ben's pending score-entry state. Completed and finished: Ana won -123 vs 200, and career wins increased to Ana 6, Ben 2. No unfinished game remains.
- Stickr: One Piece Owned filter showed Buggy alone. Toggling Buggy off while filtered yielded 0/23, an empty-state message and Show all button; Show all worked and Buggy was restored.
- One Piece Not owned filter excluded Buggy and included the final item VS504. Offline, marked VS504 collected; after force-stop and offline relaunch, 2/23 persisted and Owned showed Buggy and VS504. Unmarked VS504 and confirmed 1/23. Wi-Fi and mobile data restored. No independent cloud read-back was performed.
- App exit history showed deliberate force-stops, Rummy/Stickr package-update records and the earlier Stickr background low-memory termination; no recorded app crash/ANR in these checks.
- End state: Stickr signed in, One Piece 1/23, Quidditch 2/26; Rummy QA_Ana 6 wins, QA_Ben 2, Vedo 0. No application source changes or external feedback submissions.

### 16 December — further emulator testing

Stickr 1.5.5 (12), Rummy 3.2.6 (9), emulator-5554. No Play update check was repeated.

- Rummy roster: renamed QA_Ben to QA_Case, force-stopped/restarted and checked ranking. The renamed player retained 2 career wins. Restored the name QA_Ben afterward.
- Stickr all-collected boundary: DC Heroes initially 0/17. Marked all 17, saw 17/17 (100.0%), selected Not owned and observed `You own every figurine` and Show all. Show all returned the grid. Unmarked all 17 and confirmed 0/17 after restart. Copy Missing was tapped at 17/17, but its exact feedback/payload was not captured; no assertion about clipboard content. Screenshot: `output/closed-testing/2026-12-16-edge/stickr-all-collected.png`.
- Rummy score cancellation: in a game with Ana and Ben, completed R1 Ana -40, Ben +200. Opened Ben's score editor, selected RUMMY, then Cancel; Ben remained +200. Started R2, entered Ana -500 and advanced to Ben, then cancelled the incomplete round. R1 remained -40/+200, with no R2. Force-stop/restart and resume preserved R1 exactly. Screenshot: `output/closed-testing/2026-12-16-edge/rummy-cancel-restored.png`.
- App process-exit records showed deliberate force-stops, prior package updates and the already recorded Stickr background low-memory termination; no app crash/ANR recorded in this session. No additional defect reproduced. Tie policy remains the previously noted open question.
- State left: DC 0/17, original QA_Ben name and wins retained; Rummy has a saved unfinished game R1 Ana -40, Ben +200. Wi-Fi and mobile data enabled. No source changes or external feedback.

### 16 December — further recovery and bulk-action checks

Emulator only, Stickr 1.5.5 (12) and Rummy 3.2.6 (9); no update check repeated.

- Rummy: resumed the prior game (Ana -40, Ben +200). Added Vedo after round 1; his previous-round score was 0. Round 2 recorded Ana -40, Vedo -140, Ben +200; on completion standings correctly reordered to Vedo -140, Ana -80, Ben +400. Force-stop/restart preserved both rounds and standings. Cancelling a score edit, cancelling Vedo's removal, and cancelling Finish preserved the game. Add Player with all roster members already participating showed the appropriate message.
- Rummy observation: while round 2 was still being entered, Vedo's provisional total -140 appeared below Ana -80 with rank labels 2nd/1st; after completing the round and after restart, sorting and ranks were correct. This could be confusing during entry; it was not shown to persist after round completion. Screenshot after recovery: `output/closed-testing/2026-12-16-edge/rummy-three-players-resumed.png`.
- Stickr: navigated Panini South Korea pages 6 and 7 into Czech Republic page 8. Czech category started 0/20, album 5/992. CHECK ALL selected 10 on page 8 (10/20, album 15/992); a second tap left totals unchanged. Individually restored the ten to missing (0/20, 5/992).
- Stickr offline: marked CZE1, force-stopped and reopened with Wi-Fi and mobile data off. Album restored at 6/992 and Czech category 1/20. Unmarked CZE1, re-enabled both connections, and verified 5/992 with Copy Missing reporting 987. Full clipboard payload and independent server read-back were not checked.
- Process exit histories showed deliberate force-stops, previous package updates and previously noted background low-memory termination; no app crash/ANR recorded. No source changes or external feedback submitted.
- State: Rummy game remains saved with Vedo -140, Ana -80, Ben +400, and no winner recorded. Stickr restored to Panini 5/992, with Wi-Fi and mobile data enabled. Tie behavior remains an earlier open question.

### 16 December — Rummy fixes retest and Stickr check

Emulator only, existing Play tester account. Rummy Play listing offered an update; installed **3.2.7 (code 10)** over 3.2.6. Stickr listing showed Open, no update; tested **1.5.5 (code 12)**.

- **Live-ranking issue: passed the reported scenario.** Resumed the existing three-player game: Vedo -140, Ana -80, Ben +400. In a new round selected +200 for Vedo, making his provisional total +60. Before advancing/completing the round, the list immediately reordered and showed Ana first at -80, Vedo second at +60. Cancelled the new round afterward.
- **Tie issue: passed for a two-player tie.** Removed Vedo from the QA session, edited both Ben's prior round scores to -40, making Ana and Ben both -80. Both were immediately labeled 1st. Finish showed WINNERS with QA_Ana and QA_Ben, both #1 and -80. Career ranking increased each player's wins once: Ana 6→7, Ben 2→3, Vedo remained 0. Screenshot: `output/closed-testing/2026-12-16-edge/rummy-tie-fixed.png`. Tie behavior for three players or ties outside first place was not checked.
- Stickr: Play build retained vedad account, order and progress (One Piece 1/23, Quidditch 2/26, Panini 5/992). One Piece filter cycled Not owned → All → Owned, with Buggy alone in Owned. No Stickr collection changes made in this session.
- No new defect reproduced. Exit histories show Rummy package update and earlier deliberate force-stops; Stickr has the previously noted background LOW_MEMORY entry and no recorded crash/ANR. Game completed; emulator remains on Stickr's collection list.

### 16 December — longer tie and boundary session

Emulator only; Rummy 3.2.7 (10), Stickr 1.5.5 (12). No Play update check repeated.

- Rummy three-way tie: Vedo, QA_Ana and QA_Ben each scored -40; all three displayed 1st during entry and after force-stop/resume. Finish displayed all three as winners and #1. Career counts increased once each: Vedo 0→1, Ana 7→8, Ben 3→4. Screenshot: `output/closed-testing/2026-12-16-edge/rummy-three-tie.png`.
- Rummy tie below first: Vedo -140, Ana -40, Ben -40. During entry and on the winner screen Vedo was #1 and both others #2. Only Vedo's career count increased, 1→2; Ana stayed 8 and Ben 4.
- Rummy large/custom values: in a new three-player round, entered Vedo +9999 and Ana -9999; before confirming Ana's entry, rankings showed Ana first (-9999), Ben second (0), Vedo third (+9999). Force-stop and resume retained both numbers and the partially entered score. Cancelling the unfinished round restored all three totals to 0 and removed the provisional round. Did not test numeric limits or finish this game.
- Stickr DC Heroes: Owned filter at 0/17 displayed No owned figurines yet; Show all returned the grid. Marked Batgirl: 1/17 and Copy Missing reported 16. Owned filter showed Batgirl. With Wi-Fi and mobile data disabled, force-stop/restart retained DC 1/17 and Owned filter. Unmarked Batgirl, observed 0/17 and empty owned view, then restored both connections. No independent server read-back or full clipboard verification.
- Exit history showed only deliberate force-stops and prior recorded package updates/Stickr low-memory background termination; no app crash/ANR recorded. No new defect reproduced in these checks. No source changes or external submissions.
- Final state: Rummy has a saved empty three-player session, career wins Ana 8, Ben 4, Vedo 2 (test data). Stickr DC restored to 0/17. Wi-Fi and mobile data enabled.

## 17 December 2026 — extended emulator and boundary session

Medium_Phone_API_36.1 / emulator-5554. Both Play tester listings showed Open, with no updates offered. Tested Rummy 3.2.7 (10) and Stickr 1.5.5 (12). No physical phone used.

### Finding: oversized custom score silently becomes zero (Rummy)

Reproduced twice: start a round, focus Vedo's custom score, replace 0 with `999999999999999999999999999`, then tap Add Point. The field accepted and displayed the number; tapping Add Point advanced to QA_Ana without an error. After completing the first test round with two zero scores, Vedo's R1 score was 0. Repeated with the same input during R2; it again advanced without an error and Vedo's provisional R2 score was 0. Cancelled R2. This number is far beyond ordinary game values, but invalid input should not silently turn into an accepted zero. No app crash occurred. At a smaller boundary, editing Vedo's R1 to `2147483647` displayed that value correctly and survived force-stop/resume; afterward restored it to 0. This does not establish the intended score range or verify every boundary.

### Stickr

- World Cup 2026 started 0/432; Copy Missing reported 432. Mexico began 0/17. CHECK ALL on page 1 selected 8 (8/432, 8/17); page 2 retained the category total and CHECK ALL selected the remaining 9 (17/432, Mexico 17/17).
- Individually unmarked all 17; album returned to 0/432 and Copy Missing reported 432.
- Offline, marked Mexico flag, force-stopped and reopened. Signed-in collection showed 1/432 and Mexico 1/17. Unmarked the flag and re-enabled Wi-Fi/mobile data. The copy action temporarily reported collection loading/sync errors; after a short wait it became available and reported 432 missing. Other collection totals remained One Piece 1/23, Quidditch 2/26 and Panini 5/992. Independent server read-back and exact clipboard text not verified.

### Result / remaining state

No app crash/ANR recorded in process histories; earlier background Stickr low-memory exit remains in history, as do intentional force-stops. Rummy is left with an unfinished completed R1 at 0/0/0 for Vedo, QA_Ana and QA_Ben; no winner or career win recorded in this session. Stickr World Cup album restored to 0/432, Wi-Fi and mobile data enabled. No source changes or external feedback submitted.

## 18 December 2026 — oversized-score fix and emulator edge cases

Medium_Phone_API_36.1, emulator-5554; no physical phone used. Rummy Play listing offered an update: installed **3.2.8 (code 11)** over 3.2.7. Stickr Play listing showed Open, no update; **1.5.5 (code 12)**.

### Rummy fix retest

- Original reproduction `999999999999999999999999999`: now displays `Enter a whole number from -2147483648 to 2147483647.` Tapping Add Point left the same player and error displayed, without silently saving zero. Screenshot: `output/closed-testing/2026-12-18/rummy-invalid-score.png`.
- Exact maximum `2147483647` was accepted as Vedo's provisional score and advanced to the next player; cancelled that round afterward.
- Historical R1 editor: `2147483648` showed the range error; Save left the dialog and error in place, and Cancel preserved the previous score.
- Exact minimum `-2147483648` was accepted and shown in Vedo's provisional total. Cancelled the round afterward.
- Blank score showed the range error and Add Point did not advance; cancelled the round.
- Saved prior R1 remains 0/0/0 for Vedo, QA_Ana and QA_Ben; no game was finished and no career win was added. Both numeric boundary values were verified as provisional entry, not independently persisted as a completed round in this session.

### Stickr

- Quidditch began 2/26. In Owned, toggling Snape off removed him from the filtered view and changed progress to 1/26; in Not owned, Snape appeared. Toggling him back restored 2/26; Copy Missing reported 24.
- With Wi-Fi and mobile data disabled, marked Cedric from Not owned. Force-stop and offline restart retained the account, 3/26 progress, and Not owned filter. Owned showed Snape, Dumbledore and Cedric. Unmarked Cedric, restored connections and verified 2/26 after another restart. Other observed totals: One Piece 1/23, Panini 5/992. No independent server read-back or full clipboard payload verification.

### Result

The previously reported oversized-score silent-zero issue passes this retest on Rummy 3.2.8 in both round entry and historical editing. No other app defect reproduced in these checks. Process exit histories showed package update and deliberate force-stops; no app crash/ANR recorded during this session. Emulator Wi-Fi and mobile data restored. No application source changes or external feedback submitted.

### 18 December — additional long edge-case session

Emulator only. Rummy 3.2.8 (11), Stickr 1.5.5 (12); no Play update check repeated in this continuation.

- Rummy: resumed the previous 0/0/0 game. Added a completed round containing Vedo +2147483647 and 0 for the others; force-stop/relaunch preserved the exact completed score and rank. In a subsequent partial round, Vedo +1 showed cumulative +2147483648 (without wrapping). Cancelled that partial round, then edited the completed +2147483647 back to 0. Cumulative value across the boundary was checked provisionally, not as a completed persisted round.
- Rummy: completed another round with Vedo -140, QA_Ana -40, QA_Ben +200; winner screen and ranks matched. Vedo's career count increased 2→3, Ana stayed 8 and Ben 4. Two preceding zero rounds were part of this game; no game remains unfinished.
- Stickr Panini World Cup Host: first page resisted a right swipe before page 1. CHECK ALL changed an empty host page from 0/9 and album 5/992 to 9/9 and 14/992; repeating CHECK ALL left it unchanged. Individually restored the nine to missing, returning album to 5/992.
- Stickr: offline marked two host stickers, force-stopped and reopened; album showed 7/992 and category 2/9. Unmarked both, restored Wi-Fi/mobile data and confirmed 5/992; Copy Missing reported 987. Full clipboard payload and independent cloud read-back were not checked.
- No new defect reproduced. Process-exit records showed deliberate force-stops and previous package update, with no recorded app crash/ANR in this session. Final state: Rummy game finished, Vedo 3/Ana 8/Ben 4 test wins; Stickr Panini 5/992; network enabled.

## 19 December 2026 — Play update, recovery, and boundary session

Medium_Phone_API_36.1 / emulator-5554. No physical phone used. Both packages still report `installer=com.android.vending`.

### Play updates

- Stickr listing offered Update. Installed **1.6.1 (code 14)** over 1.5.5. Play notes: last updated Dec 18, 2026; “Refreshed the splash screen with a new intro animation.” After the update, Play opened a private feedback sheet; it was closed without posting.
- Rummy listing showed Open, no update. Tested **3.2.8 (code 11)**.
- Free storage fell from about 895 MiB to 464 MiB during the Stickr install, then recovered to about 899 MiB by the end of the session.

### Finding: accepted boundary scores overflow the Rummy scoreboard

On Rummy 3.2.8, a completed round with QA_Ana `-2147483648` and QA_Ben `0` stored and restored the exact values, and the edit dialog showed the full number. On the points tracker, the player total and R1 cell wrapped/overlapped, so the visible text was not readable as `-2147483648`. Editing that score to `2147483647` produced the same overflow (`+214748` / `3647` in the round cell). This reproduced at default font scale 1.0 and was worse at 1.3. Semantics still exposed the full values. Screenshots: `output/closed-testing/2026-12-19/rummy-intmin-font10.png`, `rummy-intmax-layout.png`. Ordinary scores such as `-40` remained readable. The extreme values were edited back before finishing.

### Stickr 1.6.1

- After the Play update, the Google-connected `vedad` session, collection order, and totals remained: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432, DC 0/17, Harry Potter 0/24.
- New splash animation rendered album covers around the shield, then home opened.
- Username upper bound: typing 65 `a` characters left 64 in the field. Saving that 64-character name updated Account and survived force-stop/restart. Restored `vedad` afterward. An earlier mistyped restore briefly saved `veda`; that was corrected in the same session.
- Harry Potter opened at 0/24. Copy Missing reported 24 missing figurines. Pasting into Chrome’s address bar showed all 24 `ID — Name` lines. Marking VD385 changed progress to 1/24; the pasted list then contained 23 IDs and excluded VD385. Unmarked VD385 and restored 0/24. Scrolled to the last row, including VD438–VD440.
- Credits: a 2-second hold on the footer did not open credits. A 5.5-second hold opened the credits album. Tap-to-open, Replay, swipe-to-rip, and the completed credit card all appeared. Back returned home.
- Logout: Cancel left the signed-in collection unchanged. Confirming logout reached the guest/Google chooser. Continue with Google, selecting the existing enrolled account, restored `vedad` and the same collection totals.
- Font scale 1.3: home and One Piece remained usable. Longer collection titles ellipsized, for example Harry Potter Quidditch. Font scale restored to 1.0.

### Rummy 3.2.8

- Career ranking at session start: QA_Ana 8, QA_Ben 4, Vedo 3.
- Players: empty or whitespace-only names were not added. `QA_Ana` and `qa_ana` both showed “Player already exists!” Roster remained Vedo, QA_Ana, QA_Ben.
- Custom scores `1.5` and `abc` both showed “Enter a whole number from -2147483648 to 2147483647.” Add Point did not advance.
- Completed INT_MIN round survived force-stop/relaunch and a Home/background resume. After restoring Ana to `-40` and Ben to `0`, Finish declared QA_Ana winner. Career ranking became Ana 9, Ben 4, Vedo 3.
- Font scale 1.3: menu and ranking remained usable.

### Result / remaining state

No crash/ANR recorded. Exit histories showed today’s deliberate force-stops plus earlier package-update and Stickr background low-memory entries. Stickr’s exit history did not record a PACKAGE UPDATED event for the 1.6.1 install. Independent cloud/second-device read-back, account deletion, and physical-device coverage were not performed. No source changes or Play feedback submitted.

Evidence: `output/closed-testing/2026-12-19/` (`stickr-splash.png`, `stickr-home.png`, `hp-missing-clipboard.txt`, `hp-missing-clipboard-23.txt`, `stickr-credits.png`, `stickr-google-signed-in.png`, `rummy-duplicate.png`, `rummy-intmin-font10.png`, `rummy-intmax-layout.png`, `rummy-winner.png`, `android-diagnostics.txt`).

Left emulator running, Wi-Fi enabled, font scale 1.0. Stickr is on the collection list, signed in as `vedad`, totals unchanged. Rummy has no unfinished game; career wins Ana 9, Ben 4, Vedo 3.

## 19 December 2026 — afternoon Play update and retest session

Medium_Phone_API_36.1 / emulator-5554. No physical phone used. Both packages still report `installer=com.android.vending`. Session ran approximately 16:37–16:55 Europe/Warsaw.

### Play updates

- Stickr listing offered Update. Installed **1.6.2 (code 15)** over 1.6.1 at 16:39:30. Play notes still say last updated Dec 18, 2026; “Added sound effects to the intro animation.” The listing also showed existing private feedback dated 12/19/26. This session did not submit or edit feedback.
- Rummy listing showed Open, no update. Tested **3.2.8 (code 11)**.
- About 886 MiB free at the end of the session.

### Finding: accepted boundary scores still overflow the Rummy scoreboard

Retested on 3.2.8. A completed round with QA_Ana `-2147483648` and QA_Ben `0` again wrapped/overlapped on the points tracker; the edit dialog still showed the full number. Editing Ana to `2147483647` produced the same overflow (`+214748` / `3647` in the round cell). Adding R2 `+1` was accepted, the total became `2147483648`, and that completed round survived force-stop/relaunch. Semantics still exposed the full values. Screenshots: `output/closed-testing/2026-12-19-afternoon/rummy-intmin-retest.png`, `rummy-intmax-scoreboard.png`, `rummy-r2-overflow-complete.png`, `rummy-resume-overflow.png`. The 64-bit total-overflow error was not reached; `2147483647 + 1` is inside that range. Extreme values were edited back to Ana `-40` / `0` and Ben `0` / `0` before finishing.

### Stickr 1.6.2

- Splash showed v1.6.2 and the album-cover intro. Home totals after the update: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432, DC 0/17, Harry Potter 0/24. Signed in as `vedad`.
- Intro SoundPool playback started in logcat. Audible output was not independently confirmed.
- Bosnian: home showed MOJE KOLEKCIJE, Račun, Odjava. Panini copy missing reported “Kopirano je 987 sličica koje nedostaju”. Pasting into Chrome showed 987 unique comma-separated IDs, first `00`, last `CC12`; collected Korea IDs KOR3/4/5/6/8 were excluded. Korea page 6/99 showed those five collected. Coca-Cola page 99/99 listed CC1–CC12. A swipe past the last page stayed on 99. CHECK ALL changed Panini to 17/992 and Coca-Cola to 12/12; a second CHECK ALL left that unchanged. The twelve were unmarked individually and Panini returned to 5/992.
- Offline signed-in: marked CC1, total 6/992. After force-stop/restart still offline, home first showed Panini 5/992. Opening the album showed 6/992 with CC1 collected; returning home then showed 6/992. Unmarked CC1 and restarted offline; home immediately showed 5/992. The stale home total after the offline mark/restart was not shown to be permanent data loss. Wi-Fi and mobile data were re-enabled; Panini remained 5/992. English was restored.
- Username field: TAB did not insert a visible character; the field stayed `vedad`. Control-character rejection was not independently exercised. The name was not saved.
- World Cup 2026 opened at 0/432. Marking Mexico sticker 1 changed Mexico to 1/17 and the album to 1/432. Copy Missing reported 431. Chrome paste showed 431 unique IDs from 2 through 432, excluding 1. Unmarked sticker 1 and restored 0/432. Last category page Legends 51/51 listed stickers 426–432; a swipe past the end stayed on 51. Panini stayed 5/992.
- Font scale 1.3: home remained usable. Longer titles wrapped or ellipsized, for example Harry Potter Quidditch. Font scale restored to 1.0.

### Rummy 3.2.8

- Career ranking at the start of this continuation: QA_Ana 9, QA_Ben 4, Vedo 3.
- Rules advanced through 8/8; CLOSE returned home. A tap on Nightfall Studio did nothing. A long-press opened About/credits for v3.2.8.
- After restoring ordinary scores, Finish declared QA_Ana winner with session totals Ana −40 and Ben 0. Career ranking became Ana 10, Ben 4, Vedo 3, and that ranking survived force-stop/relaunch.
- Bosnian home showed UPUTE, IGRAJ, IGRAČI, RANG LISTA. Ranking used POBJEDE. Rules page 1/8 was in Bosnian. English was restored.
- Background cycle: Burgundy Club, Emerald Felt, Modern Midnight, then Game Night. Game Night was left selected.
- Three-player game with Vedo, QA_Ana, and QA_Ben: Cancel on remove left Vedo in the game. Confirming remove dropped Vedo. Removing another player then showed “Minimum 2 players required”. Re-adding Vedo restored three players. Leaving before any round returned to player selection; Play Now opened a new selection, not a resumed game. Ranking stayed Ana 10 / Ben 4 / Vedo 3.

### Result / remaining state

The morning Rummy scoreboard overflow reproduced on 3.2.8. No crash/ANR recorded. Exit histories showed this session’s deliberate force-stops. Stickr’s exit history did not record a PACKAGE UPDATED event for the 1.6.2 install. Independent cloud/second-device read-back, account deletion, audible splash confirmation, and physical-device coverage were not performed. No source changes or Play feedback submitted.

Evidence: `output/closed-testing/2026-12-19-afternoon/` (`stickr-splash.png`, `stickr-panini-copy.png`, `panini-missing-clipboard.txt`, `stickr-offline-restart.png`, `stickr-wc-mark1.png`, `wc-missing-clipboard.txt`, `rummy-intmin-retest.png`, `rummy-intmax-scoreboard.png`, `rummy-winner.png`, `rummy-bosnian-home.png`, `android-diagnostics.txt`).

Left emulator running, Wi-Fi and mobile data enabled, font scale 1.0. Stickr is on the collection list, signed in as `vedad`, English, totals unchanged. Rummy has no unfinished game; career wins Ana 10, Ben 4, Vedo 3; language English; background Game Night.

## 21 December 2026 — emulator restart, landscape, and retest session

Medium_Phone_API_36.1 / emulator-5554. The emulator was off at session start and was restarted. A physical phone was attached to ADB; this session used only the emulator. Both packages still report `installer=com.android.vending`. Session ran approximately 01:52–02:04 Europe/Warsaw.

### Play updates

- Stickr listing showed Open, no update. Tested **1.6.2 (code 15)**. What’s new still says last updated Dec 18, 2026; “Added sound effects to the intro animation.”
- Rummy listing showed Open, no update. Tested **3.2.8 (code 11)**. What’s new still says last updated Dec 17, 2026.
- No feedback was submitted or edited. Free storage was about 625 MiB at start and about 593 MiB at the end.

### Finding: accepted boundary scores still overflow the Rummy scoreboard

Retested on 3.2.8. A completed round with QA_Ana `-2147483648` and QA_Ben `0` again wrapped/overlapped on the points tracker at font scale 1.3 and at 1.0. The edit dialog still showed the full number. Semantics still exposed the full values. Screenshots: `output/closed-testing/2026-12-21/rummy-intmin-font13.png`, `rummy-intmin-font10.png`. The extreme value was edited back to `-40` before later rounds.

### Stickr 1.6.2

- After emulator restart, the Google-connected `vedad` session and totals remained: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432, DC 0/17, Harry Potter 0/24.
- DC Heroes opened on the Owned filter with “No owned figurines yet”. Not owned listed the missing figurines. Marking VT270 Batgirl changed progress to 1/17 and removed Batgirl from Not owned. Copy Missing reported 16. Chrome paste showed 16 `ID — Name` lines and excluded VT270. The last row included VT287 and VT289. Unmarked Batgirl and restored 0/17. Filter restored to Owned.
- Offline signed-in retest of the 19 December stale-home observation: marked DC VT270, home showed 1/17, and after force-stop/restart still offline home immediately showed 1/17 with Batgirl collected. A second offline pass marked Panini `00`; home showed 6/992 both immediately and after restart. The earlier stale home total did not reproduce. Both marks were undone; DC returned to 0/17 and Panini to 5/992. Wi-Fi and mobile data were re-enabled.
- One Piece Owned showed only VS326 Buggy. Not owned excluded Buggy. All included Buggy. Filter restored to Owned. Progress stayed 1/23.
- Account showed Connected to Google for the enrolled account. Privacy policy opened `https://stickrweb.vercel.app/privacy` and rendered. Account deletion was not opened.
- Landscape: Account remained usable, with the Google email and policy rows below the first screen. Home cards stretched across the width; about one and a half albums were visible, and scrolling reached DC and Harry Potter. Portrait was restored.

### Rummy 3.2.8

- Career ranking at session start: QA_Ana 10, QA_Ben 4, Vedo 3. Background Game Night. Language English.
- RUMMY preset entered `-500`. After Ana R1 `-40` and R2 `-500`, totals were Ana `-540` and Ben `0`. Home/background resume kept the same unfinished game.
- Both players edited to `0`. Finish dialog said every player tied for the lowest total receives one career win. Cancel left the unfinished 0/0 game in place. EXIT discarded it. Ranking stayed Ana 10 / Ben 4 / Vedo 3.
- Players: added `QA_Tmp`, then deleted it. The roster returned to Vedo, QA_Ana, QA_Ben. A confirmation dialog was not present in the dump taken about one second after the delete tap.
- Landscape home showed HOW TO PLAY, PLAY NOW, and a partial PLAYERS row. RANKING appeared after scrolling. Portrait was restored.

### Result / remaining state

The Rummy scoreboard overflow reproduced again on 3.2.8. The 19 December Stickr stale-home total after an offline mark/restart did not reproduce on DC or Panini. No crash/ANR recorded. Exit histories showed this session’s deliberate force-stops. Independent cloud/second-device read-back, account deletion, and physical-device coverage were not performed. No source changes or Play feedback submitted.

Evidence: `output/closed-testing/2026-12-21/` (`stickr-home-start.png`, `stickr-dc-mark.png`, `dc-missing-clipboard.txt`, `stickr-offline-restart.png`, `stickr-panini-offline-restart.png`, `stickr-op-open.png`, `stickr-landscape-home.png`, `rummy-intmin-font13.png`, `rummy-r2-complete.png`, `rummy-tie-finish.png`, `rummy-landscape.png`, `android-diagnostics.txt`).

Left emulator running, Wi-Fi and mobile data enabled, font scale 1.0, portrait. Stickr is on the collection list, signed in as `vedad`, English, totals unchanged. Rummy has no unfinished game; career wins Ana 10, Ben 4, Vedo 3; language English; background Game Night.

## 21 December 2026 — afternoon Play update and retest session

Medium_Phone_API_36.1 / emulator-5554. The emulator was off at session start and was restarted. Only the emulator was used. Both packages still report `installer=com.android.vending`. Session ran approximately 14:11–14:29 Europe/Warsaw.

### Play updates

- Stickr listing showed Open, no update. Tested **1.6.2 (code 15)**. What’s new still says last updated Dec 18, 2026; “Added sound effects to the intro animation.”
- Rummy listing offered Update. What’s new: last updated Dec 20, 2026; “Redesigned end-of-game results with a podium, score chart and quick Play Again. General fixes and improvements.” Installed **3.3.0 (code 12)** at 14:14:35. After install, an in-app update dialog still appeared; it was dismissed and the app was relaunched. The listing then showed Open.
- No feedback was submitted or edited. Free storage was about 595 MiB at start and about 592 MiB at the end.

### Finding: accepted boundary scores still overflow the Rummy scoreboard

Retested on 3.3.0. A completed round with QA_Ana `2147483647` and QA_Ben `0` again wrapped/overlapped on the points tracker (`+214748` / `3647`). Semantics still exposed the full value. The edit dialog still showed `2147483647`. Screenshot: `output/closed-testing/2026-12-21-afternoon/rummy-intmax-330.png`. The extreme value was edited back to `-40` before later rounds.

### Finding: Rummy rename can create duplicate player names

Adding `qa_ana` was blocked with `"qa_ana" Player already exists!`. Renaming QA_Ben to `QA_Ana` succeeded and left two `QA_Ana` rows. Renaming QA_Ben to `qa_ana` also succeeded. Empty rename left the edit dialog open and did not change the name. QA_Ben was restored after each rename. Ranking names and wins stayed Ana 11 / Ben 4 / Vedo 3. Screenshots: `rummy-rename-dup.png`, `rummy-rename-case-dup.png`.

### Stickr 1.6.2

- After emulator restart, the signed-in `vedad` session and totals remained: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432, DC 0/17, Harry Potter 0/24.
- Album reorder: dragging One Piece below Quidditch survived force-stop/relaunch. Original order was restored and confirmed after later relaunch.
- Username validation without keeping a change: `ab` and three spaces both showed “Min 3 characters”. Typing 65 `a` characters was truncated by the field to 64 and Save stored that 64-character name; `vedad` was restored. A later accidental save of `ved` was also restored to `vedad`. Control-character rejection was not confirmed: Tab moved focus, clipboard set was unavailable, and `adb input text` rejected a control character. Account still showed Connected to Google. Account deletion was not opened.
- Harry Potter opened on All at 0/24. Owned showed “No owned figurines yet”. Not owned listed the missing figurines. Marking VD385 Harry Potter changed progress to 1/24. Copy Missing reported 23. Chrome paste showed 23 `ID — Name` entries and excluded VD385. Unmarked VD385 and restored 0/24.
- Quidditch Owned showed only VD390A Severus Snape and VD391A Albus Dumbledore. Not owned excluded those two. All included them. Filter restored to Owned. Progress stayed 2/26.
- Holding Nightfall Studio for about 6 seconds opened Credits, `#01`, `v1.6.2`. Back returned to the collection list.

### Rummy 3.3.0

- Career ranking at session start: QA_Ana 10, QA_Ben 4, Vedo 3. Background Game Night. Language English.
- After restoring ordinary scores, R2 Ana `-40` and Ben `+50` produced totals Ana `-80` and Ben `50`. Finish declared QA_Ana winner. The redesigned results screen showed a podium with QA_ANA `#1` `-80` and QA_BEN `#2` `50`, a SCORE PROGRESS chart for ROUND 2, PLAY AGAIN, and RETURN HOME. Screenshot: `rummy-winner-330.png`.
- Play Again opened Select Players. Career wins became Ana 11. A fresh 0/0 game was exited before any round. Force-stop/relaunch ranking: Ana 11, Ben 4, Vedo 3.
- Long-pressing Nightfall Studio opened About, `v 3.3.0`. CLOSE returned to home.

### Result / remaining state

The Rummy scoreboard overflow reproduced on 3.3.0. Rename still allows duplicate player names, including a case-only difference from an existing name. No crash/ANR recorded. Exit histories showed this session’s Play update for Rummy and deliberate force-stops. Independent cloud/second-device read-back, account deletion, control-character username rejection, and physical-device coverage were not performed. No source changes or Play feedback submitted.

Evidence: `output/closed-testing/2026-12-21-afternoon/` (`stickr-reordered.png`, `stickr-username-min.png`, `stickr-hp-mark.png`, `hp-missing-clipboard.txt`, `stickr-quidditch-notowned.png`, `stickr-credits.png`, `rummy-intmax-330.png`, `rummy-winner-330.png`, `rummy-rename-dup.png`, `rummy-add-case-dup.png`, `rummy-rename-case-dup.png`, `android-diagnostics.txt`).

Left emulator running, Wi-Fi and mobile data enabled, font scale 1.0, portrait. Stickr is on the collection list, signed in as `vedad`, English, totals unchanged. Rummy has no unfinished game; career wins Ana 11, Ben 4, Vedo 3; language English; background Game Night.

## 22 December 2026 — emulator testing

Medium_Phone_API_36.1, emulator-5554. Both Play Early Access listings showed Open with no update offered: Rummy **3.3.0 (12)**, Stickr **1.6.2 (15)**. No physical phone used.

### Rummy

- Reproduced the previously logged scoreboard layout issue on 3.3.0: entered the valid score +2147483647 for QA_Ana and completed R1 with QA_Ben 0. Numeric data and ranking were correct, but the long total overlapped the round-score column and the round score wrapped. Screenshot: `output/closed-testing/2026-12-22/rummy-boundary-completed.png`.
- Edited Ana's R1 score to -40, then entered R2 Ana -140 / Ben +50. Totals -180 / +50 survived force-stop and resume. Finished: results and chart showed Ana first at -180, Ben second at +50; career wins Ana 11→12, Ben remained 4, Vedo remained 3. No unfinished game left.

### Stickr

- Account, collection order and progress loaded: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432.
- In Quidditch's Not owned filter, marked Cedric: he disappeared from that filtered view and progress changed 2→3/26. Disabled Wi-Fi/mobile data, force-stopped and restarted; progress 3/26 and Not owned filter persisted. In Owned, Snape, Dumbledore and Cedric appeared. Unmarked Cedric, re-enabled network and verified original 2/26 on the collection list. Other observed totals unchanged.
- Independent cloud/second-device read-back and complete clipboard payload were not checked.

### Result / state

No new defect reproduced; the previously known Rummy extreme-score layout overlap persists. Process-exit histories showed deliberate force-stops; no app crash/ANR recorded in this session. Emulator Wi-Fi and mobile data enabled. No source changes, release uploads or external feedback submitted.

### 22 December — screenshot clarification and additional testing

Emulator only, Rummy 3.3.0 (12), Stickr 1.6.2 (15). No Play update check was repeated in this continuation.

- Rummy: reproduced +2147483647 for QA_Ana in completed R1. The scoreboard visually overflows/overlaps: the full total intrudes into the neighboring round-score column, and the round score wraps onto two lines. It is not an ellipsis or intentionally shortened `...` value. The UI accessibility text still reports the full correct number. The earlier clear screenshot `output/closed-testing/2026-12-22/rummy-boundary-completed.png` remains available; this continuation's `rummy-overlap-retest.png` shows the same value while the entry sheet is open. An attempted `rummy-overlap-completed-retest.png` was captured before the sheet had actually completed and should not be used as proof of the completed screen.
- Edited Ana's R1 back to -40; R2 Ana -140 and Ben +50 produced -180/+50, survived force-stop/resume, and the result screen/chart showed matching totals and Ana first. Career ranking became Ana 13, Ben 4, Vedo 3.
- Stickr: One Piece started 1/23 with Buggy owned. In Not owned, marked VS329 Luffy (Wanted); it disappeared from that filter and total became 2/23. Offline restart retained 2/23 and Not owned filter; Owned showed Buggy and VS329. Unmarked VS329, re-enabled Wi-Fi/mobile data and confirmed 1/23, Quidditch 2/26, Panini 5/992. Independent remote read-back not verified.
- No new defect reproduced. Exit history showed deliberate force-stops and no recorded app crash/ANR during these checks. Rummy game completed; Stickr remains signed in with original collection totals. No source changes or external feedback.

## 23 December 2026 — emulator continuation

Medium_Phone_API_36.1 / emulator-5554. Both Play tester listings showed Open and no update offered: Rummy 3.3.0 (12), Stickr 1.6.2 (15).

- Rummy: resumed a fresh game after force-stop; Ben -40 / Ana 0 persisted. Edited Ana to -40; both showed 1st. Finished: results screen showed both winners, each #1 at -40. Career counts increased once each (Ana 13→14, Ben 4→5, Vedo remained 3).
- Stickr: One Piece began 1/23 with Buggy owned. In Not owned, marked VS329 Luffy (Wanted); it disappeared from that filter and total became 2/23. Disabled Wi-Fi/mobile data and force-stopped/restarted: account, 2/23 and Not owned filter persisted; Owned showed Buggy and VS329. Unmarked VS329, re-enabled network and confirmed One Piece 1/23, Quidditch 2/26, Panini 5/992. Independent remote read-back not performed.
- No new defect reproduced. Exit records showed deliberate force-stops, no app crash/ANR recorded during this session. Wi-Fi/mobile data restored; Rummy game complete and Stickr original collection totals restored. No source changes or external feedback.

### 23 December — additional emulator edge checks

Emulator-5554, Rummy 3.3.0 and Stickr 1.6.2; no additional Play update check in this continuation.

- Rummy: started three-player game. Entered Vedo -140, Ana -40, Ben +200; force-stop during Ben's unconfirmed entry and resume retained all three values and Ben's entry state. Completed round, finished game: results correctly showed Vedo #1 -140, Ana #2 -40, Ben #3 +200. Career ranking showed Vedo 4, Ana 14, Ben 5.
- Rummy: started another game, entered invalid `2147483648`; displayed the 32-bit range error and Add Point did not advance. Cancelled the unfinished round; all three players showed zero. This empty session remains saved for future testing.
- Stickr: DC Heroes 0/17 Owned filter showed No owned figurines yet; Show all returned the grid. Marked Batgirl; Copy Missing reported 16. Disabled Wi-Fi/mobile data, force-stopped and restarted: DC remained 1/17. Unmarked Batgirl, re-enabled both connections and confirmed DC 0/17. No independent server read-back or full clipboard payload verification.
- No new defect reproduced. App exit histories show deliberate force-stops and no recorded crash/ANR during these checks. Network enabled; Stickr DC restored, Rummy empty game saved. No source edits or external feedback.

### 23 December — longer emulator continuation

Medium_Phone_API_36.1, emulator-5554; Rummy 3.3.0 (12) and Stickr 1.6.2 (15). Both Play listings showed Open, no update. No physical phone used.

- Rummy: selected Vedo, QA_Ana and QA_Ben. R1 Vedo -40, Ana -140, Ben +200; force-stop before confirming Ben and resume retained the pending +200 and other scores. R2 Ana +200, Vedo -140, Ben -40: final Vedo -180, Ana +60, Ben +160. Cancelled an attempted historical score edit; totals unchanged. Results ranked Vedo #1, Ana #2, Ben #3 and career ranking increased Vedo 4→5; Ana 14 and Ben 5 unchanged.
- Stickr: Panini World Cup Host began 0/9, Mexico 0/20 and album 5/992. Marked host 00/FWC1, navigated to Mexico and, offline, marked MEX1. Force-stop/offline restart retained album 8/992, host 2/9 and Mexico 1/20. Unmarked all three, restored Wi-Fi/mobile data and verified host 0/9, Mexico 0/20, album 5/992; Copy Missing reported 987. Full clipboard payload and independent server read-back not tested.
- No new defect reproduced. Process histories show deliberate force-stops, no recorded app crash/ANR in this session. Network restored; Rummy game complete, Stickr progress restored. No source edits or feedback submitted.

## 24 December 2026 — emulator continuation

Medium_Phone_API_36.1 / emulator-5554 only. Google Play showed Open for both Rummy 3.3.0 and Stickr 1.6.2; no update was offered.

- Rummy: started a three-player game and entered Vedo -40 and QA_Ana +50; force-stopped during QA_Ben's entry and resumed with the scores and pending entry intact. Entered Ben -40. Standings showed Vedo and Ben tied for first, and the finished results showed both as winners at -40 and Ana third at +50. The confirmation said both tied winners receive a career win; the updated career counts were not independently verified.
- Stickr: World Cup 2026 began at 0/432 and Mexico 0/17. Marked the Mexico flag; force-stop and restart retained 1/432. Unmarked it and confirmed 0/432 and Mexico 0/17. Independent cloud read-back was not checked.
- No new issue observed in these checks. Further testing was interrupted by an ADB Windows socket resource error; no crash-history inspection was completed. The previously documented extreme-score overlap was not retested. No physical device used.

### 24 December — longer edge-case continuation

Emulator-5554 only. Play showed Open with no update offered for Rummy 3.3.0 and Stickr 1.6.2.

- Rummy: QA_Ana entered the maximum permitted round value 2147483647. The full total overlaps the adjacent round-score column, which wraps; screenshot: output/closed-testing/2026-12-24/rummy-max-score.png. R2 +5 yielded the correct cumulative 2147483652 and persisted through force-stop/resume. Edited R1 to -40: total recalculated to -35 and Ana moved into first; finished results showed Ana -35 and Ben 0. Ana's career wins increased 15 to 16.
- Rummy: selecting only one player kept the selection screen open when Start Game was tapped. On a fresh game, entering 2147483648 displayed the allowed-range error and did not advance. Discarded that unfinished test game.
- Stickr: One Piece initially 1/23 with Buggy owned. Marked VS331 Monkey D. Luffy while offline in the Not owned filter, force-stopped and restarted offline; total persisted at 2/23 and Luffy disappeared from Not owned. Re-enabled network, unmarked Luffy in Owned and confirmed 1/23 with only Buggy visible. Panini remained 5/992; navigated South Korea pages 6 and 7 and back, with 5/20 retained. No independent cloud read-back or full clipboard payload verification.
- Wi-Fi and mobile data restored. Process exit history showed the deliberate force-stops and no crash/ANR entries for this session. No new issue observed beyond the known score overlap; collection test change restored.

### 24 December — additional multi-round and album edge testing

Emulator-5554 only. Both Play listings showed Open and no update; Rummy 3.3.0 and Stickr 1.6.2.

- Rummy: three players, three rounds. R1 Vedo -500, Ana +100, Ben +200; R2 Vedo +200, Ana -140, Ben -500 gave Vedo and Ben tied at -300; R3 Vedo 0, Ben -40, Ana -140 changed the order to Ben -340, Vedo -300, Ana -180. Opened an edit for Vedo R1 and cancelled once, then changed -500 to +50 and saved: order recalculated to Ben -340, Ana -180, Vedo +250. Force-stop/resume retained all three rounds and totals. Completed results showed those totals and Ben as winner. The cancelled edit's intermediate state was not separately inspected.
- Stickr: World Cup/Mexico began 0/432 and 0/17. Marked stickers 2 and 3 on page 1 and 17 on page 2; after force-stop/restart album showed 3/432. Unmarked those; an extra accidental tap on sticker 8 was also undone. Page 2 Check All marked nine stickers (9/432, page complete); repeating Check All retained 9/432. Unmarked all nine, verified 0/432 and Mexico 0/17, then force-stopped/restarted and confirmed 0/432 on home. Panini 5/992, One Piece 1/23 and Quidditch 2/26 unchanged. Independent cloud read-back not tested.
- No new defect observed. Recent exit records show the intentional force-stops, no crash/ANR recorded in this session. The known extreme-score overlap was not retested during this continuation.

### 24 December — different navigation and player-management checks

Emulator-5554 only; Rummy 3.3.0 and Stickr 1.6.2. No new Play update check in this continuation.

- Rummy: navigated How to Play from page 1 to 8, back to 7, then closed. Started with two players; removing one was blocked with Minimum 2 players required. After Ana -40 and Ben +50 in R1, added existing player Vedo; the previous round showed Vedo 0. Cancelled a remove confirmation, then scored R2 Ana +200, Vedo -140, Ben -40. Confirmed removing Vedo; Ben 10 and Ana 160 remained, survived force-stop/resume, and the final results named Ben winner at 10. This test completed a game and changed the test roster's career wins.
- Stickr: switched English to Bosnian, confirmed translated home and collection labels and persistence after force-stop/restart, then restored English. Opened account username editor; empty and two-character values produced Min 3 characters and were not saved. Back navigation returned to the original username vedad. Home counts remained One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432.
- No new issue observed. Recent exit history showed intentional force-stops and no crash/ANR in this continuation. Previously reported extreme-score layout overlap was not retested.

## 25 December 2026 — emulator edge-testing session

Medium_Phone_API_36.1 / emulator-5554 only. Both Play listings showed Open and offered no update. Installed versions from prior session: Rummy 3.3.0, Stickr 1.6.2.

- Rummy: cycled home backgrounds, confirmed Burgundy Club survives force-stop/restart, restored Game Night. Played three-player, two-round game: all 0 in R1 and -140 in R2. A cancelled finish left game available; after restart the final results showed all three #1 at -140. Ranking increased each career win once: Vedo 6→7, QA_Ana 16→17, QA_Ben 8→9.
- Rummy: a round value of -2147483649 produced the range error; -2147483648 was accepted. Adding -40 in the next round produced the correct cumulative -2147483688. The known extreme-score layout overlap also occurs for negative numbers; screenshot output/closed-testing/2026-12-25/rummy-min-cumulative.png. Edited the first score to -40; total recalculated to -80, then finished with Ana -80 and Ben 0. This second game adds another career win for Ana.
- Stickr: DC Heroes started 0/17. Marked distinct VT272 Flash and VT272A Reverse Flash; Owned showed both and Copy Missing reported 15. Offline force-stop/restart retained 2/17 and the Owned filter. Re-enabled connectivity, removed both individually, confirmed 0/17 and the empty Owned state.
- Stickr: Harry Potter started 0/24. Scrolled to last item VD440 Hermione bracelet, marked it, and verified Owned showed that item and Copy Missing reported 23. Unmarked it and confirmed 0/24. Following restart DC and Harry Potter remained 0, One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432. Clipboard payload and independent cloud read-back were not verified.
- Wi-Fi and mobile data restored. Recent process-exit records show intentional force-stops, no recorded crash/ANR during this session. No new issue beyond the known score overlap observed.

## 26 December 2026 — extended emulator session

Medium_Phone_API_36.1 / emulator-5554 only. Play listings for both apps showed Open and no update. Verified Rummy 3.3.0 and Stickr 1.6.2.

- Rummy: completed an eight-round two-player game. R1 Ana -40 / Ben +200. For R2 through R8 entered +200 for the current leader and -140 for the other player; verified alternating leads and final Ben 240 / Ana 340. Scrolled the table back to R1 and edited Ben +200 to -40: total became 0, with Ana 340. Force-stop/resume retained the edited score and game; completed results showed Round 8, Ben winner at 0, Ana second at 340. Screenshot: output/closed-testing/2026-12-26/rummy-eight-rounds.png. Career win awarded for this completed test game.
- Stickr: attempted a collection drag gesture; order remained unchanged, so reorder behavior was not verified. Quidditch began 2/26 with Snape VD390A and Dumbledore VD391A owned. In Not owned, selected Cedric VT393, verified removal and Draco VT394 moving into the first cell, then selected Draco. Offline force-stop/restart retained 4/26. Re-enabled network, opened Owned and removed Cedric and Draco individually after observing the grid reflow. Original two figurines remained; Copy Missing reported 24. Another restart confirmed Quidditch 2/26, One Piece 1/23, Panini 5/992, World Cup 0/432, DC 0/17 and Harry Potter 0/24. Independent cloud read-back and clipboard payload not verified.
- Wi-Fi/mobile data enabled at completion. Recent exit records showed deliberate force-stops, no crash/ANR entries during this session. No new defect observed. Known extreme-score layout overlap was not retested.

### 26 December — interrupted entry and last-page continuation

Emulator-5554 only; both Play listings showed Open and no update. Physical device was also attached but all Android commands explicitly targeted the emulator.

- Rummy: started three-player game. R1 Vedo -140, Ana +200, Ben pending +100. Switched to Stickr for album testing, then returned: Ben's pending entry and Complete action remained. Force-stop/resume also retained the entry and all scores. Completed R1, then R2–R4 entered 0 for current leader, -500 for next player, +5 for third. Final totals Ben -900, Vedo -640, Ana +215. Cancelled a finish confirmation and verified totals unchanged, then finished: results ranked Ben first, Vedo second, Ana third with matching totals. Screenshot output/closed-testing/2026-12-26/rummy-interrupted-four-rounds.png. This completed test game awards a career win.
- Stickr: scrolled Panini category list to the end and opened Coca-Cola page 99/99 at 0/12, album 5/992. Swiping past the last page stayed on 99. Marked CC12 Antonee Robinson: 1/12 and album 6/992 survived emulator screen sleep/wake and app force-stop/restart. Unmarked CC12, navigated back to page 98, confirmed album 5/992 and Coca-Cola 0/12; Copy Missing reported 987. Final restart confirmed original home counts: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432, DC 0/17 and Harry Potter 0/24. Full clipboard payload and independent server read-back not tested.
- No new defect observed. Latest exit records show intentional force-stops, no recorded crash/ANR during this continuation. Known large-score layout issue not retested.

### 26 December — larger-text accessibility checks

Emulator-5554 only, Play listings showed Open with no update. Temporarily changed emulator system font_scale from 1.0 to 1.5 and restored 1.0 at completion.

- Stickr: inspected home and Quidditch Owned at 150% text. The collection grid adapted to two columns, figurine names and counts remained readable, and Copy Missing reported 24. Long album titles used ellipses on home. Screenshots stickr-font150-home.png and stickr-font150-collection.png in output/closed-testing/2026-12-26. No collection selections changed; final original home counts confirmed.
- Rummy: inspected previous three-player results at 150%, then played a fresh two-round game using enlarged controls. R1 Vedo -40, Ana +200, Ben +5; R2 Vedo +200, Ben -140, Ana -40. Final Ben -135, Vedo 160, Ana 160; standings and results correctly showed both latter players #2. Finish confirmation remained usable with its resized buttons. Restored 100% text on results and verified same totals. This completed test game awards Ben a career win. Screenshots rummy-font150-results.png (previous game) and rummy-font150-entry.png in same directory.
- No new issue observed on these inspected screens. Recent process-exit records contained no new crash/ANR entries. Known extreme-score overlap not retested. This was a targeted larger-text check, not a complete accessibility audit.

## 27 December 2026 — decimal validation and collection reordering

Medium_Phone_API_36.1 / emulator-5554 only. Physical phone also attached, all Android commands targeted emulator. Both Play listings showed Open/no update; verified Rummy 3.3.0 and Stickr 1.6.2.

- Rummy: entered 12.5 in a new round; range/whole-number error appeared and Add Point did not advance. Choosing -40 cleared the error. Completed R1 Vedo -40, Ana +30, Ben +20; R2 Vedo +100, Ben -140, Ana +50 gave Ben -120, Vedo +60, Ana +80. Edited Ben R1 to 12.5; Save kept the error/dialog open. Cancelled, verified original totals unchanged, force-stopped and resumed with scores intact. Finished results showed Ben winner at -120, Vedo second at 60 and Ana third at 80. This completed test game awards a career win.
- Stickr: dragged the first collection using its right-side handle to swap One Piece and Quidditch. New order persisted after force-stop/restart. Opening the first card correctly opened Quidditch at 2/26 with original Snape/Dumbledore owned. Restored original order using the handle, restarted again, confirmed One Piece first and Quidditch second with original counts. Screenshot output/closed-testing/2026-12-27/stickr-reordered.png shows temporary order before restoration. Collection progress was not changed; independent server read-back not tested.
- No new defect observed. Recent process-exit records show intentional force-stops with no crash/ANR recorded during this session. Known extreme-score layout issue was not retested.

### 27 December — collection completion and numeric formatting

Emulator-5554 only. No additional Play update check in this continuation.

- Stickr: DC began 0/17. Selected all 17 through Not owned, observing counts at 5, 11 and 17. At 17/17, 100.0%, Not owned showed You own every figurine; Copy Missing showed You have all figurines. Force-stop/restart retained 17/17 on home. Switched to Owned and removed all 17, checking 9/17 then 0/17 and empty Owned state. Final restart confirmed original collection counts and order, including DC 0/17. Screenshot output/closed-testing/2026-12-27/stickr-complete-dc.png shows the complete collection before restoration. Independent cloud read-back not tested.
- Rummy: fresh three-player game accepted Vedo 00040 as 40 and Ana -0 as 0. Clearing Ben's input and tapping Complete produced the whole-number error without advancing. Selected +0 preset, completed round, force-stopped/resumed and confirmed Ana 0, Ben 0, Vedo 40. Finished results showed Ana and Ben both #1 at 0 and Vedo #3 at 40. This test awards each tied winner a career win.
- No new defect observed. Recent exit records show intentional force-stops with no recorded crash/ANR during these checks. Known extreme-score overlap not retested.

### 27 December — twelve-round game and two-page team completion

Emulator-5554 only. Both Play listings showed Open with no update offered.

- Rummy: played twelve rounds with Vedo, Ana and Ben. Each round entered +200 for first player in that round's displayed entry order, -140 for second, +5 for third; all round-completion totals were inspected. App switching at R6 retained Ben -15, Ana 180 and Vedo 225. At R9 Vedo 95 led with Ana/Ben tied at 245; at R12 Vedo 160 led and both others tied at 310. Scrolled back through history to R1 and edited Vedo +200 to -40, giving -80/310/310. Force-stop/resume retained the edit and totals; completed results showed Round 12, Vedo winner -80 and Ana/Ben both #2 at 310. Screenshot output/closed-testing/2026-12-27/rummy-twelve-rounds.png. Completed test game awards a career win.
- Stickr: Panini began 5/992, Mexico 0/20. Check All on page 2 marked its ten stickers only, with page complete and Mexico 10/20. Check All on page 3 completed Mexico at 20/20 and album 25/992. Category showed 100%; force-stop/restart retained album 25/992. Individually removed the ten stickers on each page, verified Mexico 0/20 and album 5/992, then restarted again. Original home totals and ordering confirmed: One Piece 1/23, Quidditch 2/26, Panini 5/992, World Cup 0/432, DC 0/17 and Harry Potter 0/24. Independent cloud read-back not checked.
- No new defect observed. Latest process-exit records show intentional force-stops with no recorded crash/ANR during this continuation. Known extreme-score layout overlap not retested.

### 28 December - second Play emulator and first launch

- Verified one different Google Play account on each AVD without recording identifiers. Both Early Access listings offered Install on Pixel_9. Installed via Google Play and verified com.android.vending as installer for Stickr 1.6.2 (15) and Rummy Tracker 3.3.0 (12). Medium_Phone_API_36.1 had the same Play versions and both listings showed Open.
- Pixel 9 started with 63 MB free. Trimmed regenerable caches and released cached background processes. No app updates or user data were removed. Android reported NORMAL afterward with about 454 MB free. Check storage again before updating.
- Rummy opened on both. Pixel's fresh ranking showed the default player at 0 wins. Medium retained prior rankings of 19, 14 and 8 wins. Stickr on Pixel showed Continue as guest and Continue with Google. Left in-app authentication to the owner. No new account, collection or game created.
- Windows recorded two exits of qemu-system-x86_64-headless.exe (0xc0000005) shortly after launching Stickr on Medium, including a retry with software rendering. The standard emulator with -no-snapshot-load -feature -Vulkan loaded all six previous Stickr counts (1/23, 2/26, 5/992, 0/432, 0/17, 0/24). Both AVDs remained connected at recheck. No Android app crash confirmed. Use the standard emulator configuration for future runs.

### 28 December - on-demand checks on both Play emulators

Medium_Phone_API_36.1 and Pixel_9 only. Both Play listings showed Open on each device. Installed versions were Stickr 1.6.2 (15) and Rummy Tracker 3.3.0 (12). No new crash or ANR seen in exit records. Screenshots are under `output/closed-testing/2026-12-28/`.

**New Rummy bug on Pixel 9.** A deleted player's saved selection allows a game with just one real player.

1. Have two players, select both and start a game. Exit and discard the game. From Players, delete one of those two players.
2. Return to Play Now. Only one row remains but the counter says 2 selected. Start Game opens the tracker with one player. Add Round allowed +5 and completed R1 with a single player.
3. Discard the solo game, force-stop, relaunch and tap Play Now. The count is still 2. Deselecting the only visible player leaves 1 selected. Selecting that player again shows 2.

Expected only current players to count, and Start Game to be blocked below two. Evidence in `pixel-selected-after-restart.png`, `pixel-after-start-deleted.png` and `pixel-solo-round.png`. Local Rummy source saves the reduced roster without removing the deleted ID from saved selections. In `lib/game_flow/phase_one_selection.dart`, saved IDs are all loaded, counted and checked before filtering to actual players. Prune stale IDs on load and deletion and validate the resolved players before starting. Retest with an existing stale selection as well as a fresh deletion. The Pixel roster is back to the original single player and 0 wins. The stale count remains reproducible. No data reset.

- **Other Rummy checks.** Pixel initially blocked a one-player start and rejected a case-only duplicate name. A partial first round resumed on the correct second player after force-stop. Two rounds yielded 60 and 10. Editing the +100 to +50 produced 10 each with both first, preserved on another restart (`pixel-rummy-corrected-tie.png`). Medium rejected -2147483649. At -2147483648 the total still overlaps the wrapped round score (`medium-rummy-min.png`). The edit dialog showed the exact value. Editing to 0 produced a shared first at 0. Both test games were discarded. Medium's original three-player selection and 19/14/8 wins were verified.
- **Stickr.** Both accounts reached their collections. Pixel's One Piece started at 0/23. Marked VS329 and VS334. Both remained in Owned after restart. Medium had VS326 alone in Owned after restart. Removed the Pixel test items and verified 0/23 and All after another restart. Medium was restored to its original 1/23 and Owned. Compared the actual clipboard text sequentially with local album JSON. All names, codes and order matched for Pixel's 21 missing figurines and later all 23, Medium's 22 missing figurines, and Pixel's 432 distinct World Cup codes. The emulators share clipboard contents through the host, so check one copy at a time. Separate accounts do not test same-account cloud sync.

## 30 December 2026 - both Play emulators

Medium_Phone_API_36.1 and Pixel_9 only. Automated QA by Claude, not tester activity. Both Play listings offered no update on either device. Stickr 1.6.2 (15), Rummy Tracker 3.3.0 (12). Screenshots in `output/closed-testing/2026-12-30/`. Rummy's tracker is being redesigned, so layout findings on 3.3.0 are secondary.

- **Rummy, Medium.** A partial round survived rotation to landscape and a force-stop. A player added mid-game and removed mid-round left the turn on the correct next player. Two rounds totalled QA_Ben -90, Vedo -30, QA_Ana 35, also after restart. Game discarded, test player deleted, 19/14/8 wins and the three-player selection verified.
- **Rummy, Pixel.** Stale selection still reproduces: 2 selected with one real player, and 3 selected with two. Fixed in source by commit d373c33, not yet on Play. Renaming a player to an existing name still creates duplicates (`rummy-rename-duplicate-5556.png`). The rename handler in `lib/players_section/players_screen.dart` has no duplicate check. Test player deleted.
- **Rummy questions.** A late joiner starts at 0, which placed them 2nd immediately in a lowest-score-wins game. Confirm whether that is intended. Landscape keypad covers the whole scoreboard. Remove gives no feedback with two players left, while the new design has a hint for this.
- **Stickr, Medium.** Switched to Bosnian, marked sticker 70, restarted: count and language were kept. "Scotland Flag" stays in English in Bosnian mode. Sticker and language restored, original counts verified.
- **Stickr, Pixel.** Figurine marked offline persisted through an offline restart and reconnect. Owned and Not owned filters were correct. Check All marked only the 8 stickers on page 9, and individual removal returned to 0/432. All counts restored. Server read-back not tested.
- Exit records show only deliberate force-stops, and the crash buffers were empty.

### 30 December - second session, Rummy 3.4.0 from Play

Both emulators, automated QA by Claude, not tester activity. Same calendar day as the entry above. Rummy updated through Play from 3.3.0 (12) to 3.4.0 (13) on both. Stickr stayed at 1.6.2 (15). Screenshots in `output/closed-testing/2026-12-30-second/`.

- **Update path passed.** 3.3.0 showed the in-app update prompt and could be dismissed. A game left on player 2 of round 2 in 3.3.0 resumed in 3.4.0 with the same scores and turn. Career wins 19/14/8 were kept.
- **Fixed in 3.4.0.** Renaming to a taken name, also in different case, is blocked. The stale selection saved by 3.3.0 was cleaned and two players are required. Scores of -2147483648 and 2147483647 fit with two players, and -2147483648 fits in a three-player column. Larger values are rejected. Landscape shows the sheet beside the keypad. The two-player minimum is explained.
- **New Rummy finding: deleting a player affects the unfinished game without warning.** With Vedo, Said and Iman in an unfinished game, deleting Said from Players removed Said and their score from it. Deleting Iman as well left one player, and Continue disappeared, so the game could no longer be opened. The confirmation says only "This cannot be undone." See `_delete` in `lib/players_section/players_screen.dart` and `_loadSavedGame` in `lib/layouts/main_layout.dart`. Suggest a warning when the player is in the unfinished game.
- **Still open.** A late joiner starts at 0. Confirm whether that is intended.
- **Other Rummy checks passed.** Finish, results, analytics, win rate, records, past game, editing a past score, discarding a round, and Bosnian. Medium's finished test game added one win to QA_Ben (now 15) and one past game. Pixel is back to one player with 0 wins.
- **New Stickr finding, emulator only: unreliable page swipes.** Panini album, 24 swipes per device at 120 to 900 ms. Page numbers were read from screenshots: 8 swipes ignored, 5 moved two pages, 1 moved backwards (`stickr-swipe-page-numbers.png`). The same kind of swipe in Rummy's table picker worked 18 of 18 on each device, though that screen uses a different swipe method. Cause not established. `_StickerPagePhysics` in `lib/features/stickers/sticker_page_screen.dart` is the first place to look. Confirm on a physical phone before changing it.
- **Stickr checks passed.** Marking inside Not owned, returning after an app switch, and a sticker mark kept after restart. All counts restored.
- No crash recorded in either app.

### 30 December - third session, Rummy 3.5.0 and Stickr 1.6.3 from Play

Both emulators, automated QA by Claude, not tester activity. Same calendar day as the two entries above. Updated through Play from 3.4.0 (13) to 3.5.0 (14) and from 1.6.2 (15) to 1.6.3 (16). The host restarted mid-session with less RAM, so the last part ran one emulator at a time with 2 GB. Screenshots in `output/closed-testing/2026-12-30-third/`.

- **Rummy update passed.** A game saved in 3.4.0 at round 2 resumed with the same scores. 3.4.0 showed the update prompt.
- **Late joiner starting points passed.** A -10 start showed in its own Start row, counted in totals, results, analytics and the past game, and survived a restart. Oversized values were rejected.
- **Delete warning passed.** Both messages appeared (removed from the game, or the game ends). Deleting down to one player cleared the saved game.
- **Landscape scrolling passed.** A newly written round stayed visible.
- **New Rummy finding: rounds before a late join count in records.** Vedo 10 and Said 10 in round 1, Iman joins with 0, everyone scores 10 in round 2. Analytics shows "Best round: Iman, round 1, 0", but Iman did not play round 1 (`rummy-350-bestround-5556.png`). `_addPlayer` in `lib/game_flow/phase_two_tracking.dart` backfills 0 into earlier rounds, and `_extreme` in `lib/game_flow/game_moments.dart` reads them without checking `LateJoin.after`. The sheet and past game also show 0 for those rounds, where a blank would be clearer.
- **Stickr swipes passed.** 24 of 24 on each emulator moved exactly one page in the right direction, at 120 to 900 ms. A sticker could be tapped right after a swipe. Not checked on a physical phone.
- **Stickr counts unchanged** after the update on both.
- Test players removed. Medium keeps one more past game and a ninth win for Vedo. Pixel keeps one past game. No Stickr or Rummy crash recorded in the final crash-buffer checks.
