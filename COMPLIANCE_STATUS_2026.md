# Google Play Compliance Status – Deutsch بالعربي (November 29, 2026 – verification)

## Summary
The app meets current Google Play requirements for target API level, Core App Quality, Data safety, permissions, privacy policy content, signing, and security standards. Risk of rejection is low. Privacy policy is publicly live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html (last updated November 28, 2026). In-app links point to the live URL. All major code-level compliance items are in place. Verified against official target API (API 36 required for new apps/updates since Aug 31, 2026), 16 KB page size support, User Data / prominent disclosure policies, and Core App Quality guidelines (last checked Nov 29, 2026).

## Target SDK
- `targetSdk 36` / `compileSdk 36` in `android/app/build.gradle`.
- Meets the August 31, 2026 requirement: new apps and updates must target Android 16 (API 36) or higher.
- Existing apps need at least API 35 to remain available to new users on newer devices.
- Extension window to November 1, 2026 has closed; current setting is compliant.

## Permissions
- Minimal set: only optional `RECORD_AUDIO` (runtime, on-demand, with prominent bilingual in-app disclosure).
- Broad storage, media, INTERNET, network state, MANAGE_EXTERNAL_STORAGE explicitly removed via `tools:node="remove"` to enforce offline-first and accurate Data safety.
- No location, contacts, SMS, or other sensitive permissions.
- Aligns with minimum-scope principles and upcoming 2027 location/contacts policy changes (not applicable here).

## Privacy Policy & Data Safety
- Public privacy policy live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html
- **Improvement applied (Nov 28, 2026):** Synced public HTML policy (deutsch-bilarabi-privacy repo) to last-updated November 28, 2026. Added explicit note on 16 KB page size full enforcement (updates blocked from Feb 1, 2027 if non-compliant). Content remains complete, accurate, and matches the offline design + on-device microphone processing.
- In-app link (constant `kPrivacyPolicyUrl` and Profile screen) points to the live Netlify URL.
- Policy explicitly covers on-device microphone processing (not collection/sharing), local storage only, no network, deletion via uninstall.
- Data safety form answers provided in policy: no collection, no sharing. Matches binary (no INTERNET permission).
- Account deletion path documented (uninstall sufficient; no remote data).
- Health-check workflow (`.github/workflows/privacy_policy_health_check.yml`) already monitors the live Netlify URL.
- Last-updated date in repository and public policy: November 28, 2026 (consistent).

## Signing & Integrity Protection
- Release signing config enforced (`secureRelease` via `release-signing.gradle`).
- Play App Signing expected (upload key separate).
- R8 minify + shrinkResources enabled.
- `allowBackup="false"`, cleartext disabled, networkSecurityConfig strict, FLAG_SECURE in MainActivity.
- No Play Integrity API (consistent with offline design; network permission removed). Integrity via Play signing, sandbox, and minification.
- Native libs use NDK 28.2+ for 16 KB page size support (required for API 35+ updates; full enforcement Feb 2027).
- Additional early integrity check in MainActivity (SecurityGuard against rooted/debugged/emulated environments in release builds).
- **Improvement applied (Nov 28, 2026):** Signature verification is now driven by `BuildConfig.EXPECTED_SIGNATURE_SHA256`. Set the Gradle property `EXPECTED_SIGNATURE_SHA256` (hex lowercase) at release build time (e.g. `-PEXPECTED_SIGNATURE_SHA256=...` or in `key.properties`). This activates anti-repackaging checks without hardcoding secrets in source. Empty value safely skips the check.
- Play Automatic Integrity Protection annotation present on critical checks.

## Core App Quality
- Offline-first, no unnecessary permissions, stable expected (pre-launch report recommended).
- No ads, no tracking, clear value for language learning.
- Prominent bilingual in-app disclosure implemented before any RECORD_AUDIO request (see `lib/core/privacy/microphone_disclosure.dart`).
- **Predictive back:** Explicitly enabled via `android:enableOnBackInvokedCallback="true"` on the application tag. Aligns with Android 16 (API 36) default behavior and Core App Quality expectations. Flutter PopScope handles navigation correctly.
- **Adaptive / large screens (upcoming):** `android:resizeableActivity="true"` and comprehensive `configChanges` already present. Prepares for Tier 3 adaptive app quality requirements for foldables (effective April 2027). No letterboxing risk expected. Documented in privacy policy for transparency.

## Upcoming Technical Quality (proactive, Feb 2027)
- From February 2027, Google Play will enforce memory usage and DEX optimization thresholds (for apps with >10 MB DEX: at least 25% optimization/obfuscation/shrinking). Current R8 minify + shrinkResources positions the app well; monitor in Play Console after upload.
- Bitmap and dynamic memory thresholds also apply; offline design keeps footprint low.

## Remaining Recommendations (future runs / Play Console)
1. Complete Permissions declaration form in Play Console for RECORD_AUDIO with core-functionality justification (pronunciation practice).
2. Ensure Data safety form is filled exactly as documented (no collection/sharing).
3. Run pre-launch report and monitor vitals (crash/ANR thresholds).
4. Test on API 36 devices for behavior changes (edge-to-edge, predictive back).
5. Optionally enable GitHub Pages on deutsch-bilarabi-privacy as a backup URL.
6. Plan foldable/large-screen testing ahead of April 2027 adaptive quality enforcement.
7. **Integrity:** When building the production AAB, pass the release certificate SHA-256 via `-PEXPECTED_SIGNATURE_SHA256=<hash>` so the runtime check is active.
8. Review Android Vitals memory metrics once available in Play Console (Nov 2026+) ahead of Feb 2027 enforcement.

**Status: Ready for production release. All code-level compliance items (target SDK, permissions, privacy policy URL, in-app disclosure, signing, integrity checks with build-time signature config, predictive back, adaptive basics) are complete as of November 29, 2026. Remaining items are Play Console form completion, providing the signature hash at build time, and final testing.**
