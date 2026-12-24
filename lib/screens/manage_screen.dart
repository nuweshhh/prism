import 'package:flutter/material.dart';
import '../models/prism_models.dart';
import '../state/prism_store.dart';
import '../theme/prism_theme.dart';
import '../widgets/liquid_glass.dart';

class ManageScreen extends StatefulWidget {
  const ManageScreen({super.key, required this.store});
  final PrismStore store;

  @override
  State<ManageScreen> createState() => _ManageScreenState();
}

class _ManageScreenState extends State<ManageScreen> {
  int _section = 0; // 0 = Timetable, 1 = Subjects, 2 = Teachers
  int _selectedWeekday = DateTime.monday;

  static const _weekdays = [
    (1, 'Mon'),
    (2, 'Tue'),
    (3, 'Wed'),
    (4, 'Thu'),
    (5, 'Fri'),
    (6, 'Sat'),
    (7, 'Sun'),
  ];

  static const _presetSlots = [
    ('08:00', '11:00'),
    ('08:00', '12:00'),
    ('09:00', '10:00'),
    ('10:00', '11:00'),
    ('11:00', '12:00'),
    ('12:00', '13:00'),
    ('13:00', '14:00'),
    ('14:00', '15:00'),
    ('15:00', '16:00'),
    ('16:00', '17:00'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.prism;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Text('Manage', style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                GlassPillButton(
                  isActive: true,
                  onTap: () {
                    if (_section == 0) _openSlotSheet();
                    if (_section == 1) _openSubjectSheet();
                    if (_section == 2) _openTeacherSheet();
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 17, color: p.textPrimary),
                      const SizedBox(width: 5),
                      Text(
                        _section == 0
                            ? 'Add Slot'
                            : (_section == 1 ? 'Add Subject' : 'Add Teacher'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Segmented Glass Switcher
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassSurface(
              tier: GlassTier.subtle,
              borderRadius: 20,
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  _SegmentTab(
                    label: 'Timetable',
                    selected: _section == 0,
                    onTap: () => setState(() => _section = 0),
                  ),
                  _SegmentTab(
                    label: 'Subjects',
                    selected: _section == 1,
                    onTap: () => setState(() => _section = 1),
                  ),
                  _SegmentTab(
                    label: 'Teachers',
                    selected: _section == 2,
                    onTap: () => setState(() => _section = 2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_section) {
                0 => _buildTimetableTab(),
                1 => _buildSubjectsTab(),
                _ => _buildTeachersTab(),
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── TIMETABLE TAB ──────────────────────────────────────────────────────────

  Widget _buildTimetableTab() {
    final p = context.prism;
    final daySlots = widget.store.schedule
        .where((e) => e.weekday == _selectedWeekday)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Column(
      key: const ValueKey('timetable'),
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: _weekdays.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final (dayNum, label) = _weekdays[i];
              final active = dayNum == _selectedWeekday;
              return GlassPillButton(
                isActive: active,
                onTap: () => setState(() => _selectedWeekday = dayNum),
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? p.textPrimary : p.textSecondary,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: daySlots.isEmpty
              ? Center(
            child: Text(
              'No slots configured for this day.',
              style: TextStyle(color: p.textMuted),
            ),
          )
              : ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
            itemCount: daySlots.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, idx) {
              final slot = daySlots[idx];
              final sub = widget.store.subjectById(slot.subjectId);
              final teacher = widget.store.teacherById(slot.teacherId);
              return GlassSurface(
                tier: GlassTier.card,
                borderRadius: 20,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 13),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: p.accent.withValues(alpha: 0.16),
                      ),
                      child: Text(
                        '${slot.startTime}\n${slot.endTime}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            slot.isLunch
                                ? 'Lunch Break'
                                : (slot.isFreeSlot
                                ? 'Free Slot'
                                : (sub?.name ?? 'Unassigned')),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (teacher != null)
                            Text(
                              teacher.displayName,
                              style: TextStyle(
                                  fontSize: 12, color: p.textSecondary),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_rounded,
                          size: 18, color: p.textSecondary),
                      onPressed: () => _openSlotSheet(existing: slot),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 19, color: p.absent),
                      onPressed: () =>
                          widget.store.deleteScheduleEntry(slot.id),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── SUBJECTS TAB ───────────────────────────────────────────────────────────

  Widget _buildSubjectsTab() {
    final p = context.prism;
    final subjects = widget.store.subjects;

    return ListView.separated(
      key: const ValueKey('subjects'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      itemCount: subjects.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final sub = subjects[idx];
        final teacherNames = sub.teacherIds
            .map((id) => widget.store.teacherById(id)?.name)
            .whereType<String>()
            .join(', ');

        return GlassSurface(
          tier: GlassTier.card,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: p.accent.withValues(alpha: 0.18),
                ),
                child: Text(
                  sub.shortCode,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: p.accent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sub.name, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      teacherNames.isEmpty ? 'No teachers linked' : teacherNames,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.edit_rounded, size: 18, color: p.textSecondary),
                onPressed: () => _openSubjectSheet(existing: sub),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    size: 19, color: p.absent),
                onPressed: () => widget.store.deleteSubject(sub.id),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── TEACHERS TAB ───────────────────────────────────────────────────────────

  Widget _buildTeachersTab() {
    final p = context.prism;
    final teachers = widget.store.teachers;

    return ListView.separated(
      key: const ValueKey('teachers'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      itemCount: teachers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final t = teachers[idx];
        return GlassSurface(
          tier: GlassTier.card,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: p.accent.withValues(alpha: 0.20),
                child: Text(
                  t.name.isNotEmpty ? t.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: p.accent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.name, style: Theme.of(context).textTheme.titleMedium),
                    if (t.designation.isNotEmpty)
                      Text(
                        t.designation,
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.edit_rounded, size: 18, color: p.textSecondary),
                onPressed: () => _openTeacherSheet(existing: t),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    size: 19, color: p.absent),
                onPressed: () => widget.store.deleteTeacher(t.id),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── MODAL SHEETS ───────────────────────────────────────────────────────────

  Future<void> _openTeacherSheet({Teacher? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final desigCtrl = TextEditingController(text: existing?.designation ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.prism;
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Register Teacher' : 'Edit Teacher',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Teacher Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: desigCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Designation (Optional, e.g. Asst. Prof)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: GlassPillButton(
                    isActive: true,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    onTap: () async {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) return;
                      await widget.store.upsertTeacher(Teacher(
                        id: existing?.id ??
                            't_${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        designation: desigCtrl.text.trim(),
                      ));
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Center(
                      child: Text(
                        'Save Teacher',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: p.textPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSubjectSheet({Subject? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.shortCode ?? '');
    final selectedTeachers = Set<String>.from(existing?.teacherIds ?? []);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.prism;
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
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
                      existing == null ? 'Register Subject' : 'Edit Subject',
                      style: Theme.of(ctx)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Subject Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: codeCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Short Code (for Widget Grid, e.g. ANAT)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Assign Teachers (Optional)',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.store.teachers.map((t) {
                        final picked = selectedTeachers.contains(t.id);
                        return GlassPillButton(
                          isActive: picked,
                          onTap: () => setModalState(() {
                            if (picked) {
                              selectedTeachers.remove(t.id);
                            } else {
                              selectedTeachers.add(t.id);
                            }
                          }),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 7),
                          child: Text(
                            t.name,
                            style: TextStyle(
                              fontSize: 12,
                              color: picked ? p.textPrimary : p.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: GlassPillButton(
                        isActive: true,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        onTap: () async {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final code = codeCtrl.text.trim().isEmpty
                              ? name.substring(0, name.length.clamp(0, 4)).toUpperCase()
                              : codeCtrl.text.trim().toUpperCase();
                          await widget.store.upsertSubject(Subject(
                            id: existing?.id ??
                                'sub_${DateTime.now().millisecondsSinceEpoch}',
                            name: name,
                            shortCode: code,
                            teacherIds: selectedTeachers.toList(),
                          ));
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: Center(
                          child: Text(
                            'Save Subject',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSlotSheet({ScheduleEntry? existing}) async {
    String startTime = existing?.startTime ?? '09:00';
    String endTime = existing?.endTime ?? '10:00';
    String? subjectId = existing?.subjectId ??
        (widget.store.subjects.isNotEmpty ? widget.store.subjects.first.id : null);
    String? teacherId = existing?.teacherId;
    bool isLunch = existing?.isLunch ?? false;

    TimeOfDay parseTod(String s) {
      final parts = s.split(':');
      return TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 9,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }

    String fmtTod(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.prism;
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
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
                      existing == null ? 'Add Timetable Slot' : 'Edit Slot',
                      style: Theme.of(ctx)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Predefined Time Slots',
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _presetSlots.map((slot) {
                        final active =
                            startTime == slot.$1 && endTime == slot.$2;
                        return GlassPillButton(
                          isActive: active,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          onTap: () => setModalState(() {
                            startTime = slot.$1;
                            endTime = slot.$2;
                          }),
                          child: Text(
                            '${slot.$1}–${slot.$2}',
                            style: TextStyle(
                              fontSize: 11,
                              color: active ? p.textPrimary : p.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GlassPillButton(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: parseTod(startTime),
                              );
                              if (picked != null) {
                                setModalState(() => startTime = fmtTod(picked));
                              }
                            },
                            child: Center(
                              child: Text(
                                'Custom Start: $startTime',
                                style: TextStyle(
                                    fontSize: 12, color: p.textPrimary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GlassPillButton(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: parseTod(endTime),
                              );
                              if (picked != null) {
                                setModalState(() => endTime = fmtTod(picked));
                              }
                            },
                            child: Center(
                              child: Text(
                                'Custom End: $endTime',
                                style: TextStyle(
                                    fontSize: 12, color: p.textPrimary),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Lunch Break Slot'),
                      value: isLunch,
                      onChanged: (v) => setModalState(() => isLunch = v),
                    ),
                    if (!isLunch) ...[
                      DropdownButtonFormField<String?>(
                        value: subjectId,
                        decoration: const InputDecoration(
                          labelText: 'Subject',
                          border: OutlineInputBorder(),
                        ),
                        items: widget.store.subjects
                            .map((s) => DropdownMenuItem<String?>(
                          value: s.id,
                          child: Text(s.name),
                        ))
                            .toList(),
                        onChanged: (v) => setModalState(() => subjectId = v),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        value: teacherId,
                        decoration: const InputDecoration(
                          labelText: 'Teacher (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('No Teacher'),
                          ),
                          ...widget.store.teachers.map(
                                (t) => DropdownMenuItem<String?>(
                              value: t.id,
                              child: Text(t.displayName),
                            ),
                          ),
                        ],
                        onChanged: (v) => setModalState(() => teacherId = v),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: GlassPillButton(
                        isActive: true,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        onTap: () async {
                          await widget.store.upsertScheduleEntry(ScheduleEntry(
                            id: existing?.id ??
                                'slot_${DateTime.now().millisecondsSinceEpoch}',
                            weekday: existing?.weekday ?? _selectedWeekday,
                            startTime: startTime,
                            endTime: endTime,
                            subjectId: isLunch ? null : subjectId,
                            teacherId: isLunch ? null : teacherId,
                            isLunch: isLunch,
                            note: isLunch ? 'Lunch Break' : '',
                          ));
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: Center(
                          child: Text(
                            'Save Slot',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.textPrimary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: selected
                ? p.accent.withValues(alpha: p.isDark ? 0.28 : 0.16)
                : Colors.transparent,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? p.textPrimary : p.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}