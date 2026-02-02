import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';

class TrackingScreen extends HookConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = useState(TrackingCategory.activity);

    return DefaultTabController(
      initialIndex: category.value.index,
      length: TrackingCategory.values.length,
      child: Scaffold(
        appBar: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          onTap: (index) => category.value = TrackingCategory.values[index],
          tabs: [
            for (final entry in AppConstants.trackingCategories.entries)
              Tab(text: entry.value),
          ],
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final cat in TrackingCategory.values)
              _TrackingCategoryView(
                category: cat,
                selected: category.value,
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showExportDialog(context),
          icon: const Icon(Icons.download_rounded),
          label: const Text('Export UI'),
        ),
      ),
    );
  }
}

class _TrackingCategoryView extends HookConsumerWidget {
  const _TrackingCategoryView({required this.category, required this.selected});

  final TrackingCategory category;
  final TrackingCategory selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(demoDataProvider.notifier);
    final entries = ref.watch(
      demoDataProvider.select(
        (state) => state.entries.where((entry) => entry.category == category).take(20).toList(),
      ),
    );

    final metricDefinitions = _metricDefinitions(category);
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final noteController = useTextEditingController();
    final metricControllers = useMemoized(
      () => {
        for (final metric in metricDefinitions)
          metric.key: TextEditingController(text: metric.initialValue)
      },
      [category],
    );

    useEffect(() {
      return () {
        for (final controller in metricControllers.values) {
          controller.dispose();
        }
        noteController.dispose();
      };
    }, [category]);

    void submit() {
      if (formKey.currentState?.validate() ?? false) {
        final metrics = <String, num>{
          for (final metric in metricDefinitions)
            metric.key: num.parse(metricControllers[metric.key]!.text),
        };
        notifier.addTrackingEntry(
          category: category,
          metrics: metrics,
          note: noteController.text.isEmpty ? null : noteController.text,
        );
        for (final controller in metricControllers.values) {
          controller.clear();
        }
        noteController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppConstants.trackingCategories[category]} gespeichert')),
        );
      }
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Manuelle Erfassung',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text('Pflichtfelder: Alle Metriken müssen ausgefüllt werden. Wertebereiche siehe Platzhalter.'),
          const SizedBox(height: 16),
          Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final metric in metricDefinitions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: metricControllers[metric.key],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: metric.label,
                        hintText: metric.hint,
                        suffixText: metric.unit,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Pflichtfeld';
                        }
                        final parsed = num.tryParse(value);
                        if (parsed == null) {
                          return 'Bitte Zahl eingeben';
                        }
                        if (parsed < metric.min || parsed > metric.max) {
                          return 'Erlaubt: ${metric.min}-${metric.max}${metric.unit ?? ''}';
                        }
                        return null;
                      },
                    ),
                  ),
                TextFormField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Notiz (optional)',
                  ),
                  minLines: 2,
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: submit,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Speichern'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Letzte Einträge', style: Theme.of(context).textTheme.titleLarge),
              TextButton.icon(
                onPressed: () => notifier.resetDemoData(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Dummy neu füllen'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            const Text('Noch keine Einträge vorhanden')
          else
            ...entries.map(
              (entry) => Card(
                child: ListTile(
                  title: Text('${entry.metrics.entries.first.key}: ${entry.metrics.entries.first.value}'),
                  subtitle: Text(entry.note ?? 'Keine Notiz'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Bearbeiten',
                        onPressed: () => _showEditDialog(context, notifier, entry, metricDefinitions),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Löschen',
                        onPressed: () => notifier.deleteTrackingEntry(entry.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _showEditDialog(
  BuildContext context,
  DemoDataNotifier notifier,
  TrackingEntry entry,
  List<_MetricDefinition> definitions,
) async {
  final formKey = GlobalKey<FormState>();
  final controllers = {
    for (final metric in definitions)
      metric.key: TextEditingController(text: entry.metrics[metric.key]?.toString() ?? ''),
  };
  final noteController = TextEditingController(text: entry.note);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('${AppConstants.trackingCategories[entry.category]} bearbeiten'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final metric in definitions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextFormField(
                    controller: controllers[metric.key],
                    decoration: InputDecoration(labelText: metric.label),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Pflichtfeld';
                      }
                      final parsed = num.tryParse(value);
                      if (parsed == null) {
                        return 'Zahl erforderlich';
                      }
                      if (parsed < metric.min || parsed > metric.max) {
                        return 'Erlaubt: ${metric.min}-${metric.max}';
                      }
                      return null;
                    },
                  ),
                ),
              TextFormField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Notiz'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                final metrics = <String, num>{
                  for (final metric in definitions)
                    metric.key: num.parse(controllers[metric.key]!.text),
                };
                notifier.updateTrackingEntry(
                  entry.copyWith(
                    metrics: metrics,
                    note: noteController.text,
                  ),
                );
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Speichern'),
          ),
        ],
      );
    },
  );
  if (result == true) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Eintrag aktualisiert')),
    );
  }
}

void _showExportDialog(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Export Demo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Hier könnte ein Export-Dialog stehen (CSV, PDF etc.). UI-only Platzhalter.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.check),
              label: const Text('OK'),
            ),
          ],
        ),
      );
    },
  );
}

class _MetricDefinition {
  const _MetricDefinition({
    required this.key,
    required this.label,
    required this.min,
    required this.max,
    this.unit,
    this.hint,
    this.initialValue,
  });

  final String key;
  final String label;
  final double min;
  final double max;
  final String? unit;
  final String? hint;
  final String? initialValue;
}

List<_MetricDefinition> _metricDefinitions(TrackingCategory category) {
  switch (category) {
    case TrackingCategory.activity:
      return const [
        _MetricDefinition(key: 'minutes', label: 'Minuten', min: 0, max: 180, unit: 'min', hint: 'z. B. 45'),
        _MetricDefinition(key: 'intensity', label: 'Intensität (1-5)', min: 1, max: 5, hint: '1=leicht', initialValue: '2'),
      ];
    case TrackingCategory.sleep:
      return const [
        _MetricDefinition(key: 'hours', label: 'Stunden', min: 0, max: 12, unit: 'h', hint: 'z. B. 7.5'),
        _MetricDefinition(key: 'quality', label: 'Qualität (0-100)', min: 0, max: 100, hint: 'z. B. 78'),
      ];
    case TrackingCategory.nutrition:
      return const [
        _MetricDefinition(key: 'meals', label: 'Mahlzeiten Check', min: 0, max: 6, hint: 'z. B. 3'),
        _MetricDefinition(key: 'hydration', label: 'Gläser Wasser', min: 0, max: 12, hint: 'z. B. 8'),
      ];
    case TrackingCategory.wellbeing:
      return const [
        _MetricDefinition(key: 'mood', label: 'Stimmung (1-5)', min: 1, max: 5, hint: '1-5 Skala'),
        _MetricDefinition(key: 'stress', label: 'Stress (1-5)', min: 1, max: 5, hint: '1-5 Skala'),
      ];
  }
}
