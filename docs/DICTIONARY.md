# Voco · Offline communication dictionary

[Spoken grammar workbook](GRAMMAR-PRACTICE.md) · [Architecture](SOLUTION-ARCHITECTURE.md)

**Scope.** A searchable English-to-English learner dictionary for the bundled curriculum. This starter set contains 36 entries, six per stage. Include every highlighted teaching term before release. Label coverage clearly. It cannot define every English word or speak arbitrary typed text.

## Learner experience

- **Practice → Dictionary** opens Search, Browse by stage and Saved. Search words, phrases and common inflections locally. Normalize case, extra spaces, curly apostrophes and punctuation. Rank exact matches first, then alternate forms and prefixes, then spelling suggestions. For “confirming” show confirm. For “confim” suggest confirm without silently changing the search.
- **Inside a lesson**, tapping a model word plays it immediately. A separate Meaning control opens a sheet at the correct sense, preserving the player position. Provide an accessible word list. For “follow up” select the whole expression. The teaching overlay never covers a live capture or starts another player. Finish or stop recording first.
- **Entry** shows plain meaning, word type, usage cue, spoken headword, phrase or sentence, normal and slow playback, Save, Practice and Back. Link back to a compatible lesson. A reused spelling can have multiple meanings and pronunciations. Never infer pronunciation from spelling alone.
- **Practice** hides the example, gives a situation and asks for an original reply. Reveal the model only on request. The learner can mark Again or Comfortable. Review at most five terms per short set, prioritizing unresolved Again items from earlier days, then unseen bookmarks, then the least recently practiced. Allow early exit and resume. No microphone required.
- **No match** says “This word isn’t in the included dictionary yet.” Offer a nearby spelling or stage browser. Empty Saved offers an example entry. No remote fallback, account or prompt to connect.
- **Listening checks** disable dictionary lookup until review. In ordinary listening practice, accessing a meaning before submitting counts as help. Never surface reserved voices, answer keys or unreleased transcripts in search.

## Starter entries

Each example is a possible answer. Say it once, change one detail, then answer the practice cue without reading.

### 1 · Introduce yourself

| Term and form | Plain meaning | Spoken example | Your turn |
|---|---|---|---|
| introduce · verb | Tell people your name or someone else’s | Let me introduce my teammate, Noor. | Introduce a friend. |
| teammate · noun | Someone on the same team | My teammate handles the bookings. | Describe a teammate’s role. |
| usually · adverb | On most occasions | I usually cycle to work. | Share a morning habit. |
| join · verb | Become part of a group or activity | Can I join your group? | Ask to take part in a class. |
| interested in · phrase | Wanting to know or do more about something | I’m interested in learning pottery. | Name a hobby using an -ing verb. |
| nice to meet you · phrase | A friendly greeting at a first meeting | Nice to meet you, Sam. | Greet someone and add a question. |

### 2 · Keep a conversation going

| Term and form | Plain meaning | Spoken example | Your turn |
|---|---|---|---|
| recently · adverb | A short time ago | Have you seen any good films recently? | Ask about a recent activity. |
| how often · question phrase | Ask about frequency | How often do you swim? | Ask about music practice. |
| outdoors · adverb | Outside a building | Do you paint outdoors? | Ask where someone exercises. |
| get into · phrase | Begin to enjoy an activity | How did you get into cycling? | Ask about someone’s first hobby. |
| what about you · question | Invite the other person to answer in turn | I prefer tea. What about you? | Share a preference and invite theirs. |
| sound like · phrase | Give an impression | That sounds like a great trip. | React to a weekend story. |

### 3 · Clarify details

| Term and form | Plain meaning | Spoken example | Your turn |
|---|---|---|---|
| confirm · verb | Check or state that a detail is correct | Could you confirm the time? | Check a room number. |
| clarify · verb | Make something easier to understand | Could you clarify the last point? | Ask about an unclear instruction. |
| appointment · noun | A planned time to meet someone | My appointment is at ten. | Ask to change the time. |
| afternoon · noun | The part of the day after noon and before evening | Are you free this afternoon? | Offer a time after lunch. |
| by · preposition | No later than a stated time | Please reply by noon. | Ask for a reply before a deadline. |
| just to check · phrase | Politely introduce a request for confirmation | Just to check, is that Friday? | Check whether a call is online. |

### 4 · Explain clearly

| Term and form | Plain meaning | Spoken example | Your turn |
|---|---|---|---|
| because · conjunction | Introduces a reason | I walked because the bus was full. | Explain why you arrived early. |
| so · conjunction | Introduces a result | It rained, so we stayed inside. | Describe what a delay caused. |
| run out of · phrase | Use all of something | We ran out of paper. | Explain why you stopped cooking. |
| halfway · adverb | At the middle of a process or journey | We stopped halfway through the tour. | Describe a pause in a task. |
| opposite · preposition | Across from something | The café is opposite the bank. | Locate a shop. |
| then · adverb | At the next step | Go straight, then turn right. | Give two directions. |

### 5 · Express a view

| Term and form | Plain meaning | Spoken example | Your turn |
|---|---|---|---|
| prefer · verb | Like one option more | I’d prefer an earlier train. | Choose between two times. |
| instead · adverb | As a replacement | Can we walk instead? | Suggest another activity. |
| would you mind · phrase | Ask someone politely to do something | Would you mind closing the door? | Ask someone to wait. |
| priority · noun | Something needing attention first | Our first priority is safety. | Explain what matters most today. |
| acknowledge · verb | Show that you recognize something | I want to acknowledge your concern. | Recognize a teammate’s effort. |
| how about · phrase | Introduce a suggestion | How about meeting after lunch? | Suggest a new venue. |

### 6 · Agree on next steps

| Term and form | Plain meaning | Spoken example | Your turn |
|---|---|---|---|
| available · adjective | Free to use or ready to help | Is a smaller room available? | Ask about a seat. |
| booking · noun | An arrangement to keep a place for someone | I’d like to change my booking. | Correct a reservation date. |
| approve · verb | Officially agree to something | Can you approve the draft today? | Ask for a decision. |
| handover · noun | A transfer of work or responsibility | Let’s plan the handover for Monday. | Name who takes over. |
| follow up · phrase | Contact again or take another step | I’ll follow up with the supplier. | Promise a later call. |
| in case · phrase | To prepare for a possibility | Take a copy in case the original gets lost. | Offer a backup plan. |

## Audio and persistence contract

Each reviewed sense needs a stable ID, revision, spelling, part of speech, stage, aliases, pronunciation cue, plain definition, model sentence, speaking prompt, lesson links, headword and sentence audio, timings and clearance reference. For example, confirm links to confirms, confirmed and confirming. Stress the second syllable of con**firm** and the last of after**noon**. Record “record” as a verb and noun separately if later added. Record complete phrases naturally.

Store the index and audio in the install. Keep bookmarks, review results and resume position in private local storage. Do not log or retain raw searches. Unbookmarking removes only the bookmark. Reset removes all learner records. Exclude queries and saved-word lists from CSV. Package corrections in store updates. Retire an obsolete sense gracefully without mapping progress to an unrelated word.

**Release evidence** — Verify all 36 starter senses, each term and example recording at both speeds, pronunciation boundaries and definitions against the intended context. Record rights and reviewer sign-off separately. This file includes editorial content only. No recordings or functional search engine have been created.
