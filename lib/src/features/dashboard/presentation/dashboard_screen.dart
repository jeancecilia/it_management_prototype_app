import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';

class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoDataProvider);
    final insightRange = demoState.insightRange;
    final entries = demoState.entries;
    final summary = _summaryMetrics(entries);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverList.list(
            children: [
              _GreetingHeader(profileName: demoState.profile.nickname),
              const SizedBox(height: 16),
              _TodaySummaryPills(),
              const SizedBox(height: 20),
              _QuickActions(),
              const SizedBox(height: 24),
              _SectionHeader(
                title: 'Deine Bereiche',
                subtitle: 'Aktuelle Statuskarten',
              ),
              const SizedBox(height: 12),
              _AreaGrid(summary: summary),
              const SizedBox(height: 24),
              _SectionHeader(
                title: 'Aktivitätstrend',
                subtitle: 'Zeitraum ${_labelForRange(insightRange)}',
                trailing: SegmentedButton<InsightRange>(
                  segments: const [
                    ButtonSegment(value: InsightRange.week, label: Text('7T')),
                    ButtonSegment(value: InsightRange.month, label: Text('30T')),
                    ButtonSegment(value: InsightRange.quarter, label: Text('90T')),
                  ],
                  selected: {insightRange},
                  showSelectedIcon: false,
                  onSelectionChanged: (value) {
                    ref.read(demoDataProvider.notifier).setInsightRange(value.first);
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: _ActivityChart(
                  entries: entries,
                  range: insightRange,
                ),
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                title: 'Routinen Highlights',
                subtitle: 'Konstanz sichert Fortschritt',
              ),
              const SizedBox(height: 12),
              _RoutineHighlightCards(routines: demoState.routines),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.profileName});

  final String profileName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hallo $profileName',
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Heute bewusst handeln, morgen profitieren', style: textTheme.bodyMedium),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              Text('Demo', style: textTheme.labelSmall),
              Text('Modus', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodaySummaryPills extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final pill in AppConstants.todaySummaryPills)
          Chip(
            label: Text(pill, style: textTheme.bodyMedium),
            avatar: const Icon(Icons.check_circle_outline, size: 18),
          ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _QuickActionButton(
          label: 'Eintrag',
          icon: Icons.add_circle_outline,
          color: colorScheme.primary,
          onTap: () => context.go('/app/tracking'),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          label: 'Routine',
          icon: Icons.play_arrow_rounded,
          color: colorScheme.secondary,
          onTap: () => context.go('/app/routines'),
        ),
        const SizedBox(width: 12),
        _QuickActionButton(
          label: 'Ziele',
          icon: Icons.flag_outlined,
          color: colorScheme.tertiary,
          onTap: () => context.go('/app/insights'),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.18),
          foregroundColor: color,
          minimumSize: const Size.fromHeight(60),
        ),
      ),
    );
  }
}

class _AreaGrid extends StatelessWidget {
  const _AreaGrid({required this.summary});

  final Map<TrackingCategory, _SummaryMetric> summary;

  @override
  Widget build(BuildContext context) {
    final cards = summary.entries.map((entry) {
      final metric = entry.value;
      return _AreaCard(
        label: AppConstants.trackingCategories[entry.key]!,
        primary: metric.primary,
        secondary: metric.secondary,
        trend: metric.trend,
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;
        return GridView.count(
          crossAxisCount: isWide ? 2 : 1,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: isWide ? 2.6 : 2,
          children: cards,
        );
      },
    );
  }
}

class _AreaCard extends StatelessWidget {
  const _AreaCard({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.trend,
  });

  final String label;
  final String primary;
  final String secondary;
  final double trend;

  @override
  Widget build(BuildContext context) {
    final trendColor = trend >= 0 ? Colors.tealAccent : Colors.orange;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text(primary, style: Theme.of(context).textTheme.headlineMedium),
            Text(secondary, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(trend >= 0 ? Icons.north_east : Icons.south_west, color: trendColor, size: 18),
                const SizedBox(width: 4),
                Text('${trend >= 0 ? '+' : ''}${trend.toStringAsFixed(1)} % vs. letzte Woche',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: trendColor)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle case final text?)
                Text(
                  text,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
            ],
          ),
        ),
        if (trailing case final trailingWidget?) trailingWidget,
      ],
    );
  }
}

class _RoutineHighlightCards extends StatelessWidget {
  const _RoutineHighlightCards({required this.routines});

  final List<RoutineModel> routines;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final routine in routines)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(routine.name, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(routine.description),
                        const SizedBox(height: 8),
                        Text('${routine.frequency} • ${routine.durationMinutes} min',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text('Streak', style: Theme.of(context).textTheme.labelMedium),
                      Text('${routine.streak} Tage',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.tealAccent)),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.entries, required this.range});

  final List<TrackingEntry> entries;
  final InsightRange range;

  @override
  Widget build(BuildContext context) {
    final spots = _spotsFor(entries, range);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(show: true, drawVerticalLine: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: _bottomTitle)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: Theme.of(context).colorScheme.primary,
                barWidth: 4,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                  Colors.transparent,
                ], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _bottomTitle(double value, TitleMeta meta) {
    final label = '${value.toInt()}d';
    return SideTitleWidget(
      axisSide: meta.axisSide,
      space: 8,
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  static List<FlSpot> _spotsFor(List<TrackingEntry> entries, InsightRange range) {
    final now = DateTime.now();
    final DateTime threshold;
    switch (range) {
      case InsightRange.week:
        threshold = now.subtract(const Duration(days: 7));
        break;
      case InsightRange.month:
        threshold = now.subtract(const Duration(days: 30));
        break;
      case InsightRange.quarter:
        threshold = now.subtract(const Duration(days: 90));
        break;
    }
    final filtered = entries
        .where((entry) => entry.category == TrackingCategory.activity && entry.timestamp.isAfter(threshold))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final spots = <FlSpot>[];
    for (var i = 0; i < filtered.length; i++) {
      final entry = filtered[i];
      final minutes = entry.metrics['minutes']?.toDouble() ?? 0;
      spots.add(FlSpot(i.toDouble(), minutes));
    }
    if (spots.isEmpty) {
      return [
        const FlSpot(0, 0),
        const FlSpot(1, 0),
      ];
    }
    return spots;
  }
}

String _labelForRange(InsightRange range) {
  switch (range) {
    case InsightRange.week:
      return '7 Tage';
    case InsightRange.month:
      return '30 Tage';
    case InsightRange.quarter:
      return '90 Tage';
  }
}

Map<TrackingCategory, _SummaryMetric> _summaryMetrics(List<TrackingEntry> entries) {
  final Map<TrackingCategory, List<TrackingEntry>> grouped = {};
  for (final entry in entries.take(40)) {
    grouped.putIfAbsent(entry.category, () => []).add(entry);
  }
  final random = Random();
  return grouped.map((key, value) {
    final primaryValue = value.first.metrics.entries.first;
    final secondaryValue = value.first.metrics.entries.skip(1).isNotEmpty ? value.first.metrics.entries.skip(1).first : primaryValue;
    final trend = random.nextDouble() * 8 - 2;
    return MapEntry(
      key,
      _SummaryMetric(
        primary: '${primaryValue.key}: ${primaryValue.value.toStringAsFixed(0)}',
        secondary: '${secondaryValue.key}: ${secondaryValue.value.toStringAsFixed(0)}',
        trend: trend,
      ),
    );
  });
}

class _SummaryMetric {
  _SummaryMetric({required this.primary, required this.secondary, required this.trend});

  final String primary;
  final String secondary;
  final double trend;
}
