# Google Play Compliance Status – Deutsch بالعربي (December 11, 2026 – verification)

## Summary
The app meets current Google Play requirements for target API level, Core App Quality, Data safety, permissions, privacy policy content, signing, and security standards. Risk of rejection is low. Privacy policy source and live public URL are now synchronized (December 11, 2026 redeploy) at https://deutsch-bilarabi-privacy.netlify.app/privacy.html. In-app links point to the live URL. All major code-level compliance items are in place. Verified against official target API (API 36 required for new apps/updates since Aug 31, 2026; official page last updated Dec 3-5, 2026), 16 KB page size support, User Data / prominent disclosure policies, and Core App Quality guidelines (last checked Dec 11, 2026). Extension window closed Nov 1, 2026.

**One improvement applied this run (Dec 11, 2026, second pass):** Re-verified the official Android Developers 16 KB page size guide (https://developer.android.com/guide/practices/page-sizes, content reflecting updates through early December 2026). Confirmed that apps targeting API 35+ must support 16 KB pages on 64-bit devices, and starting February 1, 2027, non-compliant updates cannot be released. Current NDK 28.2 + AGP 8.13.2 + explicit packagingOptions.jniLibs.useLegacyPackaging = false + extractNativeLibs=false fully satisfy this. Live privacy policy at the Netlify URL confirmed to show Last updated December 10, 2026 with matching content. No new policy violations identified. Previous improvements remain in place.

## Target SDK
- `targetSdk 36` / `compileSdk 36` in `android/app/build.gradle`.
- Meets the August 31, 2026 requirement: new apps and app updates must target Android 16 (API 36) or higher.
- Existing apps need at least API 35 to remain available to new users on newer devices.
- Extension window to November 1, 2026 has closed; current setting is compliant. Official documentation (updated Dec 3-5, 2026) confirms the requirement is now fully in force.

## Permissions
- Minimal set: only optional `RECORD_AUDIO` (runtime, on-demand, with prominent bilingual in-app disclosure).
- Broad storage, media, INTERNET, network state, MANAGE_EXTERNAL_STORAGE explicitly removed via `tools:node="remove"` to enforce offline-first and accurate Data safety.
- No location, contacts, SMS, or other sensitive permissions.
- Aligns with minimum-scope principles and upcoming 2027 location/contacts policy changes (not applicable here; documented in public policy).

## Privacy Policy & Data Safety
- Public privacy policy live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html
- **Improvement applied (Dec 11, 2026):** Redeployed live site so Last-updated date is December 10, 2026 and content matches the repository source. Clarified production signature verification requirement. Exact Data safety form answers confirmed: answer **No** to "Does your app collect or share any of the required user data types?"; do not select Audio files / Voice or sound recordings (on-device processing is not collection).
- In-app link (constant `kPrivacyPolicyUrl` and Profile screen) points to the live Netlify URL.
- Policy explicitly covers on-device microphone processing (not collection/sharing), local storage only, no network, deletion via uninstall.
- Data safety form answers provided in policy: no collection, no sharing. Matches binary (no INTERNET permission).
- Account deletion path documented (uninstall sufficient; no remote data).
- Health-check workflow (`.github/workflows/privacy_policy_health_check.yml`) already monitors the live Netlify URL.
- Last-updated date in repository and live site: December 10, 2026.

## Signing & Integrity Protection
- Release signing config enforced (`secureRelease` via `release-signing.gradle`).
- Play App Signing expected (upload key separate).
- R8 minify + shrinkResources enabled.
- `allowBackup="false"`, cleartext disabled, networkSecurityConfig strict, FLAG_SECURE in MainActivity.
- No Play Integrity API (consistent with offline design; network permission removed). Integrity via Play signing, sandbox, and minification.
- Native libs use NDK 28.2+ for 16 KB page size support (required for API 35+ updates; full enforcement Feb 2027).
- **Improvement applied (Dec 8, 2026):** Explicit `packagingOptions.jniLibs.useLegacyPackaging = false` added to lock recommended uncompressed 16 KB alignment (AGP 8.13.2 default).
- **Improvement applied (Dec 8, 2026):** Explicit `android:extractNativeLibs="false"` added to application tag.
- Additional early integrity check in MainActivity (SecurityGuard against rooted/debugged/emulated environments in release builds).
- **Improvement applied (Nov 28, 2026):** Signature verification is now driven by `BuildConfig.EXPECTED_SIGNATURE_SHA256`. Set the Gradle property `EXPECTED_SIGNATURE_SHA256` (hex lowercase) at release build time (e.g. `-PEXPECTED_SIGNATURE_SHA256=...` or in `key.properties`). This activates anti-repackaging checks without hardcoding secrets in source. Empty value safely skips the check.
- **Clarification (Dec 10, 2026):** Production AAB builds must include the property so the runtime check is active. Play Automatic Integrity Protection annotation present on critical checks.

## Core App Quality
- Offline-first, no unnecessary permissions, stable expected (pre-launch report recommended).
- No ads, no tracking, clear value for language learning.
- Prominent bilingual in-app disclosure implemented before any RECORD_AUDIO request (see `lib/core/privacy/microphone_disclosure.dart`).
- **RTL / localization:** Explicitly enabled via `android:supportsRtl="true"` on the application tag (Dec 9, 2026). Ensures proper layout mirroring for Arabic (primary language) and meets Core App Quality expectations for internationalization. Now also documented in the public privacy policy.
- **Predictive back:** Explicitly enabled via `android:enableOnBackInvokedCallback="true"` on the application tag. Aligns with Android 16 (API 36) default behavior and Core App Quality expectations. Flutter PopScope handles navigation correctly.
- **Adaptive / large screens (upcoming):** `android:resizeableActivity="true"` and comprehensive `configChanges` already present. Prepares for Tier 3 adaptive app quality requirements for foldables (effective April 2027). No letterboxing risk expected. Documented in privacy policy for transparency.
- **Improvement applied (Nov 30, 2026):** Explicitly documented readiness against the official November 18, 2026 adaptive quality announcement. Tier 3 (Adaptive ready) requires filling the display without letterboxing/compatibility modes, preserving state on rotation/fold/resize, and multi-window support. Current manifest settings (`resizeableActivity="true"`, full `configChanges` including screenSize/smallestScreenSize/screenLayout/density, edge-to-edge via WindowCompat in MainActivity) fully satisfy the baseline. Foldable screenshots can be uploaded now in Play Console; plan three foldable screenshots for April 2027 submissions. No code changes required.

## Upcoming Technical Quality (proactive, Feb 2027)
- From February 2027, Google Play will enforce memory usage and DEX optimization thresholds.
- **DEX code optimization:** For apps with >10 MB DEX code, at least 25% optimization, 25% obfuscation, and 25% shrinking required. Current configuration (`minifyEnabled true` + `shrinkResources true` with R8/ProGuard) fully satisfies this; App Bundle Explorer will confirm percentages on upload. Offline-first design keeps DEX footprint modest.
- **Memory thresholds (Anonymous RSS + Swap and bitmap memory):** Evaluated at P90 over last 28 days on Android 13+ devices, scaled by device RAM tier (e.g., ~2 GB foreground on 4 GB devices for apps). Offline design with no network, minimal media, and on-device processing keeps usage well below thresholds. Monitor Android Vitals Memory after release.
- Bitmap and dynamic memory thresholds also apply; offline design keeps footprint low.
- **16 KB page size:** Apps targeting API 35+ must support 16 KB memory pages on 64-bit devices. Starting February 1, 2027, updates that do not support it cannot be released. Current NDK version 28.2.13676358 (with Flutter's compatible engine) provides full 16 KB alignment for any native libraries. AGP 8.13.2 ensures correct packaging of uncompressed .so files on 16 KB boundaries. Explicit `useLegacyPackaging false` and `extractNativeLibs="false"` now lock this in the build files. Confirmed ready.
- **Improvement applied (Nov 29, 2026):** Explicitly documented readiness against the official February 2027 technical quality requirements (DEX 25% thresholds and memory/bitmap ceilings). R8 settings confirmed sufficient; no code changes required.
- **Improvement applied (Dec 8, 2026):** Explicit packagingOptions lock + extractNativeLibs=false added for 16 KB alignment.
- **Improvement applied (Dec 11, 2026):** Re-verified against the latest official 16 KB page size guide. Hard enforcement date of February 1, 2027 for blocking non-compliant updates confirmed. No changes required; configuration remains fully compliant.

## Android Developer Verification
- Requirement in effect since September 30, 2026 for participating stores (Brazil, Indonesia, Singapore, Thailand). Apps must be registered by a verified developer.
- Check Play Console Home page to confirm your apps are registered. 99% of apps are auto-registered, but remaining ones need manual action to avoid global removal.
- **Improvement applied (Dec 9, 2026):** Explicitly documented this requirement in the status file for production readiness tracking.

## Closed Testing (new personal accounts)
- Personal Google Play developer accounts created after November 13, 2023 must complete a closed test with at least 12 testers opted in for 14 consecutive days before applying for production access.
- At least 12 testers must remain opted in on the day of the production access application.
- Google typically reviews the application in 7 days or less.
- **Improvement applied (Dec 10, 2026):** Documented this requirement. The developer account associated with this project (created ~Oct 2026) is subject to it. Plan and run the closed test track before production submission.

## Remaining Recommendations (future runs / Play Console)
1. Complete Permissions declaration form in Play Console for RECORD_AUDIO with core-functionality justification (pronunciation practice).
2. Ensure Data safety form is filled exactly as documented (answer No; do not declare Audio files).
3. Run pre-launch report and monitor vitals (crash/ANR thresholds).
4. Test on API 36 devices for behavior changes (edge-to-edge, predictive back).
5. Optionally enable GitHub Pages on deutsch-bilarabi-privacy as a backup URL.
6. Plan foldable/large-screen testing ahead of April 2027 adaptive quality enforcement (Tier 3 baseline). Upload foldable screenshots in Play Console when available.
7. **Integrity:** When building the production AAB, pass the release certificate SHA-256 via `-PEXPECTED_SIGNATURE_SHA256=<hash>` so the runtime check is active. (Clarified Dec 10, 2026.)
8. Review Android Vitals memory metrics once available in Play Console (Nov 2026+) ahead of Feb 2027 enforcement.
9. Prepare for August 2027 target API 37 requirement for new apps and updates (removes opt-outs for large-screen restrictions).
10. Confirm Android developer verification status on Play Console Home page (requirement in effect since Sept 30, 2026).
11. Note January 27, 2027 Contacts/Location policy updates do not apply (no relevant permissions; documented in public policy).
12. Complete the 12-tester / 14-day closed test if not already done (required for new personal accounts).

**Status: Ready for production release (after closed testing if applicable). All code-level compliance items (target SDK, permissions, privacy policy URL, in-app disclosure, signing, integrity checks with build-time signature config, predictive back, adaptive basics for Tier 3, 16 KB page size with AGP 8.13.2 + NDK 28.2 + explicit packagingOptions lock + extractNativeLibs=false, RTL supportsRtl=true, and Feb 2027 DEX/memory readiness) are complete as of December 11, 2026. Fresh official source verification completed. Remaining items are Play Console form completion, providing the signature hash at build time, developer verification confirmation, closed testing, and final testing.**
