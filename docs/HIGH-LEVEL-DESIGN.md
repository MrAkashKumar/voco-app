# Voco Phase 1 high-level design

[Documentation map](../README.md) · [Component details](LOW-LEVEL-DESIGN.md) · [Requirements](PRD.md)

## System boundary

One Flutter application ships in two independently installed editions for Android phones and iPhones. The preview has generated practice voices. The store candidate has a separate asset allowlist and is blocked on approved human speech. The two editions use different app identifiers and private storage. No runtime service, account, remote configuration, voice download or online fallback is part of either edition.

| Boundary | Owner | Responsibilities |
|---|---|---|
| App | [lib/app](../lib/app) | Startup, onboarding, adaptive tabs, theme, Today and preview disclosure |
| Features | [Practice](../lib/practice), [Language](../lib/language), [Growth](../lib/growth), [Settings](../lib/settings) | Screens, activities, local answer keys, history interpretation and device controls |
| Shared UI | [lib/shared](../lib/shared) | Scrolling and responsive study pages, choice rows, recording summaries and activity timing |
| Local data | [lib/data](../lib/data) | Serialized changes, SQLite transactions, preference and attempt persistence, export |
| Audio | [lib/audio](../lib/audio) | Offline reference player, temporary AAC recording, local library, user-controlled deletion |
| OS integration | [Android](../android/app/src), [iPhone](../ios/Runner) | Device settings, free-space checks, private directories, backup rules and optional microphone |
| Authoring | [tool](../tool) | Build the text catalogue, render development samples and validate documentation. These tools never run on a learner’s phone. |

## Main interactions

1. Startup prepares private storage, opens the edition’s bundled voice index and loads progress. A failed library open offers retry without deleting history.
2. Today and Practice open activities. A learner can finish without recording. Each graded activity combines its attempt and next resume position in a local transaction.
3. Growth derives totals from local commitments. Listening and self-ratings have different evidence requirements. An activity with help can guide another practice session without establishing an unassisted gain.
4. Settings exports a learner-selected CSV or deletes local data. Exported copies remain outside the app. A third-party destination may sync independently.

## Design decisions

Flutter widget state handles temporary choices. A shared InheritedNotifier exposes committed values across features. This replaces the Riverpod proposal in the original architecture for the current implementation. One player owns audio focus across model words and learner takes. Large assets, screenshots, planning documents, voice models and source tools stay outside the release bundle. Device-specific runtime shortcuts must preserve text practice, privacy and accessibility.

The [solution architecture](SOLUTION-ARCHITECTURE.md) remains the broader design baseline. [Development status](DEVELOPMENT.md) records actual validation and remaining work.
