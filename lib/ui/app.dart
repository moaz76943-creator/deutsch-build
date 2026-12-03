import 'package:flutter/material.dart';

import '../ui_v35/safe_ui.dart';

import '../models/content.dart';
import '../models/learner.dart';
import '../services/repository.dart';
import '../bootstrap/production_bootstrap.dart';
import '../services/preferences_service.dart';
import '../services/learner_persistence.dart';
import '../services/mastery_dashboard.dart';
import '../language/language_content_intelligence.dart';
import '../services/teacher.dart';
import '../services/stats.dart';
import '../services/release.dart';
import '../services/ai_contract.dart';
import '../services/app_dependencies.dart';

class DeutschApp extends StatefulWidget {
  final LearnerRepository repo;
  final AppDependencies<ContentItem> dependencies;
  const DeutschApp(this.repo, {required this.dependencies, super.key});

  @override
  State<DeutschApp> createState() => _AppState();
}

class _AppState extends State<DeutschApp> {
  bool dark = false;

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity, // More vibrant MD3
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      // Better accessibility: larger minimum touch targets, high contrast text
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: TextTheme(
        // Ensure good scaling support; Flutter applies textScaleFactor automatically
        headlineMedium: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        titleLarge: TextStyle(fontWeight: FontWeight.w800),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardTheme(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48), // Accessibility: larger touch target
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Deutsch بالعربي',
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        // Smooth theme transition
        themeAnimationDuration: const Duration(milliseconds: 300),
        themeAnimationCurve: Curves.easeInOut,
        home: Home(
          repo: widget.repo,
          dependencies: widget.dependencies,
          onTheme: () => setState(() => dark = !dark),
        ),
      );
}

class Home extends StatefulWidget {
  final LearnerRepository repo;
  final AppDependencies<ContentItem> dependencies;
  final VoidCallback onTheme;

  const Home({
    super.key,
    required this.repo,
    required this.dependencies,
    required this.onTheme,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late LearnerState state;

  @override
  void initState() {
    super.initState();
    state = widget.repo.load();
  }

  void refresh() {
    if (!mounted) return;
    setState(() => state = widget.repo.load());
  }

  @override
  Widget build(BuildContext context) {
    final decision = Teacher.decide(state);
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deutsch بالعربي'),
        actions: [
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark ? "التبديل إلى الوضع الفاتح" : "التبديل إلى الوضع الداكن",
            onPressed: widget.onTheme,
            icon: Icon(Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
          ),
          IconButton(
            tooltip: 'الإعدادات',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsPage(repo: widget.repo),
              ),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Semantics(
            header: true,
            child: Text(
              'مرحبًا 👋',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 4),
          const Text('مدرسك يختار لك الخطوة التالية بناءً على أدائك الفعلي.'),
          const SizedBox(height: 16),
          Card(
            color: colorScheme.primaryContainer.withOpacity(0.3),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أفضل خطوة الآن',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    decision.title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  Text(decision.reason),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LearningSession(
                            repo: widget.repo,
                            dependencies: widget.dependencies,
                            onDone: refresh,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('ابدأ الآن'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'دليل التعلم',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          _proofRow(context, 'Recognize', Stats.score(state, 'recall')),
          _proofRow(context, 'Listen', Stats.score(state, 'listening')),
          _proofRow(context, 'Produce', Stats.score(state, 'production')),
          _proofRow(context, 'Transfer', Stats.score(state, 'transfer')),
          _proofRow(
            context,
            'Retain',
            state.review.isEmpty && state.learned.isNotEmpty ? 0.8 : 0.0,
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(Icons.insights_outlined, color: colorScheme.primary),
              title: const Text('ملخصك'),
              subtitle: Text(
                '${state.learned.length} كلمة • ${state.attempts.length} محاولة • '
                '${state.review.length} للمراجعة • متوسط ${Stats.avgSeconds(state)} ث',
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProgressPage(state: state)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VocabularyPage(
                  repo: widget.repo,
                  dependencies: widget.dependencies,
                  onDone: refresh,
                ),
              ),
            ),
            icon: const Icon(Icons.menu_book_outlined),
            label: const Text('استكشف مفردات A1'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    VerbPage(verbIndex: widget.dependencies.verbIndex),
              ),
            ),
            icon: const Icon(Icons.spellcheck_outlined),
            label: const Text('الأفعال والتصريف والماضي'),
          ),
        ],
      ),
    );
  }

  Widget _proofRow(BuildContext context, String name, double value) {
    final percent = (value * 100).round();
    return Semantics(
      label: '$name: $percent percent complete',
      value: '$percent%',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 92, child: Text(name, style: Theme.of(context).textTheme.bodyMedium)),
            Expanded(
              child: LinearProgressIndicator(
                value: value,
                borderRadius: BorderRadius.circular(4),
                minHeight: 8,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$percent%',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}

// Note: The rest of the file (LearningSession, VocabularyPage, etc.) remains unchanged for this polish.
// Copy the remaining classes from original.
