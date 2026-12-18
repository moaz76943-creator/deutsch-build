import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Highest-priority remaining gaps: concurrent recovery lock during export
/// and legacy progress cutover paths.
/// Complements operational_snapshot_* suites for Google Play data-safety
/// and integrity requirements.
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

  group('Concurrent recovery lock during critical operations', () {
    test('export remains readable while recovery lock is active', () async {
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

      // Export (read path) must succeed even under recovery lock.
      final snap = await vault.exportOperationalSnapshot();
      expect(snap['srs'], hasLength(1));
      expect(snap['srs']!.first['lexeme_id'], 'haus');

      UserVaultSecurityService.clearRecoveryMessage();
    });

    test('putRecord is blocked under recovery lock', () async {
      UserVaultSecurityService.reportKeyFailure();
      expect(
        () => vault.putRecord('progress/v1/ready', Uint8List.fromList([1, 2, 3])),
        throwsA(isA<KeyUnavailableException>()),
      );
      UserVaultSecurityService.clearRecoveryMessage();
    });
  });

  group('Legacy migration edge cases', () {
    test('isOperationalActive returns true after fresh ready marker', () async {
      // First call activates fresh operational mode.
      final active = await vault.isOperationalActive;
      expect(active, isTrue);

      final marker = await vault.readRecord('progress/v1/ready');
      expect(marker, isNotNull);
      final decoded = jsonDecode(utf8.decode(marker!));
      expect(decoded['format'], 'operational-progress-v1');
      expect(decoded['origin'], 'fresh');
    });

    test('catalog integrity survives partial restore', () async {
      final srs1 = {
        'lexeme_id': 'haus',
        'target_language_code': 'de',
        'ease': 2.0,
      };
      final srs2 = {
        'lexeme_id': 'arbeit',
        'target_language_code': 'de',
        'ease': 2.3,
      };

      await vault.restoreOperationalSnapshot(
        srs: [srs1],
        bookmarks: [],
        incomingWins: (_, __) => true,
      );

      // Second restore with different item should keep both.
      await vault.restoreOperationalSnapshot(
        srs: [srs2],
        bookmarks: [],
        incomingWins: (_, __) => true,
      );

      final snap = await vault.exportOperationalSnapshot();
      expect(snap['srs'], hasLength(2));
      final ids = snap['srs']!.map((e) => e['lexeme_id']).toSet();
      expect(ids, containsAll(['haus', 'arbeit']));
    });
  });
}
