# Compliance Status — December 20, 2026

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
- Privacy policy: Live at https://deutsch-bilarabi-privacy.netlify.app/privacy.html and in-repo PRIVACY_POLICY.md (last updated Dec 17, 2026; verified consistent)

## Security & Integrity
- Release signing mandatory (Play App Signing recommended)
- minifyEnabled + shrinkResources + ProGuard in release (supports upcoming DEX optimization thresholds)
- allowBackup=false, usesCleartextTraffic=false, dataExtractionRules configured (full exclude for cloud-backup and device-transfer)
- FLAG_SECURE on sensitive screens (debug-only exception)
- Signature verification via BuildConfig.EXPECTED_SIGNATURE_SHA256 when set
- Local SecurityGuard: root/Magisk/Frida/Xposed/emulator/debugger checks + signature validation (no network-dependent Play Integrity APIs)
- Play Automatic Integrity Protection annotation kept in ProGuard rules

## Core App Quality
- enableOnBackInvokedCallback=true (predictive back enabled by default on Android 16+)
- resizeableActivity=true + full configChanges (adaptive / large-screen / foldable ready for Tier 3 April 2027)
- supportsRtl=true (Arabic RTL)
- Edge-to-edge mandatory for targetSdk 36 on Android 16 devices (opt-out disabled): implemented via WindowCompat.enableEdgeToEdge(window) in MainActivity and transparent status/navigation bars in themes. Content must respect WindowInsets (Flutter handles via SafeArea / MediaQuery where needed).

## Android Developer Verification
- Effective September 30, 2026: Apps must be registered to a verified developer. Enforcement active in Brazil, Indonesia, Singapore, and Thailand on certified devices; global rollout planned for 2027 (starting January 2027 with major stores).
- For Google Play apps, 99% are auto-registered. Confirm package registration status for com.deutschbilarabi.app in Play Console Home page to avoid any risk of removal or install blocks.
- Identity verification already satisfied via existing Play developer account.

## Upcoming Technical Quality (Memory / DEX) — Effective February 15, 2027
- Google Play is introducing technical quality thresholds for dynamic memory usage (anonymous RSS + swap, P90 over rolling window), bitmap memory usage, and DEX code optimization (effective February 15, 2027, per December 9, 2026 announcement). Apps exceeding limits may face reduced visibility or publishing restrictions.
- **Memory**: Device-tiered P90 limits (e.g., ~2 GB foreground on 4 GB devices, scaling upward; bitmap caps ~200 MB background / 400 MB cached). Offline-first design and minimal native surface help keep footprint low.
- **DEX**: Apps with >10 MB uncompressed DEX must achieve ≥25% across applicable optimization, shrinking, and obfuscation metrics (R8 recommended). Current release configuration already enables minifyEnabled + shrinkResources + R8/ProGuard optimization, which aligns with the threshold. Profile installer and baseline profiles are present for startup performance.
- Continue monitoring with Android Studio Profiler and Play Console Android Vitals before each release.

## Risks of Rejection
- None identified against current policies (User Data, Data safety, Permissions, Target API, 16 KB page size, Core App Quality, upcoming adaptive and technical quality requirements, developer verification).
- Ensure Play Console Data safety form matches policy exactly (No collection/sharing).
- Link privacy policy in store listing and in-app.
- Prominent microphone disclosure must be shown before system dialog (implemented).
- On Android 16 devices, verify UI does not overlap system bars due to enforced edge-to-edge.
- Confirm Play Console shows package registered under Android developer verification.
- Monitor Play Console for any new technical quality warnings related to memory or DEX size starting February 15, 2027.

Verified against official Google Play / Android Developers documentation as of December 20, 2026. One compliance improvement applied: documented precise February 15, 2027 enforcement date and details for memory usage, bitmap usage, and DEX/R8 optimization thresholds (from Dec 9, 2026 Play announcement) to maintain visibility and publishing eligibility.
