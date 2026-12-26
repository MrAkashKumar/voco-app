# App Store Connect · App Privacy worksheet

**Provisional only.** Apple distinguishes on-device use from collection involving transfer and access beyond servicing an immediate request. Review the precise [App Privacy definitions](https://developer.apple.com/app-store/app-privacy-details/) and [review guideline 5.1](https://developer.apple.com/app-store/review/guidelines/) before signing.

| Data or feature | Expected Phase 1 behavior | Verify before declaration |
|---|---|---|
| Audio data | Local drafts and user-saved recordings | No transmission, transcription SDK, remote logging, or media in diagnostics |
| Product interaction and other content | Progress, help flags, preferences, saved vocabulary and grammar answers on device | Confirm repositories have no external destination |
| Search history | Temporary local dictionary queries | No remote suggestions, retained query log or analytics |
| CSV summary | User chooses a destination outside the sandbox | Inspect destinations, payload and provider access. Verify whether publisher or partners obtain a copy |
| Identifiers, diagnostics, advertising | No app-operated tracking or analytics planned | Inspect framework dependencies, crashes, identifiers, manifests and signed build traffic |
| Support | External user-initiated contact | Review support flow, site logs, actual processors and optional-disclosure conditions separately |

**Candidate answer** — Data Not Collected, only if the actual app and partners meet Apple's definition for all supported users and variants. If any flow qualifies, list the relevant types, purposes, identity linkage and tracking status. Do not infer tracking permission from microphone use. No tracking is planned.

**Evidence record** — Build [ ] · library inventory [ ] · privacy report [ ] · network and backup checks [ ] · external destination review [ ] · policy URL [ ] · reviewer and date [ ]. Reassess before any change to data flows.
