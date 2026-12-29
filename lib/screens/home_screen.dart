import 'package:deutsch_bilarabi/design_system/app_base_cards.dart' hide AppBaseGlassCard;
import 'package:flutter/material.dart';
import 'package:deutsch_bilarabi/features/explore/presentation/section_explorer_screen.dart';
import 'package:deutsch_bilarabi/design_system/design_system.dart';
import 'package:deutsch_bilarabi/services/database_service.dart';
import 'package:deutsch_bilarabi/core/performance/optimized_list_view.dart';
import 'flashcards_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.onNavigateToUnits, super.key});
  final VoidCallback onNavigateToUnits;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _learnedWordsCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final db = await DatabaseService.instance.progressDb;
      final result =
          await db.query('srs_progress', columns: ['COUNT(*) as count']);
      final count = (result.first['count'] as int?) ?? 0;

      if (mounted) {
        setState(() {
          _learnedWordsCount = count;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final items = <Widget>[
      // Header with Semantics for TalkBack
      Semantics(
        header: true,
        label: 'مرحباً بك، مستوى A1',
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 24,
              backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.3),
              child: Icon(Icons.person_rounded, color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'أهلاً بك يا بطل! 🇩🇪',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  _isLoading
                      ? SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.primary,
                          ),
                        )
                      : Text(
                          'مستوى A1 • $_learnedWordsCount كلمة قيد التعلم',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                ],
              ),
            ),
            Semantics(
              label: 'تحدي المتابعة 5 أيام',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.local_fire_department_rounded,
                        color: colorScheme.onSecondaryContainer, size: 20),
                    const SizedBox(width: 4),
                    Text('5 أيام',
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      // Hero card - theme aware
      Semantics(
        button: true,
        label: 'مسار اليوم التعليمي، متابعة الدرس',
        child: AppBaseGlassCard(
          gradient: isDark ? AppGradients.heroSunset : AppGradients.lightHero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'مسار اليوم التعليمي',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: isDark ? Colors.white : colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'الوحدة 1: أدوات التعريف der, die, das وتصريف الأفعال الأساسية.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? Colors.white.withValues(alpha: 0.9) : colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: widget.onNavigateToUnits,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 48),
                  backgroundColor: isDark ? Colors.white : colorScheme.primary,
                  foregroundColor: isDark ? const Color(0xFF0B1F4D) : colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('متابعة الدرس الحالي'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'أدوات التدريب السريعة',
        style: theme.textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      // Responsive feature cards
      LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 500;
          final cards = [
            Expanded(
              child: Semantics(
                button: true,
                label: 'البطاقات، تثبيت بالـ SRS',
                child: AppFeatureCard(
                  title: 'البطاقات',
                  subtitle: 'تثبيت بالـ SRS',
                  icon: Icons.style_rounded,
                  gradient: AppGradients.purpleCard,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FlashcardsScreen()),
                    ).then((_) => _loadStats());
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                button: true,
                label: 'القواعد، شروحات A1',
                child: AppFeatureCard(
                  title: 'القواعد',
                  subtitle: 'شروحات A1',
                  icon: Icons.menu_book_rounded,
                  gradient: AppGradients.blueCard,
                  onTap: () {},
                ),
              ),
            ),
          ];
          return isWide
              ? Row(children: cards)
              : Column(
                  children: [
                    cards[0],
                    const SizedBox(height: 12),
                    cards[2],
                  ],
                );
        },
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppGradients.darkScaffold : AppGradients.lightScaffold,
      ),
      child: SafeArea(
        child: OptimizedListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          // Slightly higher cacheExtent for the denser home hero + cards layout
          cacheExtent: 400,
          itemCount: items.length,
          itemBuilder: (context, index) => items[index],
        ),
      ),
    );
  }
}
