import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adaptive_cognitive_engine.dart';
import 'cognitive_metric_record.dart';

/// Manages low-stress "Calm Review" sessions that adapt difficulty in real-time
/// based on the user's cognitive strain, keeping learning effective without burnout.
/// Fully offline, uses existing AdaptiveCognitiveEngine, and persists metrics locally
/// via the app's encrypted SQLite / SharedPreferences layer (inject repository).
class CalmReviewSessionManager {
  final AdaptiveCognitiveEngine _engine;
  final String? _targetLanguageCode;

  CalmReviewSessionManager({
    AdaptiveCognitiveEngine? engine,
    this._targetLanguageCode,
  }) : _engine = engine ?? AdaptiveCognitiveEngine.instance;

  /// Start a calm review session for a set of content keys.
  /// Returns a stream of adaptation decisions so the UI can adjust (simplify, deepen, maintain).
  Stream<AdaptationDecision> startSession(List<String> contentKeys) async* {
    // Observe initial state
    yield _engine.evaluateDetailedState(targetLanguageCode: _targetLanguageCode);

    // In real integration: load next item from content pipeline / SRS based on decision
    // For now, yield periodic re-evaluations as the UI feeds metrics
  }

  /// Record a user response and immediately get the updated adaptation decision.
  /// Call this from the review card UI after each answer.
  AdaptationDecision recordResponse({
    required String contentKey,
    required Duration responseLatency,
    required bool isCorrect,
    int hesitationTaps = 0,
    bool isCefrVerified = false,
    double reviewDifficulty = 0.0,
  }) {
    final record = CognitiveMetricRecord(
      sessionEventId: DateTime.now().millisecondsSinceEpoch.toString(),
      contentKey: contentKey,
      responseLatency: responseLatency,
      hesitationTaps: hesitationTaps,
      isCorrect: isCorrect,
      recordedAt: DateTime.now().toUtc(),
      targetLanguageCode: _targetLanguageCode,
      isCefrVerified: isCefrVerified,
      reviewDifficulty: reviewDifficulty,
    );

    _engine.observe(record);

    // Optional: persist the record to encrypted local DB (sqflite_sqlcipher)
    // _persistenceRepository.saveMetric(record);

    return _engine.evaluateDetailedState(targetLanguageCode: _targetLanguageCode);
  }

  /// Clear session metrics (e.g. on exit or daily reset)
  void endSession() {
    _engine.clearSession(targetLanguageCode: _targetLanguageCode);
  }

  AdaptationDecision get currentDecision =>
      _engine.evaluateDetailedState(targetLanguageCode: _targetLanguageCode);
}

/// Riverpod provider for easy injection in UI.
/// Architecture: pure Dart core, no platform dependencies — fast to develop & test.
final calmReviewSessionManagerProvider = Provider.family<CalmReviewSessionManager, String?>(
  (ref, languageCode) => CalmReviewSessionManager(targetLanguageCode: languageCode),
);

/// Example usage in a review screen:
/// final manager = ref.watch(calmReviewSessionManagerProvider(currentLanguage));
/// final decision = manager.recordResponse(...);
/// switch (decision.action) {
///   case AdaptationAction.reduceExtraneousLoad:
///     // Show simpler cards, hide advanced grammar notes, increase rest time
///   case AdaptationAction.deepenLinguisticChallenge:
///     // Show gender/case explanations, harder plurals, example sentences
///   case AdaptationAction.maintainFlow:
///     // Standard SRS card
/// }
