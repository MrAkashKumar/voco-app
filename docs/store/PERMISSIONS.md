# Microphone disclosure and permission plan

**Before requesting access** after the learner taps Record, show the following text with equally discoverable choices.

> Voco uses the microphone to record your practice so you can listen back. Audio stays on this device. Save a take to keep it after this exercise.

Actions **Continue** and **Practice without recording**. Only Continue opens the platform permission dialog when needed. Keep capture tied to a deliberate recording action. Show a timer, recording label and Stop, with no background capture or automatic restart.

- **iPhone purpose string** — “Voco uses your microphone to record your English practice so you can replay and compare takes on this device.” Verify the localized [microphone purpose description](https://developer.apple.com/documentation/bundleresources/information-property-list/nsmicrophoneusagedescription).
- **Android** — Request microphone access at runtime only for capture. Verify [Android recording guidance](https://developer.android.com/media/platform/mediarecorder). Keep microphone hardware optional for install eligibility where supported.
- **Denied** — “You can still practice aloud. Enable microphone access in device settings to record.” Offer unrecorded practice first.
- **Interrupted** — “Recording stopped. Review the available take or try again.” Only offer review if the audio is valid.
- **Low space** — “You need 20 MiB free to record. You can keep practicing.” Do not remove other recordings.

**Audit** — No contact, location, advertising ID, speech recognition, broad file access or background recording permissions. Playback and dictionary lookup request no microphone access. Use a user-selected document destination for CSV. Inspect merged release permissions, platform privacy manifests and all libraries. Verify against [Apple review guidelines](https://developer.apple.com/app-store/review/guidelines/) and [Google User Data policy](https://support.google.com/googleplay/android-developer/answer/10144311).
