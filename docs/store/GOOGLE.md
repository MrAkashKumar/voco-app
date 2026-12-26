# Google Play · Submission checklist

**Owner** Release lead · **Status** Pending build, account and market verification.

## Account and candidate

- [ ] Confirm personal or organization account, legal identity, verified developer contacts, device verification if requested, distribution countries, agreements, public support email, app name, default language, Education category, app type and pricing. Reserve the intended package identifier. Follow [Play app setup](https://support.google.com/googleplay/android-developer/answer/9859152).
- [ ] Check the live [target API policy](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) and console deadlines. Plan for Android 16 API 36 or higher for new phone submissions under the August 2026 policy. Minimum supported Android version is separate.
- [ ] Prepare a signed Android App Bundle and configure Play App Signing. Protect upload credentials. Verify version code, production permissions, device catalogue, architectures and [16 KB page-size compatibility](https://developer.android.com/guide/practices/page-sizes) including Flutter engine, audio and database native libraries.
- [ ] Inspect store-generated installations on clean phones. Check bundled English content under different device languages. Avoid on-demand resource packs. Test a phone without voice services. Confirm absence of app-initiated traffic and unused sensitive permissions.

## Play Console declarations

- [ ] Use [App content](https://support.google.com/googleplay/android-developer/answer/9859455) to resolve every active and pending declaration. Provide public policy URL, [Data safety responses](GOOGLE-DATA-SAFETY.md), app access and permissions evidence. Review [User Data rules](https://support.google.com/googleplay/android-developer/answer/10144311).
- [ ] Intended responses if verified — all core features accessible without special credentials, no ads, no advertising ID use, no in-app purchases. Resolve any financial, health, news, government or other category questions presented. Voco teaches communication and makes no clinical claims.
- [ ] Complete IARC content rating and target audience separately. Review all examples, illustrations, store copy and intended ages. If targeting children or mixed ages, reassess [Families requirements](https://support.google.com/googleplay/android-developer/answer/9893335) including microphone use and SDKs before proceeding.
- [ ] Supply accurate title, short and full descriptions, icon, feature graphic, phone screenshots, required support details and localization. Follow [asset guidance](https://support.google.com/googleplay/android-developer/answer/9866151). Replace design mockups with verified shipped views.

## Testing and release

- [ ] Run internal testing, inspect pre-launch reports and resolve blocking issues. For **personal accounts created after 13 November 2023**, Google specifies a closed test with at least 12 testers continuously opted in for 14 days before applying for production access. Collect real feedback and document changes. Verify the [current account requirement](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en). Production access is a separate review. The seven-day curriculum pilot alone is insufficient.
- [ ] Record production access, version, release notes, countries, signing confirmation, policy status and review outcome. Publish and verify a fresh public install offline under the [release plan](../RELEASE-PLAN.md). Keep the offline edition working if Apple review takes longer.
