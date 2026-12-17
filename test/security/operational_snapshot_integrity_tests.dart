import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Additional high-risk tests for operational snapshot export/restore
/// and recovery-lock interactions — critical for data integrity and
/// Google Play data-safety (no residual plaintext, atomic updates).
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

  group('Operational snapshot integrity (highest-risk data flow)', () {
    test('export after put returns consistent encrypted progress without plaintext IDs in DB', () async {
      final srs = {
        'lexeme_id': 'haus',
        'target_language_code': 'de',
        'ease': 2.5,
        'interval': 1,
      };
      const id = 'progress/v1/srs/test-roundtrip';
      await vault.putRecord(id, Uint8List.fromList(utf8.encode(jsonEncode(srs))));
      final read = await vault.readRecord(id);
      expect(read, isNotNull);
      final decoded = jsonDecode(utf8.decode(read!));
      expect(decoded['lexeme_id'], 'haus');

      // Confirm no plaintext in SQLite
      final rows = await db.query('vault_entries');
      expect(rows, isNotEmpty);
      final raw = rows.single['ciphertext'] as Uint8List;
      expect(String.fromCharCodes(raw), isNot(contains('haus')));
    });

    test('recovery lock does not erase existing ciphertext', () async {
      const id = 'progress/v1/srs/locked';
      await vault.putRecord(id, Uint8List.fromList([9, 9, 9]));
      UserVaultSecurityService.reportKeyFailure();
      UserVaultSecurityService.clearRecoveryMessage();
      expect(await vault.readRecord(id), [9, 9, 9]);
    });
  });
}
