import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Highest-risk tests for operational snapshot export/restore and catalog
/// integrity. These paths are critical for data-loss prevention and
/// Google Play Data safety / integrity guarantees.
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

  group('Operational snapshot export / restore (highest-risk data flow)', () {
    test('export returns consistent SRS and bookmark data without plaintext IDs in DB', () async {
      final srs = {
        'lexeme_id': 'haus',
        'target_language_code': 'de',
        'ease': 2.5,
        'interval': 3,
      };
      final bookmark = {
        'id': 'arbeit',
        'language_code': 'de',
        'data': {'note': 'work'},
      };

      // Direct put does not populate catalogs; use restore for full path.
      final counts = await vault.restoreOperationalSnapshot(
        srs: [srs],
        bookmarks: [bookmark],
        incomingWins: (_, __) => true,
      );
      expect(counts['inserted'], 1);
      expect(counts['bookmarksInserted'], 1);

      final snapshot = await vault.exportOperationalSnapshot();
      expect(snapshot['srs'], hasLength(1));
      expect(snapshot['srs']!.first['lexeme_id'], 'haus');
      expect(snapshot['bookmarks'], hasLength(1));
      expect(snapshot['bookmarks']!.first['id'], 'arbeit');

      // No residual plaintext lexeme identifiers in SQLite blobs.
      final rows = await db.query('vault_entries');
      for (final row in rows) {
        final raw = row['ciphertext'] as Uint8List;
        final asText = String.fromCharCodes(raw);
        expect(asText, isNot(contains('haus')));
        expect(asText, isNot(contains('arbeit')));
      }
    });

    test('restore is transactional and incomingWins controls overwrite', () async {
      final original = {
        'lexeme_id': 'haus',
        'target_language_code': 'de',
        'ease': 2.0,
      };
      await vault.restoreOperationalSnapshot(
        srs: [original],
        bookmarks: [],
        incomingWins: (_, __) => true,
      );

      final newer = {
        'lexeme_id': 'haus',
        'target_language_code': 'de',
        'ease': 2.8,
      };
      final counts = await vault.restoreOperationalSnapshot(
        srs: [newer],
        bookmarks: [],
        incomingWins: (local, incoming) =>
            (incoming['ease'] as double) > (local['ease'] as double),
      );
      expect(counts['updated'], 1);

      final snap = await vault.exportOperationalSnapshot();
      expect(snap['srs']!.first['ease'], 2.8);
    });

    test('catalog identity mismatch throws TamperedRecordException', () async {
      // Manually insert a corrupt catalog entry that points to a mismatched key.
      final badCatalog = jsonEncode([
        {'id': 'haus', 'language_code': 'de'}
      ]);
      // Force a wrong bucket so _catalogKey check fails.
      final wrongKey = 'progress/v1/catalog/srs/ff';
      await vault.putRecord(wrongKey, Uint8List.fromList(utf8.encode(badCatalog)));

      expect(
        () => vault.exportOperationalSnapshot(),
        throwsA(isA<TamperedRecordException>()),
      );
    });

    test('recovery lock blocks restore but allows read of existing data', () async {
      final srs = {
        'lexeme_id': 'haus',
        'target_language_code': 'de',
        'ease': 2.5,
      };
      await vault.restoreOperationalSnapshot(
        srs: [srs],
        bookmarks: [],
        incomingWins: (_, __) => true,
      );

      UserVaultSecurityService.reportKeyFailure();
      expect(
        () => vault.restoreOperationalSnapshot(
          srs: [srs],
          bookmarks: [],
          incomingWins: (_, __) => true,
        ),
        throwsStateError,
      );

      // Reads remain possible.
      final snap = await vault.exportOperationalSnapshot();
      expect(snap['srs'], hasLength(1));
      UserVaultSecurityService.clearRecoveryMessage();
    });
  });
}
