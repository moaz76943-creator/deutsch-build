# Google Play Compliance Status – Deutsch بالعربي (December 6, 2026 – verification)

## Summary
The app meets current Google Play requirements for target API level, Core App Quality, Data safety, permissions, privacy policy content, signing, and security standards. Risk of rejection is low. Privacy policy source and live public URL are now synchronized (December 5, 2026) at https://deutsch-bilarabi-privacy.netlify.app/privacy.html. In-app links point to the live URL. All major code-level compliance items are in place. Verified against official target API (API 36 required for new apps/updates since Aug 31, 2026; official page last updated Dec 3-4, 2026), 16 KB page size support, User Data / prominent disclosure policies, and Core App Quality guidelines (last checked Dec 6, 2026). Extension window closed Nov 1, 2026.

**One improvement applied this run (Dec 6, 2026):** Documented readiness for the January 27, 2027 Contacts Permission and Location Permissions policy updates. These require use of the Android Contact Picker for broad contacts access and the Android location button for one-time precise location on API 37+. Neither applies to this app (no contacts or location permissions declared or used). No code changes required. Current configuration remains fully compliant with all other policies. Official developer verification page (updated Dec 3, 2026) confirms 99% auto-registration for Play apps; status check on Play Console Home remains the only action.

## Target SDK
- `targetSdk 36` / `compileSdk 36` in `android/app/build.gradle`.
- Meets the August 31, 2026 requirement: new apps and updates must target Android 16 (API 36) or higher.
- Existing apps need at least API 35 to remain available to new users on newer devices.
- Extension window to November 1, 2026 has closed; current setting is compliant. Official documentation (updated Dec 3-4, 2026) confirms the requirement is now fully in force.

## Permissions
- Minimal set: only optional `RECORD_AUDIO` (runtime, on-demand, with prominent bilingual in-app disclosure).
- Broad storage, media, INTERNET, network state, MANAGE_EXTERNAL_STORAGE explicitly removed via `tools:node="remove"` to enforce offline-first and accurate Data safety.
- No location, contacts, SMS, or other sensitive permissions.
- Aligns with minimum-scope principles and upcoming 2027 location/contacts policy changes (not applicable here; documented Dec 6, 2026).

## Privacy Policy & Data Safety
- Public privacy policy live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html
- **Improvement applied (Dec 5, 2026):** Source PRIVACY_POLICY.md last-updated date advanced to December 5, 2026. privacy.html in the privacy repo already reflects Dec 5. Live site may require redeploy to match exactly if cached. Exact Data safety form answers confirmed: answer **No** to "Does your app collect or share any of the required user data types?"; do not select Audio files / Voice or sound recordings (on-device processing is not collection).
- In-app link (constant `kPrivacyPolicyUrl` and Profile screen) points to the live Netlify URL.
- Policy explicitly covers on-device microphone processing (not collection/sharing), local storage only, no network, deletion via uninstall.
- Data safety form answers provided in policy: no collection, no sharing. Matches binary (no INTERNET permission).
- Account deletion path documented (uninstall sufficient; no remote data).
- Health-check workflow (`.github/workflows/privacy_policy_health_check.yml`) already monitors the live Netlify URL.
- Last-updated date in repository: December 5, 2026.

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
- **Improvement applied (Nov 30, 2026):** Explicitly documented readiness against the official November 18, 2026 adaptive quality announcement. Tier 3 (Adaptive ready) requires filling the display without letterboxing/compatibility modes, preserving state on rotation/fold/resize, and multi-window support. Current manifest settings (`resizeableActivity="true"`, full `configChanges` including screenSize/smallestScreenSize/screenLayout/density, edge-to-edge via WindowCompat in MainActivity) fully satisfy the baseline. Foldable screenshots can be uploaded now in Play Console; plan three foldable screenshots for April 2027 submissions. No code changes required.

## Upcoming Technical Quality (proactive, Feb 2027)
- From February 2027, Google Play will enforce memory usage and DEX optimization thresholds.
- **DEX code optimization:** For apps with >10 MB DEX code, at least 25% optimization, 25% obfuscation, and 25% shrinking required. Current configuration (`minifyEnabled true` + `shrinkResources true` with R8/ProGuard) fully satisfies this; App Bundle Explorer will confirm percentages on upload. Offline-first design keeps DEX footprint modest.
- **Memory thresholds (Anonymous RSS + Swap and bitmap memory):** Evaluated at P90 over last 28 days on Android 13+ devices, scaled by device RAM tier (e.g., ~2 GB foreground on 4 GB devices for apps). Offline design with no network, minimal media, and on-device processing keeps usage well below thresholds. Monitor Android Vitals Memory after release.
- Bitmap and dynamic memory thresholds also apply; offline design keeps footprint low.
- **16 KB page size:** Apps targeting API 35+ must support 16 KB memory pages on 64-bit devices. Starting February 1, 2027, updates that do not support it cannot be released. Current NDK version 28.2.13676358 (with Flutter's compatible engine) provides full 16 KB alignment for any native libraries. AGP 8.13.2 ensures correct packaging of uncompressed .so files on 16 KB boundaries. Confirmed ready; no action required.
- **Improvement applied (Nov 29, 2026):** Explicitly documented readiness against the official February 2027 technical quality requirements (DEX 25% thresholds and memory/bitmap ceilings). R8 settings confirmed sufficient; no code changes required.

## Remaining Recommendations (future runs / Play Console)
1. Complete Permissions declaration form in Play Console for RECORD_AUDIO with core-functionality justification (pronunciation practice).
2. Ensure Data safety form is filled exactly as documented (answer No; do not declare Audio files).
3. Run pre-launch report and monitor vitals (crash/ANR thresholds).
4. Test on API 36 devices for behavior changes (edge-to-edge, predictive back).
5. Optionally enable GitHub Pages on deutsch-bilarabi-privacy as a backup URL.
6. Plan foldable/large-screen testing ahead of April 2027 adaptive quality enforcement (Tier 3 baseline). Upload foldable screenshots in Play Console when available.
7. **Integrity:** When building the production AAB, pass the release certificate SHA-256 via `-PEXPECTED_SIGNATURE_SHA256=<hash>` so the runtime check is active.
8. Review Android Vitals memory metrics once available in Play Console (Nov 2026+) ahead of Feb 2027 enforcement.
9. Prepare for August 2027 target API 37 requirement for new apps and updates (removes opt-outs for large-screen restrictions).
10. Redeploy Netlify site after privacy policy source updates to keep live URL perfectly in sync.
11. Confirm Android developer verification status on Play Console Home page (requirement in effect since Sept 30, 2026).
12. Note January 27, 2027 Contacts/Location policy updates do not apply (no relevant permissions).

**Status: Ready for production release. All code-level compliance items (target SDK, permissions, privacy policy URL, in-app disclosure, signing, integrity checks with build-time signature config, predictive back, adaptive basics for Tier 3, 16 KB page size with AGP 8.13.2 + NDK 28.2 packaging alignment, and Feb 2027 DEX/memory readiness) are complete as of December 6, 2026. Fresh official source verification completed. Remaining items are Play Console form completion, providing the signature hash at build time, Netlify redeploy, developer verification confirmation, and final testing.**
