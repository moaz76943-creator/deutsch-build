# Compliance Status — December 17, 2026

**App:** Deutsch بالعربي (com.deutschbilarabi.app)
**Status:** Production-ready for Google Play

## Target SDK & Platform
- targetSdk / compileSdk: 36 (Android 16) — meets August 31, 2026 requirement for new apps and updates (extension window closed)
- minSdk: Flutter default (compatible)
- 16 KB page size: NDK 28.2+, AGP 8.13.2, useLegacyPackaging=false — ready for February 1, 2027 enforcement

## Permissions & Privacy
- Only optional RECORD_AUDIO (runtime, after prominent in-app disclosure)
- INTERNET, storage, media, and other sensitive permissions explicitly removed via tools:node="remove"
- Fully offline-first; no off-device data transmission possible
- Data safety: Declare "No" collection/sharing; pure on-device mic processing does not count as collection
- Privacy policy: Live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html and in-repo PRIVACY_POLICY.md (last updated Dec 17, 2026; verified consistent)

## Security & Integrity
- Release signing mandatory (Play App Signing recommended)
- minifyEnabled + shrinkResources + ProGuard in release (supports upcoming DEX optimization thresholds)
- allowBackup=false, usesCleartextTraffic=false, dataExtractionRules configured
- FLAG_SECURE on sensitive screens (debug-only exception)
- Signature verification via BuildConfig.EXPECTED_SIGNATURE_SHA256 when set
- Local SecurityGuard: root/Magisk/Frida/Xposed/emulator/debugger checks + signature validation (no network-dependent Play Integrity APIs)
- Play Automatic Integrity Protection annotation kept in ProGuard rules

## Core App Quality
- enableOnBackInvokedCallback=true (predictive back enabled by default on Android 16+)
- resizeableActivity=true + full configChanges (adaptive / large-screen / foldable ready for Tier 3 April 2027)
- supportsRtl=true (Arabic RTL)
- Edge-to-edge mandatory for targetSdk 36 on Android 16 devices (opt-out disabled): implemented via WindowCompat.enableEdgeToEdge(window) in MainActivity and transparent status/navigation bars in themes. Content must respect WindowInsets (Flutter handles via SafeArea / MediaQuery where needed).

## Risks of Rejection
- None identified against current policies (User Data, Data safety, Permissions, Target API, 16 KB page size, Core App Quality, upcoming adaptive and technical quality requirements).
- Ensure Play Console Data safety form matches policy exactly (No collection/sharing).
- Link privacy policy in store listing and in-app.
- Prominent microphone disclosure must be shown before system dialog (implemented).
- On Android 16 devices, verify UI does not overlap system bars due to enforced edge-to-edge.

Verified against official Google Play / Android Developers documentation as of December 17, 2026. One compliance improvement applied: explicit documentation of edge-to-edge readiness for API 36.
