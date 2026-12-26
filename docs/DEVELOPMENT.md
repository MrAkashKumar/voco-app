# Phase 1 development and verification

[Project index](../README.md) · [High-level design](HIGH-LEVEL-DESIGN.md) · [Component contracts](LOW-LEVEL-DESIGN.md)

## Local environment

Flutter 3.50.4, Dart 3.14.4, JDK 17 and Android SDK 36 on Apple silicon. The temporary SDK for this development session is under /private/tmp/voco-sdk. Future work should use a persistent SDK installation. Run the commands in the [README](../README.md#2-set-up-the-project) from the directory containing pubspec.yaml.

## Build 4005

The [sound lessons](../lib/practice/sound_content.dart) add ten Studio activities. Their [vector diagrams](../lib/practice/mouth_art.dart) illustrate the initial consonant and transition to the vowel. They do not model the full word or score pronunciation. Each transition lasts 780 ms. Reduced motion skips interpolation. The [sound test](../integration_test/sound_test.dart) exercises the controls and local samples. The [layout tests](../test/mouth_test.dart) check all positions with doubled text.

## Build 4004

The [recording test](../integration_test/take_playback_test.dart) used the virtual microphone on the offline Android emulator. It verified Play, Pause, a pause longer than the take, Resume, completion, replay and Stop. The [guide test](../integration_test/voice_guide_test.dart) verified phrase changes and captured Studio and Arena on the emulator. The pacing animation uses the local PNG portraits and follows text length independently of sample playback. No automatic speech assessment is performed.

## Audio editions

| Build | Identity | Asset path | Evidence |
|---|---|---|---|
| preview | app.voco.voco.preview | assets/preview | Synthetic practice samples only. The app displays a preview notice. Results are always assisted. |
| store | app.voco.voco | assets/voice | Empty human pack until approved recordings arrive. Written fallback remains available. No synthetic assets. |

The app loads the index for the selected Flutter flavour at startup. Android product flavours and iOS schemes also separate installation identity. The production review switch in lib/audio/audio.dart stays false. Reserve real application IDs and signing credentials before publication.

The development pack contains 1,450 mono MP3 files serving 1,734 text selections. The 16 training scripts and eight checkpoint scripts are distinct. Two generated voices alternate across World clips. They are listening fixtures, never models of Singaporean, Filipino, British or American accents. Single-word normalization reuses some files. Synthetic pronunciation may be wrong, especially for names, homographs and isolated words. No voice model or generation engine runs in the app.

### Rebuilding development fixtures

Use Python 3.14 with piper-tts 1.9.2, lameenc 1.9.0 and NumPy 2.5.5 in a separate build environment. Check the installed encoder version before recreating the pack. The rendering command takes local Piper models en_US-lessac-medium and en_GB-alba-medium with adjacent configuration files. It never reads learner recordings. The checked-in pack is sufficient for normal app builds.

```sh
dart tool/voice_catalog.dart | python3 tool/render_preview.py /path/en_US-lessac-medium.onnx /path/en_GB-alba-medium.onnx
flutter test test/audio_catalog_test.dart
```

Regenerate into a fresh empty preview directory when changing voice models. Review the resulting files and index together. Review rights before distributing any media. The human pack requires separate licensing, speaker and pronunciation checks and controlled assessment validation.

## Test evidence

- Flutter analysis passed. All 84 host tests passed, including persisted appearance, motion and contrast controls. Widget journeys complete all 12 communication challenges, 12 course lessons, 30 Studio drills, 50 Arena drills, 14 Speak prompts, eight Connect scenarios and 16 World transcripts. The suite covers real SQLite save, rollback and reopening, CSV, dashboard rules, curriculum, bookmark filtering, grammar, workout recovery and World controls. Test storage adapters isolate widget timing. Checkpoint tests include preview, help, failure and interruption.
- The phone matrix mounts 20 screens for Flutter Android and iOS targets at 320 × 568 with double text size, 393 × 852 and 844 × 390 with simulated system insets. Tests also exercise rotation and keyboard changes. This covers selected screens and states.
- A headless Android 16 (API 36) ARM64 virtual Pixel launched the preview with airplane mode enabled before first open. Tested Skip, Today, World, Delivery, playback completion, both correct choices, explanations, selecting “boxes”, slow playback, process restart and Growth. One completed activity persisted. Emulator host audio output was disabled. The test verifies playback state and interactions, without certifying audible sound quality or hardware latency.
- iOS Swift parsing, property lists, schemes and project structure can be checked here. Full Xcode is absent. Native compilation, provisioning, Simulator and iPhone hardware tests remain open.
- Gradle warns about older Kotlin plugin usage in file_picker and record_android. Recheck compatibility before upgrading Flutter.

## Device journey and mockup coverage

The [89-view index](VIEW-AUDIT.md) links each reference to a matching emulator state. Use the [offline gallery](../previews/android/audit/index.html) for a visual comparison. Controlled permission and storage responses test recovery without filling the device. Review scores and saved waveforms use test fixtures. The two real recording interactions use the virtual microphone. An in-app dark theme, high contrast, automatic word lists and reduced motion are covered separately by [the app shell test](../test/appearance_test.dart).

The earlier [integration test](../integration_test/offline_test.dart) passed on the Android 16 (API 36) ARM64 emulator with airplane mode enabled in both flavors. The preview replayed a complete lesson exchange in order without awarding completion, exercised slow repeated word playback and completed a World clip. The store build used written prompts. Both editions reopened a temporary on-device database and retained history and bookmarks. The integration test uses the Flutter debug bridge. Release package verification is separate.

| [Mockup boards](mockups/README.md) | Exercised | Still to verify |
|---|---|---|
| 01–05, 07, 15 | Skip and guided setup, lesson completion, drills, recovery, workout retries and recap | Full week on physical phones, artwork and spacing at every breakpoint |
| 06, 10 | World, two answers, assisted scoring and checkpoint interruptions | Approved human voices, listening quality and independent assessment |
| 08–09, 11–14 | Saved audio logic, goals, accessibility, microphone settings, privacy, help, export preview and reset cancellation | Hardware interruptions, low storage, system file providers and backup restore |
| 16–19 | All six stages, spoken prompts, recap and challenge | Native screen readers and editorial review |
| 20–24 | All 36 definitions at double text in landscape, search, save and resume | Physical keyboard, native assistive navigation and pronunciation review |
| 25–30 | Growth range, history, data rules, platform insets, rotation and text scaling | Native iPhone comparison, final editorial artwork and hardware benchmarks |

Flutter iOS engine artifacts were cached. Swift parsing and plist, scheme XML and project syntax checks passed. The [simulator runner](../tool/test_iphone.sh) now includes the 89-view audit followed by the two offline journeys. It passed shell syntax and detected missing Xcode. This does not verify native builds or simulator behavior. Run it after installing compatible Xcode and an iOS runtime. Track remaining acceptance gates in the [release plan](RELEASE-PLAN.md).

## Android delivery checks

Apple AVFoundation on macOS decoded all 1,450 preview MP3s as non-silent audio (about 1,909 seconds total). This checks media integrity. Native iPhone playback and pronunciation review are still required.

| ABI | Preview | Human-only candidate |
|---|---:|---:|
| ARM64 | 34.2 MB | 25.2 MB |
| ARMv7 | 32.0 MB | 23.0 MB |
| x86-64 | 35.5 MB | 26.4 MB |

APK sizes are compressed package sizes before human audio. The [package check](../tool/check_android.py) verified signatures, app identifiers, optional microphone hardware, absent internet and network-state permissions, asset index parity, ZIP integrity and edition separation in all six APKs. Run it with ANDROID_HOME set after both split builds. The earlier split preview APKs each have 1,149 MP3 assets. The three store candidates contain zero speech samples. All use development signing.

The ARM64 candidate and preview were installed alongside each other. The store candidate opened first-use onboarding and the World transcript fallback while the preview retained its own activity history.

[Today](../previews/android/today.png) · [World](../previews/android/world.png) · [Playing](../previews/android/playing.png) · [Questions](../previews/android/questions.png) · [Review](../previews/android/review.png) · [Word selection](../previews/android/word.png) · [Growth](../previews/android/growth.png) · [Store welcome](../previews/android/store-welcome.png) · [Store fallback](../previews/android/store-transcript.png)

[Microphone denied](../previews/android/denied.png) · [Permission granted](../previews/android/granted.png) · [Timed recording](../previews/android/recording.png) · [Compare takes](../previews/android/compare.png) · [Saved library](../previews/android/saved-recordings.png)

The ARM64 preview requested microphone permission only on Record. Denial showed practice without recording and a settings shortcut. With one-time permission, the emulator created two AAC takes. Saving the first and discarding the second left one entry in the library. After an in-place APK update, the saved take and lesson step persisted. Deleting the take emptied the library. The revised permission flow waited for Start recording after granting access. Pressing Home stopped capture and returning showed a [stopped draft](../previews/android/interruption.png) with the microphone off. The emulator used disabled host audio, so quiet meters are expected. Physical microphones, speaker output and interruptions need device tests.

## Remaining gates

Use the [release plan](RELEASE-PLAN.md) on signed, physical Android and iPhone builds. Recheck permission denial, interrupted recording, playback through headphones, low storage, backup exclusions, accessibility, cold start and long-history performance. Measure installed size after adding human recordings. Confirm publisher contacts, identifiers, signing and policy disclosures before submission.
