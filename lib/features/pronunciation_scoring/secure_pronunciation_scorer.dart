/// Secure Offline Pronunciation Scoring
///
/// On-device pronunciation feedback using local audio comparison.
/// Requires IntegrityGuard before scoring to prevent modding of XP/progress.
/// Uses encrypted storage for results. Fully offline, Play compliant.
library;

import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/security/integrity_guard.dart';

class SecurePronunciationScorer {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// Score user pronunciation against reference (local audio bytes).
  /// Returns score 0-100. Requires app integrity.
  static Future<int> scorePronunciation({
    required Uint8List userAudio,
    required Uint8List referenceAudio,
    required String wordId,
  }) async {
    // High fortification: require integrity
    await IntegrityGuard.requireIntegrityOrThrow();

    // Simple offline scoring: MFCC or spectral comparison placeholder
    // In production, integrate TFLite model for phoneme scoring
    final double similarity = _computeSimilarity(userAudio, referenceAudio);
    final int score = (similarity * 100).round().clamp(0, 100);

    // Persist encrypted
    await _storage.write(
      key: 'pron_score_$wordId',
      value: '$score|${DateTime.now().toUtc().toIso8601String()}',
    );

    return score;
  }

  static double _computeSimilarity(Uint8List a, Uint8List b) {
    // Placeholder: real impl would use audio feature extraction
    if (a.isEmpty || b.isEmpty) return 0.0;
    final int minLen = a.length < b.length ? a.length : b.length;
    int matches = 0;
    for (int i = 0; i < minLen; i++) {
      if ((a[i] - b[i]).abs() < 10) matches++;
    }
    return matches / minLen;
  }

  static Future<String?> getLastScore(String wordId) async {
    return _storage.read(key: 'pron_score_$wordId');
  }
}
