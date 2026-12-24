import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prism_models.dart';
import '../state/prism_store.dart';
import '../theme/prism_theme.dart';
import '../widgets/liquid_glass.dart';

class RoutineScreen extends StatefulWidget {
  const RoutineScreen({
    super.key,
    required this.store,
    required this.onOpenSettings,
  });

  final PrismStore store;
  final VoidCallback onOpenSettings;

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  DateTime _selectedDate = _stripTime(DateTime.now());

  static DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime get _weekStart =>
      _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));

  bool get _isToday => toDateKey(_selectedDate) == toDateKey(DateTime.now());

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = _stripTime(picked));
    }
  }

  void _shiftWeek(int deltaWeeks) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: deltaWeeks * 7));
    });
  }

  InputDecoration _roundedInput(PrismPalette p, String label) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(
        color: p.glassBorder.withValues(alpha: p.isDark ? 0.18 : 0.45),
      ),
    );
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: p.glassTint.withValues(alpha: p.isDark ? 0.05 : 0.45),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: p.accent, width: 1.4),
      ),
    );
  }

  Future<void> _showExtraClassSheet() async {
    if (widget.store.subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Add at least one subject in Manage first.')),
      );
      return;
    }

    String selectedSubjectId = widget.store.subjects.first.id;
    String? selectedTeacherId;
    TimeOfDay start = const TimeOfDay(hour: 17, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 18, minute: 0);

    String fmtTod(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Extra Class',
                      style: Theme.of(ctx)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEE, d MMM yyyy').format(_selectedDate),
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedSubjectId,
                      decoration: _roundedInput(p, 'Subject'),
                      items: widget.store.subjects
                          .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.name} (${s.shortCode})'),
                      ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => selectedSubjectId = v);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: selectedTeacherId,
                      decoration: _roundedInput(p, 'Teacher (Optional)'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('No Teacher'),
                        ),
                        ...widget.store.teachers
                            .map((t) => DropdownMenuItem<String?>(
                          value: t.id,
                          child: Text(t.displayName),
                        )),
                      ],
                      onChanged: (v) =>
                          setModalState(() => selectedTeacherId = v),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: GlassPillButton(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: start,
                              );
                              if (picked != null) {
                                setModalState(() => start = picked);
                              }
                            },
                            child: Center(
                              child: Text(
                                'Start: ${formatTime12h(fmtTod(start))}',
                                style: TextStyle(
                                    fontSize: 12, color: p.textPrimary),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassPillButton(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: end,
                              );
                              if (picked != null) {
                                setModalState(() => end = picked);
                              }
                            },
                            child: Center(
                              child: Text(
                                'End: ${formatTime12h(fmtTod(end))}',
                                style: TextStyle(
                                    fontSize: 12, color: p.textPrimary),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: GlassPillButton(
                        isActive: true,
                        onTap: () async {
                          await widget.store.markAttendance(
                            date: _selectedDate,
                            entryId:
                            'extra_${DateTime.now().millisecondsSinceEpoch}',
                            subjectId: selectedSubjectId,
                            startTime: fmtTod(start),
                            endTime: fmtTod(end),
                            teacherId: selectedTeacherId,
                            status: AttendanceStatus.unmarked,
                            isExtraClass: true,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Center(
                          child: Text(
                            'Add to Day',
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    final settings = widget.store.settings;
    final classes = widget.store.classesForDate(
      _selectedDate,
      includeFreeAndLunch: settings.showFreeAndLunch,
    );
    final todayKey = toDateKey(DateTime.now());
    final selectedKey = toDateKey(_selectedDate);

    return CustomScrollView(
      physics:
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                            color: p.accent,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Routine',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (!_isToday) ...[
                      GlassPillButton(
                        onTap: () => setState(
                                () => _selectedDate = _stripTime(DateTime.now())),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Text(
                          'Today',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: p.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    GlassPillButton(
                      onTap: _showExtraClassSheet,
                      padding: const EdgeInsets.all(10),
                      child: Icon(Icons.add_rounded,
                          size: 20, color: p.textPrimary),
                    ),
                    const SizedBox(width: 8),
                    GlassPillButton(
                      onTap: widget.onOpenSettings,
                      padding: const EdgeInsets.all(10),
                      child: Icon(Icons.settings_rounded,
                          size: 20, color: p.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Month dropdown + Week switcher
                Row(
                  children: [
                    GlassPillButton(
                      onTap: _pickDate,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_month_rounded,
                              size: 16, color: p.accent),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('MMMM yyyy').format(_selectedDate),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: 18, color: p.textMuted),
                        ],
                      ),
                    ),
                    const Spacer(),
                    GlassPillButton(
                      onTap: () => _shiftWeek(-1),
                      padding: const EdgeInsets.all(9),
                      child: Icon(Icons.chevron_left_rounded,
                          size: 20, color: p.textPrimary),
                    ),
                    const SizedBox(width: 8),
                    GlassPillButton(
                      onTap: () => _shiftWeek(1),
                      padding: const EdgeInsets.all(9),
                      child: Icon(Icons.chevron_right_rounded,
                          size: 20, color: p.textPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Mon–Sun Date Strip
                GlassSurface(
                  tier: GlassTier.subtle,
                  borderRadius: 24,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Row(
                    children: List.generate(7, (i) {
                      final day = _weekStart.add(Duration(days: i));
                      final dKey = toDateKey(day);
                      final isSelected = dKey == selectedKey;
                      final isToday = dKey == todayKey;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _selectedDate = day),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: isSelected
                                  ? p.accent
                                  .withValues(alpha: p.isDark ? 0.30 : 0.18)
                                  : Colors.transparent,
                              border: isSelected
                                  ? Border.all(
                                color: p.accent.withValues(alpha: 0.65),
                                width: 1,
                              )
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  DateFormat('E').format(day),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color:
                                    isSelected ? p.textPrimary : p.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? p.textPrimary
                                        : p.textSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 4.5,
                                  height: 4.5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                    isToday ? p.accent : Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),

                // Day label + Free Slots & Lunch Break toggle
                Row(
                  children: [
                    Text(
                      DateFormat('EEEE, d MMM').format(_selectedDate),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    GlassPillButton(
                      isActive: settings.showFreeAndLunch,
                      onTap: () => widget.store.updateSettings(
                        settings.copyWith(
                          showFreeAndLunch: !settings.showFreeAndLunch,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            settings.showFreeAndLunch
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: 14,
                            color: settings.showFreeAndLunch
                                ? p.accent
                                : p.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Free & Lunch',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: settings.showFreeAndLunch
                                  ? p.textPrimary
                                  : p.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        ),

        // Daily Classes List or Empty State
        if (classes.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
            sliver: SliverToBoxAdapter(
              child: GlassSurface(
                tier: GlassTier.card,
                padding:
                const EdgeInsets.symmetric(vertical: 38, horizontal: 24),
                child: Column(
                  children: [
                    Icon(Icons.nights_stay_rounded, size: 38, color: p.accent),
                    const SizedBox(height: 12),
                    Text(
                      'No Classes Scheduled',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap the month above to jump to any date, or + to log an extra class.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: p.textMuted),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverList.separated(
              itemCount: classes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final item = classes[idx];
                if (item.isLunch || item.isFreeSlot) {
                  return _BreakSlotCard(item: item);
                }
                return _ClassAttendanceCard(
                  item: item,
                  onMark: (status) {
                    if (item.subject == null) return;
                    widget.store.markAttendance(
                      date: _selectedDate,
                      entryId: item.entryId,
                      subjectId: item.subject!.id,
                      startTime: item.startTime,
                      endTime: item.endTime,
                      teacherId: item.teacher?.id,
                      status: status,
                      isExtraClass: item.isExtraClass,
                    );
                  },
                  onDeleteExtra: item.isExtraClass
                      ? () => widget.store.removeExtraClass(
                    item.dateKey,
                    item.entryId,
                  )
                      : null,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _BreakSlotCard extends StatelessWidget {
  const _BreakSlotCard({required this.item});
  final ResolvedClass item;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    final tint = item.isLunch ? p.warning : p.cancelled;

    return GlassSurface(
      tier: GlassTier.subtle,
      borderRadius: 20,
      tintColor: tint,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Icon(
            item.isLunch
                ? Icons.restaurant_rounded
                : Icons.event_available_rounded,
            size: 18,
            color: tint,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.note.isNotEmpty
                  ? item.note
                  : (item.isLunch ? 'Lunch Break' : 'Free Slot'),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
          ),
          Text(
            '${item.startTime} – ${item.endTime}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: p.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassAttendanceCard extends StatelessWidget {
  const _ClassAttendanceCard({
    required this.item,
    required this.onMark,
    this.onDeleteExtra,
  });

  final ResolvedClass item;
  final ValueChanged<AttendanceStatus> onMark;
  final VoidCallback? onDeleteExtra;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    final isCancelled = item.status == AttendanceStatus.cancelled;
    final Color? statusTint = switch (item.status) {
      AttendanceStatus.present => p.present,
      AttendanceStatus.absent => p.absent,
      AttendanceStatus.cancelled => p.cancelled,
      AttendanceStatus.unmarked => null,
    };

    return GlassSurface(
      tier: GlassTier.card,
      borderRadius: 24,
      tintColor: statusTint,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Time Squircle
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: (statusTint ?? p.accent)
                      .withValues(alpha: p.isDark ? 0.18 : 0.13),
                  border: Border.all(
                    color: (statusTint ?? p.accent).withValues(alpha: 0.42),
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.startTime,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.endTime,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: p.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Subject & Teacher
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.subject?.name ?? 'Class',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              decoration: isCancelled
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                        if (item.isExtraClass)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: p.accent.withValues(alpha: 0.20),
                            ),
                            child: Text(
                              'EXTRA',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: p.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.teacher?.displayName ?? 'No teacher assigned',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Overflow menu for Cancelled / Restore / Delete Extra
              PopupMenuButton<String>(
                icon:
                Icon(Icons.more_vert_rounded, size: 18, color: p.textMuted),
                onSelected: (value) {
                  if (value == 'cancel') {
                    onMark(AttendanceStatus.cancelled);
                  } else if (value == 'restore') {
                    onMark(AttendanceStatus.unmarked);
                  } else if (value == 'delete') {
                    onDeleteExtra?.call();
                  }
                },
                itemBuilder: (_) => [
                  if (isCancelled)
                    const PopupMenuItem(
                      value: 'restore',
                      child: Text('Restore Class (Unmark)'),
                    )
                  else
                    const PopupMenuItem(
                      value: 'cancel',
                      child: Text('Mark Class Cancelled'),
                    ),
                  if (onDeleteExtra != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Remove Extra Class'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),

          // Cancelled banner with instant Undo, OR Present / Absent / Unmarked buttons
          if (isCancelled)
            Row(
              children: [
                Icon(Icons.block_rounded, size: 15, color: p.cancelled),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Class cancelled (excluded from total)',
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: p.cancelled,
                    ),
                  ),
                ),
                GlassPillButton(
                  isActive: true,
                  activeColor: p.accent,
                  onTap: () => onMark(AttendanceStatus.unmarked),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(
                    'Undo',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _StatusButton(
                    label: 'Present',
                    icon: Icons.check_rounded,
                    active: item.status == AttendanceStatus.present,
                    activeColor: p.present,
                    onTap: () => onMark(AttendanceStatus.present),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    label: 'Absent',
                    icon: Icons.close_rounded,
                    active: item.status == AttendanceStatus.absent,
                    activeColor: p.absent,
                    onTap: () => onMark(AttendanceStatus.absent),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    label: 'Unmarked',
                    icon: Icons.remove_rounded,
                    active: item.status == AttendanceStatus.unmarked,
                    activeColor: p.textMuted,
                    onTap: () => onMark(AttendanceStatus.unmarked),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    return GlassPillButton(
      isActive: active,
      activeColor: activeColor,
      onTap: onTap,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 14,
            color: active ? activeColor : p.textMuted,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? p.textPrimary : p.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}