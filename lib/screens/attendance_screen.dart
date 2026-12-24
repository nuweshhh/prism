import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/prism_models.dart';
import '../state/prism_store.dart';
import '../theme/prism_theme.dart';
import '../widgets/liquid_glass.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, required this.store});
  final PrismStore store;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int _tab = 0; // 0 = Attendance, 1 = Calendar
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDay =
  DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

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
            child: Text(
              'Attendance',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),

          // Top 2-Tab Switcher
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GlassSurface(
              tier: GlassTier.subtle,
              borderRadius: 20,
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  _TopTab(
                    label: 'Attendance',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  _TopTab(
                    label: 'Calendar',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _tab == 0 ? _buildOverviewTab(p) : _buildCalendarTab(p),
            ),
          ),
        ],
      ),
    );
  }

  // ── TAB 1: ATTENDANCE OVERVIEW ─────────────────────────────────────────────

  Widget _buildOverviewTab(PrismPalette p) {
    final overall = widget.store.overallAttendance();
    final stats = widget.store.allSubjectStats();
    final settings = widget.store.settings;
    final targetEnabled = settings.enableTargetThreshold;
    final target = settings.targetPercentage;

    final overallColor = !targetEnabled
        ? p.accent
        : (overall.percentage >= target ? p.present : p.absent);

    return ListView(
      key: const ValueKey('attendance_overview'),
      physics:
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      children: [
        // Hero Overall Card
        GlassSurface(
          tier: GlassTier.elevated,
          borderRadius: 26,
          tintColor: (overall.total == 0 || !targetEnabled) ? null : overallColor,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'OVERALL ATTENDANCE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: p.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          overall.total == 0
                              ? '—%'
                              : '${overall.percentage.toStringAsFixed(1)}%',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(fontSize: 36),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${overall.attended} attended out of ${overall.total} classes',
                          style:
                          TextStyle(fontSize: 12.5, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: overall.total == 0
                              ? 0
                              : (overall.percentage / 100).clamp(0.0, 1.0),
                          strokeWidth: 7,
                          strokeCap: StrokeCap.round,
                          backgroundColor: p.glassBorder.withValues(alpha: 0.14),
                          valueColor: AlwaysStoppedAnimation(overallColor),
                        ),
                        Center(
                          child: Text(
                            targetEnabled ? '$target%' : 'OFF',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Target Threshold',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: p.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GlassPillButton(
                        isActive: !targetEnabled,
                        onTap: () => widget.store.updateSettings(
                          settings.copyWith(enableTargetThreshold: false),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Center(
                          child: Text(
                            'Off',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: !targetEnabled
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: !targetEnabled
                                  ? p.textPrimary
                                  : p.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...[75, 80, 85].map((pct) {
                    final active = targetEnabled && target == pct;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: pct == 85 ? 0 : 8),
                        child: GlassPillButton(
                          isActive: active,
                          onTap: () => widget.store.updateSettings(
                            settings.copyWith(
                              enableTargetThreshold: true,
                              targetPercentage: pct,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Center(
                            child: Text(
                              '$pct%',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                                color: active ? p.textPrimary : p.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Per-Subject Cards
        ...stats.map((st) {
          final isSafe = st.totalHappened == 0 || st.percentage >= target;
          final accentColor = st.totalHappened == 0
              ? p.textMuted
              : (!targetEnabled
              ? p.accent
              : (isSafe ? p.present : p.absent));

          final String statusLine;
          if (st.totalHappened == 0) {
            statusLine = 'No classes marked yet';
          } else if (!targetEnabled) {
            statusLine = '${st.attended} present · ${st.absent} absent';
          } else if (st.classesNeeded > 0) {
            statusLine =
            'Attend next ${st.classesNeeded} class${st.classesNeeded == 1 ? '' : 'es'} to reach $target%';
          } else if (st.safeToMiss > 0) {
            statusLine =
            'Safe to miss ${st.safeToMiss} class${st.safeToMiss == 1 ? '' : 'es'}';
          } else {
            statusLine = 'Right on target ($target%) — don\'t miss next';
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => _openSubjectAbsenceSheet(st),
              child: GlassSurface(
                tier: GlassTier.card,
                borderRadius: 22,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: accentColor.withValues(alpha: 0.16),
                          ),
                          child: Text(
                            st.subject.shortCode,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            st.subject.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          st.totalHappened == 0
                              ? '—'
                              : '${st.percentage.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: st.totalHappened == 0
                            ? 0
                            : (st.percentage / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: p.glassBorder.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation(accentColor),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            statusLine,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: (st.totalHappened == 0 || !targetEnabled)
                                  ? p.textSecondary
                                  : accentColor,
                            ),
                          ),
                        ),
                        Text(
                          '${st.attended}/${st.totalHappened}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded,
                            size: 18, color: p.textMuted),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _openSubjectAbsenceSheet(SubjectStats st) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.prism;
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
          child: GlassSurface(
            tier: GlassTier.elevated,
            borderRadius: 28,
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.65,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    st.subject.name,
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${st.attended} Present · ${st.absent} Absent (${st.totalHappened} total)',
                    style: TextStyle(fontSize: 12.5, color: p.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'ABSENT HISTORY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (st.absentRecords.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No absences recorded for this subject.',
                          style: TextStyle(color: p.textMuted),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: st.absentRecords.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final rec = st.absentRecords[idx];
                          final dt = DateTime.tryParse(rec.dateKey);
                          final formattedDate = dt != null
                              ? DateFormat('EEE, d MMM yyyy').format(dt)
                              : rec.dateKey;
                          return GlassSurface(
                            tier: GlassTier.subtle,
                            borderRadius: 16,
                            tintColor: p.absent,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            child: Row(
                              children: [
                                Icon(Icons.event_busy_rounded,
                                    size: 18, color: p.absent),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        formattedDate,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${rec.startTime} – ${rec.endTime}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: p.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GlassPillButton(
                                  onTap: () async {
                                    if (dt == null) return;
                                    await widget.store.markAttendance(
                                      date: dt,
                                      entryId: rec.entryId,
                                      subjectId: rec.subjectId,
                                      startTime: rec.startTime,
                                      endTime: rec.endTime,
                                      teacherId: rec.teacherId,
                                      status: AttendanceStatus.present,
                                      isExtraClass: rec.isExtraClass,
                                    );
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  },
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  child: Text(
                                    'Mark Present',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: p.present,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── TAB 2: FULL MONTH CALENDAR ─────────────────────────────────────────────

  Widget _buildCalendarTab(PrismPalette p) {
    final firstOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
    DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final leadingBlanks = firstOfMonth.weekday - 1;
    final selectedKey = toDateKey(_selectedDay);
    final dayClasses = widget.store
        .classesForDate(_selectedDay, includeFreeAndLunch: false);

    return ListView(
      key: const ValueKey('attendance_calendar'),
      physics:
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      children: [
        GlassSurface(
          tier: GlassTier.card,
          borderRadius: 24,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    DateFormat('MMMM yyyy').format(_focusedMonth),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  GlassPillButton(
                    onTap: () => setState(() {
                      _focusedMonth =
                          DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                    }),
                    padding: const EdgeInsets.all(7),
                    child: Icon(Icons.chevron_left_rounded,
                        size: 18, color: p.textPrimary),
                  ),
                  const SizedBox(width: 6),
                  GlassPillButton(
                    onTap: () => setState(() {
                      _focusedMonth =
                          DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                    }),
                    padding: const EdgeInsets.all(7),
                    child: Icon(Icons.chevron_right_rounded,
                        size: 18, color: p.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map((d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: p.textMuted,
                      ),
                    ),
                  ),
                ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: leadingBlanks + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 4,
                  childAspectRatio: 1.0,
                ),
                itemBuilder: (_, idx) {
                  if (idx < leadingBlanks) return const SizedBox.shrink();
                  final dayNum = idx - leadingBlanks + 1;
                  final date =
                  DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
                  final dKey = toDateKey(date);
                  final isSelected = dKey == selectedKey;

                  final recs = widget.store.attendance
                      .where((r) => r.dateKey == dKey)
                      .toList();
                  final hasPresent =
                  recs.any((r) => r.status == AttendanceStatus.present);
                  final hasAbsent =
                  recs.any((r) => r.status == AttendanceStatus.absent);

                  Color? dotColor;
                  if (hasAbsent && hasPresent) {
                    dotColor = p.warning;
                  } else if (hasAbsent) {
                    dotColor = p.absent;
                  } else if (hasPresent) {
                    dotColor = p.present;
                  }

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = date),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? p.accent.withValues(alpha: p.isDark ? 0.30 : 0.18)
                            : Colors.transparent,
                        border: isSelected
                            ? Border.all(
                          color: p.accent.withValues(alpha: 0.65),
                          width: 1,
                        )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? p.textPrimary
                                  : p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: dotColor ?? Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          DateFormat('EEEE, d MMM yyyy').format(_selectedDay),
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: p.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        if (dayClasses.isEmpty)
          GlassSurface(
            tier: GlassTier.subtle,
            borderRadius: 20,
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(
                'No classes scheduled on this date.',
                style: TextStyle(color: p.textMuted),
              ),
            ),
          )
        else
          ...dayClasses.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassSurface(
              tier: GlassTier.card,
              borderRadius: 20,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.subject?.name ?? 'Class',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${item.startTime} – ${item.endTime}',
                          style:
                          TextStyle(fontSize: 12, color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                  _MiniMarkButton(
                    label: 'P',
                    active: item.status == AttendanceStatus.present,
                    color: p.present,
                    onTap: () =>
                        _markDayItem(item, AttendanceStatus.present),
                  ),
                  const SizedBox(width: 6),
                  _MiniMarkButton(
                    label: 'A',
                    active: item.status == AttendanceStatus.absent,
                    color: p.absent,
                    onTap: () =>
                        _markDayItem(item, AttendanceStatus.absent),
                  ),
                  const SizedBox(width: 6),
                  _MiniMarkButton(
                    label: '—',
                    active: item.status == AttendanceStatus.unmarked,
                    color: p.textMuted,
                    onTap: () =>
                        _markDayItem(item, AttendanceStatus.unmarked),
                  ),
                ],
              ),
            ),
          )),
      ],
    );
  }

  void _markDayItem(ResolvedClass item, AttendanceStatus status) {
    if (item.subject == null) return;
    widget.store.markAttendance(
      date: _selectedDay,
      entryId: item.entryId,
      subjectId: item.subject!.id,
      startTime: item.startTime,
      endTime: item.endTime,
      teacherId: item.teacher?.id,
      status: status,
      isExtraClass: item.isExtraClass,
    );
  }
}

class _TopTab extends StatelessWidget {
  const _TopTab({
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
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? p.textPrimary : p.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMarkButton extends StatelessWidget {
  const _MiniMarkButton({
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    return GlassPillButton(
      isActive: active,
      activeColor: color,
      onTap: onTap,
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: active ? color : p.textSecondary,
        ),
      ),
    );
  }
}