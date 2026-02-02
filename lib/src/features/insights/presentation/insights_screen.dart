import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/constants/app_strings.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';
import 'package:it_management_prototype_app/src/widgets/state_widgets.dart';

class InsightsScreen extends HookConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(demoDataProvider);
    final range = state.insightRange;
    final insights = state.insights;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            sliver: SliverList.list(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.insightsTitle, style: Theme.of(context).textTheme.headlineSmall),
                    SegmentedButton<InsightRange>(
                      segments: const [
                        ButtonSegment(value: InsightRange.week, label: Text('7T')),
                        ButtonSegment(value: InsightRange.month, label: Text('30T')),
                        ButtonSegment(value: InsightRange.quarter, label: Text('90T')),
                      ],
                      showSelectedIcon: false,
                      selected: {range},
                      onSelectionChanged: (value) =>
                          ref.read(demoDataProvider.notifier).setInsightRange(value.first),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (insights.isEmpty)
                  const EmptyState(
                    title: AppStrings.insightsEmpty,
                  )
                else ...[
                  for (final insight in insights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _InsightCard(insight: insight),
                    ),
                ],
                const SizedBox(height: 8),
                Text('Trends', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _TrendSection(entries: state.entries, range: range),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});

  final InsightModel insight;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(insight.icon, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(insight.title, style: Theme.of(context).textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(insight.description),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(insight.highlight, style: Theme.of(context).textTheme.labelLarge),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendSection extends StatelessWidget {
  const _TrendSection({required this.entries, required this.range});

  final List<TrackingEntry> entries;
  final InsightRange range;

  @override
  Widget build(BuildContext context) {
    final charts = [
      _TrendConfig(title: 'Aktivität', category: TrackingCategory.activity, color: Colors.teal),
      _TrendConfig(title: 'Schlaf', category: TrackingCategory.sleep, color: Colors.indigo),
      _TrendConfig(title: 'Wohlbefinden', category: TrackingCategory.wellbeing, color: Colors.orange),
    ];

    return Column(
      children: [
        for (final config in charts)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _TrendCard(config: config, entries: entries, range: range),
          ),
      ],
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.config, required this.entries, required this.range});

  final _TrendConfig config;
  final List<TrackingEntry> entries;
  final InsightRange range;

  @override
  Widget build(BuildContext context) {
    final points = _mapEntries(entries, config.category, range);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(config.title, style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text('${points.isNotEmpty ? points.last.y.toStringAsFixed(1) : 0}')
              ],
            ),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: config.color,
                      barWidth: 4,
                      spots: points.isEmpty ? [const FlSpot(0, 0), const FlSpot(1, 0)] : points,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: config.color.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<FlSpot> _mapEntries(
    List<TrackingEntry> source,
    TrackingCategory category,
    InsightRange range,
  ) {
    final now = DateTime.now();
    final threshold = switch (range) {
      InsightRange.week => now.subtract(const Duration(days: 7)),
      InsightRange.month => now.subtract(const Duration(days: 30)),
      InsightRange.quarter => now.subtract(const Duration(days: 90)),
    };
    final filtered = source
        .where((entry) => entry.category == category && entry.timestamp.isAfter(threshold))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return [
      for (var index = 0; index < filtered.length; index++)
        FlSpot(index.toDouble(), filtered[index].metrics.values.first.toDouble()),
    ];
  }
}

class _TrendConfig {
  const _TrendConfig({
    required this.title,
    required this.category,
    required this.color,
  });

  final String title;
  final TrackingCategory category;
  final Color color;
}
