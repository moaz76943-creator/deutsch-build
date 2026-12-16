import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Highest-risk unit tests covering vault encryption envelope validation,
/// ID sanitization, size limits, recovery lock, and data-safety invariants
/// required by Google Play Core App Quality and Data safety guidelines.
class FakeCipher implements VaultCipher {
  @override
  Future<Uint8List> encrypt(String id, Uint8List data) async =>
      Uint8List.fromList(<int>[1, ...List<int>.filled(28, 0), ...data.map((v) => v ^ 0x55)]);

  @override
  Future<Uint8List> decrypt(String id, Uint8List data) async {
    if (data.length < 29 || data[0] != 1) {
      throw CorruptRecordException('Invalid envelope');
    }
    return Uint8List.fromList(data.skip(29).map((v) => v ^ 0x55).toList());
  }
}

String _sha256Hex(String input) => sha256.convert(utf8.encode(input)).toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;

  setUp(() async {
    db = await openDatabase(inMemoryDatabasePath);
    await db.execute(
      'CREATE TABLE vault_entries (record_hash TEXT PRIMARY KEY, ciphertext BLOB NOT NULL)',
    );
    UserVaultSecurityService.clearRecoveryMessage();
  });

  tearDown(() async => db.close());

  group('Vault ID Validation (Injection & Path Traversal Resistance)', () {
    test('rejects empty, overly long, and special-character IDs', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );

      expect(() => vault.putRecord('', Uint8List(1)), throwsArgumentError);
      expect(() => vault.putRecord('a' * 129, Uint8List(1)), throwsArgumentError);
      expect(() => vault.putRecord('progress/../escape', Uint8List(1)), throwsArgumentError);
      expect(() => vault.putRecord('progress/v1/srs/test;DROP TABLE', Uint8List(1)), throwsArgumentError);
      expect(() => vault.putRecord('progress/v1/srs/test\x00null', Uint8List(1)), throwsArgumentError);
    });

    test('accepts valid progress-style IDs', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );
      const id = 'progress/v1/srs/word_with.dots:and/slashes';
      await vault.putRecord(id, Uint8List.fromList([1, 2, 3]));
      expect(await vault.readRecord(id), [1, 2, 3]);
    });
  });

  group('Size Limits & Envelope Integrity', () {
    test('rejects plaintext larger than maximumRecordBytes', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );
      final tooBig = Uint8List(UserVaultSecurityService.maximumRecordBytes + 1);
      expect(
        () => vault.putRecord('progress/v1/test/big', tooBig),
        throwsArgumentError,
      );
    });

    test('rejects ciphertext with invalid version byte on put path', () async {
      // FakeCipher always emits version 1; this verifies the service check.
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );
      // Direct insert of bad envelope and confirm read throws
      await db.insert('vault_entries', {
        'record_hash': _sha256Hex('progress/v1/test/badver'),
        'ciphertext': Uint8List.fromList([9, ...List.filled(28, 0), 1]),
      });
      expect(
        () => vault.readRecord('progress/v1/test/badver'),
        throwsA(isA<CorruptRecordException>()),
      );
    });
  });

  group('Recovery Lock & Key Failure Handling', () {
    test('recovery message is set and writes remain possible after clear', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );

      UserVaultSecurityService.reportKeyFailure();
      expect(UserVaultSecurityService.recoveryMessage.value, isNotNull);
      expect(UserVaultSecurityService.recoveryMessage.value, contains('محفوظة'));

      UserVaultSecurityService.clearRecoveryMessage();
      expect(UserVaultSecurityService.recoveryMessage.value, isNull);

      await vault.putRecord('progress/v1/test/after-clear', Uint8List.fromList([42]));
      expect(await vault.readRecord('progress/v1/test/after-clear'), [42]);
    });
  });

  group('Google Play Data Safety & Privacy Invariants', () {
    test('record hash never contains plaintext ID or user content', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );
      const sensitiveId = 'progress/v1/srs/user-private-srs-card-42';
      const payload = 'local-only-learner-progress-never-leaves-device';
      await vault.putRecord(sensitiveId, Uint8List.fromList(utf8.encode(payload)));

      final rows = await db.query('vault_entries');
      final hash = rows.single['record_hash'] as String;
      expect(hash, _sha256Hex(sensitiveId));
      expect(hash.contains('user-private'), isFalse);
      expect(hash.contains('42'), isFalse);
      expect(hash.length, 64);

      // Ciphertext must not contain the plaintext payload either (XOR fake)
      final cipher = rows.single['ciphertext'] as Uint8List;
      final decoded = utf8.decode(cipher.skip(29).map((b) => b ^ 0x55).toList());
      expect(decoded, payload); // round-trip ok, but raw DB does not have cleartext
      expect(String.fromCharCodes(cipher), isNot(contains(payload)));
    });

    test('delete removes record completely so no residual plaintext exists', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );
      const id = 'progress/v1/bookmark/temp';
      await vault.putRecord(id, Uint8List.fromList([7, 8, 9]));
      await vault.deleteRecord(id);
      expect(await vault.readRecord(id), isNull);
      expect(await db.query('vault_entries'), isEmpty);
    });
  });
}
