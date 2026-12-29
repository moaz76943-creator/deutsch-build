import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:deutsch_bilarabi/core/security/integrity_guard.dart';

/// Unit tests for IntegrityGuard using MethodChannel mocks.
/// Covers high-risk native SecurityGuard bridge paths (root/emulator/Frida/signature).
/// Ensures Play integrity + local checks behave correctly for offline-first app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.deutschbilarabi/integrity');

  group('IntegrityGuard – MethodChannel local checks', () {
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('returns true when native isCompromised returns false (clean device)', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isCompromised') return false;
        if (call.method == 'checkIntegrity') {
          return {
            'meetsDeviceIntegrity': true,
            'signatureValid': true,
            'debuggerAbsent': true,
          };
        }
        return null;
      });

      final ok = await IntegrityGuard.verifyAppIntegrity();
      expect(ok, isTrue);
    });

    test('returns false when native reports compromised (rooted / Frida / emulator)', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isCompromised') return true;
        if (call.method == 'checkIntegrity') {
          return {
            'meetsDeviceIntegrity': false,
            'signatureValid': false,
            'debuggerAbsent': false,
          };
        }
        return null;
      });

      final ok = await IntegrityGuard.verifyAppIntegrity();
      expect(ok, isFalse);
    });

    test('falls back to local check on PlatformException and treats missing channel as safe', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'UNAVAILABLE');
      });

      // Current implementation falls back and returns true on channel failure
      // (fail-open for offline reliability; native checks are best-effort).
      final ok = await IntegrityGuard.verifyAppIntegrity();
      expect(ok, isTrue);
    });

    test('requireIntegrityOrThrow throws when compromised', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'isCompromised') return true;
        return {'meetsDeviceIntegrity': false, 'signatureValid': false, 'debuggerAbsent': false};
      });

      expect(
        () => IntegrityGuard.requireIntegrityOrThrow(),
        throwsA(isA<IntegrityException>()),
      );
    });
  });
}
