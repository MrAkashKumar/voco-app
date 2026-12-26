# Voco · Responsive phone design

[Android captures for all 89 views](VIEW-AUDIT.md)

[Product requirements](PRD.md) · [Design system](MOBILE-DESIGN.md) · [Screen gallery](mockups/README.md) · [Release plan](RELEASE-PLAN.md)

**Phase 1 design specification for Android phones and iPhones.** Every supported phone should offer the same learning, review and privacy controls. Its available space determines their arrangement. The gallery illustrates sample states. This document defines behavior between those samples. Device support and performance remain unverified until the release tests pass.

## 1. Choose the layout from available space

Measure in logical pixels, with OS insets removed once and before page padding. Use the actual app window and the local space inside each pane. Re-evaluate when the window, keyboard, text settings, display zoom or insets change. The following are Voco design thresholds. They are independent of the device name and pixel density.

| Profile | Usable width | Side padding | Default composition |
|---|---:|---:|---|
| Compact | Below 360 | 12 | One reading column. Shorten decorative headers. Put long labels and paired actions on separate lines. |
| Standard | 360 to below 600 | 16 | One column. Pair short choices only if labels and touch areas fit. Keep the full model sentence prominent. |
| Wide | 600 and above | 24 | Center a reading column of at most 560. At 720 and above consider two panes for a list with detail, or a prompt with practice controls. |

**Two panes require a fit check.** At 720 usable width, two 24-unit margins and a 16-unit gap leave 656 units. Allocate at least 296 to the list and 360 to the detail. Count any persistent navigation or hinge exclusion before applying those minima. When either side is too narrow for its actual text or actions, use one column and retain the selection. A wider phone does not require two panes. Keep text-heavy articles and destructive decisions single-column.

**Short height applies below 480 usable units or whenever the keyboard is open.** Reduce artwork first, then remove decorative space, then move ordinary actions into the scrollable content. Keep the active recording indicator, timer and Stop visible. On a short wide phone, let the prompt scroll beside a compact player if both panes fit. A narrow landscape window still uses one scrollable page. Never lock orientation to avoid a layout problem.

**Example.** At 320 usable units the page has 296 units for content. A three-choice level selector can become three full-width rows. At 390 the same page has 358 units and can pair two short workout choices. At 780 × 340 a lesson can show the model beside its player. A larger type setting may stack it again. The learner keeps the same sentence and position.

These rules follow Flutter's guidance on [adapting to the window](https://docs.flutter.dev/ui/adaptive-responsive/best-practices) and [safe areas and media settings](https://docs.flutter.dev/ui/adaptive-responsive/safearea-mediaquery).

## 2. Platform and interaction rules

| Area | iPhone | Android phone |
|---|---|---|
| Screen edges | Check portrait and both landscape directions. Keep interactive content inside the [safe area](https://developer.apple.com/documentation/uikit/positioning-content-relative-to-the-safe-area), including the home indicator and any side cutout. | Apply [window insets](https://developer.android.com/develop/ui/compose/system/insets) to controls over edge-to-edge backgrounds. Test gestures, three-button navigation, camera cutouts and display size changes. |
| Back and dismissal | Provide a visible back or close control and honor the standard back gesture where available. | Route system Back and the toolbar arrow through the same exit decisions. Check the keyboard, overlays and navigation stack in that order. |
| Text and input | Respect [Dynamic Type](https://developer.apple.com/documentation/uikit/scaling-fonts-automatically), bold text, VoiceOver and the user's motion preference. | Respect OS font and display scaling, TalkBack and reduced motion. Size text using the effective platform setting, including nonlinear scaling. |
| System surfaces | Use the system microphone prompt, Settings handoff and document picker. Return to the original activity after cancellation. | Use the system microphone prompt, permission settings and document destination chooser. Preserve the same state on return. |

- Use Today, Practice, Growth and Settings in that order. Keep labels visible on root screens. If four labeled targets cannot fit, use a compact two-by-two navigation area or a clearly labeled Sections control opening the same four destinations at full size. Keep the current section and selection understandable. Focused exercises use Back and Close. No extra dashboard tab.
- Allow backgrounds to extend to screen edges. Reserve space for each persistent control once. The final row must scroll fully above the bottom bar. When the keyboard opens, bring the field and at least the active result or a reachable path to it above the keyboard. Collapse decorative headers. Dismissing the keyboard keeps the query, results and focus context.
- On a crowded or enlarged display, expand bottom sheets to a full-screen, scrollable view. Keep a visible close action. Neither a swipe nor rotation may discard audio, reset history or submit an answer. On closing a sheet, restore focus to the initiating word, row or button.
- On rotation or resize preserve selected tab, visible item, text query and cursor, filters, pending choices, lesson step, draft and playback position. Reflow must not start playback, double-count an answer or create a new attempt. If the OS actually suspends recording, apply the [audio interruption rules](SOLUTION-ARCHITECTURE.md) and require a fresh action to start again.

## 3. Make every control usable

1. **Type first.** Start around 16–18 for body copy and 24–32 for the model sentence. Honor system scaling throughout. Allow wrap and growth in buttons, headings, badges, score labels and rows. A custom text preference must never reduce the effective size a learner needs. Do not cap accessibility sizes to fit a mockup.
2. **Touch and alternatives.** Reserve at least 48 × 48 logical units per independent control. Keep adjacent hit regions separate. When words are crowded, show the word list with full-size rows. Provide a visible alternative to swiping, dragging, long-pressing or picking a tiny chart mark. A waveform needs labeled Play, Pause or Replay controls.
3. **Legibility.** Target 4.5:1 contrast for normal text and 3:1 for large text and meaningful non-text controls in both themes. Check highlighted words, pressed states and chart marks. Pair every state with a label, icon or shape. Reserve yellow for attention and teal for actions. Keep decorative artwork outside reading order.
4. **Assistive reading.** Present the heading, context, prompt, controls and outcome in reading order even when the layout splits. Announce button purpose, selected state, assistance and denominators. For example, “First listen, five correct out of six.” Announce a recording start or stop once, without reading every timer tick. Support focus navigation with an external keyboard.
5. **Listening and movement.** Offer transcripts, textual prompts and unrecorded speaking. Clearly explain when a transcript or replay counts as help. Disable decorative motion under reduced motion. No meaning depends entirely on movement, haptics or sound. Keep essential highlights steady.

Use the [Flutter accessibility checklist](https://docs.flutter.dev/ui/accessibility) as a review aid. The dimensions and appearance choices here are shared Voco targets to test on both platforms.

## 4. Screen-by-screen adaptation

Each row covers all panels and alternate states of the corresponding [gallery board](mockups/README.md). In every case, use stacked content when the wider arrangement fails its fit check.

| Board and task | Compact, enlarged text or limited height | When space permits |
|---|---|---|
| 01 · Welcome, goals, Today | Shorten the illustration, keep Skip visible, stack level choices and workout options. Put search below the primary lesson. | Pair duration choices, preserve a single first action. |
| 02 · Path and listening | Wrap stage titles and replace crowded inline targets with the word list. Keep Meaning separate from Play. | Align the active step with its prompt. Keep dialogues in sequence. |
| 03 · Repeat, adapt, reply | Put original and replacement details in labeled rows. Keep Grammar tip reachable without covering the draft. | Show substitutions side by side with a clear direction. |
| 04 · Practice, workout, recap | Stack shortcuts and filters. Let the duration move below a step title. Wrap the rating scale with explicit values if needed. | Use paired shortcuts or plan and current step panes. |
| 05 · Studio, Arena, Speak | Wrap seven level choices in order. Replace the large timer ring with elapsed or remaining text on short screens. | Keep the phrase and controls together. Give the timer its own space. |
| 06 · World | Reduce skyline artwork. Stack answer options. Keep the help explanation next to transcript and replay. | Pair audio and questions. Keep the transcript closed until requested. |
| 07 · Connect and review | Put each reply, play action and tone label together. Wrap checklist cues. | Show alternatives together after the reply. |
| 08 · Capture and comparison | Keep Stop, duration and recording status visible. Collapse waveform height. Stack takes and preserve the save prompt. | Show takes side by side with independent play labels and one active player. |
| 09 · Growth and recordings | Use the evidence order in §5. Put long recording names above date and duration. Expand deletion confirmation as needed. | Pair a selected recording with its player. Keep delete scope explicit. |
| 10 · Listening check | Stack form choices and results. Keep fresh, repeated, assisted and partial states legible. | Never reveal held-out audio, transcripts or answers in a second pane before allowed. |
| 11 · Settings and export | Move values under labels. Keep destination warning before the action. Restore the preview after picker cancellation. | Pair settings list and selected detail. Keep the native picker separate. |
| 12 · Recovery | Use full-height notices when necessary. Provide an unrecorded path and visible safe cancel. | Center bounded notices. Never preselect destructive actions. |
| 13 · Appearance | Let preview text grow and wrap. Show switches separately when the row is crowded. | Preview the chosen theme alongside settings. |
| 14 · Help and privacy | Use readable paragraphs and expanding answers. Keep the return control visible. | Limit line length and give the topic list a separate pane if useful. |
| 15 · First visit | Put a short explanation and a useful action ahead of decoration. | Keep an inviting illustration and one clear way to begin. |
| 16 · Grammar stages | Move progress under stage names. Stack paired examples. | Pair stage browser and selected situation. |
| 17 · Speak and reveal | Keep the example hidden initially. Open tips full-screen if necessary. | Preserve the learner's reply when a tip opens beside it. |
| 18 · Grammar check | Wrap the sentence and complete choices. Label corrections without relying on color. | Show choice and explanation together only after submission. |
| 19 · Challenge and pause | Shrink the station art and keep the spoken task. Show pause consequences before leaving. | Separate recap and suggested next activity. |
| 20 · Dictionary | Preserve Search, Browse and Saved. Wrap segments into labeled rows if needed. Keep speaker and bookmark independent. | Pair subject list with entries. Keep the current stage visible. |
| 21 · Search outcomes | Keep typed text and Clear accessible. Prioritize the first result or spelling suggestion over artwork. | Pair selected result and entry. Preserve original spelling until accepted. |
| 22 · Word and phrase entries | Wrap complete expressions and stress cues. Expand Meaning to full screen without losing the sentence. | Keep the source visible alongside the definition when appropriate. |
| 23 · Saved terms | Keep Resume ahead of a new review. Put removal consequences and cancel in reading order. | Pair saved list and selected term. |
| 24 · Recall | Prioritize the verbal cue, optional recording and reveal. Wrap review labels. | Show comparison only after reveal. Keep the next action explicit. |
| 25 · History | Convert crowded weekday markers into dated rows. Use full sentences for previous answers. | Pair selected history and explanation while retaining dates and units. |
| 26 · Dark mode and access | Verify the keyboard, larger word rows and focus ring simultaneously. | Keep the word list available even where inline tapping fits. |
| 27 · Growth and comparison | Stack the period, observation and practice action. Keep both dates with any matched results. | Pair summary and selected evidence following §5. |
| 28 · Dashboard size variants | Place the period above a wrapped title. Keep an accessible text alternative to each chart. | Compare compact, standard and enlarged layouts against the same history. |
| 29 · Landscape | Collapse decorative content and preserve the main action when side insets narrow the view. | Give controls their own pane only when both panes fit. |
| 30 · Empty, early and returning states | Prioritize a first exercise, a baseline or a resume action appropriate to the local history. | Keep the same one-step suggestion without filling space with invented changes. |

## 5. Dashboard and lightweight rendering

**Growth** opens a history-based view. Today can point to the same next exercise. Keep a single period selection when navigating to details and back. Apply the evidence rules in the [PRD](PRD.md) consistently across widths.

- **Compact.** Show the date range, one meaningful observation and one practice action. Place activity, listening, grammar, recall and confidence evidence in a vertical list. If a chart becomes cramped, use a labeled list with actual dates and values. A reader must be able to understand the result without opening a tooltip.
- **Standard.** Short metrics can share a row. Keep the previous value, present value, time span and units together. Paired listening checks need the same eligibility in every layout. An activity increase alone does not establish better English.
- **Wide or landscape.** Keep the period, summary and practice action on the leading side. Use the other side for the selected details only where readable. When it collapses, return to the same selected metric and date. Keep simple chronological reading order.
- **Sparse history.** Show a first action for a new learner. Show the first observation by itself when no valid comparison exists. Distinguish a period without practice from a failed exercise. A returning learner gets a resume action without a penalty. Refresh after locally committed changes and clear cached views on full reset.
- **Cost control.** Reuse the same content, data summaries and playback owner across layouts. Never ship gallery boards as interface images. Size local artwork to its displayed area and omit it when space is limited. Load long histories in bounded pages. Update playback indicators independently so elapsed time does not refresh unrelated charts or lists. Reflow reuses results instead of rescanning all history. Avoid continuously moving charts, decorative video and large blurred layers.

## 6. Verification matrix

Use with the [release checks](RELEASE-PLAN.md). These proposed test inputs describe usable logical space after system insets. For physical devices record the actual values. Simulated windows supplement physical phone checks.

| Verification profile | Conditions | Required outcome |
|---|---|---|
| Narrow stress | 320 × 568, 359 × 640, large type, default and dark theme | Read long sentences, find the last option, play a short word, save or cancel without overlap. |
| Typical phone | 360 × 720, 390 × 780 and 430 × 860 | Verify first-run, resumed lesson, entire workout, Growth, search, export, help and reset cancellation. |
| Boundary pairs | Widths 359/360, 599/600 and 719/720. Heights 479/480. Resize in both directions | No content loss, unstable switching, duplicate attempt, unexpected reveal or focus jump. |
| Short or wide window | 568 × 290, 780 × 340, 800 × 640, both landscape directions | Check single-column fallback and two-pane eligibility. Stop stays visible throughout capture. |
| System surfaces | Small and large iPhones with different safe areas. Android gesture and three-button modes, at least two manufacturers. Keyboard with suggestions | No covered action or duplicated padding. Query, selected term and scroll anchor survive keyboard dismissal. |
| Accessibility | Default and enlarged text, 200% where supported, largest system setting, bold text, reduced motion, VoiceOver and TalkBack | Reach all essential actions, hear labels and results once, and complete practice without recording. No accidental playback on focus. |
| Real history | Empty, one session, a gap, comparable and ineligible checks, long history containing 10,000 attempts and 100 takes | Verify identical dates, denominators, empty states and totals at each size. No lost selection or growth in active audio players after repeated resizes. |

**Coverage.** Review every screen family in compact and standard widths, light and dark, plus a short landscape pass. Repeat search, recording, answer review, dashboard and destructive confirmation at the largest text size on each OS. Use offline release builds on the weakest supported phone and a current phone per OS. Include display zoom, device rotation and a return from system settings. For support of resizable windows, include live resizing while the lesson, search and history are active.

**Release evidence.** Record board and state, app build, OS, device, usable dimensions, text and display settings, keyboard mode, expected action, observed outcome and evidence. Use synthetic histories and approved test recordings. Block release for inaccessible primary actions, clipped essential instructions, accidental recording, misleading chart values, lost progress or a keyboard covering a required control. List the supported ranges only once measured on the release candidate.
