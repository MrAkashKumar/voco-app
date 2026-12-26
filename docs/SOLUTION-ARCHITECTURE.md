# Voco · Solution architecture

Phase 1 · Android phones and iPhones · Design baseline. See the [implemented architecture](HIGH-LEVEL-DESIGN.md), [component contracts](LOW-LEVEL-DESIGN.md) and [verification status](DEVELOPMENT.md).

[Document map](../README.md) · [Requirements](PRD.md) · [Learning rules](LEARNING-DESIGN.md) · [Verification and release](RELEASE-PLAN.md)

[Responsive layouts](RESPONSIVE-DESIGN.md) · [Growth dashboard](HISTORY-DASHBOARD.md) · [Engineering and visual conventions](MOBILE-DESIGN.md)

## 1. Decision and boundaries

**Phase 1 is a complete mobile product delivered through Google Play and the Apple App Store.** The store handles acquisition, installation and updates. Once installation finishes, a person who disables all connectivity before opening Voco must be able to learn, listen, record, compare, save, close, restart and review their history. This must also work indefinitely with no connectivity. An install or store update may itself require internet access.

**Phase 2 starts only after public Phase 1 availability in both stores.** Section 10 describes future options for planning. No cloud development, endpoint setup, provider accounts, API scaffolding, integration testing or online feature flags belong to Phase 1.

| Boundary | Phase 1 decision | Consequence |
|---|---|---|
| Distribution | One fully installed application per platform with embedded resources | No first-run download, optional language pack, streamed asset, hosted font or delayed asset delivery |
| Identity | One local learner per app installation | No sign-in, entitlement lookup, email, online licence check or remote recovery |
| Execution | All activity and scoring on the phone | An unavailable network cannot change behaviour or delay launch |
| Persistence | Local database and private audio files | No hosted database, file bucket, content server, analytics SDK or crash uploader |
| Maintenance | Signed store releases carry content and schema changes | A correction to a clip needs an app update. Previously installed lessons continue working |
| Platform | Mobile apps only | No web client, admin console, desktop app or companion web service |

Store listing material and any public policy URL needed for submission are publishing artifacts. Include the full privacy explanation, help and credits inside the app. Runtime use must never depend on visiting a website.

## 2. Architecture decisions

See [mobile design and technology decision](MOBILE-DESIGN.md) for Kotlin, Flutter and React Native alternatives, device measurements, feature boundaries and review conventions.

**Recommended baseline.** Build one Flutter application using Dart. Keep learner records in a single SQLite database managed by Drift. Use Riverpod for short-lived view state and dependency wiring, and put playback, recording and audio focus under one coordinator. Package the entire learning library at install. These decisions guide future work. No dependencies have been installed or benchmarked.

| Decision | Recommendation and rationale | Trade-off and validation |
|---|---|---|
| Application | Flutter and Dart for one mobile codebase, with narrow native audio and lifecycle adapters | Verify real device recording, accessibility, installed size and startup on both platforms before locking framework versions |
| Organisation | One modular application. Feature screens call shared learning, audio and persistence components | Shared rules reduce duplicate work. Enforce one owner for every local write |
| Interface | Standard Flutter layout, navigation, semantics and drawing primitives, shared tokens and adaptive controls | No chart engine, web view or second UI framework. Every visual summary has an equivalent text or list view |
| State | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) for dependency injection, screen state and selective updates | Store transient selections and loading state here. Persist checkpoints separately. Never depend on a live screen for recovery |
| Storage | [Drift over SQLite](https://drift.simonbinder.eu/isolates/) with a single database owner. Keep database work off the UI isolate | Indexed queries return small results. Migrations protect completed practice across store updates |
| Content | Immutable bundled catalogue, indexed locally, with versioned audio and answer keys | Slightly larger install in return for reliable first launch and reproducible assessment |
| Media | Start evaluation with [just_audio](https://pub.dev/packages/just_audio) for file and asset playback, [record](https://pub.dev/packages/record) for AAC capture and [audio_session](https://pub.dev/packages/audio_session) for focus and interruptions | Check exact clip boundaries, pitch at 0.75×, stop behavior, microphone permissions and delivered footprint on both platforms |
| Intelligence | Deterministic learning rules, authored examples and self-review | No speech model download, speech recognition, cloud fallback, synthetic voice or implied pronunciation measurement |
| Deployment | Single store release per OS with no backend component | Data remains device-specific. Support cannot retrieve a learner's history |

### Keep platform code and dependencies small

- **One code path per job.** Share learned behavior, storage and screen logic across phones. Use Flutter's built-in navigation and controls first. Each new package needs a named owner, a concrete benefit and a check of size, transitive libraries, privacy, licence, supported OS versions and maintenance history. Keep test tools and mockup boards out of production assets.
- **Native escape hatch.** If a playback or capture dependency fails a physical-device test, isolate the failure. First check content boundaries, codec and audio-session settings. If necessary, replace only the failing adapter with Kotlin on Android or Swift on iOS. Remove the superseded package where possible. Keep lesson screens, saved takes and assessment rules unchanged.
- **Compatibility gate.** Lock a tested compatible set of framework, tooling and dependency versions when the build begins. Publish the lowest supported phone and OS combinations only after checking the intersection of toolchain, library and device-test results. Re-run audio, store, accessibility and data migration checks before upgrades.

## 3. High-level and module design

Read this table from the screen to the device. Data returns to screens through the same boundaries. No component has a remote dependency.

| Component | Owns | Inputs and outputs | Must avoid |
|---|---|---|---|
| App lifecycle and navigation | Today, Practice, Growth, Settings, accessible focus and foreground state | Launch, app switch, lock, return, restored checkpoint | Microphone prompts during launch |
| Workout coordinator | Session creation, ordering, substitutions, deadlines, resume and finish | Selected plan and local preferences to a saved ordered activity list | Rebuilding an active plan after midnight |
| Communication course | Six stages, lesson sequence, step completion and next lesson | Ordered catalogue lessons plus session steps and local completion evidence | Counting previews as completed lessons |
| Spoken grammar | Staged practice, explanation and retries | Prompt revisions, local answer keys, authored examples and review choices | Scoring open speech automatically |
| Communication | Twelve challenges reuse the corresponding recorded lesson models | Stable skill IDs, practice time and reflection stored together in the local log and preferences | Automatic scoring |
| Lesson words | Saved word search, meaning sheets, audio and bookmarks | Bundled normalized headwords, aliases, alternate senses, reviewed examples, occurrence links and user-selected bookmarks | Remote lookup, query telemetry, revealing checkpoint content |
| Learning engine | Next activity, difficulty, repeat scheduling, confidence display rules | Catalogue plus local attempt history to a recommendation with a human-readable reason | Ranking a learner by accent or treating missing evidence as failure |
| Studio and Arena | Reference playback, phrase chunks, repetitions and seven difficulty bands | Bundled drill or tongue twister to a reviewable attempt | Unlocking by speed alone |
| World | Region and speaker rotation, training and assessment forms | Clip, transcript, question choices and first answers to listening evidence | Exposing held-out material during training |
| Speak and Connect | Prompt, preparation, response, reflection and model examples | Timed activity plus learner review to an attempt | Inferring meaning, emotion or empathy from audio |
| Audio coordinator | Single playback or foreground recording session, route and microphone state | Bundled or private media to playback, draft, save or discard | Recording while backgrounded or playing another clip |
| Progress and reporting | Growth summary, period comparisons, history, assessment results and CSV export | Committed attempts, answer evidence, bookmarks and saved-take metadata to a consistent local snapshot | Duplicating counts across layouts, loading audio for charts or storing an unexplained overall score |
| Privacy and storage | File lifecycle, deletion, reset, export consent, backup controls | Explicit actions to local transactions and cleanup | Silent sync or collecting identity |
| Catalogue and repository | Revision checks, migrations, atomic writes and recovery | Packaged content and local records to stable domain objects | Updating bundled assets in place |

### Principal flows

1. **Cold start.** Load the embedded shell, open the local database, apply any required migration, reconcile pending audio changes and validate the catalogue index. Restore settings and offer a checkpoint or a new plan. Defer nonessential chart calculations. Do not request permissions, test connectivity or wait for remote configuration.
2. **Start a workout.** Select an authored recipe and resolve eligible activities using [learning rules](LEARNING-DESIGN.md). Persist the ordered steps, revisions, selected focus and local start day before showing the first exercise. The same steps survive navigation and relaunch.
3. **Listen and respond.** Resolve media by local asset ID. Register assessment exposure at playback start. Persist first answers and help events before revealing feedback. Process any recording independently. Completing an activity commits its review and advances the checkpoint in one transaction.
4. **Review.** Read committed attempts and recording availability. Build chart points from comparable evidence. Show missing data explicitly. A user may compare two saved takes without granting microphone access.
5. **Interrupt and resume.** Pause timers on loss of foreground and stop capture. Persist elapsed active time and completed steps. Resume at the unfinished step after relaunch, explaining any lost draft. Repeated taps or a replayed completion event cannot duplicate an attempt.
6. **Denied permission or storage pressure.** Offer listen, speak aloud without recording, reflection and manual completion. If no durable write is possible, explain which progress was not saved, retain the current screen where possible and allow retry or exit. Never silently display a saved state.

### Adaptive screen lifecycle

Measure the actual window, content constraints, text scaling, safe areas and keyboard. Let the [layout specification](RESPONSIVE-DESIGN.md) decide column count and action placement. Avoid device-model branches. The same lesson, microphone session, dashboard range and selected history item survive rotation and resizing. Keep the audio coordinator above the layout that changes. Reflow cannot submit an answer, restart playback, create a second player or close an unsaved take. Device lock or loss of foreground still stops recording.

Restore keyboard and assistive focus to the invoking word when a definition closes. Keep list position by stable item ID when a second pane collapses. A small phone receives the same action set through accessible vertical scrolling. The [Flutter adaptive-design guidance](https://docs.flutter.dev/ui/adaptive-responsive/best-practices) covers the underlying window and state behavior.

## 4. Local data design

The packaged catalogue owns lesson definitions. A separate writable database owns learner state. Store media outside database rows. Use opaque local identifiers and relative file references. No global user identifier, contacts, precise location, advertising ID, profile photo or email is needed.

| Record | Essential data | Relationship and invariant |
|---|---|---|
| Catalogue release | Edition, compatible schema, asset index, language, rights references | One active bundled edition, verified during packaging |
| Exercise revision | Stable exercise ID, revision, module, topic, skill, level, reference, instructions, duration, alternatives | Existing evidence keeps its original revision. Never reuse IDs for different meanings |
| Course lesson | Stage, order, lesson revision, six ordered steps, model and transfer prompt | Store a course session separately from the daily plan. Resume by step. Commit one completed attempt per lesson run |
| Grammar item | Stage, lesson, ordered prompts, cue, example, audio, choice key and rationale | Reuse session steps and attempts. Keep grammar choice evidence separate from listening scores |
| Lesson sense and bookmark | Bundled sense ID, aliases, revision, entry audio, examples and exercise references. Private bookmark keyed by sense ID | Store completed reviews and resume position separately. Queries stay in memory. Reset clears bookmarks and reviews. Export omits queries and bookmark lists |
| Pronunciation segment | Model revision, occurrence ID, text range, word or phrase, media ID, start and end time, optional separate recording and stress cue | Each displayed model word resolves locally to one reviewed sound. Reject stale timings after audio or transcript edits |
| Clip and question | Media ID, anonymised speaker ID, region, transcript, role, form, matched group, question IDs, choices, key, explanation | Each question belongs to one revision. Practice and held-out speaker sets are disjoint |
| Recipe | Stable ID, ordered slots, durations, skill and eligibility | Authoring definition, independent of the learner's chosen activities |
| Preferences | Onboarding, goal, comfort level, time budget, accessibility and focus choices | One local record with changeable defaults. Permission state comes from the OS |
| History coverage | First local setup date and UTC offset, known gaps or migration limitations | Establish even when setup is skipped. Full reset starts a new observation period. Never infer prior coverage from install metadata or the first successful exercise |
| Session | ID, recipe or free practice, start time, local date and offset, status, current step, elapsed active time, assessment form | One resumable guided workout at a time. Assessment state is distinct |
| Session step | Session, position, selected revision, replacements, reason, status, elapsed time | Unique by session and position. Preserve the selection during resume |
| Attempt | ID, activity kind, step or free practice, module, exercise revision, completion sequence, retry parent, local completion date and offset, timestamp, active duration, state, focus, optional review and confidence | Append a separate retry. Only completed training attempts count as practice. A retry never overwrites original evidence |
| Grammar response | Check ID, comparable revision, attempt, first submitted choice, correctness and completion sequence | Preserve first evidence across retries and exclude ungraded speaking reflections |
| Listening response | Attempt, question, first choice, correctness, help flags and ordering | One first answer per question per attempt. Preserve whether help came before the answer |
| Assessment exposure | Form, matched group, clip revision, session, first exposure time and type, interruption, completion and repeat status | Record the earliest of playback start, transcript access and answer reveal. An interrupted exposure survives restart and cannot become a fresh sample |
| Saved recording | ID, attempt, local file token, format, duration, size, created time, lifecycle state | One attempt can have several explicitly saved takes. Missing media does not invalidate the attempt |
| Maintenance | Schema version, migration status, pending file operations, reset state | Recovery records contain no voice data or transcripts |

**Write discipline.** Create the in-progress attempt before accepting answers or saving a take. Serialize writes. Use a unique completion identity per attempt. Index history by exercise, completion sequence and local day, responses by attempt, and takes by attempt and state. Derive totals from the underlying records. An interrupted or skipped activity does not count as a failed answer.

**Time.** Use elapsed time for active timers and local calendar dates for practice history. Retain the original date and offset across travel. Use durable sequence numbers to resolve ties and clock changes. No clock check may lock a user out.

### From recorded practice to Growth

The [dashboard specification](HISTORY-DASHBOARD.md) defines which evidence is comparable. One shared query layer supplies Today, Growth and the history details. Never infer progress from files, app openings or microphone access.

1. **Choose dates.** A 7-day or 28-day period ends on the current local date, inclusive. The previous period is the immediately preceding equal number of calendar dates. Count calendar dates across daylight-saving changes. All history has no prior-period delta. If either window predates known coverage, has a known gap or otherwise fails the evidence rules, show available totals and explain the missing comparison. An observed day without practice is different from an unobserved day.
2. **Read one snapshot.** Use one consistent database read for the visible range and its eligible prior range. Sum active seconds before rounding. Count distinct training dates and completed practice attempts directly. Aggregate answers and takes separately before linking to the activity. A single attempt with two questions and three recordings must still count once. Exclude previews, skipped steps, assessment-only days and incomplete attempts from practice totals.
3. **Separate evidence.** Select the original answer for a grammar check before applying any period filter, so a retry in a new window cannot become a first answer. Keep assisted and unaided listening separate. Retrieve matched listening assessments independently of the activity window and label their scope as all-time. Self-ratings remain optional. Bookmark and recording counts describe the current library. Removing a take changes storage and comparison availability without changing completed activity.
4. **Return only what the view renders.** Send small date buckets, denominators, eligibility reasons and detail identifiers to the view model. Group long histories before drawing. Load details in pages anchored by completion sequence. No waveform, transcript or file decoding is required to show Growth. Every summary and its accessible alternative use the same snapshot.
5. **Refresh predictably.** Refresh affected sections after a completed transaction, change of range, local midnight or return to foreground. Discard stale responses when the learner switches ranges rapidly. Keep the selected range stable across resize. On reset invalidate pending reads and clear cached summaries before re-opening setup. Show a local retry action on read failure rather than a fabricated empty history.

**Acceptance example.** When setup occurs on 4 June, a 7-day view ending 14 June covers 8–14 June and would compare against 1–7 June. The comparison stays hidden because 1–3 June were unobserved. On 17 June, both 11–17 June and 4–10 June have observable dates. Only metrics meeting their own comparison requirements can show change.

**Upgrade.** Validate migrations against old populated installations, low disk space and interrupted launches. Apply schema changes transactionally before activating the new catalogue. Retain short display labels for retired lessons. When an unfinished activity is gone, offer a compatible replacement and explain the substitution. Never silently mix different assessment editions. Preserve old results as history. On migration failure keep original data, offer retry and accessible help, and require confirmation before any reset.

## 5. Audio, playback and storage

### Local media boundary

Accept only trusted bundled resource IDs and validated files inside the app's private directory. For [just_audio](https://pub.dev/packages/just_audio), explicitly exclude URL loading, HTTP headers, proxy-based caching and stream sources that can start a local HTTP server. Do not enable cleartext exceptions, remote fetching or background media services. Verify the merged Android manifest and final iOS package, and check loopback as well as external traffic. Remove a dependency that requires a listener to play local content.

Initialize a single speech session when needed. The coordinator owns audio focus, device changes and interruption policy. Verify playback and recording libraries cannot override one another's session settings. Stop the player before capture, release the microphone promptly on stop and keep playback paused after headphone loss. No automatic microphone resume.

### Tap-to-hear pronunciation

Resolve a tapped occurrence through the local segment index. Prefer its reviewed standalone recording where specified. Otherwise play the bounded range of the matching bundled utterance. Use one player for words, phrases, whole models and saved takes. Prepare only the current lesson's media. Do not unpack a second copy of the library or start an OS text-to-speech service. Use the [learning design](LEARNING-DESIGN.md#6-guided-communication-course) for editorial scope.

Support normal and pitch-preserving 0.75× playback, replay and stop. Prefer reviewed alternate recordings if a platform cannot slow a short segment clearly. A new selection cancels the old one. Ignore stale completion callbacks. Never mix a model into a microphone take. Require an explicit stop before switching from capture to playback. Keep progress independent from playback speed. On missing media keep the text visible, offer full sentence playback if available and flag the defect during QA. No remote fallback.

Opening a World training transcript, revealing a definition, slowing playback or replaying part of it before submission counts as help. Hold back segmented audio and word help in a reserved check until review. Preserve the existing transcript accessibility route and its assistance label. No preview or course link can expose a reserved voice.

### Capture lifecycle

- Ask for microphone permission only after Record. With refusal, keep the instructions, timer, reference and self-review usable. Check again on every return from system settings.
- Stop other playback first. Use a visible recording state, elapsed time, clear stop action and accessible feedback. Limit a take to **120 seconds**. Stop on interruption, route loss, lock or background. Never resume microphone capture automatically.
- Target mono AAC in an M4A container at approximately 64 kb/s, subject to device and listening tests. At this rate a two-minute take is approximately 0.96 MB before container overhead. A hundred maximum-length takes require roughly 96 MB. Show actual measured file sizes.
- Require at least **20 MiB** free before starting a new take. Recheck at save and handle disk-full errors even after preflight. Do not purge an older saved take to make room.
- Store a draft in private temporary storage. A user can play it, retry or save. Explain that unsaved drafts disappear on exercise exit or process restart. If an interruption produces an invalid file, discard it and offer another attempt. A valid interrupted take can be reviewed while the exercise is still open.
- For an explicit save, register a pending operation, finalize and verify the file in private storage, then mark it playable. A restart reconciles pending saves by checking file presence and integrity. Remove abandoned drafts. Never show a broken take as available.
- Comparison plays A and B separately at matched playback speed with date and prompt labels. Headphones disconnecting must pause private playback to prevent surprise speaker output.

### Retention and deletion

| Action | Data effect | Recovery behaviour |
|---|---|---|
| Discard or leave | Remove unsaved draft | Sweep abandoned temporary files on launch |
| Save | Keep on the device until deletion or removal of app data | No automatic expiration, upload or server recovery |
| Delete take | Hide take, remove its file, then clear its record. Keep practice history | Retry incomplete deletion before offering media on next launch |
| Reset all | After explicit confirmation block writes, clear drafts, recordings, database, sidecars and preferences, then restart onboarding | A durable reset marker survives interruption until cleanup finishes. Bundled lessons remain |
| Export | Write only the selected progress summary to a user-chosen destination | Remove staging files on completion, failure or cancellation. A separate copy is outside Voco's control |

Deletion describes removal from app access and storage, without claiming forensic erasure. Make loss of local history on device loss or app removal clear. CSV is a report, with no import or restore path.

## 6. Offline learning and evidence

The [learning specification](LEARNING-DESIGN.md) governs scheduling, activity selection, assistance and assessment. Keep these rules versioned with the catalogue. All reasoning must be reproducible from local choices and history.

- Package at least seven daily plans, thirty Studio drills, fifty tongue twisters across ten levels, twenty-four World clips, fourteen impromptu prompts, eight dialogue scenarios, thirty-six speaking grammar prompts and twelve speaking challenges and thirty-six contextual entries. Include all instructions, samples, rights credits, local privacy and help pages and accessibility alternatives. Open public policy URLs in the external browser only on deliberate user action. Never preload them.
- For each of Singapore, the Philippines, the UK and the US, reserve two clips from two distinct unfamiliar speakers for separate assessment forms. Use four training clips from at least two other speakers. Check rights for offline distribution and continued use of installed copies before shipping.
- Record elapsed duration and answer correctness directly. Treat comfort, confidence and communication reflections as learner reports. A replay, transcript or slower playback is useful practice and must remain distinguishable from unaided assessment.
- Never derive speaking quality, pronunciation accuracy, grammar, words per minute, emotional state or a native-likeness score from elapsed time. Optional future analysis requires separate validation. No transcription component is needed for Phase 1.

## 7. Privacy and security design

| Concern | Phase 1 control | Verification |
|---|---|---|
| Unexpected transfer | No network client for app features or remote assets. Restrict general-purpose media libraries to trusted local input. Omit Android internet permission in the shipped build | Inspect final packages and observe connected and disconnected runs, including loopback. Attribute OS, browser and store activity separately |
| Device access | Use private app directories and platform data protection. Stop capture and obscure sensitive previews when inactive. Keep paths and content out of logs | Check locked state, app switcher, logs, file listings and permission revocation |
| Unwanted backup | Exclude private history, recordings, journals and temporary files from supported backup and migration mechanisms. Verify after moves and updates | Test actual restore and transfer on supported OS versions. Document residual system behaviour |
| Unwanted disclosure | No automatic export, external audio sharing or background recording. Warn before opening the system document destination picker | Check cancellation, failed write and destination visibility |
| Untrusted content | Only reviewed packaged lessons. No imported database, arbitrary file paths, runtime content updates or web views | Check asset references, rights and invalid fixtures before release |
| Irrecoverable loss | Explain local-only ownership at first save and reset. Confirm destructive actions and distinguish deleting a take from resetting the learner | Verify restart during deletion, stale chart removal and no automatic recreation |

Android documents manufacturer variation in device transfers even with backups disabled. Inspect separate cloud and transfer exclusions using [Android backup guidance](https://developer.android.com/identity/data/autobackup). Apple describes limitations on retaining the [backup exclusion attribute](https://developer.apple.com/documentation/foundation/urlresourcevalues/isexcludedfrombackup). Validate placement and exclusions on real devices. Do not promise absolute control over user-managed OS copies, unlocked shared phones or compromised devices.

**CSV contract.** One row per completed attempt, ordered by completion. Use UTF-8, a header row, local date, module, exercise ID, active duration in seconds, optional first-answer correct count and total, help used, self-review and confidence. Use fixed enumerations and safe identifiers, quote fields consistently and leave unavailable measurements blank. No audio, file names, free text, transcript, device ID or credentials. Recommend a local destination. A user-selected external provider may transfer a copy independently. Core practice and local saving must work without that provider.

## 8. Performance, reliability and scale

Proposed engineering budgets apply to release builds on the slowest supported test phones. They are targets to validate.

| Measure | Target | Design response |
|---|---|---|
| Cold launch to usable home for a returning learner | p95 at most 3 seconds | Small catalogue index, deferred charts, bounded recovery |
| Playback request to audible start on built-in speaker | p95 at most 500 ms | Indexed local assets and one active player |
| Repeated word playback with reference prepared | p95 goal at most 200 ms | Reuse the current player and reviewed segment index |
| Warm Growth dashboard with 10,000 attempts and 100 saved takes | p95 at most 500 ms | Measure from tab tap to visible correct summary. Test range changes independently from tap to fresh result |
| Saved word search | p95 at most 150 ms | Measure from final query edit through any delay to settled ranked results or an explicit empty state |
| Installed baseline excluding user data | Aim for 150 MiB or less. Maximum 250 MiB per supported device | Compress speech, deduplicate assets and inspect delivered store variants |
| Long history | Exercise with 10,000 attempts and 100 saved takes | Page history, aggregate indexed records and open media on demand |
| Offline reliability | No required network requests, no duplicate completions or lost committed history on normal restart | Transactional checkpoints, restart reconciliation and offline regression tests |

### Footprint and responsiveness

| Cost | Control | Evidence |
|---|---|---|
| Installed assets | Keep one copy of a model sentence with indexed word ranges. Record separate forms only where clarity requires them. Prefer system typography and appropriately sized local illustrations | Itemize app engine and libraries, catalogue, artwork, type and audio separately. At 64 kb/s, one hour of voice is about 27.5 MiB before container overhead |
| Startup | Load a small manifest, preferences and active checkpoint. Defer audio setup, vocabulary index loading, history charts and full-library checks until needed | Compare clean and populated cold launches separately. Test all assets before distribution, without decoding the full bundle at every launch |
| Memory | Load visible list rows and appropriately sized images. Keep one active media source and release resources when the user leaves. Generate transient waveform samples in small batches | Track baseline, peak and post-session memory during repeated dashboard, player and bookmark cycles. Investigate sustained growth or retained controllers |
| CPU and battery | Pause offscreen work, do not poll history and confine playback updates to the active controls. Run no idle microphone, full-screen animation or background synchronizer | Compare 15 minutes of repeatable practice and a separate idle run on the same physical phone. Investigate sustained activity after stopping |
| Data growth | Aggregate at query time and page detail reads. Add indexes based on measured query plans. Avoid a second persistent summary table until measured latency requires it | Check empty, sparse and 10,000-attempt histories. Ensure reset, deletion and migration invalidate stale data |

**Verification protocol.** Collect at least 30 trials per timing series on each baseline physical phone. Sort samples and report the 95th percentile separately per device and action, including empty and long-history states. Retain slow samples and report errors separately. Distinguish a cold process from a warm navigation and a prepared audio clip. A loading placeholder does not finish the timer. Diagnose frame stalls in [Flutter profile mode](https://docs.flutter.dev/perf/ui-performance) against the display's actual refresh budget. Verify timings, [per-device installed footprint](https://docs.flutter.dev/perf/app-size) and offline traffic on the signed release variant. A store download, compressed bundle and installed app are three different measurements.

Scale first through more content and longer local histories. Maintain stable IDs, revisioned content, separate language metadata and clear speaker rights. Before increasing install size, measure per-platform package impact. Any future downloadable content must leave the embedded core complete. No server capacity planning is required for Phase 1.

## 9. Failure cases and release handoff

| Event | User-visible response | Data invariant |
|---|---|---|
| Missing lesson asset | Explain the unavailable lesson and offer another eligible activity. Treat as a release blocker in test | No fabricated result or substitution of a held-out item |
| Unreadable saved recording | Mark unavailable, offer removal and keep other comparisons usable | History and unrelated files survive |
| OS terminates app during exercise | Resume last committed step with draft warning | Completed evidence and prior exposure remain |
| Device time moves backwards | Show original practice dates and permit practice | No duplicate credit for the same completion |
| Database unavailable | Offer safe retry and read-only bundled practice when possible | No automatic database destruction |
| No internet for months | Continue normal practice, history and assessment | No expiry or token refresh |

Use the [release plan](RELEASE-PLAN.md) for the publication decision. Store approval, policy materials, physical-device tests and licensed content remain future work.

## 10. Phase 2 only · Optional online API architecture

**Planning boundary.** Reopen this design after both Phase 1 publications. Validate use cases, provider eligibility, pricing, consent, operating budget and retention first. Do not ship unused networking infrastructure in Phase 1.

### Proposed online capabilities

1. **Expression coaching.** A learner deliberately submits a short piece of text for a clearer phrasing and an explanation. Start with text to minimize data exposure.
2. **Selected response review.** A learner chooses one take, sees what will be transferred and approves transcription or coaching. Prefer editable transcript-only coaching when adequate. Sending audio requires separate explicit consent. Identify feedback as advisory.
3. **Guided conversation.** A limited scenario session with turn and cost controls. Keep the existing authored offline version available. History sync, backup and multi-device accounts require their own later product decisions.

### Request path and ownership

| Stage | Responsibilities |
|---|---|
| Mobile client | Offer online actions only by choice. Preview payload type, destination, purpose and retention. Send only selected material for this action. No unattended retry queue |
| Optional service boundary | Authenticate online access only, enforce quotas and payload limits, protect credentials, validate request identity, reject duplicates and apply deadlines |
| Coaching service | Select permitted capability, enforce structured feedback limits, treat submitted text as untrusted content and strip identifying metadata where possible |
| Provider adapters | Evaluate OpenAI, Claude or other eligible services by supported modality and authorised billing. Verify current terms before selection. No assumption of consumer subscription access |
| Response | Return concise suggestions, limitations and a request reference. Permit dismissal or a deliberate local save. Do not overwrite offline evidence |

Provision provider credentials only on the future service. No user passwords for third-party AI products, session cookies or embedded provider secrets. Use encrypted transport and device-protected credentials for optional online sessions. Never silently reroute a submission to another provider. Establish documented retention and deletion commitments before enabling a provider. Avoid storing raw input or responses in service logs.

### Failure, cost and scaling

- Declining, losing connectivity, timing out or exhausting quota leaves the completed local exercise untouched. Offer manual retry. A request identifier must prevent duplicate processing or billing on repeated taps. Explain uncertain delivery after an interruption.
- Estimate monthly cost from active online users, sessions per user, turns per session, mean input and output tokens, transcription minutes, any generated speech, storage, egress and service overhead. Price each unit at procurement time. As an illustration, 100 users taking four reviews of two minutes each require up to 800 transcription minutes before retries.
- Set a monthly ceiling, per-user allowance, audio length limit, maximum output and early warning thresholds before launch. Disable paid requests at the ceiling while keeping all local features usable. Track aggregate cost, latency and errors without lesson content.
- Start with one service and provider-specific adapters. Add bounded workers for longer jobs only when measured latency warrants them. Use minimal durable request metadata for accounting and deduplication with defined expiry. Avoid a central learner-history database unless a separately approved feature requires one.
- Require offline regression, consent withdrawal, partial failure, provider outage, quota, data deletion and independent cost tests before any connected release. A learner who never opts in must still receive the full Phase 1 experience.
