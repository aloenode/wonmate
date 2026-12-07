import 'dart:convert';

const journeyStages = ['before', 'arrival', 'semester'];
const studentTypes = ['degree', 'exchange', 'language', 'unknown'];
const stayLengths = ['unknown', 'over90', 'short'];

class UnsupportedBackupVersion implements Exception {
  const UnsupportedBackupVersion(this.version);
  final Object? version;
  @override
  String toString() =>
      'Unsupported backup version: $version. Data was not changed.';
}

DateTime? parseStoredDate(Object? value) {
  if (value == null) return null;
  if (value is! String) throw const FormatException('Invalid saved date.');
  final match = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})\.(\d{3,6})Z?$',
  ).firstMatch(value);
  if (match == null) throw const FormatException('Invalid saved date format.');
  final date = DateTime.parse(value);
  final parts = List.generate(6, (i) => int.parse(match.group(i + 1)!));
  if (date.year != parts[0] ||
      date.month != parts[1] ||
      date.day != parts[2] ||
      date.hour != parts[3] ||
      date.minute != parts[4] ||
      date.second != parts[5] ||
      date.year < 2000 ||
      date.year > 2100) {
    throw const FormatException('Invalid saved calendar date.');
  }
  return date;
}

class LocalText {
  const LocalText(this.en, this.ko);
  factory LocalText.fromJson(Map<String, dynamic> json) =>
      LocalText(json['en'] as String, json['ko'] as String);
  final String en;
  final String ko;
  String read(String locale) => locale == 'ko' ? ko : en;
}

class GuideSource {
  const GuideSource(this.title, this.publisher, this.url, this.checkedAt);
  factory GuideSource.fromJson(Map<String, dynamic> json) {
    final url = Uri.parse(json['url'] as String);
    if (url.scheme != 'https' || url.host.isEmpty) {
      throw const FormatException('Guide source must be an HTTPS URL.');
    }
    return GuideSource(
      json['title'] as String,
      json['publisher'] as String,
      url,
      DateTime.parse(json['checkedAt'] as String),
    );
  }
  final String title;
  final String publisher;
  final Uri url;
  final DateTime checkedAt;
}

class Guide {
  const Guide({
    required this.id,
    required this.stage,
    required this.category,
    required this.title,
    required this.summary,
    required this.types,
    required this.stayIntent,
    required this.items,
    required this.steps,
    required this.completion,
    required this.source,
    required this.caution,
    required this.needsSchoolCheck,
    required this.keywords,
    this.recurrence,
  });
  factory Guide.fromJson(Map<String, dynamic> json) {
    if (!journeyStages.contains(json['stage'])) {
      throw const FormatException('Invalid guide stage.');
    }
    final audience = json['audience'] as Map<String, dynamic>;
    List<LocalText> texts(String field) => (json[field] as List)
        .map(
          (value) =>
              LocalText.fromJson(Map<String, dynamic>.from(value as Map)),
        )
        .toList(growable: false);
    return Guide(
      id: json['id'] as String,
      stage: json['stage'] as String,
      category: json['category'] as String,
      title: LocalText.fromJson(json['title'] as Map<String, dynamic>),
      summary: LocalText.fromJson(json['summary'] as Map<String, dynamic>),
      types: List<String>.from(audience['studentTypes'] as List),
      stayIntent: audience['stayIntent'] as String,
      items: texts('requiredItems'),
      steps: texts('steps'),
      completion: LocalText.fromJson(
        json['completion'] as Map<String, dynamic>,
      ),
      source: GuideSource.fromJson(json['source'] as Map<String, dynamic>),
      caution: LocalText.fromJson(json['caution'] as Map<String, dynamic>),
      needsSchoolCheck: json['verification'] == 'school-confirmation-required',
      keywords: List<String>.from(json['keywords'] as List),
      recurrence: json['recurrence'] as String?,
    );
  }
  final String id, stage, category, stayIntent;
  final LocalText title, summary, completion, caution;
  final List<String> types, keywords;
  final List<LocalText> items, steps;
  final GuideSource source;
  final bool needsSchoolCheck;
  final String? recurrence;

  bool appliesTo(StudentProfile profile) =>
      (profile.studentType == 'unknown' ||
          types.contains(profile.studentType)) &&
      !(stayIntent == 'over90' && profile.stayLength == 'short');

  bool needsApplicabilityCheck(StudentProfile profile) =>
      profile.studentType == 'unknown' ||
      (stayIntent == 'over90' && profile.stayLength == 'unknown');

  bool matches(String query) {
    final text =
        '${title.en} ${title.ko} ${summary.en} ${summary.ko} '
                '$category ${keywords.join(' ')} ${steps.map((s) => '${s.en} ${s.ko}').join(' ')}'
            .toLowerCase();
    return query
        .toLowerCase()
        .trim()
        .split(RegExp(r'\s+'))
        .every(text.contains);
  }
}

class StudentProfile {
  const StudentProfile({
    this.locale = 'en',
    this.stage = 'before',
    this.studentType = 'unknown',
    this.stayLength = 'unknown',
    this.university = '',
    this.arrivalDate,
  });
  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    if (!['en', 'ko'].contains(json['locale']) ||
        !journeyStages.contains(json['stage']) ||
        !studentTypes.contains(json['studentType']) ||
        !stayLengths.contains(json['stayLength']) ||
        (json['university'] as String).length > 80) {
      throw const FormatException('Invalid profile values.');
    }
    return StudentProfile(
      locale: json['locale'] as String,
      stage: json['stage'] as String,
      studentType: json['studentType'] as String,
      stayLength: json['stayLength'] as String,
      university: (json['university'] as String).trim(),
      arrivalDate: parseStoredDate(json['arrivalDate']),
    );
  }
  final String locale, stage, studentType, stayLength, university;
  final DateTime? arrivalDate;
  Map<String, dynamic> toJson() => {
    'locale': locale,
    'stage': stage,
    'studentType': studentType,
    'stayLength': stayLength,
    'university': university,
    'arrivalDate': arrivalDate?.toIso8601String(),
  };
}

enum TaskStatus { todo, doing, done, skipped }

class TaskRecord {
  const TaskRecord({
    this.status = TaskStatus.todo,
    this.note = '',
    this.targetDate,
    this.completedAt,
  });
  factory TaskRecord.fromJson(Map<String, dynamic> json) {
    final status = TaskStatus.values.byName(json['status'] as String);
    final completed = parseStoredDate(json['completedAt']);
    final note = json['note'] as String;
    if (note.length > 4000 ||
        (status == TaskStatus.done) != (completed != null)) {
      throw const FormatException('Inconsistent saved task.');
    }
    return TaskRecord(
      status: status,
      note: note,
      targetDate: parseStoredDate(json['targetDate']),
      completedAt: completed,
    );
  }
  final TaskStatus status;
  final String note;
  final DateTime? targetDate, completedAt;
  Map<String, dynamic> toJson() => {
    'status': status.name,
    'note': note,
    'targetDate': targetDate?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };
  TaskRecord withStatus(TaskStatus value, DateTime now) => TaskRecord(
    status: value,
    note: note,
    targetDate: targetDate,
    completedAt: value == TaskStatus.done ? now : null,
  );
  TaskRecord withDetails(String newNote, DateTime? date) => TaskRecord(
    status: status,
    note: newNote,
    targetDate: date,
    completedAt: completedAt,
  );
}

class PersonalTask {
  const PersonalTask({
    required this.id,
    required this.title,
    required this.stage,
  });
  factory PersonalTask.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final title = (json['title'] as String).trim();
    if (!id.startsWith('personal-') ||
        title.isEmpty ||
        title.length > 120 ||
        !journeyStages.contains(json['stage'])) {
      throw const FormatException('Invalid personal task.');
    }
    return PersonalTask(id: id, title: title, stage: json['stage'] as String);
  }
  final String id, title, stage;
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'stage': stage};
}

class AppState {
  const AppState({
    this.profile,
    this.records = const {},
    this.personalTasks = const [],
  });
  factory AppState.decode(String value) {
    final json = Map<String, dynamic>.from(jsonDecode(value) as Map);
    if (json['schemaVersion'] is! int) {
      throw const FormatException('Missing backup version.');
    }
    if (json['schemaVersion'] != 1) {
      throw UnsupportedBackupVersion(json['schemaVersion']);
    }
    final rawRecords = Map<String, dynamic>.from(json['records'] as Map);
    final personal = (json['personalTasks'] as List)
        .map((v) => PersonalTask.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList();
    if (personal.map((p) => p.id).toSet().length != personal.length) {
      throw const FormatException('Duplicate personal tasks.');
    }
    final profile = json['profile'] == null
        ? null
        : StudentProfile.fromJson(
            Map<String, dynamic>.from(json['profile'] as Map),
          );
    return AppState(
      profile: profile,
      records: rawRecords.map(
        (key, value) => MapEntry(
          key,
          TaskRecord.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      ),
      personalTasks: personal,
    );
  }
  final StudentProfile? profile;
  final Map<String, TaskRecord> records;
  final List<PersonalTask> personalTasks;
  TaskRecord record(String id) => records[id] ?? const TaskRecord();
  String encode() => jsonEncode({
    'schemaVersion': 1,
    'profile': profile?.toJson(),
    'records': records.map((key, value) => MapEntry(key, value.toJson())),
    'personalTasks': personalTasks.map((p) => p.toJson()).toList(),
  });
  AppState copy({
    StudentProfile? profile,
    Map<String, TaskRecord>? records,
    List<PersonalTask>? personalTasks,
  }) => AppState(
    profile: profile ?? this.profile,
    records: records ?? this.records,
    personalTasks: personalTasks ?? this.personalTasks,
  );
}

class PlannedTask {
  const PlannedTask({
    required this.id,
    required this.stage,
    required this.title,
    required this.record,
    this.guide,
    this.personal,
  });
  final String id, stage, title;
  final TaskRecord record;
  final Guide? guide;
  final PersonalTask? personal;
  bool get isPersonal => personal != null;
}
