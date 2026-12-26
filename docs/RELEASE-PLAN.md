# Voco mobile release plan

**Design baseline · Planning only · No test results or publication claimed**

[Product requirements](PRD.md) · [Solution architecture](SOLUTION-ARCHITECTURE.md) · [Learning design](LEARNING-DESIGN.md) · [Phone layouts](RESPONSIVE-DESIGN.md) · [Growth dashboard](HISTORY-DASHBOARD.md)

This document defines what evidence is needed to ship the offline mobile app and when work on the online edition may begin. The PRD defines learner behavior and content minimums. The architecture defines persistence, media handling and technical budgets. Each change to those baselines requires review of the corresponding checks here.

## 1. Release boundary

**Phase 1 is complete only when the offline app is publicly available on Google Play and the Apple App Store and each public build passes an offline smoke test.** A review approval, private test channel, one live store or a pending rollout does not meet this gate. Keep the published offline version usable indefinitely without a service operated by Voco.

The store handles acquisition and optional updates. Complete the store installation, close the store, disable connectivity **before Voco is first opened**, then test. No additional assets, account, speech service, API key, runtime entitlement check, hosted configuration, periodic revalidation or remote recovery may be necessary. A working internet connection must not change Phase 1 behavior. Store operations and release administration are separate from runtime.

Only offline product work, content production, validation, distribution and fixes belong to Phase 1. Phase 2 is a future decision after publication. No online prototype, server provisioning, API integration, dormant online feature, cloud permission prompt or waitlist ships as part of the offline project.

## 2. Phase 1 milestones

Use the [publication pack](store/README.md) from M1 onward. Establish account type and launch regions early. If the [Play closed-test rule](store/GOOGLE.md) applies, schedule the required 14-day participation window and allow for production access review before release. The seven-day teaching pilot is a separate milestone. At M6 require live policy and support links, no unresolved draft fields, rights clearance and both privacy worksheets reconciled with signed builds.

Each milestone is a review point within one release. Roles below describe responsibilities and may be shared by a small team. Timing depends on recording rights, device access and store review.

| Milestone | Accountable role | Evidence required to exit |
| --- | --- | --- |
| M1 · Freeze offline scope | Product lead | Signed scope, platform support matrix, accessibility goals, initial audience, content counts, performance limits and mutually consistent acceptance criteria. Identify who can approve a build for each store. |
| M2 · Prepare the learning material | Curriculum lead | Versioned catalog with original or cleared audio, speaker and usage records, transcripts, answers, alternatives, difficulty review, representative samples from all four regions and seven tongue-twister levels. Two reviewers independently verify answer keys. |
| M3 · Prove the offline experience | Mobile lead | A complete practice session from a clean install on each platform, including a denied-microphone path, local playback, retry, progress after restart and deletion. Network inspection confirms that the app initiates no requests. |
| M4 · Complete coverage and hardening | QA lead | Every required module, content item, learning rule, interruption path and local-data operation passes Q01–Q26. Attach adaptive layout evidence, dashboard reconciliation and release-build measurements for size, audio quality and speed. |
| M5 · Validate with learners | Research lead | Offline pilot report, issues by device and task, findings on unseen scenarios, change list and retest decisions. No study participant needs an app account or internet access. |
| M6 · Submit the candidate | Release lead | Signed builds from the reviewed versions, completed privacy and rights review, accurate listing material, tested store-distributed candidates and recorded release decision. |
| M7 · Publish and verify | Release lead | Both public listings accessible in the agreed launch markets, versions and availability dates recorded, fresh public installs verified offline, and support and recovery steps ready. |

Begin content clearance at M1. A representative cleared sample can support M3 while the rest is in review. Require the complete M2 catalog before exiting M4. If one store lags, maintain the first public app as an offline product while the second completes review.

## 3. Test design and evidence

Use production-equivalent, signed builds. Run the final delivery tests on **physical devices** using store-distributed packages, since development builds and emulators cannot establish how media, permissions or installation behave for real users. Use fresh test devices or isolated profiles with synthetic histories. Never clear a learner's actual data to prepare a test.

### Device and environment coverage

| Dimension | Minimum coverage proposed for the release |
| --- | --- |
| Android | Oldest supported OS on a lower-memory phone, a typical midrange phone and a current OS phone. Include at least two manufacturers. |
| iOS | Oldest supported device and OS combination plus a current iPhone. Include a small display. |
| Window and input | Narrow and wide usable windows, short landscape, cutouts on both sides, navigation gestures and Android three-button navigation, keyboard open with suggestions, split view or fold changes where supported. |
| Audio | Speaker, built-in microphone, headphones, Bluetooth route change, competing audio, incoming call and microphone denial or revocation. |
| Connectivity | First launch and full session offline, subsequent launches offline, connected with monitoring, blocked network and toggling during capture. |
| Storage and lifecycle | Normal space, low space, failed write, application termination, reboot, time-zone change, update with existing history and interrupted migration. |
| Inclusion | Large system text, screen reader on each platform, high contrast, silent environment, background noise, varied voices and use without recording. |

Run the clean-install smoke path on every device. Run the entire acceptance matrix on both platforms, with storage and performance checks on the weakest supported devices. Re-run affected cases after any change and repeat the smoke path on the exact final candidate. Test each new content revision against the same catalog rules as the first one.

At M1, record the supported OS and hardware ranges, the smallest usable windows and which real devices represent them. A signed build must demonstrate the claim. Simulation can test intermediate dimensions but cannot establish production device support. Keep a coverage log by screen, state, platform, usable width and height, text setting, orientation, input method and result. Capture failures and the corresponding passing retest.

### Test layers

1. **Learning rules.** Use fixed examples for a new learner, a returning learner, skipped practice, repeated attempts, a missed day, exhaustion of available content and different calendar boundaries. Verify the next selection, completion state and progress against the PRD.
2. **Catalog checks.** Check every identifier, media reference, duration, transcript, rubric, level, regional label, quiz answer and rights record. Play all shipped assets from the installed package. Distinguish reviews of audio quality from simple file readability.
3. **Integration checks.** Exercise recording, local storage and database changes together, then interrupt them at each save or delete boundary. Recover without losing unrelated sessions, showing incomplete files as playable or counting the same attempt twice.
4. **End-to-end checks.** Complete learner journeys on a clean device, after a restart and after an update. Repeat with microphone permission denied and with no connection. Include accessibility and audio-route changes.
5. **Release audit.** Inspect final dependencies, platform settings, requested permissions, assets, privacy disclosures and signing configuration. Compare the public package with the approved candidate and repeat the offline smoke test.

For each result record the test ID, build and catalog versions, device and OS, starting state, steps, expected and actual outcome, evidence location, tester, date, disposition and linked defect. Use synthetic voices or approved samples in evidence. Keep learner recordings and personal notes out of defect trackers. Mark unexecuted tests as pending.

## 4. Offline acceptance matrix

These checks are release conditions. They apply to both mobile platforms. Trace each failure back to its product requirement and rerun adjacent tests when a fix changes shared behavior.

| Test | PRD reference | Action and passing result |
| --- | --- | --- |
| Q01 · First opening | OFF-01–03 | Install from the store without launching. Disable Wi-Fi and cellular service. Skip setup and reach Today with the 15-minute introductory plan. Navigate all four tabs, change preferences and reopen. Also test guided setup. No sign-in, payment, service activation, download, speech recognition, network warning or empty content placeholder blocks use. |
| Q02 · Zero app traffic | OFF-01 | On a connected device inspect app-attributable traffic during initial launch, full practice, errors, idle, backgrounding and relaunch. Repeat with connectivity blocked. Require zero app-initiated DNS lookups, remote connections, telemetry, deferred uploads or SDK calls. Inspect dependency and permission inventories as a second check. Distinguish OS and store traffic from app traffic. |
| Q03 · Daily practice | DAY-01–02 | Complete both the 15-minute and 5-minute choices, including a pause, retry, interruption and reopening. Check seven daily plans. Resume at the valid checkpoint, keep completed work and count it once. A skipped slot makes the plan partial until the original or a valid replacement is completed. Full completion requires the recap. Never recover a discarded microphone draft. |
| Q04 · Studio | STU-01 | Verify 12 or more drills. Follow pacing, articulation, emphasis and expression instructions. Play examples, practice aloud with the microphone off, review and repeat. No step depends on automatic speech analysis. |
| Q05 · Arena | ARE-01 | Check at least five distinct tongue twisters per level across all seven levels. Repeat the same prompt, try different prompts on separate days and test the last level. Recommendations follow the learning rules without assigning unsupported pronunciation scores. |
| Q06 · World practice | WRL-01 | Verify at least six clips per region across Singapore, the Philippines, the UK and the US. In each region separate four practice clips from two assessment clips. Verify at least two practice speakers and two separate reserved speakers per region. Use the transcript, change speed and replay. Assisted answers cannot inflate unassisted first-pass results. |
| Q07 · Unseen assessment | WRL-02 | Inspect every daily and free-practice entry point for assessment leakage. Each form contains one unseen clip per region with two questions each. Verify zero, partial and eight correct, interrupted runs, help use and repeats. Never label a repeated form as fresh evidence. |
| Q08 · Spontaneous speaking | SPK-01 | Exercise at least 14 prompts. Verify preparation and response timing, retry, reflection and a microphone-free response. Backgrounding must not produce a false completion. |
| Q09 · Conversation | CON-01 | Review at least eight scenarios. Check intent, acknowledgment, clarification and next-step cues. Complete with self-review only. No simulated human or generated evaluation is required. |
| Q10 · Microphone | AUD-01, OFF-03 | Request access only on a recording action. Deny, revoke and re-enable access. Make a recording at the duration limit of 120 seconds. Interrupt capture with a call, device lock and route change. Stop safely, make the state clear, never start again without user action and offer a retry. |
| Q11 · Temporary and saved audio | AUD-01–02, DAT-01 | Compare two takes locally, save one, confirm discarding the other on exit, terminate and reopen. Only the saved take remains playable. Repeat with an interrupted draft and check cleanup. Delete a saved take and confirm removal from player, references and private files while retaining practice history. |
| Q12 · Growth | GRW-01–02 | Compare empty, partial and multi-day histories. Check actual dates, time-zone changes, skipped confidence input, repeated attempts and small samples. Display missing data as unknown. Review recommendations follow recorded preferences. Confidence is self-reported and distinct from listening results. |
| Q13 · Storage failure | AUD-01, DAT-01 | Test just below, at and above 20 MiB free. Block new recording below the limit and offer practice without capture. Exhaust space during a write. Show save failure with a recovery choice, preserve previous work, clean incomplete files and permit retries after freeing space. |
| Q14 · Export | DAT-02 | Save a summary to a local destination while offline. Compare rows to completed attempts and the approved CSV field list. Exclude audio, paths and free text. Test cancellation, destination failure and no eligible local destination. Require a disclosure before handing data to the system picker. The app never initiates an upload. |
| Q15 · Privacy and reset | DAT-01–02 | Cancel and then confirm deletion. Inspect the database, private audio, temporary files, logs, previews and backup or transfer behavior on each OS. A full reset leaves only bundled content and fresh defaults. Inform users that independently saved exports remain outside Voco's control. |
| Q16 · Update continuity | DAY-02, GRW-01, DAT-01 | Upgrade an earlier pilot build containing saved recordings, progress, changed content IDs and a partial session. Open the update offline. Verify earlier history, correct asset mapping, safe checkpoint recovery and no double counting. Interrupt the migration and retry. Never silently reset a damaged library. |
| Q17 · Accessible use | UX-01 | With VoiceOver and TalkBack, navigate, answer, review, compare, delete and cancel. Repeat at large text size. Check focus order, meaningful labels, timers, touch targets and non-color feedback. Make transcripts available for assisted practice while distinguishing assessment conditions. |
| Q18 · Extended offline use | OFF-01, DAY-01, GRW-02 | Use the app through a full weekly rotation, restart the device and test simulated later dates beyond the first month. No expiring trial, mandatory upgrade, network check or exhausted exercise pool prevents further practice. Repeat transitions while changing connectivity. |
| Q19 · Communication course | COM-01, DAY-02, GRW-01 | From Today and Practice open all 12 lessons in six stages. Complete a lesson without microphone access, restart between steps, skip a step and return, revisit a completed lesson and finish the path. Verify distinct completed lesson counts, next step, no earned workout and no loss of an independent workout checkpoint. |
| Q20 · Tap-to-hear | PRN-01, UX-01, WRL-02 | On both platforms start offline with no reliance on installed English voices. Check every model word and phrase mapping, including contractions, repeated words and differences in stress. Review the audio at normal and 0.75× speed. Check rapid switching, stop, large text, screen reader activation and blocked playback during capture. No overlapping clips, truncated sounds, unauthorized microphone prompt or traffic. Verify training help labels and that reserved word playback appears only during review. |
| Q21 · Grammar | GRM-01 | In airplane mode exercise both situations at each stage. Verify all 36 prompts, six answer explanations and six transfer tasks. Test retry, resume, declined microphone, no false automatic grading and separate listening results. |
| Q22 · Dictionary | DIC-01 | Test all 36 entries, inflections, typo suggestions, no match, slow playback, save, resume, unbookmark and reset. Confirm first-tap audio, meaning sheet return position, no query persistence or checkpoint leakage. Verify assisted practice labeling. |
| Q23 · Publication | POL-01 | Verify offline policy, help, rights credits and microphone rationale. Inspect final URLs in an external browser separately. Check zero app traffic on opening Settings. Compare production SDKs, CSV routes, actual supported audiences, store answers and published policy. |
| Q24 · Adaptive layout | UX-02, UX-01 | Exercise the [responsive matrix](RESPONSIVE-DESIGN.md) across all views and alternate states. Resize with a selection, keyboard, audio session and confirmation sheet active in separate runs. Preserve the learner's place and reachable actions without clipping, unintended dismissal, duplicate audio or duplicate credit. |
| Q25 · History dashboard | GRW-03, GRW-01 | Reconcile local source records with Growth, range changes, dates and detail views using the cases below. Check the same information with a screen reader. Keep practice activity, comparable assessments and self-reports distinct. |
| Q26 · Lightweight operation | PERF-01, OFF-01 | Measure the signed installed app, launch, audio, local search and Growth on baseline phones with airplane mode enabled. Repeat with a long history, memory pressure and low storage. Verify all hard limits below and no deferred dependencies. |

### Q24 · Layout edge cases

Use logical dimensions after system insets and before page padding. Test the same content at 359 and 360, 599 and 600, and 719 and 720 units wide, and at 479 and 480 units high. Include 320 × 568 and the rotated equivalent as stress cases. Increase text to 200% or the largest supported setting and repeat with the keyboard open. Two panes must collapse when text, hinges or available space prevent both from fitting.

Check Today, the full course and all Practice players, Growth details, Settings and sheets, including empty and error states. Verify focused search results above the keyboard, readable chart summaries, reachable Save and Cancel actions, and an always-visible Stop during capture. Repeat while comparing two takes and opening a Meaning sheet. Preserve the same prompt, input, selection, selected range and focus across reflow. If the OS interrupts capture, verify Q10. Resizing alone must never submit answers, start a second capture or restart a stopped one.

### Q25 · Reproducible dashboard checks

Use an isolated synthetic history covering 56 observed local dates ending today. Call today D. Keep all other training dates empty for this case. Count only committed training activities and exclude paused time. Use the original local completion dates. The offsets below are calendar days, including weekends.

| Completion dates | Completed activities in date order | Active minutes in date order | Expected totals |
|---|---|---|---|
| D−13, D−10, D−7 | 2, 2, 3 | 8, 10, 12 | 3 days, 7 activities, 30 minutes |
| D−6, D−4, D−2, D | 2, 3, 1, 3 | 10, 12, 5, 15 | 4 days, 9 activities, 42 minutes |

1. Select the last seven dates. Expect **+1 practice day, +12 minutes and +2 activities** over the preceding seven dates. Open a day and reconcile its rows to the summary. Select 28 dates and expect 7 days, 16 activities and 72 minutes. The preceding 28 observed dates have zero activity. Do not divide by zero. All history shows the same totals with no prior-period change.
2. Replace the history with a new installation, incomplete observation coverage and then a reset. Check that unavailable prior periods have no invented changes. Verify recorded dates after a midnight crossing, time-zone travel and a repeated calendar date. A missed day within observed history is different from a day before tracking began.
3. In separate cases add a skipped step, preview, playback, confirmed retry, interrupted write, assessment-only day, invalid duplicate submission and deleted recording. Only the deliberately completed training retry adds another activity. Deleting a take removes the audio link while retaining practice. Reopening or rotating cannot add another completion.
4. Add two matched fresh, uninterrupted and unaided listening forms, first 5/8, then 6/8. The separately labeled all-time comparison shows **one additional correct answer**. Change one to assisted, interrupted, repeated, incomplete or unmatched. Suppress the comparison and preserve the original results with context. A sample with 5/6 first-listen and 2/2 assisted answers must stay split. Never derive a speaking improvement score from these results.
5. Test missing confidence, a single rating, a changed grammar answer on retry and edited bookmarks. Keep optional ratings labeled as self-reports and preserve first answers. Verify each next-practice link opens the intended exercise. After a reset, no stale totals, example data, comparisons or recommendations from the old profile may reappear.

### Performance and storage evidence

Use the agreed [technical budgets](SOLUTION-ARCHITECTURE.md) on each supported baseline device. Compare a clean profile and an isolated library containing 10,000 attempts and 100 saved takes. Record build and catalog versions, sample sizes, device state, battery mode, heat and any outliers. For each timed operation and profile, use at least 30 measurements per device. Report the 95th percentile separately for each series. With 30 ordered samples, use the 29th smallest. Keep fresh installs separate from returning cold starts. Averages across devices must not hide failures.

| Measure | Target | Method |
| --- | --- | --- |
| Returning cold launch | p95 ≤ 3 seconds | Process absent, network disabled. Time launch to an interactive Today view with local content. Test both a new profile and a populated library. |
| Local playback | p95 ≤ 500 ms | Measure play action to audible output with the built-in speaker. Report bundled references and saved takes separately. Also check Bluetooth usability. |
| Pronunciation | p95 ≤ 500 ms, warm word tap goal ≤ 200 ms | Measure first word, repeat word and whole sentence separately using the [mobile comparison plan](MOBILE-DESIGN.md). Confirm correct audible boundaries in addition to timing. |
| Installed baseline | Goal ≤ 150 MiB, ceiling ≤ 250 MiB | Measure installed app and required local assets after offline setup, before learner history or audio. Report store transfer size separately. Inspect per-device variants for duplicate media and undeclared downloads. |
| Warm Growth | p95 ≤ 500 ms | Measure tab tap to correct, visible summary. Separately time changing each range to its settled totals. A spinner, outdated results or partial chart does not end the measurement. |
| Dictionary search | p95 ≤ 150 ms | Measure the final edit through the settled ranked results or no-match message, including any input delay. Include exact, prefix, inflection, misspelling and empty-result cases. |
| Stability | No lost saved data or uncontrolled capture | Repeat the same 15-minute mix of scroll, search, range switching, recording, comparison and navigation. Compare settled and peak memory, frame delays, thermal behavior and storage after draft cleanup. Investigate persistent growth across identical cycles. Confirm prior results survive forced termination and a low-memory restart. |

**Decision.** A ceiling or required timing failure blocks the candidate. If only a planning goal is missed, record the measured gap, owner and response before approval. Never remove a required lesson, compress audio past intelligibility or shift work to a download to meet a size goal.

## 5. Seven-day learner pilot

The pilot answers two different questions. Can learners complete and repeat the offline workout independently? Is there a preliminary signal that practice helps with a different speaker and scenario?

1. Recruit **20 adult volunteers** with varied English experience, phone models and familiarity with the four listening regions. Obtain participation consent separately from any optional consent for external review of recordings. People who decline recording can still participate.
2. On day 1, distribute participants equally between A-then-B and B-then-A sequences. Complete the first assessment before training. Use unseen clips with comparable pace, vocabulary, background quality and question difficulty. Verify that neither the learner nor the practice rotation has used the reserved clips.
3. Over days 1–7, let participants choose short or full workouts. Observe first-use friction, denial of microphone permission, recovery and self-review. Capture only agreed aggregate results through an in-person review of Growth or a voluntary summary. No background study tracking or automated report delivery is part of the app.
4. On day 7, use the other form with unfamiliar speakers and a matched new situation. Compare first-pass correct responses out of eight for each valid pair. Report missing, assisted, interrupted and repeated assessments separately. If an optional speaking comparison is conducted, use only specifically consented samples. Have reviewers unaware of day order check whether the response understood the request, acknowledged the speaker and gave a clear next step. Do not judge accent similarity.
5. Report counts, paired differences, participant comments and suspected content issues. Keep identifiable research records outside the product, restrict access to the study team, and agree a disposal date before recruitment.

| Proposed pilot target | If missed |
| --- | --- |
| At least 16 of 20 complete a workout | Observe the failed steps, simplify the first session and repeat affected usability tasks. |
| At least 16 of 20 independently identify the activity change, explain how it differs from a listening result and open the suggested practice on the Q25 example profile | Observe which measure or action caused confusion. Improve labels and navigation, repeat on both phone platforms and keep the example out of real learner histories. |
| At least 16 of 20 independently find a lesson, hear a word slowly, replay the sentence, practice without recording and resume | Review control visibility, first-use guidance, accessibility and saved step behavior. Retest the same tasks. |
| At least 12 of 20 practice on four or more distinct days | Review duration, relevance, repetition and the usefulness of feedback before adding more features. |
| At least 12 valid paired listening assessments | Review assessment availability, form leakage and missing data. Repeat collection with fresh material where needed. |

The targets are planning thresholds. A missed threshold requires documented product review and corrective action or an explicit decision to proceed with limitations. A positive change in this small pilot cannot establish effectiveness or support guaranteed learning claims. No pilot outcome waives the offline, rights, privacy or data-integrity gates.

For measurement, count a workout only after all training slots and the recap are complete. Count a practice day if at least one exercise is completed, including standalone practice. Exclude passive previews and assessment-only days. A participant can complete a full workout without saving audio, entering a rating or consenting to recording review.

## 6. Release decision and store checklist

The release lead records one decision per platform and a separate decision for Phase 1 completion. Review the applicable store requirements at submission time. The following is an internal readiness checklist.

| Owner | Required review and deliverable |
| --- | --- |
| Product | Confirm working name and launch regions, intended audience, supported devices, accurate app category and disclosures. Check that listing screenshots show the actual shipped offline app and never promise online coaching. |
| Curriculum | For each recording and text obtain evidence covering the planned markets, offline redistribution, duration of rights and continued use by existing installations. Confirm exclusion of assessment voices from preview material. Replace or remove anything with uncertain rights before submission while preserving minimum coverage. |
| Privacy reviewer | Verify data declarations against observed behavior, bundled dependencies, permission text, backups, local deletion and export. Provide readable offline privacy and help text. Confirm any store-facing URLs and support contacts separately. Their unavailability must not affect practice. |
| Mobile engineering | Confirm production identifiers, version numbers, signing custody and release configuration. Archive exact builds, checksums, diagnostic symbols, catalog revision, schema revision and migration evidence under controlled access. Verify the public candidate contains no test data or study identifiers. |
| QA | Attach device results, layout coverage log, reconciled dashboard cases, traffic audit, permission and accessibility review, performance measurements, content checks, pilot decision and all retest evidence. Confirm access to the complete app from a new store install without opening any other product. |
| Release lead | Provide reviewer instructions to skip onboarding, try a World exercise, record and delete a take, and export offline. Confirm both listings, distribution scope, availability and public versions independently. Log support owner and stop-release authority. |

**Block publication** for a failing P0 requirement, unresolved loss of user data, unauthorized capture or network use, missing rights, installation or startup failure, unusable core path, invalid progress or a critical accessibility barrier. A deferrable polish issue needs a recorded impact, owner and review date. No submission may depend on fixing the defect from a server later.

**Public smoke sequence on each platform** — Install fresh, switch to airplane mode before first launch, skip setup, finish a short workout with microphone denied, allow recording on request, save and replay after reboot, verify Growth, export locally and delete the saved take. Confirm at least one exercise in every module starts offline. Record listing URL, country or region, version, device, time and outcome. If a release is staged, require the agreed public distribution scope before closing M7.

## 7. Failure handling and maintenance

| Risk or discovery | First responder | Response |
| --- | --- | --- |
| Store-delivered build omits audio | Mobile lead | Pause further distribution where possible. Inspect delivered device variants, correct packaging and repeat the complete installed-catalog check. |
| New version opens an empty history or breaks playback | Mobile lead | Protect existing files, stop rollout, reproduce with a synthetic older library and prepare a forward-compatible repair. Never make uninstall the standard fix. |
| Unexpected network contact or background audio capture | Privacy reviewer | Treat as critical. Halt rollout where possible, investigate affected builds and scope, remove the cause, assess communication obligations and repeat the complete traffic and capture audit. |
| Incorrect answer keys or assessment leakage | Curriculum lead | Identify affected content versions, invalidate misleading comparisons without deleting practice history and publish reviewed replacements in an app update. |
| Storage footprint grows unexpectedly | QA lead | Compare baseline, saved audio and draft cleanup. Reproduce interruption cases and repair cleanup without removing intentional saves. |
| One store rejects or delays distribution | Release lead | Record the reported issue, change the affected release material, repeat impacted checks and resubmit. Keep Phase 2 closed until both public versions meet M7. |

**Recovery model.** An offline install cannot receive a remote switch or forced repair. Review voluntary support reports and store-provided feedback without adding client telemetry. Record only necessary details such as platform, version and reproduction steps. Do not solicit personal recordings for routine troubleshooting.

For a critical incident, the release lead coordinates pausing rollout or limiting new availability where supported. Existing installations may continue operating. Prepare an updated build using the last known good behavior and a version that can read any data already written by the affected version. Test upgrades from both the last stable and affected builds. Avoid assuming a binary downgrade or database reversal is safe. Communicate available workarounds through support and store channels, publish the corrective update, and repeat the public smoke sequence. Users must obtain the update through the store. Previously exported summaries cannot restore lost recordings.

## 8. Phase 2 entry and future acceptance

The following is a decision record template. Leave all fields pending until supporting evidence exists.

| Condition | Required evidence | Initial status |
| --- | --- | --- |
| Google Play publication | Public listing and version, launch-market availability and passing offline smoke result | Pending |
| Apple App Store publication | Public listing and version, launch-market availability and passing offline smoke result | Pending |
| Phase 1 quality | P0 acceptance, content rights and privacy sign-off, pilot disposition and critical defect closure | Pending |
| Phase 1 closure | Product and release leads record completion date and evidence references | Pending |
| Phase 2 start | Product owner authorizes a separately scoped online effort **after** closure | Pending |

If Phase 2 is approved later, retain Q01–Q26 for the offline core. Compare a clean offline installation and an upgraded Phase 1 library with the online option unused or declined. Verify that no recording, progress record, export or dashboard history is sent automatically. For the future online requirements in the PRD, test explicit per-request authorization, payload review, cancellation, connectivity loss, rejected credentials, rate or cost limits, unavailable providers and deletion behavior. A failed online action must leave local practice intact and must never silently retry when the device reconnects. These are future acceptance conditions only.
