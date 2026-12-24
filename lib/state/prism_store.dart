import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/default_seed.dart';
import '../models/prism_models.dart';
import '../services/widget_service.dart';

class PrismStore extends ChangeNotifier {
  static const _storageKey = 'prism_app_state_v1';

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<Teacher> _teachers = [];
  List<Subject> _subjects = [];
  List<ScheduleEntry> _schedule = [];
  List<AttendanceRecord> _attendance = [];
  List<TaskItem> _tasks = [];
  AppSettings _settings = const AppSettings();

  List<Teacher> get teachers => List.unmodifiable(_teachers);
  List<Subject> get subjects => List.unmodifiable(_subjects);
  List<ScheduleEntry> get schedule => List.unmodifiable(_schedule);
  List<AttendanceRecord> get attendance => List.unmodifiable(_attendance);
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  AppSettings get settings => _settings;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _loadFromMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seedDefaults();
      }
    } else {
      _seedDefaults();
      await _persist();
    }
    _loaded = true;
    notifyListeners();
  }

  void _seedDefaults() {
    _teachers = DefaultSeed.teachers();
    _subjects = DefaultSeed.subjects();
    _schedule = DefaultSeed.schedule();
    _attendance = [];
    _tasks = [];
    _settings = const AppSettings();
  }

  void _loadFromMap(Map<String, dynamic> map) {
    _teachers = (map['teachers'] as List<dynamic>? ?? [])
        .map((e) => Teacher.fromJson(e as Map<String, dynamic>))
        .toList();
    _subjects = (map['subjects'] as List<dynamic>? ?? [])
        .map((e) => Subject.fromJson(e as Map<String, dynamic>))
        .toList();
    _schedule = (map['schedule'] as List<dynamic>? ?? [])
        .map((e) => ScheduleEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    _attendance = (map['attendance'] as List<dynamic>? ?? [])
        .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    _tasks = (map['tasks'] as List<dynamic>? ?? [])
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList();
    _settings = map['settings'] != null
        ? AppSettings.fromJson(map['settings'] as Map<String, dynamic>)
        : const AppSettings();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, exportToJson());
    WidgetService.syncAll(this);
  }

  String exportToJson() => const JsonEncoder.withIndent('  ').convert({
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'teachers': _teachers.map((e) => e.toJson()).toList(),
    'subjects': _subjects.map((e) => e.toJson()).toList(),
    'schedule': _schedule.map((e) => e.toJson()).toList(),
    'attendance': _attendance.map((e) => e.toJson()).toList(),
    'tasks': _tasks.map((e) => e.toJson()).toList(),
    'settings': _settings.toJson(),
  });

  Future<bool> importFromJson(String jsonStr) async {
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      _loadFromMap(map);
      await _persist();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Lookups ────────────────────────────────────────────────────────────────

  Subject? subjectById(String? id) {
    if (id == null) return null;
    for (final s in _subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  Teacher? teacherById(String? id) {
    if (id == null) return null;
    for (final t in _teachers) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Checks if [date] is the 2nd or 4th Saturday of the month (Mentor-Mentee rule).
  bool _isSecondOrFourthSaturday(DateTime date) {
    if (date.weekday != DateTime.saturday) return false;
    final occurrence = ((date.day - 1) ~/ 7) + 1;
    return occurrence == 2 || occurrence == 4;
  }

  /// Returns all resolved classes (template + extra classes) for a given date.
  List<ResolvedClass> classesForDate(DateTime date, {bool includeFreeAndLunch = true}) {
    final key = toDateKey(date);
    final dayEntries = _schedule.where((e) => e.weekday == date.weekday).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final result = <ResolvedClass>[];

    for (final entry in dayEntries) {
      // KINS rule: No class on 2nd & 4th Saturdays from 4:00 to 5:00 PM
      if (entry.id == 'sat_7' && _isSecondOrFourthSaturday(date)) {
        if (includeFreeAndLunch) {
          result.add(ResolvedClass(
            entryId: entry.id,
            dateKey: key,
            startTime: entry.startTime,
            endTime: entry.endTime,
            status: AttendanceStatus.unmarked,
            isFreeSlot: true,
            note: 'Mentor-Mentee Meeting (No Class)',
          ));
        }
        continue;
      }

      if ((entry.isLunch || entry.isFreeSlot) && !includeFreeAndLunch) {
        continue;
      }

      final record = _findRecord(key, entry.id);
      result.add(ResolvedClass(
        entryId: entry.id,
        dateKey: key,
        startTime: entry.startTime,
        endTime: entry.endTime,
        subject: subjectById(entry.subjectId),
        teacher: teacherById(entry.teacherId),
        status: record?.status ?? AttendanceStatus.unmarked,
        isLunch: entry.isLunch,
        isFreeSlot: entry.isFreeSlot,
        note: entry.note,
      ));
    }

    // Append any extra classes logged for this specific date
    final extras = _attendance
        .where((r) => r.dateKey == key && r.isExtraClass)
        .toList();
    for (final ex in extras) {
      result.add(ResolvedClass(
        entryId: ex.entryId,
        dateKey: key,
        startTime: ex.startTime,
        endTime: ex.endTime,
        subject: subjectById(ex.subjectId),
        teacher: teacherById(ex.teacherId),
        status: ex.status,
        isExtraClass: true,
        note: 'Extra Class',
      ));
    }

    result.sort((a, b) => a.startTime.compareTo(b.startTime));
    return result;
  }

  AttendanceRecord? _findRecord(String dateKey, String entryId) {
    for (final r in _attendance) {
      if (r.dateKey == dateKey && r.entryId == entryId) return r;
    }
    return null;
  }

  // ── Attendance Actions ─────────────────────────────────────────────────────

  Future<void> markAttendance({
    required DateTime date,
    required String entryId,
    required String subjectId,
    required String startTime,
    required String endTime,
    String? teacherId,
    required AttendanceStatus status,
    bool isExtraClass = false,
  }) async {
    final key = toDateKey(date);
    final idx = _attendance.indexWhere(
          (r) => r.dateKey == key && r.entryId == entryId,
    );

    if (status == AttendanceStatus.unmarked && !isExtraClass) {
      if (idx != -1) _attendance.removeAt(idx);
    } else if (idx != -1) {
      _attendance[idx] = _attendance[idx].copyWith(status: status);
    } else {
      _attendance.add(AttendanceRecord(
        id: '${key}_$entryId',
        dateKey: key,
        entryId: entryId,
        subjectId: subjectId,
        startTime: startTime,
        endTime: endTime,
        teacherId: teacherId,
        status: status,
        isExtraClass: isExtraClass,
      ));
    }
    await _persist();
    notifyListeners();
  }

  Future<void> removeExtraClass(String dateKey, String entryId) async {
    _attendance.removeWhere(
          (r) => r.dateKey == dateKey && r.entryId == entryId && r.isExtraClass,
    );
    await _persist();
    notifyListeners();
  }

  // ── Attendance Analytics ───────────────────────────────────────────────────

  List<SubjectStats> allSubjectStats() {
    return _subjects.map((sub) {
      final recs = _attendance.where((r) => r.subjectId == sub.id).toList();
      final attended =
          recs.where((r) => r.status == AttendanceStatus.present).length;
      final absentRecs =
      recs.where((r) => r.status == AttendanceStatus.absent).toList()
        ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
      return SubjectStats(
        subject: sub,
        attended: attended,
        absent: absentRecs.length,
        targetPercentage: _settings.targetPercentage,
        absentRecords: absentRecs,
      );
    }).toList();
  }

  ({int attended, int total, double percentage}) overallAttendance() {
    final attended =
        _attendance.where((r) => r.status == AttendanceStatus.present).length;
    final absent =
        _attendance.where((r) => r.status == AttendanceStatus.absent).length;
    final total = attended + absent;
    final pct = total == 0 ? 100.0 : (attended / total) * 100.0;
    return (attended: attended, total: total, percentage: pct);
  }

  // ── Settings & CRUD ────────────────────────────────────────────────────────

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _persist();
    notifyListeners();
  }

  Future<void> upsertTeacher(Teacher teacher) async {
    final idx = _teachers.indexWhere((t) => t.id == teacher.id);
    if (idx != -1) {
      _teachers[idx] = teacher;
    } else {
      _teachers.add(teacher);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteTeacher(String id) async {
    _teachers.removeWhere((t) => t.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> upsertSubject(Subject subject) async {
    final idx = _subjects.indexWhere((s) => s.id == subject.id);
    if (idx != -1) {
      _subjects[idx] = subject;
    } else {
      _subjects.add(subject);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteSubject(String id) async {
    _subjects.removeWhere((s) => s.id == id);
    _schedule.removeWhere((e) => e.subjectId == id);
    await _persist();
    notifyListeners();
  }

  Future<void> upsertScheduleEntry(ScheduleEntry entry) async {
    final idx = _schedule.indexWhere((e) => e.id == entry.id);
    if (idx != -1) {
      _schedule[idx] = entry;
    } else {
      _schedule.add(entry);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteScheduleEntry(String id) async {
    _schedule.removeWhere((e) => e.id == id);
    await _persist();
    notifyListeners();
  }

  Future<void> upsertTask(TaskItem task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      _tasks[idx] = task;
    } else {
      _tasks.add(task);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _persist();
    notifyListeners();
  }
}