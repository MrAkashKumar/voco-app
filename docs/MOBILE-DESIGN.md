# Voco · Mobile technology, engineering and interface design

[Document map](../README.md) · [Product requirements](PRD.md) · [Architecture](SOLUTION-ARCHITECTURE.md) · [Learning design](LEARNING-DESIGN.md) · [Release checks](RELEASE-PLAN.md)

**Recommendation for Phase 1.** Start with Flutter and Dart, assuming one small team with no existing framework advantage and equal priority for Android and iPhone. Share the lesson UI, local data and progression logic. Keep native audio access behind a small boundary. Verify the decision with real release builds before committing to full production. No benchmark or implementation has been performed.

## 1. Technology decision

Kotlin is a language. A fair comparison separates Android-only Kotlin from Kotlin Multiplatform (KMP). All options below can package recordings, play them offline and persist progress locally. A server is unnecessary for each.

| Approach | What can be shared | Size and responsiveness considerations | When I would select it |
|---|---|---|---|
| Android Kotlin with native Android UI, separate Swift or SwiftUI iPhone app | Content, design, acceptance fixtures. Two app implementations | Best starting candidate for minimizing framework overhead and controlling platform audio directly. Duplicate implementation and testing effort | Native control or a strict measured footprint limit justifies two platform teams. Android alone would favor Kotlin |
| Kotlin Multiplatform with native UIs | Curriculum logic, data and scheduling. SwiftUI and Android UI remain separate | Avoids adding a shared UI renderer. Native screen behavior and accessibility can be tuned independently. More work to keep both players consistent | Existing Kotlin and Swift expertise, a need for platform-specific interaction, or a demonstrated performance advantage |
| Kotlin Multiplatform with Compose Multiplatform | Business logic and much of the UI | Shared Compose rendering and libraries affect footprint. Verify iOS interaction, accessibility and audio interoperation | A Kotlin-heavy team wants one shared player and can maintain the iOS integration |
| Flutter with Dart | Design system, lesson player, screens, logic, storage interfaces and tests | Includes the Flutter engine. A consistent custom player is straightforward to share. Check memory, launch and short-clip playback on older phones | Voco's current priorities of two stores, one team and a distinctive shared learning experience |
| React Native with TypeScript | React components, learning logic, application state and tests | Includes a JavaScript runtime. Use native audio and keep playback timing out of busy JavaScript work. Validate library compatibility across upgrades | Strong React Native experience, proven local audio modules and a team ready to support their native dependencies |

**Why Flutter leads here.** Most of Voco's interaction is the same on both phones. The learner sees a sentence, chooses a word, hears it and retries. One shared control can carry that interaction through every lesson. Flutter offers that fit without maintaining two UI implementations. Compose Multiplatform and React Native also support a shared approach. Existing expertise in either could outweigh the proposed choice. An audio library that misses word boundaries or leaks microphone state is a reason to revisit the implementation or framework.

**Which is lightest and fastest?** For the least additional runtime overhead, start by testing native Kotlin on Android and Swift on iOS. Installed size, working memory, startup, animation smoothness and audio latency are separate measurements. A small binary can respond slowly. Bundled speech adds the same media cost to every candidate. At 64 kb/s, one hour of reference audio adds about 28.8 MB before container overhead. Reuse whole recordings with indexed segments wherever they sound clear. No framework alone guarantees the smallest complete Voco build.

**Device support.** Commit to a tested support range, never “all devices.” Choose minimum OS versions from the intersection of the selected toolchain, audio and database libraries, target-market devices and accessibility testing. Confirm that the chosen range includes the intended low-cost phones. Keep a buildable iOS toolchain and physical iPhone testing even with shared code. Publish the verified range before launch.

### Evidence and comparison plan

Use the same exercise content, encoding, target architectures, release optimizations and device settings. Measure identical tasks on the same physical phones. Start with the recommended implementation during Phase 1 engineering. If a budget fails or a close alternative matters, compare the same small lesson on that alternative before switching. Avoid funding three full apps for a benchmark.

| Question | Comparable test | Decision |
|---|---|---|
| Smallest install? | Measure delivered download, installed bytes with no learner data, and the size contributed by media separately | Aim for ≤150 MiB installed, cap at 250 MiB and investigate duplicated content |
| Quickest to use? | 30 returning cold launches and 30 taps each for first word, repeated word, sentence and saved take on each baseline device | Meet p95 launch ≤3 s and audio ≤500 ms. Prefer warm word taps ≤200 ms as a UX goal |
| Smoothest on low-memory phones? | Scroll a lesson, tap successive words, record, compare, navigate and repeat for 15 minutes. Record dropped frames, memory peak, steady growth and failures | Reject sustained memory growth, crashes, clipped syllables or lost capture state |
| Easiest to maintain? | Change one lesson control and one interruption rule. Review files touched, platform exceptions, tests and build complexity | Prefer one behavioral change with small platform adapters and repeatable offline tests |

**Primary technical references.** [Kotlin Multiplatform sharing options](https://kotlinlang.org/docs/multiplatform/faq.html), [Flutter architecture](https://docs.flutter.dev/resources/architectural-overview), [deployment support](https://docs.flutter.dev/reference/supported-platforms), [Flutter app size measurement](https://docs.flutter.dev/perf/app-size), [React Native platform integration](https://reactnative.dev/docs/native-platform) and [Hermes](https://reactnative.dev/docs/hermes). These explain mechanisms and constraints. They supply no head-to-head Voco measurements.

## 2. Proposed project organization

This is a future directory plan only. Use a feature-first layout with a simple view and view-model split, repositories for data and services for device operations. Follow the [Flutter architecture guide](https://docs.flutter.dev/app-architecture/guide) and [recommendations](https://docs.flutter.dev/app-architecture/recommendations) selectively. Add a domain layer only for substantial shared rules.

| Planned location | Responsibility |
|---|---|
| lib/app | Startup, routing, dependency assembly, theme selection and resume behavior |
| lib/features | Today, course, practice, growth and settings. Group Studio, Arena, World, Speak, Connect, Grammar Studio and Dictionary under Practice. Keep Dictionary entries accessible from other lessons |
| Within each feature | Presentation contains screens, small components and view models. Data contains only feature-specific repositories or mapping. Add domain rules when needed. Omit empty layers |
| lib/learning | Shared selection, progression, assessment eligibility and completion rules with no UI or platform dependency |
| lib/audio | One audio coordinator, pronunciation selection, playback and capture contracts. One owner for interruptions and permission changes |
| lib/storage | Local catalogue access, SQLite history, migrations, private file lifecycle and export |
| lib/design_system | Color, type, spacing, motion, focus and shared controls. No database access or feature decisions |
| android and ios | Packaging, native audio behavior, permissions, privacy and platform-specific integration only |
| assets | Bundled audio, local fonts if needed, transcripts, pronunciation ranges and reviewed lesson data |
| test and integration_test | Mirror features and shared modules for isolated checks. Exercise full offline journeys across modules separately |

### Design patterns and review rules

- **One direction for updates.** A view reports an intent, its view model asks the appropriate component to act, and the view renders the resulting state. A word tap never opens a database or audio player directly from a visual component.
- **One owner per concern.** The audio coordinator owns media state. The learning rules own progression. The repository owns durable changes. Screens observe those decisions. Use dependency injection at startup so a test can replace the device player or clock.
- **Small methods.** Name each operation for one outcome. Separate locating a word, requesting playback and rendering feedback. Prefer early exits for errors and shallow control flow. Review methods beyond roughly 25 lines or two nested decisions for a meaningful split. Keep a cohesive operation together if splitting it obscures the behavior.
- **Reuse by behavior.** A pronunciation control, speed selector, recording panel and comparison row should each have one shared implementation. Use composition and named variants. Keep unique feature behavior local. Avoid universal screen builders, large flag lists, base-class hierarchies and miscellaneous utility folders.
- **Consistent style.** Use the official Dart formatter and analyzer, one agreed lint configuration, descriptive names, immutable view state and explicit error outcomes. Document why a rule exists when it is surprising. Review every new dependency for platform support, size, maintenance, license and network activity.
- **Review example.** Adding a slower playback choice should update the shared control, audio capability and tests once. If five screens need independent timing changes, move the repeated decision back to its owner. A new lesson with existing interaction types should require only content and media review.
- **Definition of done.** Cover the normal action, interrupted or missing state, accessible use and offline behavior. Confirm local data survives restart. Keep Phase 2 dependencies entirely outside the Phase 1 build.

### Shared interactions for Grammar Studio and Dictionary

Use [the workbook](GRAMMAR-PRACTICE.md) and [the offline dictionary](DICTIONARY.md) as the content sources. Adding a seventh example to a stage should change its content, audio and review material without requiring a new screen. Keep these responsibilities small and distinct.

| Interaction | Reuse | Keep specific to the feature |
|---|---|---|
| Choose a stage | Course stage names, order, progress row and resume action | Grammar shows situations practiced. Dictionary shows available terms. Neither awards course completion |
| Hear a model | Sentence player, word highlight, pronunciation controls and the single audio coordinator | The lesson chooses the word or phrase in context. The dictionary supplies the matching sense and recording |
| Understand a word | One entry view for search results, bookmarks and the lesson Meaning sheet | A sheet returns to the selected word and paused position. A full entry returns to the same results and scroll position |
| Practice an answer | Prompt, optional recording, Reveal example, retry and optional Again or Comfortable review | Grammar explains a closed choice from its answer key. Vocabulary asks for recall. Open speech receives no automatic grade |
| Save or resume | Local history and checkpoint handling | Keep bookmarks separate from attempts. Preserve unfinished course work and temporary takes while viewing a tip within the same exercise |

**Find words quickly.** Put a labeled “Search words or phrases” field at the top of Dictionary with a visible Clear action. Use one local lookup rule for search and filtered Saved results. Show exact matches before alternate forms, prefixes and spelling suggestions. A search for “confirming” should surface “confirm.” For “confim,” show “Did you mean confirm?” and leave the query editable. Offer Browse by stage when nothing matches. Keep the query in memory only and never send it to analytics. Entry links from lessons use the reviewed meaning directly, avoiding another search.

**Review the shared behavior once, then check each entry point.** Save “confirm” from a lesson, find it in Saved, unbookmark it and return to the same lesson step. Verify that no audio overlaps, no practice credit is granted for a lookup and no active recording is interrupted. During a reserved listening check, keep Meaning unavailable until review. In ordinary listening practice, label pre-answer lookup as help.

## 3. Interface direction

Use [responsive phone rules](RESPONSIVE-DESIGN.md) on every screen and [Growth evidence rules](HISTORY-DASHBOARD.md) for all summaries. Reuse the same view model when the screen changes size. Select a stacked or paired layout from available space, never create device-specific copies of whole features.

**Phase 1 additions.** Keep four tabs. Put Grammar Studio and Dictionary shortcuts under Practice with a sentence icon and book icon. Tapping a word plays it. A separate Meaning action opens a sheet with the definition, audio, example, Save and Practice. Restore focus on dismissal. Grammar uses one pattern cue and a speak-first prompt. Use the same large-text layout and microphone-free path as the lessons.

**Make the sentence the focus.** Use a warm paper background, dark ink text, deep teal actions and a soft yellow marker under the currently spoken word. A restrained moving audio indicator shows when sound is playing. Reserve red for active recording and destructive actions, both with text labels. Provide a dark appearance with independently checked contrast. Use platform fonts or bundled type, never remote fonts.

| Screen | First glance | Interaction details |
|---|---|---|
| Today | “Continue · Asking for clarification” above a large sample sentence and one primary Continue button | First visit shows “Learn step by step.” Put the 5- and 15-minute choices below. Keep history and detailed charts in Growth |
| Communication path | A vertical list of six skills with two lessons each. A slim line connects completed, current and available steps | Show “3 of 12 lessons complete” and a labeled next action. Let people jump to a skill without locked tiles or forced streaks |
| Lesson | “Step 2 of 6 · Break it down” followed by oversized, tappable sentence text | Show “Tap a word to hear it” on first use. A speaker icon with Play sentence, Slow and Repeat remain visible. Put Next near the thumb. Move to a dedicated recording panel only when needed |
| Compare | Two stacked audio rows labeled Model and My take, or Take 1 and Take 2 | Only one plays at a time. Offer one specific listening cue, then Retry, Save or Continue. Explain draft loss before leaving |
| Growth | Date range, practice change, one next action and all-time skill history | Use a compact period menu or a segmented control. Place detail beside the selected range only if readable. Always expose dates, counts and help status |

**Interaction details.** Use a consistent spacing scale of 4, 8, 12, 16, 24 and 32 logical units. Start with 16–18 body text and 24–32 example text, both scalable. Let sentences wrap. Enlarge short-word targets with padding and provide an accessible word list when inline targets crowd together. Aim for at least 48 logical units for interactive targets. Use high-contrast labels and visible keyboard or assistive focus. Verify text contrast of at least 4.5 to 1 for normal text.

**Motion and feedback.** A brief underline and a visible “Playing ‘Thursday’” state connect the tap to its sound. Keep transitions short, honor reduced motion, and never depend on animation or color to convey state. Do not autoplay on screen entry. Announce selection once without competing with pronunciation. Let screen reader users move word by word and activate intentionally. Keep playback controls reachable with large fonts, portrait or landscape, safe areas and narrow phones.

**Usability acceptance.** Ask first-time learners to find a lesson, play a single word slowly, return to the full sentence, practice without recording, then resume after closing. Observe wrong taps and requests for help. In the existing 20-person pilot aim for at least 16 to complete this sequence without coaching. Record findings by device and fix recurring confusion before adding visual polish.
