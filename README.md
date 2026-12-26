# Voco · Offline English practice

Voco is a Flutter app for Android phones and iPhones. Practice spoken English through short lessons, daily workouts, Grammar Studio, guided speaking challenges and World listening. History, settings and saved takes stay on the device. No account, API, analytics, network request or runtime voice download is needed.

**Pronunciation** · Choose Practice → Mouth movements. Pick a word and tap Next step to see how to shape the initial sound, then release it into the vowel. Replay a movement or tap a word to hear it in the preview. The yellow dot shows the tongue tip in the side view. Reduced motion shows one still position per step.

[Sound library](previews/android/pronunciation/sounds.png) · [Get ready](previews/android/pronunciation/ready.png) · [Shape the sound](previews/android/pronunciation/shape.png) · [Say the word](previews/android/pronunciation/release.png)

**Voice practice** · Open Practice → Studio for 30 voice exercises or Arena for 50 tongue twisters. Levels 8–10 cover sound contrasts, consonant clusters and three-part phrases. Choose Practice in chunks to follow the animated guide. With reduced motion, tap Next phrase to advance manually.

[Voice guide](previews/android/voice/studio-17.png) · [Level 10 practice](previews/android/voice/arena-49.png)

After recording, tap Play and then Pause to hold your place. Resume continues from there. Stop returns to the beginning. Starting another take switches the controls to that recording.

**Communication practice** · Open Today → Communication skills or Practice → Speaking skills. Choose any of 12 challenges across six levels. Study a model, answer a new prompt aloud and reflect. Recording is optional. Growth keeps your practice history and saved words.

[Challenges](previews/android/communication/20a.png) · [Model reply](previews/android/communication/20b.png) · [Practice](previews/android/communication/20c.png) · [Self-check](previews/android/communication/21a.png) · [Progress](previews/android/communication/21b.png) · [Clarification example](previews/android/communication/21c.png)

**Install the [universal Android preview](builds/android/universal/Voco-1.0.0-preview-universal.apk)** for offline pronunciation. This development build uses synthetic voices. It has its own app ID and local history. World offers 16 training clips and two four-clip practice forms. The preview never awards verified listening credit.

The separate [universal store candidate](builds/android/universal/Voco-1.0.0-store-universal.apk) excludes all generated speech. Human recordings, rights clearance, physical-device testing and publisher signing are still required. Neither edition has been submitted. Phase 2 stays out of scope until Phase 1 is live on both stores.

[Android builds](builds/android/) · [Test evidence and audio authoring](docs/DEVELOPMENT.md) · [Previous 89-view comparison](previews/android/audit/index.html) · [Android screenshots](previews/android/) · [Source](lib/) · [Tests](test/)

**Verification** · 84 host tests passed, including the compact welcome screen regression. The previous Android language suite passed 33 views and 99 additional layout checks. See the [dark theme](previews/android/communication/26a.png) and [universal APK launch screens](previews/android/universal/screens.jpg). The earlier four Android visual suites covered 89 states with 267 additional compact and iPhone-style reflow checks. The [full report](docs/VIEW-AUDIT.md) separates fixture data and simulated layouts from native testing. Native iPhone validation is pending.

## Start here

1. [Choose an edition](#1-choose-an-edition) and [install the tools](#2-set-up-the-project).
2. On the [existing QA Mac](#existing-qa-mac), load the local SDK paths. Run on [Android](#3-run-on-android) or [iPhone](#4-run-on-iphone).
3. [Verify the build](#5-verify-the-build), inspect the [89-view audit](docs/VIEW-AUDIT.md) and [troubleshoot](#6-troubleshooting).
4. Read the [project map](#project-map), [technology decisions](#technology-decisions) and [documentation index](#documentation-index).
5. [Contribute a change](#7-contribute-a-change) or [suggest a feature](#8-suggest-a-feature).

## 1. Choose an edition

| Flavor | Android ID and iOS bundle ID | Intended use |
|---|---|---|
| `preview` | `app.voco.voco.preview` | Development, tap-to-hear and assisted World practice with bundled synthetic speech |
| `store` | `app.voco.voco` | Default human-only candidate. Uses written fallback until approved speech ships |

The editions have separate local data. Use the preview to hear pronunciation today. Neither needs an API key, server, account or environment file. Developer tools, SDKs, signing and initial package resolution can require a connection. Once installed, the app works in airplane mode.

## 2. Set up the project

These examples use a macOS terminal. Android also supports Windows and Linux with the corresponding SDK paths. The iOS toolchain needs macOS.

1. Install the [Flutter SDK](https://docs.flutter.dev/install) in a permanent directory. Add its `bin` directory to PATH. The tested toolchain uses Flutter 3.50.4 and its bundled Dart 3.14.4. See [pubspec.yaml](pubspec.yaml) and the [package lock](pubspec.lock).
2. For Android install Android Studio, JDK 17 and SDK 36. In SDK Manager include platform-tools, command-line tools, build-tools 36.0.0 and an emulator system image. For iOS install full Xcode and the iOS Simulator runtime.
3. Open the folder containing `pubspec.yaml`. If starting from its parent, run the following commands. Replace the SDK paths if installed elsewhere.

```sh
cd voco-app
export PATH="$HOME/development/flutter/bin:$PATH"
flutter --version
dart --version
flutter doctor -v
flutter pub get
flutter analyze
flutter test test
```

Fix doctor findings for the platform you plan to run. There is no separate database setup or generated Dart model step. SQLite tables are created on first launch.

### Existing QA Mac

On the Mac used for this review, Flutter is installed temporarily and the Android SDK is managed by Homebrew. From the project root, the following commands select those paths for one terminal session. Skip the Android Studio path exports in the next section when using this setup. Temporary directories may be cleared on restart. Use a permanent Flutter installation and recreate the virtual device if these paths are missing.

```sh
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
export ANDROID_USER_HOME=/private/tmp/voco-android-home
export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"
export PATH="/private/tmp/voco-sdk/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
flutter doctor -v
flutter pub get
emulator -list-avds
```

Start the existing virtual phone with `emulator -avd VocoPhone -port 5578 -no-snapshot -no-audio`. In a second terminal with those exports, use `flutter run --flavor preview -d emulator-5578`. Omit `-no-audio` for a listening session. The original visual checks ran with host audio disabled.

## 3. Run on Android

Follow the [Flutter Android setup guide](https://docs.flutter.dev/platform-integration/android/setup). With the tested Flutter SDK, the minimum Android API is 24. The commands below use the default Android Studio location on macOS.

```sh
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
flutter doctor --android-licenses
flutter doctor -v
```

**Physical Android phone**

1. Enable Developer options by tapping Build number seven times in the phone's software information. Enable USB debugging.
2. Connect with a data cable, unlock the phone and approve the computer's debugging prompt.
3. Find the device ID and substitute it for `ANDROID_DEVICE_ID` below. Run one edition at a time. Press `q` to stop the Flutter session.

```sh
adb devices -l
flutter devices
flutter run --flavor preview -d ANDROID_DEVICE_ID
flutter run --flavor store -d ANDROID_DEVICE_ID
```

**Android emulator**

Create a phone in Android Studio → Device Manager with an image compatible with the host CPU. The audit used an Android 16 ARM64 phone. Substitute the AVD identifier from the first command, then the running device ID from the third.

```sh
flutter emulators
flutter emulators --launch AVD_ID
flutter devices
flutter run --flavor preview -d EMULATOR_ID
```

**Install an APK without running Flutter**

Use the [universal preview](builds/android/universal/Voco-1.0.0-preview-universal.apk) for offline speech or the [store candidate](builds/android/universal/Voco-1.0.0-store-universal.apk) for text-only practice. Both target Android 7.0 (API 24) or later on ARMv7, ARM64 and x86-64. Screen size does not affect the choice. These release-mode builds use the local development signing key.

1. Copy your chosen APK to the phone and open it in Files. If prompted, allow installation for that file manager and turn the permission back off after installing.
2. Select Install or Update. Each edition has independent progress. An update requires the same signing key and package ID. Keep the installed app if Android reports a signature mismatch to avoid losing recordings and progress.
3. Open Voco with airplane mode enabled. The microphone is optional.

For a USB-connected test phone, use the following command. The [smaller preview packages](builds/android/preview/) and [smaller store packages](builds/android/store/) require selecting the correct processor. Git excludes generated APKs. In a source-only checkout, [build them first](#5-verify-the-build).

```sh
adb -s ANDROID_DEVICE_ID install -r builds/android/universal/Voco-1.0.0-preview-universal.apk
```

## 4. Run on iPhone

Use the [Flutter iOS setup guide](https://docs.flutter.dev/platform-integration/ios/setup) and [Apple's compatibility table](https://developer.apple.com/xcode/system-requirements) to choose Xcode for your Mac and phone. The project targets iOS 15.0 or later. Open Xcode once to finish setup, review the license and install required components. Command Line Tools alone lack Simulator. These instructions are prepared for native verification, which remains pending.

**Simulator**

```sh
export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
xcodebuild -version
xcodebuild -downloadPlatform iOS
flutter precache --ios
flutter doctor -v
open -a Simulator
xcrun simctl list devices available
flutter devices
flutter run --flavor preview -d SIMULATOR_UDID
```

If no iPhone appears, create one in Xcode → Window → Devices and Simulators. Use a debug run on Simulator. The project uses Flutter's Swift package integration. Follow doctor guidance if a native plugin also needs CocoaPods.

**Physical iPhone**

1. Connect the unlocked phone to the Mac, trust the computer and pair it in Xcode. On iOS 16 and later enable Developer Mode under Privacy & Security and follow the restart prompt.
2. Add your Apple account in Xcode Settings. Run `open ios/Runner.xcworkspace`. Select Runner → Signing & Capabilities, select your development team and enable automatic signing for the intended configuration. Use a unique development bundle ID if required. Preserve the separate preview identifier.
3. Select the lowercase `preview` scheme and your phone. Run once in Xcode to resolve provisioning prompts. Trust the developer profile on the phone if prompted.
4. From the project root run the matching Flutter flavor. Replace `IPHONE_ID` with your device ID.

```sh
flutter devices
flutter run --flavor preview -d IPHONE_ID
flutter run --flavor store -d IPHONE_ID
```

## 5. Verify the build

Use dedicated test devices for integration tests. Flutter can replace an existing installation. Startup clears temporary recording drafts. The [offline journey](integration_test/offline_test.dart) uses a temporary learner database. Run commands sequentially so debug and release plugin registration stay separate.

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test test
python3 tool/check_docs.py
flutter test integration_test/offline_test.dart --flavor preview -d DEVICE_ID
flutter test integration_test/offline_test.dart --flavor store -d DEVICE_ID
```

For all 89 preview views and both offline journeys use the [iPhone runner](tool/test_iphone.sh) with `tool/test_iphone.sh SIMULATOR_UDID`. Use a disposable simulator with host audio input muted. The runner installs the preview, grants microphone permission, checks all 89 view IDs and runs both editions. It can replace local test data. With no argument it chooses an available iPhone, preferring a booted one. For the [visual suite](integration_test/all_views_test.dart) use a dedicated Android emulator with microphone permission granted to Voco Preview and host audio input disabled. The [view report](docs/VIEW-AUDIT.md) explains fixtures, coverage and screenshots.

**Repeat the full view review**

On a dedicated emulator with no personal data, authorize the microphone for the debug preview while the app is in use. Close Voco, keep the emulator running and run the following checks. The recording group starts two brief captures. Keep host microphone input disabled. Each suite uses test history.

```sh
adb -s EMULATOR_ID shell cmd connectivity airplane-mode enable
flutter test integration_test/all_views_test.dart --flavor preview -d EMULATOR_ID -r expanded
```

The test prints a line per completed view. See the [panel index](docs/VIEW-AUDIT.md) for limitations and capture instructions. A simulated iPhone layout checks Flutter sizing. Use the native [iPhone procedure](#4-run-on-iphone) for iOS permissions, audio and platform behavior.

**Manual offline smoke test**

1. Enable airplane mode and switch Wi-Fi off before first open. Skip setup and open a lesson.
2. Select a word and replay it slowly in preview. In store check the written fallback. Decline microphone access and continue practicing.
3. Open Communication skills → Ask for specifics. Tap “confirm” → Meaning → Save. Return to the challenge, try it aloud and finish the self-check. Open World → Delivery and answer both questions.
4. Restart offline. Check Growth, saved words and lesson progress. In Settings open the CSV preview and cancel. Check both portrait and landscape, enlarged text and dark mode.

**Build the universal APKs**

Build number 4005 exceeds the previous split package codes (1001, 2001 and 4001). Increase it for future updates. The [SHA-256 checksums](builds/android/universal/SHA256SUMS) apply to the current local files.

```sh
mkdir -p builds/android/universal
for edition in store preview; do
  flutter build apk --release --flavor "$edition" --build-number 4005 --target-platform android-arm,android-arm64,android-x64
  cp "build/app/outputs/flutter-apk/app-$edition-release.apk" "builds/android/universal/Voco-1.0.0-$edition-universal.apk"
done
python3 tool/check_android.py --universal
(cd builds/android/universal && shasum -a 256 *.apk > SHA256SUMS && shasum -a 256 -c SHA256SUMS)
```

**Build processor-specific packages**

Run the last command only on macOS with full Xcode. For a source-only checkout the local package links resolve after copying the builds. Repeat the documentation check then.

```sh
flutter build apk --release --flavor preview --split-per-abi
flutter build apk --release --flavor store --split-per-abi
python3 tool/check_android.py
mkdir -p builds/android/preview builds/android/store
cp build/app/outputs/flutter-apk/app-*-preview-release.apk builds/android/preview/
cp build/app/outputs/flutter-apk/app-*-store-release.apk builds/android/store/
flutter build ios --release --flavor store --no-codesign
```

Android outputs go to `build/app/outputs/flutter-apk/`. The [checker](tool/check_android.py) needs ANDROID_HOME, JDK 17 and Android build-tools 36.0.0. It checks signing, ZIP integrity, identifiers, network permissions and audio separation. The unsigned iOS build is a compilation check only. For publication follow the [release plan](docs/RELEASE-PLAN.md) and [store guide](docs/store/README.md). Replace development signing, verify rights and complete the physical-device checks first.

## 6. Troubleshooting

| Symptom | Next step |
|---|---|
| Flutter or adb missing | Check PATH in this terminal and rerun `flutter doctor -v`. Confirm Android Studio's SDK location. |
| Android reports unauthorized | Unlock the phone, reconnect the cable and accept the debugging prompt. |
| INSTALL_FAILED_VERSION_DOWNGRADE | Split APKs can have a higher version code than debug. Use a fresh emulator or another test device. Uninstalling erases local progress and recordings. |
| Xcode cannot find simctl | Check DEVELOPER_DIR points to full Xcode. Install a runtime, then check `xcrun simctl list devices available`. |
| iPhone signing fails | Check team, developer account, bundle identifier, signing configuration and device pairing in Runner. |
| Audio unavailable | Open Voco Preview → Practice → Mouth movements → TH · thought. Tap Hear “thought”, then tap “thin” and select Slow. Check media volume and Bluetooth output. Store currently has no approved human audio. Microphone permission is only needed to record. |
| Plugin registration or stale build errors | Stop concurrent builds. Run `flutter clean`, then `flutter pub get` and rebuild one flavor. |

## 7. Contribute a change

1. Read the [PRD](docs/PRD.md) and locate the relevant mockup and release test. Describe the learner problem, scope and acceptance criteria in an issue or a short change note.
2. In a Git checkout create a focused branch, for example `git switch -c fix/skill-focus`. If working from a folder export, keep a patch and list the files changed.
3. Keep feature behavior in its module. Reuse [study controls](lib/shared/components.dart), [local pages](lib/shared/widgets.dart) and [theme](lib/app/theme.dart). Split rendering, validation and persistence into small methods. Use stable content IDs and preserve stored progress.
4. Add a regression test. For UI changes check narrow phones, rotation, text scaling, dark mode and keyboard insets. Include before and after screenshots using synthetic test data. Keep personal audio, exports, signing material and local SDK paths out of changes.
5. Run the checks above. Update linked docs, audio coverage and release tests when behavior changes. Submit a focused pull request or patch with verification results, device details, known gaps and any migration or rollback steps.
6. Credit contributors in the change record with their preferred name, role and relevant files. Reviewers should verify the offline boundary and accessibility before merging.

| Contribution area | Work to review | Evidence |
|---|---|---|
| App and accessibility | Theme, responsive navigation, recorder and recovery | [UI audit](docs/VIEW-AUDIT.md) |
| Learning experience | Course, workouts, grammar, vocabulary and listening | [Feature tests](test/) |
| Data and privacy | SQLite consistency, Growth, local export and reset | [Component contracts](docs/LOW-LEVEL-DESIGN.md) |
| QA and release | Device journeys, voice catalog and package checks | [Engineering report](docs/DEVELOPMENT.md) |

## 8. Suggest a feature

Use a project issue if available, or send the following outline to the maintainer. Include only anonymized examples.

- **Learner and goal** — Who is practicing, at what level and in which situation?
- **Current difficulty** — Which screen and steps reproduce the problem? What happens today?
- **Proposed experience** — Describe the smallest useful change, including denial, empty and retry states.
- **Offline impact** — Identify any additional assets, storage, permissions or connectivity and estimate the size cost.
- **Acceptance** — Give a testable result for Android and iPhone, including one accessible layout.
- **Priority** — Suggest Phase 1 for offline work or Phase 2 for optional online services.

Possible contributions include a five-word review for missed vocabulary, additional licensed human recordings and more role-play situations per lesson. These are suggestions. Online coaching requires a separate Phase 2 decision after the offline release.

## Documentation index

Start with the [89-state audit](docs/VIEW-AUDIT.md) for panel-by-panel evidence. The [side-by-side comparison](previews/android/audit/index.html) opens locally without a server. Select a board number, then select an image to enlarge it. Keep the docs and previews directories together when sharing the gallery.

| Area | Documents |
|---|---|
| Product | [Final PRD](docs/PRD.md) · [Learning design](docs/LEARNING-DESIGN.md) · [Release plan](docs/RELEASE-PLAN.md) |
| Engineering | [High-level design](docs/HIGH-LEVEL-DESIGN.md) · [Low-level design](docs/LOW-LEVEL-DESIGN.md) · [Solution architecture](docs/SOLUTION-ARCHITECTURE.md) · [Development notes](docs/DEVELOPMENT.md) |
| Interface | [Mobile design](docs/MOBILE-DESIGN.md) · [Responsive rules](docs/RESPONSIVE-DESIGN.md) · [Growth and history](docs/HISTORY-DASHBOARD.md) · [iPhone launch assets](docs/IOS-LAUNCH-ASSETS.md) |
| Practice | [Grammar](docs/GRAMMAR-PRACTICE.md) · [Lesson words](docs/DICTIONARY.md) |
| Visual references | [Current gallery](docs/mockups/README.md) · [Art briefs](docs/mockups/PROMPTS.md) · [Illustration sheet](assets/scenes.png) · [Practice portraits](assets/portraits.png) · [Original gallery](docs/mockups-original/README.md) |
| Publication | [Store overview](docs/store/README.md) · [App Store](docs/store/APPLE.md) · [Play Store](docs/store/GOOGLE.md) · [Listing and discovery](docs/store/LISTING.md) |
| Privacy | [Privacy policy](docs/store/PRIVACY-POLICY.md) · [Apple disclosures](docs/store/APPLE-PRIVACY.md) · [Google Data safety](docs/store/GOOGLE-DATA-SAFETY.md) · [Permissions](docs/store/PERMISSIONS.md) |
| Support and licensing | [Deletion](docs/store/DATA-DELETION.md) · [Support](docs/store/SUPPORT.md) · [Terms](docs/store/TERMS.md) · [Rights register](docs/store/RIGHTS.md) |

The [archive](docs/archive/) contains earlier planning snapshots. Use the live documents above for current decisions.

## Project map

| Directory | Responsibility |
|---|---|
| [lib/app](lib/app/) | Application shell, theme, welcome and Today |
| [lib/practice](lib/practice/) | Course, workouts, Studio, Arena, Speak, Connect and World |
| [lib/language](lib/language/) | Grammar and lesson vocabulary, search, pronunciation selection and recall |
| [lib/growth](lib/growth/) and [lib/settings](lib/settings/) | Progress summaries, history, goals, privacy, help and controls |
| [lib/audio](lib/audio/) and [lib/data](lib/data/) | Playback, recording, local database, transactions and export |
| [lib/shared](lib/shared/) | Reusable responsive pages, study controls and recording summaries |
| [test](test/) and [integration_test](integration_test/) | Data, screen, device journey and visual regression suites |
| [assets](assets/) and [tool](tool/) | Bundled media and separate development tools |
| [android](android/) and [ios](ios/) | Platform projects, identifiers, backup settings and permissions |

## What the learner can do

| Destination | Main action | What persists locally |
|---|---|---|
| Today | Start or resume a lesson, select 5 or 15 minutes, find a term | Current step, preferences and chosen plan |
| Practice | Explore the six-stage course, Studio, Arena, World, Speak, Connect, Grammar Studio and Speaking skills | Attempts, answer evidence, bookmarked terms and chosen takes |
| Growth | Compare 7 or 28 days, inspect all history and act on one recommendation | Dated learning evidence. Summaries are derived from local history |
| Settings | Adjust accessibility, review privacy, export a CSV or remove local data | Preferences. Exports are user-controlled separate files |

### How improvement is shown

In the [worked example](docs/HISTORY-DASHBOARD.md), 42 minutes across four days is 12 more minutes and one more practice day than the prior period. Separately, two matched listening checks show one additional correct answer. A learner can inspect the source dates and revisit a missed question. The dashboard does not turn practice time into a fluency score.

### Phone layout rules

Every view uses the available window after system insets. Compact screens stack actions and omit decorative artwork first. Wider screens can pair a prompt with its player if the text fits. Rotating, changing type size or opening the keyboard should preserve the current task. See [landscape examples](docs/mockups/29-landscape.png) and the [screen-by-screen matrix](docs/RESPONSIVE-DESIGN.md).

## Architecture walkthrough

1. [Startup](lib/main.dart) prepares the local speech index, removes abandoned drafts and opens the learner database. A failed open offers retry without replacing history.
2. [The app shell](lib/app/voco.dart) reads preferences, applies appearance and motion settings and routes to onboarding or four tabs. Each feature owns its transient state.
3. [VocoStore](lib/data/store.dart) serializes writes. [Drift](lib/data/database.dart) stores preferences and attempts in the private SQLite database. A completed activity and its progress changes commit together. Growth derives activity and recommendation summaries from those rows.
4. [Speech playback](lib/audio/playback.dart) resolves the selected text against packaged assets. [Recorder](lib/audio/recorder.dart) requests permission on demand, checks 20 MiB of free space and limits takes to 120 seconds. Saved AAC and waveform metadata stay separate from the CSV.
5. [Content](lib/practice/curriculum.dart) and [language entries](lib/language/content.dart) are authored locally. Review [audio authoring](docs/DEVELOPMENT.md) before changing text that needs a new speech asset.

## Technology decisions

| Job | Phase 1 choice | Reason |
|---|---|---|
| Mobile UI | Flutter with Dart | One set of screens and accessibility behavior across both phones |
| Screen state | Flutter InheritedNotifier with ChangeNotifier and widget-local state | Share committed progress. Keep recorder ticks local. Riverpod remains a design option. |
| Durable data | Drift with SQLite | Local searches, history comparisons and safe schema upgrades |
| Audio | Bundled human speech and private AAC takes. Uses just_audio, record and audio_session | Share one player and recorder. Use Kotlin or Swift only where an adapter fails a device test |
| Coaching | Authored examples, answer keys, local scheduling and self-review | No account, external API, voice model download or paid service needed |

The [engineering guide](docs/MOBILE-DESIGN.md) compares alternatives and describes reusable components. The [architecture](docs/SOLUTION-ARCHITECTURE.md) records dependency checks, scope boundaries, data ownership and recovery. Keep design boards, documents and ZIP files out of the app bundle.

## Lightweight release targets

| Measure | Target on each baseline phone |
|---|---|
| Installed footprint before learner data | Aim for ≤150 MiB. Hard ceiling 250 MiB |
| Returning cold launch | p95 ≤3 s |
| Local playback | p95 ≤500 ms. Aim for ≤200 ms on a prepared word |
| Warm dashboard and range changes | p95 ≤500 ms, including 10,000 attempts and 100 saved takes |
| Saved word search | p95 ≤150 ms |

These are design budgets. [Release test Q26](docs/RELEASE-PLAN.md) defines the measurement protocol. File sizes of the design archives say nothing about the future app size.

## Coverage of the 14 requested topics

| # | Topic | Primary location |
|---|---|---|
| 1 | Consolidated product requirements | [PRD](docs/PRD.md) §§1–7 |
| 2 | MVP priority and exclusions | [PRD](docs/PRD.md) §§2–4 |
| 3 | High-level system architecture | [Architecture](docs/SOLUTION-ARCHITECTURE.md) §§1–3 |
| 4 | Module responsibilities and flows | [Architecture](docs/SOLUTION-ARCHITECTURE.md) §3 |
| 5 | Database design and ownership | [Architecture](docs/SOLUTION-ARCHITECTURE.md) §§4–5 |
| 6 | Speech and audio processing | [Architecture](docs/SOLUTION-ARCHITECTURE.md) §§5–6 |
| 7 | Future AI integration and cost controls | [PRD](docs/PRD.md) §7 and [Architecture](docs/SOLUTION-ARCHITECTURE.md) §10 |
| 8 | Offline functionality matrix | Table below and [release tests](docs/RELEASE-PLAN.md) §4 |
| 9 | Screens and user journeys | [PRD](docs/PRD.md) §5 |
| 10 | Security and privacy | [Architecture](docs/SOLUTION-ARCHITECTURE.md) §§5 and 7 |
| 11 | Learning progression and evidence | [Learning design](docs/LEARNING-DESIGN.md) §§2–5 |
| 12 | Milestones and acceptance criteria | [Release plan](docs/RELEASE-PLAN.md) §§2 and 6–8, [PRD](docs/PRD.md) §3 |
| 13 | Quality strategy and learner pilot | [Release plan](docs/RELEASE-PLAN.md) §§3–5 |
| 14 | Scaling and future roadmap | [Architecture](docs/SOLUTION-ARCHITECTURE.md) §§8–10 and [release gate](docs/RELEASE-PLAN.md) §8 |

## Offline functionality and acceptance matrix

| Capability | Phase 1 in airplane mode | Requirement | Evidence |
|---|---|---|---|
| First launch, setup and navigation | Open immediately, skip setup, no sign-in or remote check | OFF-01–03 | Q01–02, Q18 |
| Today | Choose a 5- or 15-minute workout, pause and resume | DAY-01–02 | Q03, Q16, Q18 |
| Guided communication | Six stages, twelve lessons, independent replies and local resume | COM-01 | Q19 |
| Tap-to-hear pronunciation | Bundled speech at normal or slower speed for teaching words, phrases and sentences | PRN-01 | Q20 |
| Spoken grammar | Six stages, 36 spoken prompts, six checks and new situations | GRM-01 | Q21 |
| Lesson words | Local lookup, pronunciation, bookmarks and review | DIC-01 | Q22 |
| Privacy and support | Bundled notices and controls, optional external policy link | POL-01 | Q23 |
| Studio and Arena | Play included examples, practice and progress through ten levels | STU-01, ARE-01 | Q04–05 |
| World | Four listening regions, transcripts, keys and two reserved assessment forms | WRL-01–02 | Q06–07 |
| Speak and Connect | Timed or untimed responses, authored alternatives and reflection | SPK-01, CON-01 | Q08–09 |
| Record and compare | Optional private capture, retry, save and replay. Continue without capture if denied | AUD-01–02 | Q10–11, Q13 |
| Growth | Local recommendations, history and comparable results | GRW-01–03 | Q12, Q16, Q18, Q25 |
| Settings and data | Delete audio, reset or save a local CSV summary | DAT-01–02 | Q11, Q13–16 |
| Accessibility and adaptation | Text alternatives, large text, reliable reflow and reachable controls | UX-01–02 | Q17, Q24 |
| Lightweight operation | Launch, search, history, playback and installed footprint | PERF-01 | Q26 |
| Online coaching | Absent from Phase 1. Phase 2 requests require connectivity and consent | ON-01–03 | Future checks in release plan §8 |
