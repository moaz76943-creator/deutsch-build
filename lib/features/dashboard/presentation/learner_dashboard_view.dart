import 'package:flutter/material.dart';

import '../../../design_system/app_colors.dart';
import '../../../design_system/app_glass_card.dart';
import '../../../design_system/app_typography.dart';
import '../../../domain/adaptive_agent/adaptive_srs_agent.dart';

class LearnerDashboardView extends StatelessWidget {
  const LearnerDashboardView({
    required this.analytics,
    this.languageCode = 'ar',
    this.onStartQuickReview,
    super.key,
  });

  final LearnerDashboardAnalytics analytics;
  final String languageCode;
  final ValueChanged<List<String>>? onStartQuickReview;

  @override
  Widget build(BuildContext context) {
    final strings = _DashboardStrings.forLanguageCode(languageCode);
    final direction = AppTextDirection.forLanguageCode(languageCode);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: direction,
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: AppBar(
          title: Text(strings.dashboardTitle),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth >= 720 ? 28.0 : 16.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AnimatedEntrance(
                      delay: 0,
                      child: _Header(
                        analytics: analytics,
                        strings: strings,
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _AnimatedEntrance(
                      delay: 80,
                      child: _StatsGrid(
                        analytics: analytics,
                        strings: strings,
                        availableWidth: constraints.maxWidth - (horizontal * 2),
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _AnimatedEntrance(
                      delay: 160,
                      child: _ProgressCard(
                        analytics: analytics,
                        strings: strings,
                        colorScheme: colorScheme,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _AnimatedEntrance(
                      delay: 240,
                      child: _ErrorBankCard(
                        analytics: analytics,
                        strings: strings,
                        colorScheme: colorScheme,
                        onStartQuickReview: onStartQuickReview,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AnimatedEntrance extends StatelessWidget {
  const _AnimatedEntrance({
    required this.delay,
    required this.child,
  });

  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.analytics,
    required this.strings,
    required this.colorScheme,
  });

  final LearnerDashboardAnalytics analytics;
  final _DashboardStrings strings;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final subtitle = analytics.dailyReview.isEmpty
        ? strings.noDueItems
        : strings.dueItems(analytics.dailyReview.length);

    return Semantics(
      container: true,
      label: '${strings.progressTitle}. $subtitle',
      child: AppGlassCard(
        glowColor: colorScheme.primary,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colorScheme.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.insights_rounded,
                color: colorScheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.progressTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.analytics,
    required this.strings,
    required this.availableWidth,
    required this.colorScheme,
  });

  final LearnerDashboardAnalytics analytics;
  final _DashboardStrings strings;
  final double availableWidth;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    const gap = 12.0;
    final columns = availableWidth >= 840 ? 4 : 2;
    final width = (availableWidth - gap * (columns - 1)) / columns;
    final items = <_StatData>[
      _StatData(
        label: strings.retention,
        value: '${(analytics.retentionRate * 100).round()}%',
        icon: Icons.memory_rounded,
        accent: colorScheme.secondary,
      ),
      _StatData(
        label: strings.masteredWords,
        value: '${analytics.masteredWords}',
        icon: Icons.verified_rounded,
        accent: colorScheme.tertiary,
      ),
      _StatData(
        label: strings.streakDays,
        value: '${analytics.currentStreakDays}',
        icon: Icons.local_fire_department_rounded,
        accent: colorScheme.error,
      ),
      _StatData(
        label: strings.progressBand,
        value: analytics.progressBand,
        icon: Icons.route_rounded,
        accent: colorScheme.primary,
      ),
    ];

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final item in items)
          SizedBox(
            width: width,
            child: Semantics(
              label: '${item.label}: ${item.value}',
              child: AppGlassCard(
                glowColor: item.accent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.icon, color: item.accent),
                    const SizedBox(height: 14),
                    Text(
                      item.value,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.analytics,
    required this.strings,
    required this.colorScheme,
  });

  final LearnerDashboardAnalytics analytics;
  final _DashboardStrings strings;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final percent = (analytics.a1ToB1Progress * 100).round();
    final summary = strings.progressSummary(
      analytics.progressBand,
      analytics.trackedItems,
      (analytics.masteryIndex * 100).round(),
    );

    return Semantics(
      container: true,
      label: '${strings.curriculumProgress}: $percent percent. $summary',
      child: AppGlassCard(
        glowColor: colorScheme.tertiary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.curriculumProgress,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                  ),
                ),
                Text(
                  '$percent%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colorScheme.tertiary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: analytics.a1ToB1Progress),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(colorScheme.tertiary),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Text(
              summary,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBankCard extends StatelessWidget {
  const _ErrorBankCard({
    required this.analytics,
    required this.strings,
    required this.colorScheme,
    required this.onStartQuickReview,
  });

  final LearnerDashboardAnalytics analytics;
  final _DashboardStrings strings;
  final ColorScheme colorScheme;
  final ValueChanged<List<String>>? onStartQuickReview;

  @override
  Widget build(BuildContext context) {
    final queue = analytics.dailyReview;
    final ids = queue.map((item) => item.itemId).toList(growable: false);
    final note = queue.isEmpty ? strings.noStrugglingWords : strings.priorityNote;

    return Semantics(
      container: true,
      label: '${strings.errorBank}. $note',
      child: AppGlassCard(
        glowColor: colorScheme.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.errorBank,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            if (queue.isNotEmpty) ...[
              const SizedBox(height: 14),
              for (final item in queue.take(5)) ...[
                _ReviewRow(
                  item: item,
                  strings: strings,
                  colorScheme: colorScheme,
                  onTap: onStartQuickReview == null
                      ? null
                      : () => onStartQuickReview!([item.itemId]),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 4),
              Semantics(
                button: true,
                label: strings.quickReview,
                child: FilledButton.icon(
                  onPressed: onStartQuickReview == null
                      ? null
                      : () => onStartQuickReview!(ids),
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text(strings.quickReview),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.item,
    required this.strings,
    required this.colorScheme,
    this.onTap,
  });

  final AdaptiveReviewItem item;
  final _DashboardStrings strings;
  final ColorScheme colorScheme;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final priority = item.priority.round();
    final label = strings.reviewRow(priority, item.reviewIntervalDays);

    return Semantics(
      button: onTap != null,
      label: '${item.displayLabel}. $label',
      child: AppGlassCard(
        onTap: onTap,
        blur: 10,
        opacity: .08,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_forward_rounded,
                color: colorScheme.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

final class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });
}

final class _DashboardStrings {
  final String dashboardTitle;
  final String progressTitle;
  final String noDueItems;
  final String retention;
  final String masteredWords;
  final String streakDays;
  final String progressBand;
  final String curriculumProgress;
  final String errorBank;
  final String noStrugglingWords;
  final String priorityNote;
  final String quickReview;
  final String Function(int) dueItems;
  final String Function(String, int, int) progressSummary;
  final String Function(int, int) reviewRow;

  const _DashboardStrings({
    required this.dashboardTitle,
    required this.progressTitle,
    required this.noDueItems,
    required this.retention,
    required this.masteredWords,
    required this.streakDays,
    required this.progressBand,
    required this.curriculumProgress,
    required this.errorBank,
    required this.noStrugglingWords,
    required this.priorityNote,
    required this.quickReview,
    required this.dueItems,
    required this.progressSummary,
    required this.reviewRow,
  });

  static _DashboardStrings forLanguageCode(String languageCode) {
    final code = languageCode.trim().toLowerCase().split(RegExp('[-_]')).first;
    if (code == 'ar') return _arabic;
    if (code == 'de') return _german;
    return _english;
  }

  static final _arabic = _DashboardStrings(
    dashboardTitle: 'لوحة المتعلم',
    progressTitle: 'لوحة تقدّمك',
    noDueItems: 'لا توجد عناصر متعثرة مستحقة الآن.',
    retention: 'معدل الاحتفاظ',
    masteredWords: 'الكلمات المتقنة',
    streakDays: 'أيام السلسلة',
    progressBand: 'نطاق المنهج',
    curriculumProgress: 'تغطية المنهج من A1 إلى B1',
    errorBank: 'بنك الأخطاء',
    noStrugglingWords: 'لا توجد كلمات متعثرة مستحقة اليوم.',
    priorityNote: 'مرتبة حسب الأولوية من العناصر المستحقة اليوم فقط.',
    quickReview: 'ابدأ مراجعة سريعة',
    dueItems: (count) => 'لديك $count عناصر ذات أولوية للمراجعة اليوم.',
    progressSummary: (band, tracked, mastery) =>
        'نطاق المنهج الحالي: $band · $tracked عنصرًا متابعًا · مؤشر الإتقان $mastery%',
    reviewRow: (priority, interval) =>
        'أولوية $priority · الفاصل التالي بعد المراجعة: $interval يوم',
  );

  static final _german = _DashboardStrings(
    dashboardTitle: 'Lernübersicht',
    progressTitle: 'Dein Lernfortschritt',
    noDueItems: 'Heute sind keine schwierigen Elemente fällig.',
    retention: 'Behaltensrate',
    masteredWords: 'Gemeisterte Wörter',
    streakDays: 'Lerntage',
    progressBand: 'Curriculum-Band',
    curriculumProgress: 'Curriculum-Abdeckung A1 bis B1',
    errorBank: 'Fehlerbank',
    noStrugglingWords: 'Heute sind keine schwierigen Wörter fällig.',
    priorityNote: 'Nur heute fällige Elemente, nach Priorität sortiert.',
    quickReview: 'Schnellwiederholung starten',
    dueItems: (count) => '$count priorisierte Elemente sind heute fällig.',
    progressSummary: (band, tracked, mastery) =>
        'Aktuelles Curriculum-Band: $band · $tracked Elemente verfolgt · Beherrschung $mastery%',
    reviewRow: (priority, interval) =>
        'Priorität $priority · nächstes Intervall nach Review: $interval Tage',
  );

  static final _english = _DashboardStrings(
    dashboardTitle: 'Learner dashboard',
    progressTitle: 'Your learning progress',
    noDueItems: 'No struggling items are due now.',
    retention: 'Retention rate',
    masteredWords: 'Mastered words',
    streakDays: 'Streak days',
    progressBand: 'Curriculum band',
    curriculumProgress: 'A1 to B1 curriculum coverage',
    errorBank: 'Error bank',
    noStrugglingWords: 'No struggling words are due today.',
    priorityNote: 'Only items due today, ordered by priority.',
    quickReview: 'Start quick review',
    dueItems: (count) => '$count priority items are due for review today.',
    progressSummary: (band, tracked, mastery) =>
        'Current curriculum band: $band · $tracked tracked items · mastery index $mastery%',
    reviewRow: (priority, interval) =>
        'Priority $priority · next interval after review: $interval days',
  );
}
