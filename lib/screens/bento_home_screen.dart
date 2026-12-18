import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:deutsch_bilarabi/design_system/design_system.dart';
import 'package:deutsch_bilarabi/repositories/vocabulary_repository.dart';
import 'vocabulary_journal_screen.dart';
import 'focus_quiz_screen.dart';
import 'db_health_screen.dart';
import 'mastery_mosaic_screen.dart';
import 'wellbeing_sanctuary_screen.dart';

class BentoHomeScreen extends ConsumerWidget {
  const BentoHomeScreen({super.key});

  String getCircadianGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 12) {
      return 'صباح النقاء: ذهنك متقد وجاهز للاستيعاب العميق ☀️';
    } else if (hour >= 12 && hour < 18) {
      return 'مساء الاستقرار: إيقاع ثابت وتدفق معرفي هادئ 🌿';
    } else {
      return 'هدوء الليل: تثبيت عميق في الذاكرة طويلة المدى 🌙';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final VocabularyRepository repo = VocabularyRepository();

    final scaffoldGradient = isDark ? AppGradients.darkScaffold : AppGradients.lightScaffold;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: scaffoldGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header with semantics
                Semantics(
                  header: true,
                  label: 'Deutsch بالعربي - الشاشة الرئيسية',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deutsch بالعربي 🌿',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              getCircadianGreeting(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Semantics(
                            button: true,
                            label: 'تقرير الصحة التشخيصي',
                            child: IconButton(
                              icon: Icon(Icons.assessment_rounded, color: colorScheme.primary),
                              onPressed: () async {
                                final report = await repo.generateDiagnosticReport();
                                if (!context.mounted) return;
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    backgroundColor: colorScheme.surfaceContainer,
                                    title: Text(
                                      '📋 التقرير التشخيصي المحلي',
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    content: SelectableText(
                                      report,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(dialogContext),
                                        child: Text(
                                          'إغلاق',
                                          style: TextStyle(color: colorScheme.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              tooltip: 'تقرير الصحة التشخيصي',
                              style: IconButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: 'صحة البيانات المحلية',
                            child: IconButton(
                              icon: Icon(Icons.monitor_heart_rounded, color: colorScheme.tertiary),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const DbHealthScreen()),
                                );
                              },
                              tooltip: 'صحة البيانات المحلية',
                              style: IconButton.styleFrom(
                                minimumSize: const Size(48, 48),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        children: [
                          _BentoTile(
                            title: 'المفكرة الكونية',
                            subtitle: 'SM-2 ولغات متعددة',
                            icon: Icons.menu_book_rounded,
                            color: colorScheme.primary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const VocabularyJournalScreen()),
                              );
                            },
                          ),
                          _BentoTile(
                            title: 'استوديو التركيز',
                            subtitle: 'Pomodoro وفراغات سياقية',
                            icon: Icons.psychology_rounded,
                            color: colorScheme.secondary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const FocusQuizScreen()),
                              );
                            },
                          ),
                          _BentoTile(
                            title: 'فسيفساء الإنجاز',
                            subtitle: 'اليقين المعرفي الهادئ',
                            icon: Icons.local_florist_rounded,
                            color: colorScheme.tertiary,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const MasteryMosaicScreen()),
                              );
                            },
                          ),
                          _BentoTile(
                            title: 'مملكة الرفاهية',
                            subtitle: 'الاحتفاء الذاتي واللاتنافسية',
                            icon: Icons.spa_rounded,
                            color: colorScheme.primaryContainer,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const WellbeingSanctuaryScreen()),
                              );
                            },
                          ),
                        ].animate(interval: 80.ms).fadeIn(duration: 400.ms).scale(
                              begin: const Offset(0.95, 0.95),
                              end: const Offset(1.0, 1.0),
                              duration: 400.ms,
                              curve: Curves.easeOutCubic,
                            ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BentoTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _BentoTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        borderRadius: BorderRadius.circular(16),
        child: AppBaseGlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const Spacer(),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
