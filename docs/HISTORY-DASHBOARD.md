# Growth · What changed, and what to practice next

[PRD](PRD.md) · [Responsive design](RESPONSIVE-DESIGN.md) · [Data model](SOLUTION-ARCHITECTURE.md) · [Q25 test cases](RELEASE-PLAN.md)

**Phase 1 · GRW-03.** Growth is the dashboard. It uses the current installation's saved activity. A learner should be able to explain what changed, inspect the attempts behind it and begin an appropriate exercise without creating an account. Numbers on these boards are examples.

![Dashboard, daily activity and matched listening results](mockups/27-dashboard.png)

## What the learner sees

| Order | Question | Content and next action |
|---|---|---|
| 1 | How much did I practice? | Date selector, explicit dates, active days, active time and completed activities. View history opens a dated list. Select a day for its exercises, retries and durations. |
| 2 | What should I try now? | One suggestion with a reason and a direct action. Allow another suggestion without changing scores or losing an active session. |
| 3 | What did I learn? | Label Skill history as all-time. Keep listening and grammar separate. Open either for dated first attempts, denominators, explanations and review. |
| 4 | How does my speech sound? | Find two saved takes of the same prompt and version. Play one at a time and ask what sounds clearer. With one take offer another try. With none offer practice without a microphone. |
| 5 | What did I choose to revisit? | Current saved words, self-rated confidence with its date and saved recordings. Open the appropriate list. Show missing confidence as “Not rated”. |

Activity filters apply only to the first section and its drill-down. The next action uses current learning needs. Skill history uses comparable evidence even if the earlier check falls outside the activity range. Label this scope on the dashboard and on the detail view. Never add these measures into an overall English score.

## Counting rules

- **Period.** Default to the last seven local dates, including today. Offer 28 days and All. Display the actual date range and year when needed. Compare with the immediately preceding equal number of dates, never a partial calendar week. Today is still in progress. Use “previous 7 days” or “previous 28 days” in production copy. All has no comparison.
- **Coverage.** Store a start date when setup completes or is skipped. Show changes only when both windows have known coverage and no known gaps. A day with no activity after setup is zero. A date before setup is unknown. A migrated profile with unknown start can show existing totals but must establish new coverage before showing period changes.
- **Completion.** Count each committed training attempt once. One course lesson run, one finished workout training slot, one three-prompt grammar situation one speaking challenge with a self-rating or one reviewed lesson term each counts once in its own context. A separately finished retry adds one activity. Substeps, embedded help, extra takes, recaps and parent workout summaries add none. A closed knowledge check contributes skill evidence separately. Checkpoint-only days do not earn practice days.
- **Time.** Attribute each attempt and its active seconds to the original local completion date. Stop elapsed time during pauses, backgrounding, interstitial sheets and non-practice browsing. Avoid overlapping clocks for a child activity and its parent. Add seconds before display. Show under a minute as “<1 min” when positive. Otherwise round totals to the nearest minute, half up. Compute change from raw seconds and use exact durations in details. If rounded figures would obscure a change, show exact times instead.
- **Travel.** Preserve original dates on time-zone changes. A repeated calendar date counts once. Never assume each calendar day is 24 hours. On a backward clock jump preserve later events in All, suppress uncertain comparisons and keep practice available.
- **Privacy.** No learner identity, bookmark search or microphone sample is needed to render Growth. Unbookmarking changes the library, deleting a take removes playback, and neither action changes completed practice. Reset clears learner data, cached suggestions and history coverage. Cloud recovery and report import are unavailable.

## What counts as improvement?

| Evidence | Show | Avoid |
|---|---|---|
| Practice | “You practiced on one more day.” Use absolute changes and actual units. | Equating extra minutes with improved speech, percentages against a zero baseline or punitive streaks |
| Listening | Compare only two completed, first-exposure, uninterrupted, unassisted matched forms from the same compatible edition. Show dates and results in chronological order, either form first. | Comparing ordinary training with checkpoints, combining assisted answers with independent answers, or scoring missing questions as wrong |
| Grammar | Count the first answer per distinct check and comparable revision. “2 of 3 first answers correct” links to the missed question and explanation. Keep retry outcomes as practice. | Replacing a first answer with a later success or inferring spoken grammar accuracy |
| Speaking | Offer dated A/B playback and a cue such as “Could you hear the time clearly?” Display optional learner reflections separately. | A calculated accent, confidence or fluency grade |
| Vocabulary | Show current bookmarks and completed recall history separately. Offer unresolved Again items. | Calling every saved term learned or counting a search as practice |

**Mixed evidence.** With five correct answers from six unaided questions and two correct after help, show “First listen 5/6” and “With help 2/2”. Keep that form out of the paired comparison. If both reserved forms have been heard, offer labeled review. Reinstalling cannot prove that a person has never heard a clip.

## One next action

Follow this order. Drop unavailable or retired content, then choose the oldest unresolved item within a priority. A manual selection always wins. A history filter cannot change the next exercise.

1. Resume an unfinished exercise at its saved step. No automatic microphone restart.
2. Revisit an explicit Again from an earlier practice day. A later Comfortable resolves it.
3. Review a missed first grammar check with no subsequent correct retry. Explain “You missed the follow-up question.” A successful retry clears the suggestion while preserving the first-answer result.
4. Use the learner's selected focus, otherwise continue the next unfinished course lesson. If all are complete, select an eligible least-recently practiced task using the [learning rules](LEARNING-DESIGN.md).

No forced checkpoint, automatic recording or mandatory self-rating. On return, refresh only after the learner commits an action. Restore the selected range, date, scroll position and focus.

## Worked example for design and release testing

Assume a 56-date observation history ending Sunday, 14 June 2026, with no other training days. The four current bars show 10, 12, 5 and 15 minutes and use the same zero baseline. A dated text list conveys the same information. Inactive dates remain available in calendar detail.

| Range | Sessions by active date | Practice days | Active minutes | Activities |
|---|---|---:|---:|---:|
| Jun 1–7 | Jun 1, 4, 7 with 2, 2, 3 activities | 3 | 30 | 7 |
| Jun 8–14 | Jun 8, 10, 12, 14 with 2, 3, 1, 3 activities | 4 | 42 | 9 |
| Change | Current minus previous | +1 | +12 | +2 |
| Last 28 days | All seven active dates | 7 | 72 | 16 |

Two eligible listening forms on June 3 and June 14 give 5/8 then 6/8. The supported statement is “One more correct answer.” A grammar check from a separate activity can still need review.

## Edge states and delivery

![New learner, first check and return after a break](mockups/30-history-states.png)

Never render a loading or failed read as zero practice. With no history show an invitation to start. With one result show the result alone. If a selected period is empty but older activity exists, offer All and a resume action. If a read fails, show Retry and keep Practice available. No simulated personal values appear in the released app.

Use the same local snapshot for visual and screen-reader summaries. Page long lists. Skip animated charts, media decoding and full-history scans on rotation. For compact widths use a date menu and labeled rows. For wide layouts keep the selection beside its detail only if both fit. [Acceptance Q24–Q26](RELEASE-PLAN.md) covers resize, aggregation, resets and warm-load latency.
