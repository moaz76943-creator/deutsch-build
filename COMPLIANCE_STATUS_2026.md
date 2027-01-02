# Compliance Status — January 2, 2027

**App:** Deutsch بالعربي (com.deutschbilarabi.app)
**Status:** Production-ready for Google Play

## Target SDK & Platform
- targetSdk / compileSdk: 36 (Android 16) — meets August 31, 2026 requirement for new apps and updates (extension window closed)
- minSdk: Flutter default (compatible)
- 16 KB page size: NDK 28.2+, AGP 8.13.2, useLegacyPackaging=false, extractNativeLibs=false — ready for February 1, 2027 enforcement

## Permissions & Privacy
- Only optional RECORD_AUDIO (runtime, after prominent in-app disclosure)
- INTERNET, storage, media, and other sensitive permissions explicitly removed via tools:node="remove"
- Fully offline-first; no off-device data transmission possible
- Data safety: Declare "No" collection/sharing; pure on-device mic processing does not count as collection
- Privacy policy: Live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html and in-repo PRIVACY_POLICY.md (synchronized as of Dec 26, 2026; verified consistent; includes technical quality thresholds note)

## Security & Integrity
- Release signing mandatory (Play App Signing recommended)
- minifyEnabled + shrinkResources + ProGuard in release (supports upcoming DEX optimization thresholds)
- allowBackup=false, usesCleartextTraffic=false, dataExtractionRules configured (full exclude for cloud-backup and device-transfer)
- FLAG_SECURE on sensitive screens (debug-only exception)
- Signature verification via BuildConfig.EXPECTED_SIGNATURE_SHA256 **now mandatory for release builds** (Gradle fails if unset when a release task is requested)
- Local SecurityGuard: root/Magisk/Frida/Xposed/emulator/debugger checks + signature validation (no network-dependent Play Integrity APIs)
- Play Automatic Integrity Protection annotation kept in ProGuard rules

## Core App Quality
- enableOnBackInvokedCallback=true (predictive back enabled by default on Android 16+)
- resizeableActivity=true + full configChanges (adaptive / large-screen / foldable ready for Tier 3 April 2027)
- supportsRtl=true (Arabic RTL)
- Edge-to-edge mandatory for targetSdk 36 on Android 16 devices (opt-out disabled): implemented via WindowCompat.enableEdgeToEdge(window) in MainActivity and transparent status/navigation bars in themes. Content must respect WindowInsets (Flutter handles via SafeArea / MediaQuery where needed).

## Android Developer Verification
- Effective September 30, 2026: Apps must be registered to a verified developer. Enforcement active in Brazil, Indonesia, Singapore, and Thailand on certified devices; **global rollout began January 2027** (starting with major stores including Google Play).
- **Post-deadline action (as of Jan 2, 2027):** The September 30 registration deadline has passed and global expansion is underway. Confirm package registration status for com.deutschbilarabi.app immediately in Play Console Home page. Unregistered packages risk global removal from Google Play and install blocks on certified devices as rollout expands.
- For Google Play apps using Play App Signing, 99% are auto-registered based on the signing key held by Google. Identity verification is already satisfied via the existing Play developer account.
- Latest update (Dec 26, 2026 blog, reconfirmed Jan 2 2027): Verification process is being rolled out to all developers in Play Console and Android Developer Console. Check status promptly as global protections expand.
- If the package is not shown as registered, complete the manual registration flow in Play Console (upload signed APK or follow the claim process). Also register any distribution outside Play if needed for the Android Developer Console.
- Global expansion begins January 2027 in partnership with major stores; continue monitoring Play Console for any new registration requirements.
- Reference: https://developer.android.com/developer-verification

## Upcoming Technical Quality (Memory / DEX) — Effective February 15, 2027
- Google Play is introducing technical quality thresholds for dynamic memory usage (anonymous RSS + swap, P90 over rolling window), bitmap memory usage, and DEX code optimization (effective February 15, 2027, per December 9, 2026 announcement). Apps exceeding limits may face reduced visibility or publishing restrictions.
- **Memory**: Device-tiered P90 limits (e.g., ~2 GB foreground on 4 GB devices, scaling upward; bitmap caps ~200 MB background / 400 MB cached). Offline-first design and minimal native surface help keep footprint low.
- **DEX**: Apps with >10 MB uncompressed DEX must achieve ≥25% across applicable optimization, shrinking, and obfuscation metrics (R8 recommended). Current release configuration already enables minifyEnabled + shrinkResources + R8/ProGuard optimization, which aligns with the threshold. Profile installer and baseline profiles are present for startup performance.
- Continue monitoring with Android Studio Profiler and Play Console Android Vitals before each release.
- Documented in privacy policy for transparency.

## Risks of Rejection
- None identified against current policies (User Data, Data safety, Permissions, Target API, 16 KB page size, Core App Quality, upcoming adaptive and technical quality requirements, developer verification).
- Ensure Play Console Data safety form matches policy exactly (No collection/sharing).
- Link privacy policy in store listing and in-app.
- Prominent microphone disclosure must be shown before system dialog (implemented).
- On Android 16 devices, verify UI does not overlap system bars due to enforced edge-to-edge.
- **Priority:** Confirm Play Console shows package registered under Android developer verification (post-Sept 30 deadline; global rollout in progress).
- Monitor Play Console for any new technical quality warnings related to memory or DEX size starting February 15, 2027, and for developer verification global rollout beginning January 2027.
- When building a release, set EXPECTED_SIGNATURE_SHA256 (now enforced by Gradle) so the anti-repackaging check is active.

Verified against official Google Play / Android Developers documentation as of January 2, 2027. One compliance improvement applied: re-verified all key policies (target API 36 confirmed active, 16 KB page size Feb 1 2027, Data safety on-device exception still valid, Core App Quality adaptive Tier 3 prep for April 2027, developer verification status with global rollout now underway) and updated this status document with the latest confirmation. No code changes required; app remains production-ready.
