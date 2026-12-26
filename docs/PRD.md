# Voco · Product requirements document

**Edition 1.2 · Final Phase 1 design baseline · Android phones and iPhones**  
Status — Development underway. See [implementation status](../README.md#2-set-up-the-project). Device validation, rights clearance and publication remain pending.

**Release decision.** Publish a complete offline English communication trainer first. A learner installs Voco through Google Play or the Apple App Store, switches on airplane mode before opening it and can practice indefinitely. Only after Phase 1 is publicly available on both stores may work on optional online capabilities begin.

This edition builds on the visible [original product discussion](https://chatgpt.com/share/6b2f663c-6ec4-83ee-8139-97703355089a) and subsequent product decisions. The offline-first brief governs scope. The three additions in this edition are release requirements with defined tests. Targets and sample learner history are illustrative until validated.

| Decision | Observable outcome | Release check |
|---|---|---|
| Adapt every view to the available phone window | A learner can enlarge text, rotate, use a keyboard and return from a sheet without losing a word, take or answer | UX-02 · Q24 |
| Make Growth the history dashboard | A learner can identify a change, inspect its source and start an appropriate next exercise | GRW-03 · Q25 |
| Keep installation and everyday actions lightweight | A learner on a baseline phone can open Voco, play a word, search and review a long history within defined limits | PERF-01 · Q26 |

| Companion | Governs |
|---|---|
| [Dashboard contract](HISTORY-DASHBOARD.md) | Counting rules, eligible comparisons, examples and recommendations |
| [Responsive phone design](RESPONSIVE-DESIGN.md) | Layout behavior for every screen family, text scaling and platform controls |
| [Visual gallery](mockups/README.md) | Reference views for review. Written acceptance criteria govern when a static illustration differs |
| [Solution architecture](SOLUTION-ARCHITECTURE.md) | Modules, local data ownership, audio lifecycle, privacy controls, future integration and cost boundaries |
| [Learning design](LEARNING-DESIGN.md) | Exercise sequence, content specification, progression and assessment rules |
| [Release plan](RELEASE-PLAN.md) | Milestones, verification, pilot and store publication gates |

**Development preview only.** The separately installed preview may use labeled synthetic samples for offline testing. Its package, history and speech assets are isolated from the store candidate. Preview answers never provide verified evidence of accent comprehension. The human recording and release requirements below remain unchanged.

## 1. Product promise

Help people understand English spoken by a variety of people, organize their thoughts quickly and respond clearly in their own voice. One daily session connects listening with a spoken response, a chance to hear it and a concrete next step. The learner decides what to save.

**Primary audience for the pilot** — adults learning or using English in everyday and professional settings. No English proficiency test, purchase, identity or prior practice is required to enter the first workout. The starting experience uses short English instructions, examples and replay. The pilot does not establish suitability for children, clinical speech therapy or language certification.

| Learner situation | Job to be done | Evidence the experience worked |
|---|---|---|
| Beginner practicing privately with intermittent connectivity | Hear a phrase, break it down and try it without exposing a recording | Completes a drill offline, can discard the recording and repeat tomorrow |
| Professional preparing for an international meeting | Catch a constraint in a colleague's request, acknowledge it and clarify the next action | Answers a new listening question and gives a relevant response |
| Learner who freezes when put on the spot | Organize an answer in seconds and improve the delivery | Replays two attempts at the same prompt and chooses a focus for next time |
| Commuter who cannot speak aloud now | Practice listening without granting microphone access | Completes comprehension questions with microphone access denied |

## 2. Scope and priority

**P0** means the first store release is blocked if the requirement fails. **P1** is planned offline polish that can be deferred without an online substitute. **Future** items belong exclusively to Phase 2. No Phase 2 development, provisioning, API trials or integration work enters the first release.

| Priority | Deliverable |
|---|---|
| P0 | Offline first launch, guided course, workouts, all practice modules including Grammar Studio and Speaking skills, recording, history dashboard, responsive layouts, local data controls and performance ceilings. All numbered Phase 1 requirements below are P0. |
| P1 | Extra exercise themes above the minimum, favorite prompts and additional visualizations of existing measures. No hidden reliance on connectivity. |
| Future | Optional per-attempt online language coaching through an authorized API, subject to independent post-publication approval and testing. |

**Phase 1 exclusions.** No web or desktop app, sign-in, server, synchronization, activation, remote configuration, subscription check, runtime downloads, cloud backup by the app, remote analytics, ads or online crash reporting. No system dictation, speech recognition, required device language pack, generated voice, model downloads or automated grammar, accent, emotion or pronunciation grades. No remote switch, dormant SDK, upload queue or disabled online tab. Lessons, illustrations, fonts needed by the design, instructions, recordings, explanations, privacy information and help must work from the installation. Store acquisition and voluntary app updates are outside the offline runtime promise.

## 3. Phase 1 functional requirements and acceptance

Each final column is observable on both platforms with networking unavailable. A skipped self-rating is missing information. A skipped exercise is not a failed answer.

### Supported phones and operating limits

The intended platforms are Android phones and iPhones. The minimum OS and device combinations must be selected and tested before claiming support. A screen size alone does not establish compatibility. All Phase 1 activities must remain usable without a microphone except actual audio capture. No server check may control device eligibility.

| ID | Learner experience | Acceptance check |
|---|---|---|
| UX-02 | Keep the same task when the available screen changes. | Use safe-area width, available height and actual text size. Across all [screen families](RESPONSIVE-DESIGN.md), preserve answers, scroll anchor, playback position, draft and visible Stop control. No clipping, accidental submission, repeated credit or required horizontal page scrolling. Verify portrait, landscape, large text, system navigation and keyboard cases in Q24. |
| GRW-03 | Understand what changed and what to try next. | Growth offers 7 days, 28 days and All. Show actual dates and source activities. Only compare covered periods. Keep all-time matched listening results, first grammar choices, self-ratings and current library counts distinct. Offer one explainable exercise. Meet the [worked examples and fallback rules](HISTORY-DASHBOARD.md) in Q25. |
| PERF-01 | Open and use the installed app quickly even with years of saved practice. | Meet the hard limits below on each baseline phone, offline, for fresh and populated libraries. No required download or lost progress under memory pressure. Benchmark Q26 before release. |

**Performance contract.** Use signed release builds and at least 30 samples for each timed operation per device and profile. Measure the 95th percentile, including visible correct content and audible output. Use both a clean library and one with 10,000 attempts and 100 saved takes.

| Measure | Release requirement | Additional design goal |
|---|---|---|
| Installed application and required content, excluding learner data | At most 250 MiB | Aim for 150 MiB or less |
| Returning cold launch to usable Today | At most 3 seconds | No network wait, first-install setup measured separately |
| Tap to local sound | At most 500 ms | Prepared repeat word at most 200 ms |
| Warm Growth and range changes | At most 500 ms each | Read only the displayed summary and page the detail |
| Saved word search edit to stable local results | At most 150 ms | Include typo suggestions, empty results and input delay |

A missed design goal requires documented review. A failed release limit blocks publication. Preserve pronunciation clarity, the minimum curriculum and readable controls when optimizing.

### Start and continue

| ID | Learner experience | Acceptance check |
|---|---|---|
| OFF-01 | Use the complete app from the first launch without connectivity. | Install from the store delivery build, disable networking before opening and finish a workout. Force quit, reboot, open again and exercise, review history and manage files without a request for access to a network. There is no app-initiated traffic even with connectivity restored. |
| OFF-02 | Set a local goal, starting difficulty and preferred workout length, or skip setup. | Skip leads directly to Today with an introductory 15-minute plan. Change preferences later without clearing history or repeating onboarding. No identity fields or mandatory diagnostic. |
| OFF-03 | Give microphone permission only when choosing Record. | First launch and playback cause no microphone prompt. Denial, permanent refusal or later revocation leaves listening, text, timers, unrecorded speaking, self-review and progress usable. Show a route to device settings at the point of need. |
| DAY-01 | Choose a 15-minute guided workout, a 5-minute option or a single exercise. | Both plan lengths work on day one. Show the sequence, adjustable pacing, pause, repeat, skip and finish. The 15-minute guide allocates 2 minutes Studio, 2 Arena, 3 World, 2 expression, 3 response, 2 comparison or practice retry and 1 reflection. The short guide allocates 2 World, 2 response and 1 review. These are suggestions, never a countdown to failure. |
| DAY-02 | Resume after an interruption without restarting completed work. | After a completed step, closing and reopening offers the next unfinished step or a choice to end the plan. Reopening never starts the microphone. An interrupted step may be restarted. An all-skipped plan earns no practice credit. A single completed exercise remains visible even in a partial plan. |

### Practice and feedback

**Guided communication course · P0**  
The [lesson sequence and example](LEARNING-DESIGN.md#6-guided-communication-course) define the curriculum. The [mobile design guide](MOBILE-DESIGN.md) defines the player and engineering conventions.

| ID | Learner need | Acceptance |
|---|---|---|
| COM-01 | Learn what to say, how to say it and how to respond without a script. | From Today or Practice, begin or resume a six-stage path with at least two lessons per stage. Each lesson moves from hearing a model to an original spoken reply and a self-check. Show the next unfinished step after a restart. Allow revisiting, skipping and choosing a stage. A skipped lesson stays open. No timer, microphone or grade gates progress. |
| PRN-01 | Tap a word, phrase or sentence to hear how to say it. | Across the course, Studio, Arena and revealed Speak and Connect examples, one tap on any model word plays its pronunciation in context. Play phrase groups or the full model, repeat, and select normal or slower speed. Highlight and label the active selection. No microphone permission, installed voice, speech service, download or connection is needed. World offers word playback on practice transcripts with help labeling. Reserved checks expose pronunciation controls only in review. |

| ID | Learner experience | Acceptance check |
|---|---|---|
| STU-01 | Practice articulation, comfortable voice preparation, word emphasis, pacing, pauses and modulation. | Each topic has a local reference, visible text, a delivery cue and a repeat action. A learner can compare emphasis in two deliveries and practice quietly without recording. Give a rest or stop option without penalty. |
| ARE-01 | Explore ten tongue-twister levels. Prioritize clarity before increasing pace. | Each level offers at least five distinct phrases. Learners can hear, break down, repeat and attempt a phrase from memory. Show the suggested level and why, with free movement to easier or harder drills. Speed alone gives no mastery award. |
| GRM-01 | Use grammar to speak in real situations. | Open [Grammar](GRAMMAR-PRACTICE.md) from Practice or a course tip. Hear the pattern, make a new sentence, reveal an example and retry. Score only closed selections and explain them. Resume locally without a microphone or speech service. |
| DIC-01 | Understand and reuse new expressions. | Choose Meaning after selecting a supported [lesson word](DICTIONARY.md). Filter saved words offline, play the intended sense or example slowly, save, recall and return to the same lesson step. No search history. Protect reserved assessment content. |
| POL-01 | Read the privacy and support information without connectivity. | Bundle approved [policy materials](store/README.md) with the app. Make the public privacy link available through a deliberate external browser action. Explain transfer of exported files. No automatic web request or activation. |
| WRL-01 | Understand speakers from Singapore, the Philippines, the UK and the US. | Each region has a training choice. Hear a clip, answer a main-idea and a detail question, then access an explanatory transcript and answer review. Replay or early transcript access marks assistance for the comparison. Never rank the speaker's or learner's accent. |
| WRL-02 | Check listening on previously unheard material. | Enter a separate checkpoint from Growth. Confirm before consuming an assessment form. Show first-pass and supported results separately. A replay, answer reveal or reused clip cannot earn fresh unassisted credit. Reserved voices never appear in daily training or previews. |
| SPK-01 | Respond spontaneously to an everyday or professional prompt. | Choose a timed or untimed prompt, prepare, respond aloud, optionally record, then retry. Example options include a 5-second preparation, 30-second explanation and 60-second story. A timer ending gives a cue and never starts recording. |
| CON-01 | Practice empathy, phrasing and active listening. | A scenario gives a context and objective. Let the learner respond before revealing authored alternatives and a checklist. Include a chance to rephrase the same thought with a different tone, acknowledge the other person and ask a follow-up. No inference of empathy from voice. |

### Recording, reflection and control

| ID | Learner experience | Acceptance check |
|---|---|---|
| AUD-01 | Record an attempt privately with a clear start, stop and save choice. | Show an active indicator, elapsed time and a 120-second upper limit per take. At the limit stop and offer review. Stop capture on interruption or backgrounding. Never resume automatically. If the microphone or storage fails, preserve earlier saves and offer unrecorded practice. |
| AUD-02 | Replay and compare two takes of the same prompt. | Review a take, retry and switch between the two. The first take stays available while trying the second. Label each by prompt, date or take order and duration. Confirm before leaving unsaved audio behind. Drafts expire on exercise exit or process restart. Saved audio is available after reboot. If no comparison exists, offer a first recording. |
| GRW-01 | See practice and improvement separately. | Show completed attempts, practice days, durations, listening denominators, assistance, optional self-ratings and saved takes. Separate practice history from skill evidence. With no baseline, offer a first check. With one observation, show it without a trend. Confidence is always self-reported. |
| GRW-02 | Decide what to work on next. | After a speaking attempt, optionally choose Again or Comfortable, a focus tag and confidence from 1 to 5. Recommendations give a plain-language reason and can be replaced. A learner with no ratings still receives practice. Declining to save audio does not remove progress. |
| DAT-01 | Know what stays on this device and remove it. | Settings shows saved audio usage and explains loss on uninstall or device replacement. Audio is temporary unless explicitly saved. Saved recordings persist until deleted. Deleting a take preserves its practice history. Distinguish removing recordings from full reset. Confirm destructive scope and show an empty initial state after reset, including no residual recommendations. |
| DAT-02 | Take a readable summary away without sharing recordings. | Preview what will be included, choose a local destination and save a CSV offline or cancel without side effects. Show a row for each completed attempt with local date, module, exercise ID, duration in seconds, optional first-pass correct and total, help used, self-review and confidence. Missing values stay empty. Exclude audio, paths and personal text. Explain that exported copies are separate, may sync if a cloud destination is chosen and cannot be recalled by reset. No import or recovery promise. |
| UX-01 | Use the app with assistive technology or in a quiet setting. | Essential controls have spoken labels and sensible focus order, text can grow without hiding actions, and feedback uses words as well as color. Provide text equivalents for reference audio, adjustable or untimed practice, and visible recording status. A transcript-assisted check remains useful with assistance labeled. |

## 4. Minimum installed curriculum

These proposed minimums apply per install, independent of store region, user language settings or connectivity. Distinct items require different instructional material. Playing the same recording twice or changing its speed does not create another item.

| Collection | Minimum at launch | Content acceptance |
|---|---:|---|
| Today | 7 themed plans | Each has a short and a full path. Reuse remains available after day seven. Each links the listening task with a related speaking goal. |
| Guided communication | 12 lessons across 6 stages | Two distinct situations per stage. Reuse suitable reviewed activities and media. Both a worked model and a new transfer prompt are required per lesson. |
| Studio | 30 drills | Cover all STU-01 topics plus phrasing and expression, with original or cleared reference audio and text. |
| Arena | 50 phrases | Five per level across ten levels, each with audio, chunking and an articulation cue. |
| Grammar | 36 prompts | Six per stage, one closed check and a transfer task per stage. Include spoken models. |
| Speaking skills | 12 challenges | Two per level. Use a coached example, an original spoken reply and a self-check with optional recording. Track distinct challenges practiced and allow retries. |
| Lesson vocabulary | 36 contextual entries | Six per stage plus coverage of all designated teaching terms. Include local word and example audio. |
| World | 24 clips | Six per region. Four training clips across at least two speakers plus one clip for each of two assessment forms, each with a different reserved speaker. At least four speakers per region. |
| Speak | 14 prompts | Two per theme. Include personal, community and workplace topics, short explanations, storytelling and respectful disagreement. |
| Connect | 8 scenarios | Cover all seven themes and one alternate outcome. Include two or more opportunities to express the same thought in different tones. Give at least one example response and a self-check per scenario. |

Every World clip has a reviewed transcript, two answerable questions, answer keys and explanations. All content must have traceable editorial review and rights for offline distribution in the launch markets. Keep recording agreements and personal rights records outside the installed app. Present regional labels as context for individual speakers. Avoid statements implying that a region has one uniform sound. Content changes ship through optional store releases. Older installs must continue working.

## 5. Navigation and screens

**Adaptive behavior.** Below 360 logical units use a compact column. At 360–599 use a standard column. From 600 allow a centered reading area. Starting at 720, use two panes only when both can accommodate the actual content. Dimensions exclude system insets. Below 480 units of usable height or with the keyboard open, remove decorative space before reducing available content. At 200% text or the largest supported setting, wrap or stack controls. Keep targets at least 48 logical units. Provide labeled text equivalents for every chart and audio action.

**Design references** · [Phone variants](mockups/28-size-variants.png) · [Landscape](mockups/29-landscape.png) · [History states](mockups/30-history-states.png)

Four persistent destinations keep the daily route short. Exercise players, reviews, checkpoints and dialogs are reached from those destinations. Accommodate back navigation, clear permission denial and accessible confirmation for irreversible actions.

| Screen | Main controls and information | Empty, interrupted or alternate path |
|---|---|---|
| Welcome and preferences | Offline promise, local data limits, goal, starting level, time, Skip | Skip to Today, edit later |
| Today | Start or resume a lesson, choose a 5- or 15-minute workout, find a word, review saved terms | Prioritize the active session. Keep the same next action as Growth. Hide the review shortcut when nothing is saved |
| Communication path | Six stages, learned skills, completed lessons and next step, also reached from Practice | Start at introductions or choose any lesson. Show partial work separately |
| Guided lesson | Hear, break down, repeat, adapt, reply and review. Tap model words, phrase groups or full sentence for audio | Resume the unfinished step. Offer text and microphone-free practice. No automatic capture |
| Practice | Open Grammar Studio or Speaking skills, then browse Studio, Arena, World, Speak and Connect by topic, level or region | Change filters, start any training item without unlocking |
| Grammar | Choose a stage, practice a pattern, check a choice and reveal alternatives | No recording needed. Resume an unfinished prompt |
| Lesson words | Entry sheet with audio and example, Saved and recall | Filter only bookmarked words. Return to exact lesson position |
| Workout | Current step, progress, pause, replace, skip, next | Return to last completed boundary after interruption |
| Studio and Arena player | Listen, breakdown, pace, recall, practice, record | Listen or mark spoken practice without a microphone |
| World player | Region, playback, speed, assistance indicator, transcript, questions and answer review | Explain when help changes the result. Offer another practice clip |
| Speak and Connect player | Situation, preparation cue, timer, optional recording and examples | Untimed response, replay prompt or retry |
| Take review and comparison | Play A or B, save, discard, retry, compare earlier matching recording | Explain a missing comparison or failed save, offer practice without capture |
| Recap | Completed steps, Again or Comfortable, optional focus and confidence, finish | Mark incomplete work partial, allow skipping optional fields |
| Growth | Activity range, dated totals, next exercise, skill history, library and self-rated confidence | First activity, partial coverage, quiet period, unavailable data and local retry |
| Practice history | Select a day, inspect active time, module and completed attempts, revisit an eligible exercise | Keep date, period and scroll position on back or rotation. Full history needs no previous period |
| Listening checkpoint | Choose assessment form, explain prior exposure, start, answer, review | Mark interrupted or assisted status and offer practice once fresh forms run out |
| Saved recordings | Locate by prompt and date, replay, compare, delete | Empty-state guidance and a way to remove a broken reference |
| Settings | Goals, preferences, accessibility, microphone guidance, storage, data controls, local help, privacy and app version | Explain device limits and available recovery actions offline |
| Export and deletion dialogs | Preview fields, select destination, confirm scope, cancel | Explain cancellation or failure. Keep source data unchanged on export failure |

### Representative end-to-end journeys

**Understand improvement.** Open Growth and compare the latest seven days with the previous seven. Inspect one date, return to the selected period, then open an eligible listening comparison. Find a missed grammar question and rehearse its corrected form. Keep the first choice as historical evidence and clear the review suggestion after a correct retry.

**Switch screen size.** Search “confirming” with the keyboard open. Rotate, choose “confirm”, enlarge text and play the example. Return without losing the query. During a separate recording rotate again. Stop remains visible and reflow alone never starts a second take.

**First conversation.** Choose Learn step by step, hear a short introduction, tap “usually” to hear it slowly, listen to the whole phrase, substitute a personal interest and introduce yourself without the script. Check whether you shared a detail and invited a reply. Mark the lesson complete and return tomorrow to the next lesson. All actions work in airplane mode.

**First launch, no network.** Install, enable airplane mode, skip setup, choose a short plan. Listen to a colleague describing a delivery delay, identify what is needed and when, then say a response confirming the deadline and asking one follow-up. Finish review without recording. Reopen to the saved result in Growth.

**Private rehearsal before an interview.** Open Practice, select a Speak prompt and try a 30-second response. Record, review the first take and try again with a more direct opening. Compare both, save one and discard the other. Later open the saved take from Growth and delete it. The practice count remains unchanged.

**Returning with unfinished work.** Start a full plan, finish Studio and Arena, then close the app. Resume World without repeating prior work. Use a transcript, see assistance recorded, and mark a follow-up response Again. On a later visit, view a recommendation with a reason and choose whether to repeat or replace it.

**Running low on storage.** Start an exercise on a device with insufficient space for a recording. See the reason and a route to manage saved takes. Continue speaking without recording. If history cannot be written, keep the activity usable and clearly state that progress has not been saved.

## 6. Evidence of progress

![Growth dashboard and evidence detail](mockups/27-dashboard.png)

Default to seven local dates including today. Use absolute differences against an immediately preceding fully observed window of the same length. On 14 June, 8–14 June compares with 1–7 June. A start date of 4 June makes that comparison unavailable. Show available totals alone. All-time skill history stays explicitly labeled and independent of the date filter. Recalculate after local commits, reset, local day change and return to the foreground.

A completed exercise is the basic unit of practice. A learner can complete a speaking task by explicitly confirming an unrecorded attempt. Merely opening a lesson, listening to a preview or waiting out a timer gives no credit. Count a guided workout as complete when all its training slots have completed exercises or replacements and the learner finishes recap. Otherwise show the completed count and partial status. Count a practice day once for any completed training exercise on that local date, including standalone work. Exclude assessment-only activity.

| Measure | Interpretation | Guardrail |
|---|---|---|
| Practice days and time | Frequency and active effort | Never used as proof of fluency. Pause time is excluded. |
| Listening | First-pass correct over eligible questions with separate assisted practice | Compare equivalent clips under comparable conditions. Distinguish new from familiar material. |
| Grammar and vocabulary | First answer per check, reviewed terms and unresolved practice requests | No score for open speech. A bookmark does not show recall. |
| Speaking | Learner's own review and comparable saved takes | No automated skill grades. A recording length alone cannot establish pace or clarity. |
| Confidence | Optional self-rating from 1 to 5 | Never infer from voice. Compare only where ratings were supplied. |
| Next exercise | Local suggestion based on goal, review and coverage | Explain why. Recommend the next Arena level after Comfortable on two different current-level prompts on separate practice days. The user always controls selection. |

**Pilot decision.** Test with 20 consenting adults over seven days. Aim for 16 completing a workout, 12 practicing on four or more days and 12 valid paired listening checks. Half start with form A and half with B. On day seven use the other form. Each has one new voice per region and two questions per clip, giving eight questions per form. Compare day-seven and day-one correct counts within each eligible pair. Report exclusions and repeat exposure separately. Any optional speaking review should compare matched new situations with separate consent and listeners unaware of recording order. Gather results through voluntary review, without product telemetry. The pilot tests usability and explores learning transfer. It cannot establish general effectiveness. See [release plan](RELEASE-PLAN.md) for decisions if targets are missed.

### Release evidence and accountability

Product and curriculum owners verify the 12-lesson course, rights and scoring rules. Mobile engineering records the smallest supported device and OS combinations, final package contents and measured results. QA verifies [Q01–Q26](RELEASE-PLAN.md) on both platforms and signs off on data recovery, accessibility and performance. Ask all 20 pilot learners to identify an activity change, distinguish it from a listening result and open the proposed practice using an example profile. Aim for at least 16 independent completions. Record outcomes and redesign points. A pilot cannot waive a P0 failure.

The release lead completes the [publication pack](store/README.md) and verifies both public installs. No platform, performance or learning outcome may be advertised solely from mockups.

## 7. Phase 2 product brief — after publication only

Start consideration only after verified public releases on both stores pass offline smoke tests. Existing users retain the offline experience indefinitely. The following items are future scope for a separate online release decision. They imply no Phase 1 service, integration, entitlement, budget or delivery date.

| ID | Future learner benefit | Required behavior before any online release |
|---|---|---|
| ON-01 | Request coaching for one chosen response. | Identify what will leave the device, destination, purpose, price or quota and retention terms before sending. Offer text where possible. Audio requires separate explicit consent. Cancel sends nothing. Choosing online feedback once grants no standing upload permission. |
| ON-02 | Receive focused suggestions for clearer wording, organization or a more thoughtful response. | Begin with one approved API provider. Label generated feedback and distinguish it from local observations. Give an example revision and a retry exercise. Avoid provider-specific requirements for core practice. Evaluate OpenAI or Claude only after the publication gate. Never assume an existing consumer subscription grants API access. |
| ON-03 | Return to offline practice whenever desired. | Refusal, missing connectivity, provider error, quota exhaustion or timeout leaves the saved attempt and all local features intact. Show clear status. No silent retries, surprise billing or delayed sends when connectivity returns. Allow disabling connected features. |

**Later decisions.** Determine provider eligibility, service ownership, abuse prevention, retention, consent language, cost per session and hard spend limits before an online pilot. Any connected account applies only to online services. Cross-device backup, two-way sync, live simulated calls and paid subscriptions require separate product decisions. Phase 1 has no dependency on them.
