import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../models/prism_models.dart';
import '../state/prism_store.dart';

/// Top-level background callback for interactive Android home screen widget taps.
@pragma('vm:entry-point')
Future<void> prismWidgetCallback(Uri? uri) async {
  if (uri == null || uri.host != 'mark') return;

  final dateStr = uri.queryParameters['date'];
  final entryId = uri.queryParameters['entryId'];
  final subjectId = uri.queryParameters['subjectId'];
  final startTime = uri.queryParameters['start'] ?? '';
  final endTime = uri.queryParameters['end'] ?? '';
  final statusStr = uri.queryParameters['status'] ?? 'unmarked';

  if (dateStr == null || entryId == null || subjectId == null) return;
  final date = DateTime.tryParse(dateStr);
  if (date == null) return;

  final status = AttendanceStatus.values.firstWhere(
        (e) => e.name == statusStr,
    orElse: () => AttendanceStatus.unmarked,
  );

  final store = PrismStore();
  await store.init();
  await store.markAttendance(
    date: date,
    entryId: entryId,
    subjectId: subjectId,
    startTime: startTime,
    endTime: endTime,
    status: status,
  );
  await WidgetService.syncAll(store);
}

class WidgetService {
  static const dailyProvider = 'DailyRoutineWidgetProvider';
  static const weeklyProvider = 'WeeklyRoutineWidgetProvider';
  static const tasksProvider = 'UpcomingDeadlinesWidgetProvider';

  static Future<void> syncAll(PrismStore store) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final s = store.settings;

      // 1. Today's Classes payload
      final todayClasses = store
          .classesForDate(today, includeFreeAndLunch: false)
          .where((c) => c.subject != null)
          .map((c) => {
        'entryId': c.entryId,
        'dateKey': c.dateKey,
        'subjectId': c.subject!.id,
        'subjectName': c.subject!.name,
        'shortCode': c.subject!.shortCode,
        'teacher': c.teacher?.name ?? '',
        'startTime': c.startTime,
        'endTime': c.endTime,
        'status': c.status.name,
      })
          .toList();

      // 2. Weekly Routine payload (symmetrical time-aligned grid)
      final monday = today.subtract(Duration(days: today.weekday - 1));
      final dayCount = s.includeSaturdayInWidget ? 6 : 5;

      // Gather all unique start times across the displayed weekdays
      final timeSet = <String>{};
      final rawDays = [];
      for (var i = 0; i < dayCount; i++) {
        final d = monday.add(Duration(days: i));
        final slots = store.classesForDate(d, includeFreeAndLunch: true);
        for (final slot in slots) {
          timeSet.add(slot.startTime);
        }
        rawDays.add((d, slots));
      }

      final timeHeaders = timeSet.toList()..sort();
      final weekRows = [];

      for (final (d, slots) in rawDays) {
        final cells = [];
        for (final colTime in timeHeaders) {
          // Match exact start OR a multi-hour class covering this column (e.g. 08:00-12:00)
          ResolvedClass? matched;
          for (final slot in slots) {
            if (slot.startTime == colTime ||
                (slot.startTime.compareTo(colTime) < 0 &&
                    slot.endTime.compareTo(colTime) > 0)) {
              matched = slot;
              break;
            }
          }

          if (matched == null) {
            cells.add({
              'label': '',
              'isLunch': false,
              'isEmpty': true,
              'status': 'unmarked',
            });
          } else {
            cells.add({
              'label': matched.isLunch
                  ? 'Lunch'
                  : (matched.isFreeSlot
                  ? ''
                  : (matched.subject?.shortCode ?? '')),
              'isLunch': matched.isLunch,
              'isEmpty': matched.isFreeSlot,
              'status': matched.status.name,
            });
          }
        }

        weekRows.add({
          'dayLabel': DateFormat('E').format(d),
          'isToday': toDateKey(d) == toDateKey(today),
          'cells': cells,
        });
      }

    // 3. Upcoming Deadlines payload
    final pendingTasks = store.tasks.where((t) => !t.isDone).toList()
    ..sort((a, b) => a.dueDateTime.compareTo(b.dueDateTime));
    final taskPayloads = pendingTasks.take(5).map((t) {
    final sub = store.subjectById(t.subjectId);
    final isOverdue = t.dueDateTime.isBefore(now);
    final isToday = toDateKey(t.dueDateTime) == toDateKey(today);
    final badge = isOverdue
    ? 'Overdue'
        : (isToday ? 'Today' : DateFormat('d MMM').format(t.dueDateTime));
    return {
    'title': '${sub?.shortCode ?? 'TASK'} · ${t.title}',
    'badge': badge,
    'isOverdue': isOverdue,
    };
    }).toList();

    await Future.wait([
      HomeWidget.saveWidgetData<String>(
        'weekly_headers_json',
        jsonEncode(timeHeaders),
      ),
    HomeWidget.saveWidgetData<String>(
    'today_date_label',
    DateFormat('d MMM').format(today),
    ),
    HomeWidget.saveWidgetData<String>(
    'today_classes_json',
    jsonEncode(todayClasses),
    ),
    HomeWidget.saveWidgetData<String>(
    'weekly_grid_json',
    jsonEncode(weekRows),
    ),
    HomeWidget.saveWidgetData<String>(
    'weekly_range_label',
    s.includeSaturdayInWidget ? 'Mon – Sat' : 'Mon – Fri',
    ),
    HomeWidget.saveWidgetData<String>(
    'upcoming_tasks_json',
    jsonEncode(taskPayloads),
    ),
    HomeWidget.saveWidgetData<int>(
    'upcoming_tasks_count',
    pendingTasks.length,
    ),
    HomeWidget.saveWidgetData<String>('widget_theme', s.widgetTheme),
    HomeWidget.saveWidgetData<bool>('app_is_dark', s.isDarkMode),
    ]);

    await Future.wait([
    HomeWidget.updateWidget(androidName: dailyProvider),
    HomeWidget.updateWidget(androidName: weeklyProvider),
    HomeWidget.updateWidget(androidName: tasksProvider),
    ]);
    } catch (e) {
    debugPrint('Widget sync skipped: $e');
    }
  }

  static Future<void> pinWidget(String androidProviderName) async {
    await HomeWidget.requestPinWidget(androidName: androidProviderName);
  }
}