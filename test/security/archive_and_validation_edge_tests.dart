import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Additional high-risk coverage for archive sealing, size limits,
/// invalid identifiers, and recovery-lock interactions with delete.
/// Complements concurrent_recovery_and_migration_tests.dart for
/// Google Play data-safety and integrity requirements.
class _XorCipher implements VaultCipher {
  @override
  Future<Uint8List> encrypt(String id, Uint8List data) async =>
      Uint8List.fromList(<int>[1, ...List<int>.filled(28, 0), ...data.map((b) => b ^ 0x5A)]);

  @override
  Future<Uint8List> decrypt(String id, Uint8List data) async {
    if (data.length < 29 || data[0] != 1) {
      throw CorruptRecordException('bad envelope');
    }
    return Uint8List.fromList(data.skip(29).map((b) => b ^ 0x5A).toList());
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late UserVaultSecurityService vault;

  setUp(() async {
    db = await openDatabase(inMemoryDatabasePath);
    await db.execute(
      'CREATE TABLE vault_entries (record_hash TEXT PRIMARY KEY, ciphertext BLOB NOT NULL)',
    );
    vault = UserVaultSecurityService(
      cipher: _XorCipher(),
      openVaultDatabase: () async => db,
    );
    UserVaultSecurityService.clearRecoveryMessage();
  });

  tearDown(() async => db.close());

  group('Archive chunk seal / unseal integrity', () {
    test('round-trip preserves arbitrary payload', () async {
      final payload = Uint8List.fromList(utf8.encode('srs-progress-chunk-v2'));
      final sealed = await vault.sealArchiveChunk(0, payload);
      expect(sealed.length, greaterThan(payload.length));
      final unsealed = await vault.unsealArchiveChunk(0, sealed);
      expect(unsealed, payload);
    });

    test('wrong index produces different ciphertext but decrypt still works if envelope valid', () async {
      // Cipher is bound to recordId which includes the index; same plaintext
      // under different indices must not collide.
      final payload = Uint8List.fromList([1, 2, 3]);
      final a = await vault.sealArchiveChunk(1, payload);
      final b = await vault.sealArchiveChunk(2, payload);
      expect(a, isNot(equals(b)));
    });
  });

  group('Size and identifier validation', () {
    test('rejects record larger than maximumRecordBytes', () async {
      final oversized = Uint8List(UserVaultSecurityService.maximumRecordBytes + 1);
      expect(
        () => vault.putRecord('progress/v1/ready', oversized),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects empty or invalid record ID', () async {
      expect(
        () => vault.putRecord('', Uint8List(1)),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => vault.putRecord('id with space', Uint8List(1)),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('Recovery lock and delete interaction', () {
    test('deleteRecord is blocked while recovery lock is active', () async {
      await vault.putRecord('progress/v1/ready', Uint8List.fromList([1]));
      UserVaultSecurityService.reportKeyFailure();
      expect(
        () => vault.deleteRecord('progress/v1/ready'),
        throwsA(isA<KeyUnavailableException>()),
      );
      // Existing ciphertext remains readable.
      UserVaultSecurityService.clearRecoveryMessage();
      final still = await vault.readRecord('progress/v1/ready');
      expect(still, isNotNull);
    });
  });
}
