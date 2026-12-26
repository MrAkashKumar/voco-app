# Google Play · Data safety worksheet

**Candidate answers for verification only.** Read [Data safety definitions and exceptions](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) and [User Data](https://support.google.com/googleplay/android-developer/answer/10144311). Review all distributed versions, regions and SDKs covered by the declaration. Evaluate collection and sharing separately, including transient off-device processing and transfers to another app.

| Data category | Proposed handling | Evidence needed |
|---|---|---|
| Audio files and voice recordings | Optional capture, local playback only | Capture logs excluding actual audio, file inventory, network inspection and deletion tests |
| App activity and in-app searches | Local exercises, choice history, saved terms and temporary searches | No search API, embedded analytics or logs containing queries |
| User-generated content and files | Summary exported only to the selected document provider | Check CSV preview, explicit action, local and cloud destinations, provider processing and any transfer exceptions |
| Device identifiers, diagnostics, personal information | No account, advertising SDK or app telemetry planned | Inspect merged manifest, native libraries and all release variants |
| Help and email | External contact deliberately initiated by the learner | Verify no automatic attachment, embedded collection or identifying URL parameters |

**Decision rule.** Local-only use generally falls outside Play's collection definition. Mark no collection and no sharing only after proving both independently. A user-requested export may qualify for a sharing exception. It does not automatically exempt all collection. Check same-device transfers to other apps, backups, support tools and every destination. If applicable declare type, purpose, optionality, ephemeral handling, security and deletion accurately. Do not claim certification or encryption without evidence.

**Privacy link.** Provide a working public, non-geoblocked, non-editable web page, not a PDF. Identify the app and listing developer, privacy contact, data, purposes, recipients, security, retention and deletion. Put the full policy in the installed app. Phase 1 does not create accounts. Use the [local deletion guide](DATA-DELETION.md) for learner controls. Recheck account-deletion rules if registration becomes available.

**Evidence** — Version codes [ ] · destinations [ ] · SDK list [ ] · export classification [ ] · observed traffic [ ] · policy URL [ ] · reviewer and date [ ].
