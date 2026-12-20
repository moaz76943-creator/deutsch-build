import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Additional high-risk coverage for vault integrity, size limits, ID validation,
/// and recovery-lock interactions. Complements existing security suites for
/// Google Play data-safety and Core App Quality.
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

  group('ID validation and size limits', () {
    test('rejects invalid record IDs', () async {
      expect(
        () => vault.putRecord('bad id with spaces', Uint8List.fromList([1])),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => vault.putRecord('', Uint8List.fromList([1])),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => vault.putRecord('a' * 129, Uint8List.fromList([1])),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects oversized plaintext', () async {
      final huge = Uint8List(4 * 1024 * 1024 + 1);
      expect(
        () => vault.putRecord('progress/v1/ready', huge),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('Recovery lock interactions', () {
    test('restoreOperationalSnapshot is blocked under recovery lock', () async {
      UserVaultSecurityService.reportKeyFailure();
      expect(
        () => vault.restoreOperationalSnapshot(
          srs: [{'lexeme_id': 'haus', 'target_language_code': 'de'}],
          bookmarks: [],
          incomingWins: (_, __) => true,
        ),
        throwsA(isA<StateError>()),
      );
      UserVaultSecurityService.clearRecoveryMessage();
    });

    test('deleteRecord is blocked under recovery lock', () async {
      UserVaultSecurityService.reportKeyFailure();
      expect(
        () => vault.deleteRecord('progress/v1/ready'),
        throwsA(isA<StateError>()),
      );
      UserVaultSecurityService.clearRecoveryMessage();
    });
  });

  group('Envelope integrity', () {
    test('rejects ciphertext with invalid version byte', () async {
      final id = 'progress/v1/ready';
      await vault.putRecord(id, Uint8List.fromList([1, 2, 3]));
      final rows = await db.query('vault_entries');
      expect(rows, isNotEmpty);
      final hash = rows.first['record_hash'] as String;
      await db.update(
        'vault_entries',
        {'ciphertext': Uint8List.fromList([3, ...List.filled(28, 0), 1, 2, 3])},
        where: 'record_hash = ?',
        whereArgs: [hash],
      );
      expect(
        () => vault.readRecord(id),
        throwsA(isA<CorruptRecordException>()),
      );
    });
  });

  group('Catalog integrity via public API', () {
    test('export after legitimate restore contains no residual plaintext IDs in raw DB', () async {
      await vault.restoreOperationalSnapshot(
        srs: [
          {
            'lexeme_id': 'haus',
            'target_language_code': 'de',
            'ease': 2.5,
          }
        ],
        bookmarks: [],
        incomingWins: (_, __) => true,
      );
      final rows = await db.query('vault_entries');
      for (final row in rows) {
        final ct = row['ciphertext'] as Uint8List;
        final ctStr = String.fromCharCodes(ct);
        expect(ctStr.contains('haus'), isFalse);
      }
      final snap = await vault.exportOperationalSnapshot();
      expect(snap['srs'], hasLength(1));
      expect(snap['srs']!.first['lexeme_id'], 'haus');
    });
  });
}
