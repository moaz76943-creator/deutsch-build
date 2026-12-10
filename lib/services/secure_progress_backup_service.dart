import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Secure offline progress backup service.
///
/// Encrypts progress data with AES-GCM using a device-bound key stored in
/// flutter_secure_storage. Prevents modding, reverse engineering of progress,
/// and data theft. Fully offline, Play Store compliant.
///
/// Uses existing `cryptography` package for modern authenticated encryption.
///
/// Architecture considerations:
/// - Service layer, injectable via Riverpod.
/// - Call from settings UI after confirming SecurityGuard.isCompromised() == false
///   (via MethodChannel from native SecurityGuard.kt).
/// - Export produces a base64 string that can be saved via SAF / share intent
///   (no storage permission required).
///
/// Security measures:
/// - AES-GCM (authenticated encryption) — ciphertext + MAC.
/// - Device-bound master key in encrypted SharedPreferences (flutter_secure_storage).
/// - Optional future: user passphrase + PBKDF2 for cross-device transfer.
/// - Constant-time comparisons where applicable.
/// - Integrates with existing R8, signature verification, and Play Automatic Integrity Protection.
class SecureProgressBackupService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: true,
    ),
  );

  static const _keyAlias = 'progress_backup_master_key_v2';

  final Cipher _cipher = AesGcm.with256bits();

  /// Generate or retrieve device-bound 256-bit master key.
  Future<SecretKey> _getOrCreateMasterKey() async {
    final existing = await _storage.read(key: _keyAlias);
    if (existing != null) {
      return SecretKey(base64Decode(existing));
    }
    final keyBytes = await _cipher.newSecretKey();
    final encoded = base64Encode(await keyBytes.extractBytes());
    await _storage.write(key: _keyAlias, value: encoded);
    return keyBytes;
  }

  /// Export all progress keys from SharedPreferences as encrypted + authenticated blob.
  Future<String> exportProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs
        .getKeys()
        .where((k) =>
            k.startsWith('progress_') ||
            k.startsWith('srs_') ||
            k.startsWith('vocab_') ||
            k.startsWith('grammar_') ||
            k.startsWith('mastery_'))
        .toList();
    final data = <String, dynamic>{};
    for (final key in keys) {
      data[key] = prefs.get(key);
    }
    final jsonStr = jsonEncode({
      'version': 2,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    });

    final secretKey = await _getOrCreateMasterKey();
    final nonce = _cipher.newNonce();
    final plainBytes = utf8.encode(jsonStr);

    final secretBox = await _cipher.encrypt(
      plainBytes,
      secretKey: secretKey,
      nonce: nonce,
    );

    final payload = {
      'version': 2,
      'nonce': base64Encode(nonce),
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
      'algo': 'aes-gcm-256',
    };
    return base64Encode(utf8.encode(jsonEncode(payload)));
  }

  /// Import and restore progress. Verifies authentication tag first.
  Future<bool> importProgress(String backupBase64) async {
    try {
      final payloadJson =
          jsonDecode(utf8.decode(base64Decode(backupBase64))) as Map<String, dynamic>;
      if (payloadJson['algo'] != 'aes-gcm-256') return false;

      final nonce = base64Decode(payloadJson['nonce'] as String);
      final ciphertext = base64Decode(payloadJson['ciphertext'] as String);
      final macBytes = base64Decode(payloadJson['mac'] as String);

      final secretKey = await _getOrCreateMasterKey();
      final secretBox = SecretBox(
        ciphertext,
        nonce: nonce,
        mac: Mac(macBytes),
      );

      final plainBytes = await _cipher.decrypt(secretBox, secretKey: secretKey);
      final jsonStr = utf8.decode(plainBytes);
      final root = jsonDecode(jsonStr) as Map<String, dynamic>;
      final data = root['data'] as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();
      for (final entry in data.entries) {
        final value = entry.value;
        if (value is String) {
          await prefs.setString(entry.key, value);
        } else if (value is int) {
          await prefs.setInt(entry.key, value);
        } else if (value is bool) {
          await prefs.setBool(entry.key, value);
        } else if (value is double) {
          await prefs.setDouble(entry.key, value);
        } else if (value is List) {
          await prefs.setStringList(entry.key, value.cast<String>());
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
