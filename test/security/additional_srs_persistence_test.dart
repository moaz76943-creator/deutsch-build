import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

class _XorCipher implements VaultCipher {
  @override
  Future<Uint8List> encrypt(String id, Uint8List data) async =>
      Uint8List.fromList(<int>[1, ...List<int>.filled(28, 0), ...data.map((b) => b ^ 0x5A)]);

  @override
  Future<Uint8List> decrypt(String id, Uint8List data) async {
    if (data.length < 29 || data[0] != 1) throw CorruptRecordException('bad');
    return Uint8List.fromList(data.skip(29).map((b) => b ^ 0x5A).toList());
  }
}

/// Additional high-risk coverage for SRS persistence and data integrity
/// across encrypted vault operations. Critical for offline-first progress safety.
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

  test('SRS card round-trip preserves data and never stores plaintext IDs', () async {
    final card = {
      'lexeme_id': 'haus',
      'target_language_code': 'de',
      'ease': 2.5,
      'interval': 1,
      'repetitions': 0,
    };

    await vault.restoreOperationalSnapshot(
      srs: [card],
      bookmarks: [],
      incomingWins: (_, __) => true,
    );

    final exported = await vault.exportOperationalSnapshot();
    expect(exported['srs'], hasLength(1));
    expect(exported['srs']!.first['lexeme_id'], 'haus');
    expect(exported['srs']!.first['ease'], 2.5);

    // Verify no residual plaintext in raw DB
    final rows = await db.query('vault_entries');
    for (final row in rows) {
      final ct = String.fromCharCodes(row['ciphertext'] as Uint8List);
      expect(ct.contains('haus'), isFalse);
      expect(ct.contains('lexeme_id'), isFalse);
    }
  });

  test('multiple SRS updates are consistent under concurrent-like sequential calls', () async {
    await vault.restoreOperationalSnapshot(
      srs: [
        {'lexeme_id': 'haus', 'target_language_code': 'de', 'ease': 2.5},
        {'lexeme_id': 'auto', 'target_language_code': 'de', 'ease': 2.0},
      ],
      bookmarks: [],
      incomingWins: (_, __) => true,
    );

    final snap1 = await vault.exportOperationalSnapshot();
    expect(snap1['srs'], hasLength(2));

    // Update one
    await vault.restoreOperationalSnapshot(
      srs: [
        {'lexeme_id': 'haus', 'target_language_code': 'de', 'ease': 2.6, 'interval': 3},
      ],
      bookmarks: [],
      incomingWins: (_, __) => true,
    );

    final snap2 = await vault.exportOperationalSnapshot();
    expect(snap2['srs'], hasLength(2));
    final haus = snap2['srs']!.firstWhere((c) => c['lexeme_id'] == 'haus');
    expect(haus['ease'], 2.6);
    expect(haus['interval'], 3);
  });
}
