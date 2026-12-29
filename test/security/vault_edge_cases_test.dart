import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:deutsch_bilarabi/services/user_vault_security_service.dart';

/// Additional edge-case tests for UserVaultSecurityService.
/// Strengthens coverage for data-handling reliability required by Google Play
/// Core App Quality and Data safety (local-only, encrypted, no residual plaintext).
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
  });

  tearDown(() async => db.close());

  group('Vault Edge Cases – Reliability & Data Safety', () {
    test('empty payload round-trips successfully', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );

      const id = 'progress/v1/srs/empty';
      await vault.putRecord(id, Uint8List(0));
      final retrieved = await vault.readRecord(id);
      expect(retrieved, isNotNull);
      expect(retrieved!.length, 0);
    });

    test('large payload (64 KiB) round-trips without corruption', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );

      const id = 'progress/v1/srs/large';
      final large = Uint8List(64 * 1024);
      for (var i = 0; i < large.length; i++) {
        large[i] = i & 0xFF;
      }
      await vault.putRecord(id, large);
      final retrieved = await vault.readRecord(id);
      expect(retrieved, large);
    });

    test('sequential overwrite preserves latest value', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );

      const id = 'progress/v1/srs/overwrite';
      await vault.putRecord(id, Uint8List.fromList([1]));
      await vault.putRecord(id, Uint8List.fromList([2, 3]));
      expect(await vault.readRecord(id), [2, 3]);
    });

    test('delete of non-existent record is a no-op', () async {
      final vault = UserVaultSecurityService(
        cipher: FakeCipher(),
        openVaultDatabase: () async => db,
      );

      await vault.deleteRecord('progress/v1/does-not-exist');
      expect(await vault.readRecord('progress/v1/does-not-exist'), isNull);
    });
  });
}
