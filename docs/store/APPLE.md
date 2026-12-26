# Apple App Store · Submission checklist

**Owner** Release lead · **Status** Pending build, publisher and territory decisions. Use the current [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) at each submission.

## Before upload

- [ ] Confirm Apple Developer Program membership, team roles, contacts and agreements. Set legal seller identity, cleared name, bundle identifier, SKU, primary language, pricing, territories and Education category. Confirm EU trader status and verification if applicable under [Apple's trader process](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/).
- [ ] Choose the supported iPhone range, orientation and device families. Check [current minimum SDK and build requirements](https://developer.apple.com/news/upcoming-requirements/). The reviewed baseline is Xcode 26 or later with the iOS 26 SDK or later. The deployment target is a separate decision.
- [ ] Validate signed archive, version and build number, app icon, launch view, microphone purpose string, accessibility and offline resources. No debug menus, review-only functionality or placeholder content. Review third-party SDK privacy manifests, applicable signatures and approved reasons for covered APIs. Include free-space checks in the audit. See [SDK requirements](https://developer.apple.com/support/third-party-SDK-requirements/).
- [ ] Review [content rights](RIGHTS.md), third-party material declarations, encryption export compliance, licences and country-specific documentation using [app and compliance information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-compliance-information). Determine answers from delivered libraries including database encryption. Offline operation alone does not decide export status.

## App Store Connect

- [ ] Supply the [store copy](LISTING.md), name, subtitle, keywords, description, copyright owner, support URL and localized screenshots for required device classes. The [support URL must reach contact information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information). Use actual app screens.
- [ ] Complete the age-rating questionnaire from the full catalogue. Confirm whether children's rules apply. Do not select Kids or advertise to children without a separate review. Verify accessibility feature statements on actual devices.
- [ ] Publish the [privacy policy](PRIVACY-POLICY.md) and complete [App Privacy](APPLE-PRIVACY.md). Include accessible in-app privacy text and link. If the release still has no account or tracking, no account credentials or tracking consent flow should be required.
- [ ] Upload the archive, process warnings, distribute a TestFlight candidate and verify playback, offline lookup, denied permission, export and deletion. Confirm install assets require no later download. Select the tested build.
- [ ] Provide reachable review contact, no-login instructions, sample review path and any requested documentation. Resolve all validation errors, submit for review and monitor reviewer messages. Recheck all metadata following any resubmission.

## Public release

Record listing URL, markets, public build, verification device, date, privacy version and approver. Perform the [public smoke test](../RELEASE-PLAN.md) with connectivity disabled before first opening. No Phase 2 work until Google Play is also publicly verified.
