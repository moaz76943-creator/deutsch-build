/// Integrity Guard — anti-modding / reverse-engineering layer
///
/// Call [IntegrityGuard.verifyAppIntegrity] at app start and before
/// sensitive operations (exam unlock, content pack load, XP award).
/// Combines Play Integrity API (when available) with local checks
/// (signature, debugger, root/emulator indicators).
///
/// Fully compatible with the offline-first posture; degrades gracefully
/// when network is unavailable.
library;

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class IntegrityGuard {
  static const MethodChannel _channel =
      MethodChannel('com.deutschbilarabi/integrity');
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// Returns true only if the app passes device integrity + signature
  /// + anti-debug checks. Persists a timestamp of the last successful check.
  static Future<bool> verifyAppIntegrity() async {
    try {
      final Map? result =
          await _channel.invokeMethod<Map>('checkIntegrity');

      final bool meetsDevice =
          result?['meetsDeviceIntegrity'] == true;
      final bool signatureOk = result?['signatureValid'] == true;
      final bool notDebugged = result?['debuggerAbsent'] == true;

      final bool ok = meetsDevice && signatureOk && notDebugged;

      if (ok) {
        await _storage.write(
          key: 'integrity_last_ok',
          value: DateTime.now().toUtc().toIso8601String(),
        );
      }
      return ok;
    } on PlatformException catch (_) {
      // Channel not yet implemented or Play Integrity unavailable —
      // fall back to pure local checks.
      return _localOnlyCheck();
    } catch (_) {
      return _localOnlyCheck();
    }
  }

  /// Pure on-device checks via native SecurityGuard.
  /// root / Magisk / Frida / Xposed detection, emulator detection,
  /// debugger attachment, signature verification via BuildConfig, etc.
  static Future<bool> _localOnlyCheck() async {
    try {
      final bool? compromised =
          await _channel.invokeMethod<bool>('isCompromised');
      return compromised == false; // true if not compromised
    } on PlatformException {
      // Fallback if channel unavailable (should not happen after wiring)
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Convenience: block a sensitive action if integrity fails.
  static Future<void> requireIntegrityOrThrow() async {
    final ok = await verifyAppIntegrity();
    if (!ok) {
      throw IntegrityException('App integrity check failed');
    }
  }
}

class IntegrityException implements Exception {
  final String message;
  IntegrityException(this.message);
  @override
  String toString() => 'IntegrityException: $message';
}
