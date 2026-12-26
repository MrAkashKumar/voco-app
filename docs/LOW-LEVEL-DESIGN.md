# Voco component contracts

[High-level design](HIGH-LEVEL-DESIGN.md) · [Dashboard calculations](HISTORY-DASHBOARD.md) · [Device layouts](RESPONSIVE-DESIGN.md)

## State and storage

[StoreScope](../lib/data/store.dart) supplies one VocoStore per app. A queue serializes mutations. Bookmark edits read the latest committed list inside the write queue. The store commits preferences and an attempt in one Drift transaction before notifying listeners. A failed write preserves previously committed values. The next write can still proceed. The database reads attempts in batches of 512 into an in-memory history. Paging limits the temporary result size. The retained history still grows with use and needs long-history profiling.

| Record | Fields and lifetime |
|---|---|
| Preferences | String key and value. Onboarding, stage, goal, workout plan, course steps, bookmarks, recall queue and checkpoint state persist until changed or reset. |
| Attempts | Monotonic local ID, module, content ID, title, local wall time, UTC offset, duration, optional correctness, help, rating, confidence, focus, score and total. An omitted answer is distinct from an incorrect one. |
| Draft take | Timestamped AAC file under the drafts directory. Discarded on exit and cleared at next startup. |
| Saved take | Recording with a JSON sidecar for prompt, duration and up to 42 waveform peaks. Saving moves the recording to the takes directory. Deleting a recording leaves learning history intact. File operations and SQL reset are separate operations. |

## Communication challenges

[Communication skills](../lib/practice/communication.dart) pairs two challenges per level with existing [course models](../lib/practice/curriculum.dart). Keep their order stable. The index identifies both the recording source and the persisted skill. Append new items or migrate these references together.

The prompt and reflection step live in widget state. Leaving before a rating creates no attempt. Finishing writes a Communication event and the latest skill rating in one local transaction. A repeat adds practice time and history while the practiced count remains distinct. Growth can reopen the skill by ID. A rating is self-reported and never awards assessment credit.

[Lesson words](../lib/language/lesson_words.dart) filters bookmarked terms only. Existing bookmark and review keys remain valid. Historical Dictionary events display as Word review.

## Playback and interruption

[Playback](../lib/audio/playback.dart) uses a local [clip index](../lib/audio/clip_index.dart). Exact text wins. Differences in case, punctuation and spacing resolve only when there is one matching file. The active selection records the text, speed and repeat mode so switching from normal to slow playback starts the requested mode. A newer play or stop request invalidates older requests. Only a completed stream returns success. Repeat pauses before seeking and plays twice. Tapping another word, leaving a route or losing foreground focus cancels previous playback. Missing content offers written practice. No microphone access is required.

[Recording](../lib/audio/recorder.dart) checks free space before requesting permission. It requires 20 MiB available, caps a take at 120 seconds and stops on interruption or backgrounding. It never restarts capture automatically. Explicit Save keeps a take. Back prompts before dropping unsaved takes. Permission denial offers OS settings. After granting access, the learner explicitly starts recording.

## World and scoring

- [World](../lib/practice/world.dart) saves exposure before playback. First playback, replay, early transcript and interrupted playback have distinct states. Questions unlock after listening or opening the text. Two selected indices persist until submission.
- [Checkpoints](../lib/practice/checkpoint.dart) reserve two forms of four clips each. Each clip has two keyed answers. A form tracks its own progress and reviews. A checkpoint never enters the standard workout picker.
- [ListeningChecks](../lib/growth/listening.dart) uses the earliest result per form and version. Only matching, unassisted, complete first attempts qualify. Preview audio and transcript practice remain assisted. The production verification gate is closed until editorial approval.
- [Tests](../test) separate SQLite rollback and reopen checks from deterministic widget scenarios. WorldMedia injection tests playback success, failure, assistance and interruption without platform audio.

## Content changes

Update authored text, regenerate the catalogue and compare it with the bundled index. The preview reuses normalized word samples across contexts. A production pack must resolve ambiguous words with context-specific IDs, include independently reviewed recordings, and pass the [rights review](store/RIGHTS.md). Keep assessment edits versioned so unrelated forms cannot be compared.
