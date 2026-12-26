# Phase 1 · Android review of 89 views

[Project guide](../README.md) · [Visual comparison gallery](../previews/android/audit/index.html) · [Mockups](mockups/README.md) · [Release checks](RELEASE-PLAN.md)

Build 4003 passed the 33-view Android language suite with 99 additional size and text-scale checks. See the [new screens](../previews/android/communication/). The original gallery predates build 4003. The current language suite uses 20a–21c and 26a for communication challenges and keeps 22–24 for contextual word help and saved reviews.

## How to read the results

Each row links a Flutter frame from the preview on the Android 16 ARM64 emulator to its design board. A, B and C follow the board from left to right. Board 29 runs from top to bottom. The screenshots come from isolated routes, so the app-wide synthetic preview banner, status bar, platform keyboard and file picker are outside the captured area. All speech in this audit is synthetic. The images are QA artifacts and stay outside the installable package.

All 89 panel references were exercised on Android. The 89 captures contain 88 distinct images. Boards 15B and 30A both show Growth before the first practice session and intentionally share one empty state. The automated checks cover rendering and selected interactions. Separate integration tests cover the complete offline journey with on-device persistence. Screens use deterministic learner histories, prepared answers and controlled failure states where noted. A captured view alone does not certify every action or pixel-level parity.

## Changes made during the review

The [nine character portraits](../assets/portraits.png) use a separate transparent sheet. See the [portrait brief](mockups/PROMPTS.md#practice-portraits). The [16 original illustrations](../assets/scenes.png) share one bundled image. Flutter draws additional illustrations for [study and search](../lib/language/study_art.dart), [settings](../lib/settings/settings_art.dart), [regional landmarks](../lib/practice/world.dart) and [listening checks](../lib/practice/checkpoint.dart). [VocoArt](../lib/shared/art.dart) reduces artwork on short phones and hides it in landscape below 480 logical pixels, with an open keyboard or when enlarged text needs more space. Interactive text, highlights, progress and buttons remain Flutter controls. See the [art brief](mockups/PROMPTS.md#phase-1-illustration-atlas).

| Boards | Implementation |
|---|---|
| 01–07 and 10 | Added illustrated practice menus, expandable lessons, course and checkpoint progress tracks, Arena level selection and workout reflection. Increased pronunciation text size and kept the selected word visible across layout changes. |
| 08–09 and 12 | Added direct actions to continue without recording or manage storage, searchable saved prompts, a named delete confirmation and an empty-library action. |
| 11 and 13–15 | Added a minimum text size slider, untimed practice, appearance settings, motion and contrast preferences, automatic word list expansion, help and voice credits. Theme selection is checked in the full app shell as well as isolated dark screens. |
| 16–19 | Added a pause sheet and a lesson grammar tip. First-choice corrections remain available after retries. |
| 20–26 | Added search-result examples and a clear action on unsuccessful lookups. Shortened history rows and corrected singular labels. |
| 27–30 | Added a landscape history pane with relative duration bars. The dashboard retains its range menu on compact and large-text displays. |

### Refinements in the latest pass

- Today introduces the first lesson with “Start speaking”. Learners with progress see “Ready to practice?”. [Practice scenes](../lib/practice/practice_art.dart) pair portraits with a listening cue, a conversation, a calendar or a celebration.
- World shows four full-width region buttons. Each selection scrolls to the corresponding clip list. The checkpoint globe and headphones distinguish assessment from regional practice.
- The dictionary uses different book illustrations for search and bookmarks. The appearance screen uses a sun and moon. Storage, export and privacy use a locked phone, a spreadsheet and a shield.
- The welcome and first lesson share the conversation illustration. Recording pairs a headphone listener with a second speaker. The waveform uses microphone measurements, so a silent emulator produces a flat trace.
- Tappable practice phrases use larger type. Long lines wrap and the active phrase uses dark lettering on yellow in both themes. The compact dashboard pairs a [flower illustration](../lib/growth/bloom.dart) with practice totals.
- Dialogue uses alternating speech bubbles. Expand either line for word practice. When both clips are available, **Replay exchange** plays the opening and response in sequence.
- Saved takes are grouped by day. The waveform moves above playback controls below 350 logical pixels. The comparison question follows the takes.
- Grammar examples and recall exercises use smaller action groups. The appointment scene pairs the speaker and calendar.
- Growth uses a [vector seedling](../lib/growth/seedling.dart) before the first session. The split history view shares the available safe area. The export preview lists report fields without displaying private recordings.

## Reflow results

Four Android integration groups passed with 89 distinct panel IDs. For each panel, the harness first captured the Flutter frame, then resized the same mounted route through three additional profiles and restored the original size. The test checked for Flutter exceptions on every transition. The 267 additional layout checks produced no reported overflow or layout exceptions. Only the initial frame per panel is saved in the gallery.

| Profile | Logical pixels | Settings |
|---|---|---|
| Compact Android | 320 × 568 | Double text size, 24 top and 16 bottom inset |
| Simulated iPhone portrait | 393 × 852 | 47 top and 34 bottom inset |
| Simulated iPhone landscape | 844 × 390 | 48 side and 21 bottom inset |

These are Flutter constraint and inset changes on one Android emulator. They do not exercise the iOS runtime, native font rendering, VoiceOver or a physical device. Actions were performed in the primary layout. Resizing tests cover the rendered content and cannot certify every off-screen row.

## iPhone Simulator verification

After [Xcode setup](../README.md#4-run-on-iphone), run the [iPhone suite](../tool/test_iphone.sh) on a dedicated simulator. It checks the preview bundle ID before granting microphone access, validates each expected panel ID, and then runs both offline journeys. Use the simulator log independently of this Android gallery. The native iOS run remains pending.

## Reproduce on a dedicated emulator

1. Follow the [Android setup](../README.md#3-run-on-android). Use a disposable emulator, disable host microphone input and turn on airplane mode. The recording suite creates and discards two short test drafts.
2. Run the preview once, grant recording permission while in use, then quit. Keep the same debug install. If the permission prompt appears again, the test needs a preauthorized emulator.
3. Run the suite from the project root. Replace EMULATOR_ID with the identifier shown by Flutter.

```sh
flutter test integration_test/all_views_test.dart --flavor preview -d EMULATOR_ID -r expanded 2>&1 | tee audit.log
```

The [view harness](../integration_test/view_audit.dart) captures app frames before resizing the same route. Each completed state prints a VIEW line. For a subset, run the [practice](../integration_test/practice_audit_test.dart), [language](../integration_test/language_audit_test.dart), [recording](../integration_test/recording_audit_test.dart) or [settings](../integration_test/settings_audit_test.dart) test file. The frames are temporary inside the debug app cache. To copy the current frames while the suite is still running use the following command in a second terminal. The app may be removed at test completion.

```sh
adb -s EMULATOR_ID exec-out run-as app.voco.voco.preview tar -cf - -C cache/view-audit . > frames.tar
```

Use a fresh capture directory for each run. Extract repeated snapshots from the same run there until the last frame has been saved. After the test passes, the [gallery tool](../tool/refresh_gallery.py) checks each view ID, its metadata and the PNG boundaries before copying any files. Omit `--apply` for validation only.

```sh
mkdir -p frames
tar -xf frames.tar -C frames
python3 tool/refresh_gallery.py frames audit.log --apply
python3 tool/check_docs.py
```

## Panel index

| View | Android frame | Reference | Fixture or difference |
|---|---|---|---|
| 01A | [First launch](../previews/android/audit/01a.png) | [01](mockups/01-welcome.png) | Welcome uses an offline illustration. Returning learners can also reach grammar and World directly. |
| 01B | [Learning preferences](../previews/android/audit/01b.png) | [01](mockups/01-welcome.png) | Same flow |
| 01C | [Returning learner](../previews/android/audit/01c.png) | [01](mockups/01-welcome.png) | Seeded lesson and bookmarks |
| 02A | [Learning path](../previews/android/audit/02a.png) | [02](mockups/02-path.png) | Lessons expand under six stages. Expand either speech bubble for word practice. Replay exchange requires both audio clips. |
| 02B | [Conversation](../previews/android/audit/02b.png) | [02](mockups/02-path.png) | Same flow |
| 02C | [Select an individual word](../previews/android/audit/02c.png) | [02](mockups/02-path.png) | Same flow |
| 03A | [Repeat aloud](../previews/android/audit/03a.png) | [03](mockups/03-speaking.png) | Recording is optional. Adapt and reply are separate steps with reveal controls. |
| 03B | [Change the example](../previews/android/audit/03b.png) | [03](mockups/03-speaking.png) | Same flow |
| 03C | [Independent reply](../previews/android/audit/03c.png) | [03](mockups/03-speaking.png) | Same flow |
| 04A | [Practice library](../previews/android/audit/04a.png) | [04](mockups/04-practice.png) | Five activities lead to review and optional reflection. Lower actions require scrolling on compact phones. |
| 04B | [Workout in progress](../previews/android/audit/04b.png) | [04](mockups/04-practice.png) | Seeded third activity |
| 04C | [Workout recap](../previews/android/audit/04c.png) | [04](mockups/04-practice.png) | Seeded completed slots |
| 05A | [Studio stress contrast](../previews/android/audit/05a.png) | [05](mockups/05-drills.png) | The Arena level selector and untimed speaking are available. Timers never award a grade. |
| 05B | [Arena level two](../previews/android/audit/05b.png) | [05](mockups/05-drills.png) | Same flow |
| 05C | [Timed speaking prompt](../previews/android/audit/05c.png) | [05](mockups/05-drills.png) | Same flow |
| 06A | [Choose a region](../previews/android/audit/06a.png) | [06](mockups/06-world.png) | Each question has its own step. You can go back and change your answer before submitting. Synthetic audio and transcript assistance are disclosed. |
| 06B | [World listening question](../previews/android/audit/06b.png) | [06](mockups/06-world.png) | Simulated playback completion |
| 06C | [Assisted answer review](../previews/android/audit/06c.png) | [06](mockups/06-world.png) | Synthetic preview scoring |
| 07A | [Connect scenario](../previews/android/audit/07a.png) | [07](mockups/07-connect.png) | Compare responses after revealing an example. Self-ratings remain optional. |
| 07B | [Compare responses](../previews/android/audit/07b.png) | [07](mockups/07-connect.png) | Choice with feedback and checklist |
| 07C | [Review and reflection](../previews/android/audit/07c.png) | [07](mockups/07-connect.png) | Same flow |
| 08A | [Private timed recording](../previews/android/audit/08a.png) | [08](mockups/08-recording.png) | Android virtual microphone. Host sound disabled. |
| 08B | [Compare two unsaved takes](../previews/android/audit/08b.png) | [08](mockups/08-recording.png) | Same flow |
| 08C | [Save or discard recordings](../previews/android/audit/08c.png) | [08](mockups/08-recording.png) | Same flow |
| 09A | [Skill history and library](../previews/android/audit/09a.png) | [09](mockups/09-growth.png) | Uses the current Growth design on board 27 |
| 09B | [Saved takes](../previews/android/audit/09b.png) | [09](mockups/09-growth.png) | Two generated waveform fixtures, playback excluded |
| 09C | [Delete one take](../previews/android/audit/09c.png) | [09](mockups/09-growth.png) | Same flow |
| 10A | [Listening checkpoint](../previews/android/audit/10a.png) | [10](mockups/10-checkpoint.png) | These examples use assisted results. No synthetic result contributes to verified progress. |
| 10B | [Checkpoint question](../previews/android/audit/10b.png) | [10](mockups/10-checkpoint.png) | Simulated playback completion |
| 10C | [Checkpoint breakdown](../previews/android/audit/10c.png) | [10](mockups/10-checkpoint.png) | Seeded answers, preview always assisted |
| 11A | [Settings](../previews/android/audit/11a.png) | [11](mockups/11-settings.png) | The CSV preview summarizes included fields. The native destination picker is separate. |
| 11B | [Storage and data](../previews/android/audit/11b.png) | [11](mockups/11-settings.png) | Same flow |
| 11C | [CSV preview](../previews/android/audit/11c.png) | [11](mockups/11-settings.png) | Same flow |
| 12A | [Microphone denied](../previews/android/audit/12a.png) | [12](mockups/12-recovery.png) | Simulated OS permission response |
| 12B | [Insufficient storage](../previews/android/audit/12b.png) | [12](mockups/12-recovery.png) | Simulated one byte available |
| 12C | [Confirm data reset](../previews/android/audit/12c.png) | [12](mockups/12-recovery.png) | Same flow |
| 13A | [Accessibility](../previews/android/audit/13a.png) | [13](mockups/13-preferences.png) | Text size can be increased above the device default |
| 13B | [Theme selection](../previews/android/audit/13b.png) | [13](mockups/13-preferences.png) | Same flow |
| 13C | [Dark lesson player](../previews/android/audit/13c.png) | [13](mockups/13-preferences.png) | Same flow |
| 14A | [Privacy](../previews/android/audit/14a.png) | [14](mockups/14-help.png) | Offline help groups questions into expandable sections. |
| 14B | [Offline help](../previews/android/audit/14b.png) | [14](mockups/14-help.png) | Same flow |
| 14C | [About Voco](../previews/android/audit/14c.png) | [14](mockups/14-help.png) | Same flow |
| 15A | [First Today visit](../previews/android/audit/15a.png) | [15](mockups/15-first-use.png) | The first visit offers real actions. The empty library explains how to create a take. |
| 15B | [First Growth visit](../previews/android/audit/15b.png) | [15](mockups/15-first-use.png) | Same flow |
| 15C | [No saved takes](../previews/android/audit/15c.png) | [15](mockups/15-first-use.png) | Same flow |
| 16A | [Resume Grammar Studio](../previews/android/audit/16a.png) | [16](mockups/16-grammar.png) | The stage comparison expands inline. Resume uses a saved prompt index. |
| 16B | [Clarify stage](../previews/android/audit/16b.png) | [16](mockups/16-grammar.png) | Same flow |
| 16C | [Compare direct and polite questions](../previews/android/audit/16c.png) | [16](mockups/16-grammar.png) | Examples expand inline. |
| 17A | [Appointment prompt](../previews/android/audit/17a.png) | [17](mockups/17-grammar-practice.png) | The lesson tip opens over the same lesson. Return preserves the current step. |
| 17B | [Spoken example](../previews/android/audit/17b.png) | [17](mockups/17-grammar-practice.png) | Optional rating appears after the final prompt. |
| 17C | [Lesson tip sheet](../previews/android/audit/17c.png) | [17](mockups/17-grammar-practice.png) | Same flow |
| 18A | [Selected quick check](../previews/android/audit/18a.png) | [18](mockups/18-grammar-check.png) | Closed choices are scored. A later retry leaves the first answer in history. |
| 18B | [Correct explanation](../previews/android/audit/18b.png) | [18](mockups/18-grammar-check.png) | Same flow |
| 18C | [Correction after a retry](../previews/android/audit/18c.png) | [18](mockups/18-grammar-check.png) | Same flow |
| 19A | [Station challenge](../previews/android/audit/19a.png) | [19](mockups/19-grammar-transfer.png) | The recap shows actual completed work. A pause sheet offers to continue or leave. |
| 19B | [Stage recap](../previews/android/audit/19b.png) | [19](mockups/19-grammar-transfer.png) | Shows the actual partial progress of this fixture. |
| 19C | [Pause and resume prompt](../previews/android/audit/19c.png) | [19](mockups/19-grammar-transfer.png) | Same flow |
| 20A | [Offline dictionary](../previews/android/audit/20a.png) | [20](mockups/20-dictionary.png) | Browse limits results to a stage. Review starts from up to five entries. |
| 20B | [Browse stages](../previews/android/audit/20b.png) | [20](mockups/20-dictionary.png) | Same flow |
| 20C | [Clarify vocabulary](../previews/android/audit/20c.png) | [20](mockups/20-dictionary.png) | Same flow |
| 21A | [Inflected search](../previews/android/audit/21a.png) | [21](mockups/21-dictionary-search.png) | Search distinguishes exact forms, suggested spelling and missing terms. |
| 21B | [Spelling suggestion](../previews/android/audit/21b.png) | [21](mockups/21-dictionary-search.png) | Same flow |
| 21C | [No local result](../previews/android/audit/21c.png) | [21](mockups/21-dictionary-search.png) | Same flow |
| 22A | [Word definition](../previews/android/audit/22a.png) | [22](mockups/22-entries.png) | The meaning sheet retains lesson position. Phrase entries remain one dictionary item. |
| 22B | [Meaning over lesson](../previews/android/audit/22b.png) | [22](mockups/22-entries.png) | Same flow |
| 22C | [Saved phrase entry](../previews/android/audit/22c.png) | [22](mockups/22-entries.png) | Same flow |
| 23A | [Empty bookmarks](../previews/android/audit/23a.png) | [23](mockups/23-saved.png) | Removing a bookmark asks for confirmation. The paused queue is separate from history. |
| 23B | [Bookmarks with paused review](../previews/android/audit/23b.png) | [23](mockups/23-saved.png) | Same flow |
| 23C | [Confirm bookmark removal](../previews/android/audit/23c.png) | [23](mockups/23-saved.png) | Bookmark confirmation sheet. |
| 24A | [Recall a word](../previews/android/audit/24a.png) | [24](mockups/24-recall.png) | The example starts hidden. Recall ratings are voluntary and self-reported. |
| 24B | [Compare a reply](../previews/android/audit/24b.png) | [24](mockups/24-recall.png) | Same flow |
| 24C | [Review ratings](../previews/android/audit/24c.png) | [24](mockups/24-recall.png) | Same flow |
| 25A | [Seven-day practice history](../previews/android/audit/25a.png) | [25](mockups/25-history.png) | Fixture practices on one day. |
| 25B | [First answers by stage](../previews/android/audit/25b.png) | [25](mockups/25-history.png) | Same flow |
| 25C | [First-choice correction](../previews/android/audit/25c.png) | [25](mockups/25-history.png) | Same flow |
| 26A | [Dark dictionary search](../previews/android/audit/26a.png) | [26](mockups/26-access.png) | OS keyboard is outside the Flutter capture. |
| 26B | [Dark word list](../previews/android/audit/26b.png) | [26](mockups/26-access.png) | Word targets expand inside the lesson. |
| 26C | [Dark Grammar Studio](../previews/android/audit/26c.png) | [26](mockups/26-access.png) | Same flow |
| 27A | [Growth dashboard](../previews/android/audit/27a.png) | [27](mockups/27-dashboard.png) | Seeded two-week history |
| 27B | [Daily activity comparison](../previews/android/audit/27b.png) | [27](mockups/27-dashboard.png) | Same flow |
| 27C | [Listening progress](../previews/android/audit/27c.png) | [27](mockups/27-dashboard.png) | Fixture scores for two unassisted checks, unrelated to preview audio |
| 28A | [Compact Android dashboard](../previews/android/audit/28a.png) | [28](mockups/28-size-variants.png) | The range selector collapses to a menu on compact and large-text layouts. |
| 28B | [iPhone geometry](../previews/android/audit/28b.png) | [28](mockups/28-size-variants.png) | Simulated on Android |
| 28C | [Large text dashboard](../previews/android/audit/28c.png) | [28](mockups/28-size-variants.png) | Same flow |
| 29A | [Landscape dashboard](../previews/android/audit/29a.png) | [29](mockups/29-landscape.png) | Wide phones use two panes with scrolling. Top and bottom images correspond to A and B. |
| 29B | [Landscape playback](../previews/android/audit/29b.png) | [29](mockups/29-landscape.png) | Same flow |
| 30A | [No practice history](../previews/android/audit/30a.png) | [30](mockups/30-history-states.png) | Empty, single-day and inactive weeks have distinct messages and next steps. |
| 30B | [One day of activity](../previews/android/audit/30b.png) | [30](mockups/30-history-states.png) | Fixture history only |
| 30C | [Inactive week](../previews/android/audit/30c.png) | [30](mockups/30-history-states.png) | Seeded previous week and unfinished lesson |

## Visual differences still visible in the comparison gallery

| Boards | Difference |
|---|---|
| [01](../previews/android/audit/index.html#b01), 03, 08 and 15 | Welcome and Today still share one source illustration. Dialogue, recording and practice use portraits from a separate sheet. Poses and framing differ from the boards. |
| [02](../previews/android/audit/index.html#b02), 05, 07 and 17 | Word practice, microphone options and reflection add rows. Longer prompts can push the final action below the fold. |
| [06](../previews/android/audit/index.html#b06) and 10 | Each region has its own landmark. The World page also includes a clip list below the region choices. The preview discloses synthetic audio. Only recordings display measured microphone levels. |
| [16](../previews/android/audit/index.html#b16) through 26 | The app uses the current curriculum. Sentence length, practice controls and fold-out examples change card heights. Some scenes reuse a calendar, book or listener. |
| [27](../previews/android/audit/index.html#b27) through 30 | The dashboard uses local dates and actual totals. Short landscape layouts omit decorative artwork and keep both panes scrollable. |

## Open checks

The app reuses illustrations across several scenes. Artwork, copy, panel spacing and action placement differ from the artboards. Compact layouts can require scrolling to reach secondary actions. Verify physical audio quality, native iPhone behavior, screen readers and OS handoffs independently. The human voice pack, assessment validation and publisher signing remain release dependencies.
