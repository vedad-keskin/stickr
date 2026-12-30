# Stickr and Rummy Tracker | December 28, 2026 to January 10, 2027

One optional check per day, done by the owner. Use a real game or collection session whenever it fits. Skip busy days without catching up. Keep both closed tracks open. No one needs a reminder or a daily opening routine.

- **Phone A** is your normal Play install. **B** checks what actually synced. **C** covers small screens, larger text and updates. You operate all three. Use test data and avoid changing a real game or collection.
- **On-demand testing** starts only when you ask in chat, for example, "Do today's testing." The scheduled check-in is paused. Check Play for updates and test both apps on Medium_Phone_API_36.1 and Pixel_9 only. Rotate scenarios, revisit open bugs and log each build, result or reason skipped. Label local tests separately. Leave physical phones to the owner.
- **Emulator setup verified December 28.** The AVDs have different Play accounts. Both have Play installs of Stickr 1.6.2 (15) and Rummy 3.3.0 (12). Recheck versions and storage before updates. Stickr has its own sign-in screen. Use the same in-app test account on two phones for sync checks. Both emulators count as automated QA.
- **Evidence** can be one line here in chat, such as `Stickr / phone B / build / expected / observed`. Include a screenshot only if useful. Keep owner checks, [emulator and local QA](closed-testing-log.md), and any voluntary feedback separate. Leave unknown activity unknown.

## Two weeks of checks

| Date | Your check | What to look for |
| --- | --- | --- |
| Dec 28 | Stickr on A and B | Start online with the same Google test account, album and matching counts. Pick a missing code. Take A offline, mark it, reconnect. Check B before editing there. Once it appears, undo on B and confirm A returns to baseline. If devices disagree, stop and record both states. |
| Dec 29 | Rummy on A | Use a test game. Enter Ana -40 and Ben 50, then Ana 100 and Ben -40. Reopen and verify 60 and 10. Correct Ana's 100 to 50. Both should show 10 and share first place. |
| Dec 30 | Stickr on A | Paste Copy Missing into a private note. Compare actual codes before and after marking one missing sticker. Only that code should disappear. Restore it. |
| Dec 31 | Rummy on C | Try long player names and larger text. Check whether standings and individual scores are readable. Restore text size. |
| Jan 1 | Stickr on A | After initial sync, change one test item offline, close and reopen offline. Confirm it persisted. Reconnect, check B and restore. |
| Jan 2 | Rummy on A | Switch away halfway through entering a round. Return and finish it. Check for lost entries or duplicate rounds. |
| Jan 3 | Both in Play Console | Compare each app's opt-in status, private feedback, crashes, ANRs and pre-launch findings with the starting snapshot. Pick the most consequential reproducible issue, if any. |
| Jan 4 | Stickr on C | Change albums and return. Check that similar codes in different albums keep their own state. |
| Jan 5 | Rummy on A | Compare a game with a paper tally. Edit an early score in a test game and verify all later totals. |
| Jan 6 | Either app on C | If Play offers an update, note the version and saved progress first. Update through Play, then compare. Otherwise revisit the most uncertain result. |
| Jan 7 | Stickr on B | Check a real collection change or swap against the missing list. Note any confusing steps. |
| Jan 8 | Rummy on C | Recheck large negative scores on the Play build using test players. Check for wrapped digits and overlapping columns. Capture the build and screenshot if it fails. |
| Jan 9 | Whichever app needs it | Repeat the highest-risk check on a second device. For fixes, compare the original failure with the released build. |
| Jan 10 | Both in Play Console | Review each app separately. List observed use, feedback received, fixes shipped, retest results and remaining uncertainty. |

## Decisions

Today, record each app's Play version, continuous opt-in status, private feedback and stability reports. Use the same checks on January 3 and 10. If a genuine report arrives, prioritize it over the calendar. Reproduce it, decide whether a change is warranted, and verify any fix on the build distributed by Play. Avoid releases just to show activity.

December 28 local baseline: Stickr passed 29 collection session tests. Rummy passed 13 scoreboard layout tests, including boundary scores. Flutter flagged a missing `assets/audio/` directory declared in Rummy's `pubspec.yaml`. Confirm the declaration before the next build. These checks leave cross-device sync and the Play version of the scoreboard unverified.

**January 11 is a review date.** The December 27 emails ask for 14 additional days of closed testing with real people. [Google's requirements](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) include at least 12 testers per app continuously opted in for the preceding 14 days at application. Google also considers engagement. Your phones give one person's experience. Automation provides technical evidence only.

For each app, check Console eligibility and whether you can accurately describe actual tester use, how feedback arrived, what you changed and why the release is ready. If independent use is still unknown, keep that track open. Count only voluntary reports you received as tester feedback. A quiet [private Play feedback channel](https://support.google.com/googleplay/answer/7003180?hl=en) is enough to let people respond on their own terms.
