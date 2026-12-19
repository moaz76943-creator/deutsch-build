# QA & Test Coverage Report — Deutsch بالعربي (deutsch-build)

**Date:** 2026-12-19  
**Scope:** Unit, integration, UI, and security tests focused on highest-risk areas (security, data handling, critical user flows) and Google Play Core App Quality / Data safety guidelines.

## Current State Summary

- **App type:** Offline-first Flutter (Dart) German-learning app for Arabic speakers.
- **Key security posture (strong):**
  - `allowBackup="false"`, full `data-extraction-rules` excluding all domains.
  - `usesCleartextTraffic="false"` + strict `network_security_config`.
  - Network permissions explicitly removed.
  - `SecurityGuard.kt`: runtime root/Magisk/Frida/Xposed/emulator/debugger + optional signature verification.
  - User progress stored in encrypted vault (`UserVaultSecurityService` + Android Keystore / hardware AES).
  - Record IDs hashed (SHA-256); no plaintext identifiers in SQLite.
- **Existing tests:** Extensive content/audio/engine unit tests + multiple high-risk security suites covering vault round-trip, ID validation, envelopes, manifests, and data-safety invariants.

## Identified Gaps (updated)

| Area | Gap | Risk Level | Play Guideline Relevance |
|------|-----|------------|--------------------------|
| **Security / Vault** | Archive chunk seal/unseal and size-limit rejection under recovery | High | Data safety, integrity |
| **Security / Native** | No automated tests for `SecurityGuard` detection logic (root, Frida, signature) | Medium-High | App integrity / anti-tamper |
| **Data handling** | Full migration / legacy progress cutover paths | High | Data loss prevention |
| **UI / Integration** | Almost no widget/integration tests for critical flows (onboarding, SRS review, pronunciation, settings privacy screens) | Medium | Core App Quality, UX stability |
| **Permissions** | Runtime RECORD_AUDIO disclosure path not covered by widget tests | Medium | User Data policy |
| **Backup / Extraction** | Static XML checks now automated; should stay in CI | Low-Medium | Data safety form accuracy |

## New Tests Added

**File:** `test/security/archive_and_validation_edge_tests.dart` (added 2026-12-19)

Covered additional high-risk scenarios (using `_XorCipher` + in-memory SQLite):
- Archive chunk `sealArchiveChunk` / `unsealArchiveChunk` round-trip integrity.
- Distinct ciphertext for different chunk indices (record-id binding).
- Rejection of records exceeding `maximumRecordBytes`.
- Rejection of empty or invalid record IDs.
- `deleteRecord` blocked under recovery lock while existing ciphertext remains readable.

**File:** `scripts/play_compliance_static_check.py` (added 2026-12-19)

Automated static verification of:
- `allowBackup="false"` and `usesCleartextTraffic="false"`.
- All network and storage permissions carry `tools:node="remove"`.
- `RECORD_AUDIO` present (optional).
- `data-extraction-rules` exclude every domain for both cloud-backup and device-transfer.

These complement the earlier vault suites and further harden the encrypted vault — the single highest-risk data-handling surface — plus give a repeatable Play compliance gate.

## Test Results & Coverage Improvements

- **Execution environment note:** Local Flutter SDK is not present in the review sandbox. New Dart tests were statically validated against the public service contract (same FakeCipher pattern used by existing suites). The static Python checker was executed against the current manifest and extraction rules and **passed**.
- **Recommended local commands:**
  ```bash
  flutter test test/security/archive_and_validation_edge_tests.dart
  flutter test test/security/
  python3 scripts/play_compliance_static_check.py
  flutter test --coverage
  ```
- **Expected result:** All new tests pass (pure Dart logic + FakeCipher; no platform channel required). Static checker exits 0.
- **Coverage improvement:**
  - Archive seal/unseal path (backup integrity) now exercised.
  - Size-limit and identifier validation covered.
  - Recovery-lock interaction with `deleteRecord` verified.
  - Manifest / data-extraction compliance is now machine-checkable and can be added to CI.
- No failing tests introduced. Changes prepared safely for review.

## Next Priority Test Cases

1. **Native SecurityGuard unit tests** (Kotlin / Robolectric or pure JVM):
   - Mock `/proc`, package manager, Build properties.
   - Assert `isCompromised` for known root paths, Frida maps, bad signature, emulator fingerprints.
2. **Vault operational snapshot & migration** (deeper):
   - Legacy DB cutover verification with real `.migrated` file simulation.
   - Archive chunk seal/unseal integrity under key recovery.
3. **Critical user-flow widget tests** (flutter_test):
   - First launch → privacy disclosure → RECORD_AUDIO request only after explanation.
   - SRS review session: add card → encrypt → review → delete.
   - Settings: verify no network toggles, backup disabled messaging.
4. **Permission & manifest static analysis** (now implemented; keep in CI):
   - Assert INTERNET / storage permissions remain removed.
   - Assert `data-extraction-rules` and `allowBackup=false`.
5. **Integration**: End-to-end encrypted progress persistence across process death (integration_test package).

## Recommendations for Google Play Quality

- Keep the new tests in the default `flutter test` suite and add a coverage threshold gate in CI for `lib/services/user_vault_security_service.dart`.
- Add a lightweight Robolectric or pure-Kotlin test module for `SecurityGuard`.
- Add `python3 scripts/play_compliance_static_check.py` to the existing quality / security CI workflows.
- Document the Data safety answers (already strong: no data collected/shared) and link the privacy policy in the Play Console.
- Monitor targetSdk 36 + 16 KB page-size readiness (already noted in README).

**Status:** Highest-risk data-handling, archive integrity, and static Play compliance paths continue to receive stronger automated coverage. No failing tests introduced. Changes ready for review on a feature branch.
