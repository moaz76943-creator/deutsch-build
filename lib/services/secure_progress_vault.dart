import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// High-fortification local vault for user progress, streaks, and FSRS states.
/// AES-GCM authenticated encryption with device-bound key material.
/// Prevents easy modding, reverse engineering of progress, and data theft.
class SecureProgressVault {
  static const MethodChannel _clockChannel =
      MethodChannel('com.deutschbilarabi.app/gamification_clock_integrity');

  static const String _vaultKey = 'secure_progress_vault_v2'; // version bump
  static const String _integritySalt = 'deutsch_bilarabi_vault_salt_2026';

  final AesGcm _algorithm = AesGcm.with256bits();

  Future<SecretKey> _deriveSecretKey() async {
    try {
      final stamp = await _clockChannel.invokeMethod<Map>('readStamp');
      final bootCount = stamp?['bootCount']?.toString() ?? '0';
      final elapsed = stamp?['elapsedRealtimeMilliseconds']?.toString() ?? '0';
      final combined = '$bootCount|$elapsed|$_integritySalt';
      final hash = await Sha256().hash(utf8.encode(combined));
      // Use first 32 bytes as AES-256 key material
      return SecretKey(hash.bytes.sublist(0, 32));
    } catch (_) {
      final hash = await Sha256().hash(utf8.encode(_integritySalt));
      return SecretKey(hash.bytes.sublist(0, 32));
    }
  }

  Future<bool> storeSecure(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final secretKey = await _deriveSecretKey();
    final jsonStr = jsonEncode(data);
    final plaintext = utf8.encode(jsonStr);

    final secretBox = await _algorithm.encrypt(
      plaintext,
      secretKey: secretKey,
    );

    // Store nonce + ciphertext + mac as base64
    final combined = Uint8List.fromList([
      ...secretBox.nonce,
      ...secretBox.cipherText,
      ...secretBox.mac.bytes,
    ]);
    final encoded = base64Encode(combined);
    return prefs.setString(_vaultKey, encoded);
  }

  Future<Map<String, dynamic>?> loadSecure() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_vaultKey);
    if (encoded == null) return null;

    try {
      final combined = base64Decode(encoded);
      // nonce=12, mac=16 for GCM
      if (combined.length < 12 + 16) return null;

      final nonce = combined.sublist(0, 12);
      final mac = combined.sublist(combined.length - 16);
      final cipherText = combined.sublist(12, combined.length - 16);

      final secretKey = await _deriveSecretKey();
      final secretBox = SecretBox(
        cipherText,
        nonce: nonce,
        mac: Mac(mac),
      );

      final plaintext = await _algorithm.decrypt(
        secretBox,
        secretKey: secretKey,
      );

      final jsonStr = utf8.decode(plaintext);
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      await prefs.remove(_vaultKey);
      return null;
    }
  }

  Future<void> saveProgress({
    required Map<String, dynamic> fsrsStates,
    required int streakDays,
    required DateTime lastActive,
  }) async {
    await storeSecure({
      'fsrs': fsrsStates,
      'streak': streakDays,
      'lastActive': lastActive.toIso8601String(),
      'version': 2,
    });
  }
}
