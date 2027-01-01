/// Clean Architecture Feature Module Template
/// 
/// Use this as a starting point for new features to keep modularization clean,
/// development fast, and testing easy. Follows domain → data → presentation
/// with Riverpod for DI (no service locator).
/// 
/// Security: All data access stays local/offline. No network in domain.
/// Performance: Prefer OptimizedListView in presentation lists.

// ---------- DOMAIN LAYER (pure Dart, no Flutter) ----------
abstract class VocabularyRepository {
  Future<List<VocabularyItem>> getMasteredItems();
  Future<void> markMastered(String id);
}

class VocabularyItem {
  final String id;
  final String word;
  final String translation;
  VocabularyItem({required this.id, required this.word, required this.translation});
}

// ---------- DATA LAYER (implements domain) ----------
class LocalVocabularyRepository implements VocabularyRepository {
  // Inject SharedPreferences / SQLite via constructor or provider override
  @override
  Future<List<VocabularyItem>> getMasteredItems() async {
    // Implementation using local storage only
    return [];
  }

  @override
  Future<void> markMastered(String id) async {
    // Local write with encryption if sensitive
  }
}

// ---------- PRESENTATION (Riverpod Notifier = ViewModel) ----------
import 'package:flutter_riverpod/flutter_riverpod.dart';

final vocabularyRepositoryProvider = Provider<VocabularyRepository>((ref) {
  // Override in ProviderScope or tests with real/local impl
  throw UnimplementedError('Provide concrete repository');
});

class VocabularyNotifier extends AsyncNotifier<List<VocabularyItem>> {
  @override
  Future<List<VocabularyItem>> build() async {
    final repo = ref.read(vocabularyRepositoryProvider);
    return repo.getMasteredItems();
  }

  Future<void> markMastered(String id) async {
    final repo = ref.read(vocabularyRepositoryProvider);
    await repo.markMastered(id);
    ref.invalidateSelf(); // refresh
  }
}

final vocabularyNotifierProvider =
    AsyncNotifierProvider<VocabularyNotifier, List<VocabularyItem>>(VocabularyNotifier.new);

// ---------- UI (uses OptimizedListView) ----------
// In a screen:
// final items = ref.watch(vocabularyNotifierProvider);
// OptimizedListView(
//   itemCount: items.value?.length ?? 0,
//   itemBuilder: (context, i) => VocabularyCard(item: items.value![i]),
// )
