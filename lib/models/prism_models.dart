import '../theme/prism_theme.dart';

enum AttendanceStatus { unmarked, present, absent, cancelled }

enum TaskCategory {
  assignment('Assignment'),
  classTest('Class Test'),
  exam('Exam'),
  other('Other');

  const TaskCategory(this.label);
  final String label;
}

class Teacher {
  const Teacher({
    required this.id,
    required this.name,
    this.designation = '',
  });

  final String id;
  final String name;
  final String designation;

  String get displayName =>
      designation.isEmpty ? name : '$name ($designation)';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'designation': designation,
  };

  factory Teacher.fromJson(Map<String, dynamic> j) => Teacher(
    id: j['id'] as String,
    name: j['name'] as String,
    designation: (j['designation'] as String?) ?? '',
  );
}

class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.shortCode,
    this.teacherIds = const [],
  });

  final String id;
  final String name;
  final String shortCode;
  final List<String> teacherIds;

  Subject copyWith({
    String? name,
    String? shortCode,
    List<String>? teacherIds,
  }) =>
      Subject(
        id: id,
        name: name ?? this.name,
        shortCode: shortCode ?? this.shortCode,
        teacherIds: teacherIds ?? this.teacherIds,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'shortCode': shortCode,
    'teacherIds': teacherIds,
  };

  factory Subject.fromJson(Map<String, dynamic> j) => Subject(
    id: j['id'] as String,
    name: j['name'] as String,
    shortCode: j['shortCode'] as String,
    teacherIds: (j['teacherIds'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
  );
}

class ScheduleEntry {
  const ScheduleEntry({
    required this.id,
    required this.weekday, // 1 = Mon ... 7 = Sun
    required this.startTime, // "HH:mm" 24-hour
    required this.endTime, // "HH:mm" 24-hour
    this.subjectId,
    this.teacherId,
    this.isLunch = false,
    this.isFreeSlot = false,
    this.note = '',
  });

  final String id;
  final int weekday;
  final String startTime;
  final String endTime;
  final String? subjectId;
  final String? teacherId;
  final bool isLunch;
  final bool isFreeSlot;
  final String note;

  ScheduleEntry copyWith({
    int? weekday,
    String? startTime,
    String? endTime,
    String? subjectId,
    String? teacherId,
    bool? isLunch,
    bool? isFreeSlot,
    String? note,
  }) =>
      ScheduleEntry(
        id: id,
        weekday: weekday ?? this.weekday,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        subjectId: subjectId ?? this.subjectId,
        teacherId: teacherId ?? this.teacherId,
        isLunch: isLunch ?? this.isLunch,
        isFreeSlot: isFreeSlot ?? this.isFreeSlot,
        note: note ?? this.note,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'weekday': weekday,
    'startTime': startTime,
    'endTime': endTime,
    'subjectId': subjectId,
    'teacherId': teacherId,
    'isLunch': isLunch,
    'isFreeSlot': isFreeSlot,
    'note': note,
  };

  factory ScheduleEntry.fromJson(Map<String, dynamic> j) => ScheduleEntry(
    id: j['id'] as String,
    weekday: j['weekday'] as int,
    startTime: j['startTime'] as String,
    endTime: j['endTime'] as String,
    subjectId: j['subjectId'] as String?,
    teacherId: j['teacherId'] as String?,
    isLunch: (j['isLunch'] as bool?) ?? false,
    isFreeSlot: (j['isFreeSlot'] as bool?) ?? false,
    note: (j['note'] as String?) ?? '',
  );
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.dateKey, // "yyyy-MM-dd"
    required this.entryId,
    required this.subjectId,
    required this.startTime,
    required this.endTime,
    this.teacherId,
    required this.status,
    this.isExtraClass = false,
  });

  final String id;
  final String dateKey;
  final String entryId;
  final String subjectId;
  final String startTime;
  final String endTime;
  final String? teacherId;
  final AttendanceStatus status;
  final bool isExtraClass;

  AttendanceRecord copyWith({AttendanceStatus? status}) => AttendanceRecord(
    id: id,
    dateKey: dateKey,
    entryId: entryId,
    subjectId: subjectId,
    startTime: startTime,
    endTime: endTime,
    teacherId: teacherId,
    status: status ?? this.status,
    isExtraClass: isExtraClass,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'dateKey': dateKey,
    'entryId': entryId,
    'subjectId': subjectId,
    'startTime': startTime,
    'endTime': endTime,
    'teacherId': teacherId,
    'status': status.name,
    'isExtraClass': isExtraClass,
  };

  factory AttendanceRecord.fromJson(Map<String, dynamic> j) => AttendanceRecord(
    id: j['id'] as String,
    dateKey: j['dateKey'] as String,
    entryId: j['entryId'] as String,
    subjectId: j['subjectId'] as String,
    startTime: j['startTime'] as String,
    endTime: j['endTime'] as String,
    teacherId: j['teacherId'] as String?,
    status: AttendanceStatus.values.firstWhere(
          (e) => e.name == j['status'],
      orElse: () => AttendanceStatus.unmarked,
    ),
    isExtraClass: (j['isExtraClass'] as bool?) ?? false,
  );
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.category,
    required this.dueDateTime,
    this.notes = '',
    this.reminderMinutesBefore,
    this.customReminderAt,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String subjectId;
  final TaskCategory category;
  final DateTime dueDateTime;
  final String notes;
  final int? reminderMinutesBefore;
  final DateTime? customReminderAt;
  final bool isDone;

  DateTime? get effectiveReminderTime {
    if (customReminderAt != null) return customReminderAt;
    if (reminderMinutesBefore != null) {
      return dueDateTime.subtract(Duration(minutes: reminderMinutesBefore!));
    }
    return null;
  }

  TaskItem copyWith({
    String? title,
    String? subjectId,
    TaskCategory? category,
    DateTime? dueDateTime,
    String? notes,
    int? reminderMinutesBefore,
    DateTime? customReminderAt,
    bool? isDone,
  }) =>
      TaskItem(
        id: id,
        title: title ?? this.title,
        subjectId: subjectId ?? this.subjectId,
        category: category ?? this.category,
        dueDateTime: dueDateTime ?? this.dueDateTime,
        notes: notes ?? this.notes,
        reminderMinutesBefore:
        reminderMinutesBefore ?? this.reminderMinutesBefore,
        customReminderAt: customReminderAt ?? this.customReminderAt,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subjectId': subjectId,
    'category': category.name,
    'dueDateTime': dueDateTime.toIso8601String(),
    'notes': notes,
    'reminderMinutesBefore': reminderMinutesBefore,
    'customReminderAt': customReminderAt?.toIso8601String(),
    'isDone': isDone,
  };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
    id: j['id'] as String,
    title: j['title'] as String,
    subjectId: j['subjectId'] as String,
    category: TaskCategory.values.firstWhere(
          (e) => e.name == j['category'],
      orElse: () => TaskCategory.assignment,
    ),
    dueDateTime: DateTime.parse(j['dueDateTime'] as String),
    notes: (j['notes'] as String?) ?? '',
    reminderMinutesBefore: j['reminderMinutesBefore'] as int?,
    customReminderAt: j['customReminderAt'] != null
        ? DateTime.parse(j['customReminderAt'] as String)
        : null,
    isDone: (j['isDone'] as bool?) ?? false,
  );
}

class AppSettings {
  const AppSettings({
    this.themePreset = PrismThemePreset.obsidianIndigo,
    this.isDarkMode = true,
    this.targetPercentage = 75,
    this.enableTargetThreshold = true,
    this.showFreeAndLunch = true,
    this.includeSaturdayInWidget = true,
    this.widgetTheme = 'dark', // 'follow' | 'dark' | 'transparent'
    this.autoCheckUpdates = true,
  });

  final PrismThemePreset themePreset;
  final bool isDarkMode;
  final int targetPercentage;
  final bool enableTargetThreshold;
  final bool showFreeAndLunch;
  final bool includeSaturdayInWidget;
  final String widgetTheme;
  final bool autoCheckUpdates;

  AppSettings copyWith({
    PrismThemePreset? themePreset,
    bool? isDarkMode,
    int? targetPercentage,
    bool? enableTargetThreshold,
    bool? showFreeAndLunch,
    bool? includeSaturdayInWidget,
    String? widgetTheme,
    bool? autoCheckUpdates,
  }) =>
      AppSettings(
        themePreset: themePreset ?? this.themePreset,
        isDarkMode: isDarkMode ?? this.isDarkMode,
        targetPercentage: targetPercentage ?? this.targetPercentage,
        enableTargetThreshold:
        enableTargetThreshold ?? this.enableTargetThreshold,
        showFreeAndLunch: showFreeAndLunch ?? this.showFreeAndLunch,
        includeSaturdayInWidget:
        includeSaturdayInWidget ?? this.includeSaturdayInWidget,
        widgetTheme: widgetTheme ?? this.widgetTheme,
        autoCheckUpdates: autoCheckUpdates ?? this.autoCheckUpdates,
      );

  Map<String, dynamic> toJson() => {
    'themePreset': themePreset.name,
    'isDarkMode': isDarkMode,
    'targetPercentage': targetPercentage,
    'enableTargetThreshold': enableTargetThreshold,
    'showFreeAndLunch': showFreeAndLunch,
    'includeSaturdayInWidget': includeSaturdayInWidget,
    'widgetTheme': widgetTheme,
    'autoCheckUpdates': autoCheckUpdates,
  };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    themePreset: PrismThemePreset.values.firstWhere(
          (e) => e.name == j['themePreset'],
      orElse: () => PrismThemePreset.obsidianIndigo,
    ),
    isDarkMode: (j['isDarkMode'] as bool?) ?? true,
    targetPercentage: (j['targetPercentage'] as int?) ?? 75,
    enableTargetThreshold: (j['enableTargetThreshold'] as bool?) ?? true,
    showFreeAndLunch: (j['showFreeAndLunch'] as bool?) ?? true,
    includeSaturdayInWidget:
    (j['includeSaturdayInWidget'] as bool?) ?? true,
    widgetTheme: (j['widgetTheme'] as String?) ?? 'dark',
    autoCheckUpdates: (j['autoCheckUpdates'] as bool?) ?? true,
  );
}

/// Resolved class item for a specific date (used by Routine, Calendar & Widgets).
class ResolvedClass {
  const ResolvedClass({
    required this.entryId,
    required this.dateKey,
    required this.startTime,
    required this.endTime,
    this.subject,
    this.teacher,
    required this.status,
    this.isLunch = false,
    this.isFreeSlot = false,
    this.isExtraClass = false,
    this.note = '',
  });

  final String entryId;
  final String dateKey;
  final String startTime;
  final String endTime;
  final Subject? subject;
  final Teacher? teacher;
  final AttendanceStatus status;
  final bool isLunch;
  final bool isFreeSlot;
  final bool isExtraClass;
  final String note;
}

/// Computed attendance analytics for a subject (or overall).
class SubjectStats {
  const SubjectStats({
    required this.subject,
    required this.attended,
    required this.absent,
    required this.targetPercentage,
    required this.absentRecords,
  });

  final Subject subject;
  final int attended;
  final int absent;
  final int targetPercentage;
  final List<AttendanceRecord> absentRecords;

  int get totalHappened => attended + absent;

  double get percentage =>
      totalHappened == 0 ? 100.0 : (attended / totalHappened) * 100.0;

  /// Consecutive classes needed to reach [targetPercentage].
  int get classesNeeded {
    if (totalHappened == 0) return 0;
    final t = targetPercentage / 100.0;
    if (percentage >= targetPercentage) return 0;
    if (t >= 1.0) return 999;
    final needed = ((t * totalHappened - attended) / (1.0 - t)).ceil();
    return needed < 0 ? 0 : needed;
  }

  /// How many upcoming classes can be missed while staying >= [targetPercentage].
  int get safeToMiss {
    if (totalHappened == 0) return 0;
    final t = targetPercentage / 100.0;
    if (percentage < targetPercentage || t <= 0) return 0;
    final maxTotal = (attended / t).floor();
    final margin = maxTotal - totalHappened;
    return margin < 0 ? 0 : margin;
  }
}

/// Utility for formatting "HH:mm" -> "09:00 AM".
String formatTime12h(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return hhmm;
  final h = int.tryParse(parts[0]) ?? 0;
  final m = int.tryParse(parts[1]) ?? 0;
  final period = h >= 12 ? 'PM' : 'AM';
  final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
  return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}$period';
}

String toDateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';