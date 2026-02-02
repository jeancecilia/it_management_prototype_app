import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:it_management_prototype_app/src/constants/app_constants.dart';
import 'package:it_management_prototype_app/src/constants/app_strings.dart';
import 'package:it_management_prototype_app/src/data/mock/mock_models.dart';
import 'package:it_management_prototype_app/src/infra/providers.dart';
import 'package:it_management_prototype_app/src/widgets/state_widgets.dart';

class RoutinesScreen extends HookConsumerWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(demoDataProvider.select((state) => state.routines));
    final segment = useState(_RoutineSegment.recommended);
    final recommended = routines.where((routine) => !routine.isCustom).toList();
    final mine = routines.where((routine) => routine.isCustom).toList();
    final visible = segment.value == _RoutineSegment.recommended ? recommended : mine;

    return Scaffold(
      floatingActionButton: segment.value == _RoutineSegment.mine
          ? FloatingActionButton.extended(
              onPressed: () => _showRoutineForm(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: Text(AppStrings.routinesCreate),
            )
          : null,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              sliver: SliverList.list(
                children: [
                  SegmentedButton<_RoutineSegment>(
                    segments: const [
                      ButtonSegment(
                        value: _RoutineSegment.recommended,
                        label: Text(AppStrings.routinesSegmentRecommended),
                      ),
                      ButtonSegment(
                        value: _RoutineSegment.mine,
                        label: Text(AppStrings.routinesSegmentMine),
                      ),
                    ],
                    selected: {segment.value},
                    onSelectionChanged: (value) => segment.value = value.first,
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: 16),
                  if (visible.isEmpty && segment.value == _RoutineSegment.mine)
                    EmptyState(
                      title: AppStrings.routinesEmpty,
                      action: TextButton.icon(
                        onPressed: () => _showRoutineForm(context, ref),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(AppStrings.routinesCreate),
                      ),
                    )
                  else ...[
                    for (final routine in visible)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _RoutineCard(
                          routine: routine,
                          onStart: () => _showRoutineRun(context, ref, routine),
                          onDetails: () => _showRoutineDetails(context, routine),
                          onEdit: segment.value == _RoutineSegment.mine
                              ? () => _showRoutineForm(context, ref, initial: routine)
                              : null,
                        ),
                      ),
                    const SizedBox(height: 80),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _RoutineSegment { recommended, mine }

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.routine,
    required this.onStart,
    required this.onDetails,
    this.onEdit,
  });

  final RoutineModel routine;
  final VoidCallback onStart;
  final VoidCallback onDetails;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(routine.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(routine.description, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    tooltip: 'Bearbeiten',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _InfoPill(icon: Icons.schedule, label: '${routine.durationMinutes} min'),
                _InfoPill(icon: Icons.loop, label: routine.frequency),
                _InfoPill(icon: Icons.local_fire_department_outlined, label: 'Streak ${routine.streak}'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onStart,
                    child: Text(AppStrings.routinesStart),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: onDetails,
                  child: Text(AppStrings.routinesDetails),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}

Future<void> _showRoutineDetails(BuildContext context, RoutineModel routine) {
  final reminderDays = [...routine.reminderDays];
  final reminderTime = routine.reminderTime ?? const TimeOfDay(hour: 7, minute: 0);
  final reminderEnabled = ValueNotifier(routine.reminderEnabled);
  final selectedDays = ValueNotifier(reminderDays);
  final time = ValueNotifier(reminderTime);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: ListView(
          children: [
            Text(routine.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('${AppStrings.routinesLastRun}: ${routine.lastCompleted}'),
            const SizedBox(height: 16),
            Text(AppStrings.routinesSteps, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (var i = 0; i < routine.steps.length; i++)
              ListTile(
                leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                title: Text(routine.steps[i]),
              ),
            const SizedBox(height: 16),
            Text(AppStrings.routinesPlan, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: reminderEnabled,
              builder: (context, enabled, _) {
                return SwitchListTile.adaptive(
                  title: const Text('Reminder aktiv'),
                  value: enabled,
                  onChanged: (value) => reminderEnabled.value = value,
                );
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: reminderEnabled,
              builder: (context, enabled, _) {
                if (!enabled) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Zeit'),
                      subtitle: ValueListenableBuilder<TimeOfDay>(
                        valueListenable: time,
                        builder: (context, current, _) => Text(current.format(context)),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.alarm),
                        onPressed: () async {
                          final picked = await showTimePicker(context: context, initialTime: time.value);
                          if (picked != null) {
                            time.value = picked;
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    ValueListenableBuilder<List<String>>(
                      valueListenable: selectedDays,
                      builder: (context, days, _) {
                        return Wrap(
                          spacing: 8,
                          children: [
                            for (final day in AppConstants.weekdays)
                              FilterChip(
                                label: Text(day),
                                selected: days.contains(day),
                                onSelected: (value) {
                                  final updated = [...days];
                                  if (value) {
                                    updated.add(day);
                                  } else {
                                    updated.remove(day);
                                  }
                                  selectedDays.value = updated;
                                },
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.check),
              label: const Text('Fertig'),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _showRoutineRun(BuildContext context, WidgetRef ref, RoutineModel routine) {
  final controller = PageController();
  final currentStep = ValueNotifier(0);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<int>(
              valueListenable: currentStep,
              builder: (context, step, _) {
                return Column(
                  children: [
                    Text('Schritt ${step + 1} / ${routine.steps.length}'),
                    LinearProgressIndicator(value: (step + 1) / routine.steps.length),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: controller,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: routine.steps.length,
                itemBuilder: (context, index) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Schritt ${index + 1}', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(routine.steps[index]),
                    ],
                  );
                },
              ),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).maybePop();
                  },
                  child: const Text('Beenden'),
                ),
                const Spacer(),
                ValueListenableBuilder<int>(
                  valueListenable: currentStep,
                  builder: (context, step, _) {
                    final isLast = step == routine.steps.length - 1;
                    return FilledButton(
                      onPressed: () {
                        if (isLast) {
                          ref.read(demoDataProvider.notifier).completeRoutine(routine.id);
                          Navigator.of(context).pop();
                        } else {
                          currentStep.value = step + 1;
                          controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeInOut);
                        }
                      },
                      child: Text(isLast ? AppStrings.routinesRunDone : 'Weiter'),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _showRoutineForm(BuildContext context, WidgetRef ref, {RoutineModel? initial}) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: initial?.name ?? '');
  final descriptionController = TextEditingController(text: initial?.description ?? '');
  final durationController = TextEditingController(text: initial?.durationMinutes.toString() ?? '15');
  final frequency = ValueNotifier(initial?.frequency ?? 'Täglich');
  final stepsController = TextEditingController(text: initial != null ? initial.steps.join('\n') : 'Hydration\nMobility');
  final reminderTime = ValueNotifier(initial?.reminderTime ?? const TimeOfDay(hour: 7, minute: 0));

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: formKey,
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(initial == null ? AppStrings.routinesCreate : 'Routine bearbeiten',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Pflichtfeld' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Beschreibung'),
                maxLength: 120,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: durationController,
                decoration: const InputDecoration(labelText: 'Dauer (Minuten)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  final parsed = int.tryParse(value ?? '');
                  if (parsed == null || parsed <= 0) return 'Bitte Zahl eingeben';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: frequency,
                builder: (context, current, _) {
                  return DropdownMenu<String>(
                    initialSelection: current,
                    dropdownMenuEntries: const [
                      DropdownMenuEntry(value: 'Täglich', label: 'Täglich'),
                      DropdownMenuEntry(value: '5x pro Woche', label: '5x pro Woche'),
                      DropdownMenuEntry(value: '3x pro Woche', label: '3x pro Woche'),
                      DropdownMenuEntry(value: 'Wöchentlich', label: 'Wöchentlich'),
                    ],
                    label: const Text('Häufigkeit'),
                    onSelected: (value) {
                      if (value != null) frequency.value = value;
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: stepsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Schritte',
                  hintText: 'Jeder Schritt in einer neuen Zeile',
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Mindestens ein Schritt' : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reminder-Zeit'),
                subtitle: ValueListenableBuilder<TimeOfDay>(
                  valueListenable: reminderTime,
                  builder: (context, current, _) => Text(current.format(context)),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.timer_outlined),
                  onPressed: () async {
                    final picked = await showTimePicker(context: context, initialTime: reminderTime.value);
                    if (picked != null) reminderTime.value = picked;
                  },
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    final steps = stepsController.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                    final routine = RoutineModel(
                      id: initial?.id ?? 'routine-${DateTime.now().millisecondsSinceEpoch}',
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      frequency: frequency.value,
                      durationMinutes: int.parse(durationController.text),
                      steps: steps,
                      reminder: reminderTime.value.format(context),
                      lastCompleted: initial?.lastCompleted ?? DateTime.now().subtract(const Duration(days: 1)),
                      streak: initial?.streak ?? 0,
                      reminderTime: reminderTime.value,
                      reminderDays: initial?.reminderDays ?? ['Mo', 'Mi', 'Fr'],
                      reminderEnabled: true,
                      isCustom: true,
                    );
                    ref.read(demoDataProvider.notifier).upsertRoutine(routine);
                    Navigator.of(context).pop();
                  }
                },
                child: Text(AppStrings.profileSave),
              ),
            ],
          ),
        ),
      );
    },
  );
}
