import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prism_models.dart';
import '../services/notification_service.dart';
import '../state/prism_store.dart';
import '../theme/prism_theme.dart';
import '../widgets/liquid_glass.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, required this.store});
  final PrismStore store;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _filter = 0; // 0 = Upcoming, 1 = Assignments, 2 = Tests, 3 = Done

  List<TaskItem> _filteredTasks() {
    final all = List<TaskItem>.from(widget.store.tasks)
      ..sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));

    return switch (_filter) {
      0 => all.where((t) => !t.isDone).toList(),
      1 => all
          .where((t) => !t.isDone && t.category == TaskCategory.assignment)
          .toList(),
      2 => all
          .where((t) =>
      !t.isDone &&
          (t.category == TaskCategory.classTest ||
              t.category == TaskCategory.exam))
          .toList(),
      _ => all.where((t) => t.isDone).toList(),
    };
  }

  InputDecoration _glassInputDecoration(PrismPalette p, String label,
      {String? hint}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(
        color: p.glassBorder.withValues(alpha: p.isDark ? 0.18 : 0.45),
      ),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: p.glassTint.withValues(alpha: p.isDark ? 0.05 : 0.45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: p.accent, width: 1.4),
      ),
    );
  }

  Future<void> _openAddTaskSheet() async {
    if (widget.store.subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Register at least one subject first.')),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String subjectId = widget.store.subjects.first.id;
    TaskCategory category = TaskCategory.assignment;
    DateTime dueDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay dueTime = const TimeOfDay(hour: 9, minute: 0);

    // Reminder state: null = none, 15, 60, 1440, or -1 for custom
    int? reminderPreset = 60;
    DateTime customReminderDate = dueDate;
    TimeOfDay customReminderTime = const TimeOfDay(hour: 8, minute: 30);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.prism;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 14,
                right: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: GlassSurface(
                tier: GlassTier.elevated,
                borderRadius: 28,
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Deadline',
                        style: Theme.of(ctx)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),

                      // 1. Title
                      TextField(
                        controller: titleCtrl,
                        decoration: _glassInputDecoration(
                          p,
                          'Title',
                          hint: 'e.g. Anatomy Viva, Unit 2 Quiz',
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 2. Subject
                      DropdownButtonFormField<String>(
                        value: subjectId,
                        decoration: _glassInputDecoration(p, 'Subject'),
                        items: widget.store.subjects
                            .map((s) => DropdownMenuItem(
                          value: s.id,
                          child: Text('${s.name} (${s.shortCode})'),
                        ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setModalState(() => subjectId = v);
                        },
                      ),
                      const SizedBox(height: 12),

                      // 3. Optional Notes (room, syllabus, link)
                      TextField(
                        controller: notesCtrl,
                        maxLines: 2,
                        minLines: 1,
                        decoration: _glassInputDecoration(
                          p,
                          'Notes (Optional)',
                          hint: 'Room number, syllabus, or link',
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Category pills
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: TaskCategory.values.map((cat) {
                          final active = cat == category;
                          return GlassPillButton(
                            isActive: active,
                            onTap: () => setModalState(() => category = cat),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            child: Text(
                              cat.label,
                              style: TextStyle(
                                fontSize: 12,
                                color: active ? p.textPrimary : p.textSecondary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Due Date & Due Time
                      Row(
                        children: [
                          Expanded(
                            child: GlassPillButton(
                              borderRadius: 16,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: ctx,
                                  initialDate: dueDate,
                                  firstDate: DateTime.now()
                                      .subtract(const Duration(days: 1)),
                                  lastDate: DateTime(2030),
                                );
                                if (picked != null) {
                                  setModalState(() => dueDate = picked);
                                }
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.calendar_today_rounded,
                                      size: 14, color: p.accent),
                                  const SizedBox(width: 6),
                                  Text(
                                    DateFormat('EEE, d MMM').format(dueDate),
                                    style: TextStyle(
                                        fontSize: 12.5, color: p.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GlassPillButton(
                              borderRadius: 16,
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: dueTime,
                                );
                                if (picked != null) {
                                  setModalState(() => dueTime = picked);
                                }
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.schedule_rounded,
                                      size: 14, color: p.accent),
                                  const SizedBox(width: 6),
                                  Text(
                                    dueTime.format(ctx),
                                    style: TextStyle(
                                        fontSize: 12.5, color: p.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Remind Me section
                      Text(
                        'Remind Me',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _reminderPill(
                            p: p,
                            label: 'None',
                            active: reminderPreset == null,
                            onTap: () =>
                                setModalState(() => reminderPreset = null),
                          ),
                          _reminderPill(
                            p: p,
                            label: '15m before',
                            active: reminderPreset == 15,
                            onTap: () =>
                                setModalState(() => reminderPreset = 15),
                          ),
                          _reminderPill(
                            p: p,
                            label: '1h before',
                            active: reminderPreset == 60,
                            onTap: () =>
                                setModalState(() => reminderPreset = 60),
                          ),
                          _reminderPill(
                            p: p,
                            label: '1d before',
                            active: reminderPreset == 1440,
                            onTap: () =>
                                setModalState(() => reminderPreset = 1440),
                          ),
                          _reminderPill(
                            p: p,
                            label: 'Custom',
                            active: reminderPreset == -1,
                            onTap: () => setModalState(() {
                              reminderPreset = -1;
                              customReminderDate = dueDate;
                              customReminderTime = dueTime;
                            }),
                          ),
                        ],
                      ),

                      // Explicit Custom Reminder Date + Time buttons
                      if (reminderPreset == -1) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: GlassPillButton(
                                borderRadius: 16,
                                isActive: true,
                                onTap: () async {
                                  final d = await showDatePicker(
                                    context: ctx,
                                    initialDate: customReminderDate,
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime(2030),
                                  );
                                  if (d != null) {
                                    setModalState(
                                            () => customReminderDate = d);
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.notifications_rounded,
                                        size: 14, color: p.accent),
                                    const SizedBox(width: 6),
                                    Text(
                                      DateFormat('d MMM yyyy')
                                          .format(customReminderDate),
                                      style: TextStyle(
                                          fontSize: 12, color: p.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GlassPillButton(
                                borderRadius: 16,
                                isActive: true,
                                onTap: () async {
                                  final t = await showTimePicker(
                                    context: ctx,
                                    initialTime: customReminderTime,
                                  );
                                  if (t != null) {
                                    setModalState(
                                            () => customReminderTime = t);
                                  }
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.access_time_rounded,
                                        size: 14, color: p.accent),
                                    const SizedBox(width: 6),
                                    Text(
                                      customReminderTime.format(ctx),
                                      style: TextStyle(
                                          fontSize: 12, color: p.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        child: GlassPillButton(
                          isActive: true,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          onTap: () async {
                            final title = titleCtrl.text.trim();
                            if (title.isEmpty) return;

                            final due = DateTime(
                              dueDate.year,
                              dueDate.month,
                              dueDate.day,
                              dueTime.hour,
                              dueTime.minute,
                            );

                            final customAt = reminderPreset == -1
                                ? DateTime(
                              customReminderDate.year,
                              customReminderDate.month,
                              customReminderDate.day,
                              customReminderTime.hour,
                              customReminderTime.minute,
                            )
                                : null;

                            final task = TaskItem(
                              id: 'task_${DateTime.now().millisecondsSinceEpoch}',
                              title: title,
                              subjectId: subjectId,
                              category: category,
                              dueDateTime: due,
                              notes: notesCtrl.text.trim(),
                              reminderMinutesBefore: (reminderPreset != null &&
                                  reminderPreset! > 0)
                                  ? reminderPreset
                                  : null,
                              customReminderAt: customAt,
                            );

                            await widget.store.upsertTask(task);
                            final subName =
                                widget.store.subjectById(subjectId)?.name ??
                                    'Subject';
                            await NotificationService.instance
                                .scheduleTaskReminder(task, subName);

                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Center(
                            child: Text(
                              'Save Deadline',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _reminderPill({
    required PrismPalette p,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GlassPillButton(
      isActive: active,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? p.textPrimary : p.textSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    final tasks = _filteredTasks();
    final filters = ['Upcoming', 'Assignments', 'Tests', 'Done'];
    // Adapts dynamically to any phone's gesture bar / 3-button nav bar height
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Text(
                  'Tasks',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassSurface(
                  tier: GlassTier.subtle,
                  borderRadius: 20,
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    children: List.generate(filters.length, (i) {
                      final active = _filter == i;
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _filter = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: active
                                  ? p.accent
                                  .withValues(alpha: p.isDark ? 0.28 : 0.16)
                                  : Colors.transparent,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              filters[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                                color: active ? p.textPrimary : p.textMuted,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                  child: Text(
                    'No tasks in ${filters[_filter]}.',
                    style: TextStyle(color: p.textMuted),
                  ),
                )
                    : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                      20, 0, 20, bottomInset + 170),
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 11),
                  itemBuilder: (_, idx) {
                    final task = tasks[idx];
                    final sub = widget.store.subjectById(task.subjectId);
                    final isOverdue = !task.isDone &&
                        task.dueDateTime.isBefore(DateTime.now());
                    final catColor = switch (task.category) {
                      TaskCategory.assignment => p.accent,
                      TaskCategory.classTest => p.warning,
                      TaskCategory.exam => p.absent,
                      TaskCategory.other => p.cancelled,
                    };

                    return GlassSurface(
                      tier: GlassTier.card,
                      borderRadius: 22,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () async {
                              final updated =
                              task.copyWith(isDone: !task.isDone);
                              await widget.store.upsertTask(updated);
                              if (updated.isDone) {
                                await NotificationService.instance
                                    .cancelTaskReminder(updated.id);
                              }
                            },
                            child: Padding(
                              padding:
                              const EdgeInsets.only(top: 2, right: 12),
                              child: Icon(
                                task.isDone
                                    ? Icons.check_circle_rounded
                                    : Icons
                                    .radio_button_unchecked_rounded,
                                size: 24,
                                color: task.isDone
                                    ? p.present
                                    : p.textMuted,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    decoration: task.isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                if (task.notes.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    task.notes,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  crossAxisAlignment:
                                  WrapCrossAlignment.center,
                                  children: [
                                    _MiniChip(
                                      label: task.category.label,
                                      color: catColor,
                                    ),
                                    if (sub != null)
                                      _MiniChip(
                                        label: sub.shortCode,
                                        color: p.textSecondary,
                                      ),
                                    Text(
                                      DateFormat('d MMM, h:mm a')
                                          .format(task.dueDateTime),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: p.textMuted,
                                      ),
                                    ),
                                    if (task.effectiveReminderTime != null)
                                      Icon(
                                        Icons.notifications_active_rounded,
                                        size: 14,
                                        color: p.accent,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (isOverdue)
                                _MiniChip(
                                    label: 'Overdue', color: p.absent),
                              IconButton(
                                icon: Icon(Icons.delete_outline_rounded,
                                    size: 19, color: p.absent),
                                onPressed: () async {
                                  await widget.store.deleteTask(task.id);
                                  await NotificationService.instance
                                      .cancelTaskReminder(task.id);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // Floating + Add Deadline button cleanly above the GlassNavBar on all devices
          Positioned(
            right: 20,
            bottom: bottomInset + 104,
            child: GlassPillButton(
              isActive: true,
              onTap: _openAddTaskSheet,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 19, color: p.textPrimary),
                  const SizedBox(width: 6),
                  Text(
                    'Add Deadline',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.16),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}