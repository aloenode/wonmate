import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/state_store.dart';
import 'models.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.guides,
    required this.store,
    this._state = const AppState(),
    this.recovered = false,
    DateTime Function()? clock,
  }) : now = clock ?? DateTime.now;
  static Future<AppController> load(StateStore store) async {
    final raw =
        jsonDecode(await rootBundle.loadString('assets/data/guides.json'))
            as Map;
    final guides = (raw['guides'] as List)
        .map((g) => Guide.fromJson(Map<String, dynamic>.from(g as Map)))
        .toList();
    if (guides.map((g) => g.id).toSet().length != guides.length) {
      throw const FormatException('Duplicate guide ids.');
    }
    final result = await store.load();
    return AppController(
      guides: guides,
      store: store,
      state: result.state,
      recovered: result.recovered,
    );
  }

  final List<Guide> guides;
  final StateStore store;
  final DateTime Function() now;
  AppState _state;
  bool busy = false, recovered;
  String? error;
  AppState get state => _state;
  StudentProfile get profile => _state.profile ?? const StudentProfile();
  String get locale => profile.locale;
  List<PlannedTask> get tasks {
    final result = <PlannedTask>[
      ...guides
          .where((g) => g.appliesTo(profile))
          .map(
            (g) => PlannedTask(
              id: g.id,
              stage: g.stage,
              title: g.title.read(locale),
              record: _state.record(g.id),
              guide: g,
            ),
          ),
      ..._state.personalTasks.map(
        (p) => PlannedTask(
          id: p.id,
          stage: p.stage,
          title: p.title,
          record: _state.record(p.id),
          personal: p,
        ),
      ),
    ];
    return result;
  }

  List<PlannedTask> get active =>
      tasks.where((t) => t.record.status != TaskStatus.skipped).toList();
  List<PlannedTask> get pending =>
      active.where((t) => t.record.status != TaskStatus.done).toList();
  List<PlannedTask> get nextTasks {
    final result = pending;
    result.sort((a, b) {
      final ad = a.record.targetDate, bd = b.record.targetDate;
      if (ad != null && bd != null) return ad.compareTo(bd);
      if (ad != null) return -1;
      if (bd != null) return 1;
      final stageA = a.stage == profile.stage
          ? -1
          : journeyStages.indexOf(a.stage);
      final stageB = b.stage == profile.stage
          ? -1
          : journeyStages.indexOf(b.stage);
      if (stageA != stageB) return stageA.compareTo(stageB);
      return tasks
          .indexWhere((t) => t.id == a.id)
          .compareTo(tasks.indexWhere((t) => t.id == b.id));
    });
    return result;
  }

  int get completed =>
      active.where((t) => t.record.status == TaskStatus.done).length;
  double get progress => active.isEmpty ? 0 : completed / active.length;
  List<PlannedTask> get scheduled =>
      nextTasks.where((t) => t.record.targetDate != null).toList();

  Future<bool> _commit(AppState candidate) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await store.save(candidate);
      _state = candidate;
      recovered = false;
      return true;
    } catch (_) {
      error = 'save';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(StudentProfile value) =>
      _commit(_state.copy(profile: value));
  bool _hasTask(String id) =>
      guides.any((g) => g.id == id) ||
      _state.personalTasks.any((p) => p.id == id);
  Future<bool> setStatus(String id, TaskStatus status) => !_hasTask(id)
      ? Future.value(false)
      : _commit(
          _state.copy(
            records: {
              ..._state.records,
              id: _state.record(id).withStatus(status, now()),
            },
          ),
        );
  Future<bool> saveTaskDetails(String id, String note, DateTime? date) =>
      !_hasTask(id) || note.length > 4000
      ? Future.value(false)
      : _commit(
          _state.copy(
            records: {
              ..._state.records,
              id: _state.record(id).withDetails(note.trim(), date),
            },
          ),
        );

  Future<String?> savePersonalTask({
    String? id,
    required String title,
    required String stage,
    required String note,
    DateTime? date,
  }) async {
    if (title.trim().isEmpty ||
        title.trim().length > 120 ||
        note.length > 4000 ||
        !journeyStages.contains(stage)) {
      return null;
    }
    if (id != null &&
        (!id.startsWith('personal-') ||
            !_state.personalTasks.any((p) => p.id == id))) {
      return null;
    }
    final taskId = id ?? 'personal-${now().microsecondsSinceEpoch}';
    final tasks = [..._state.personalTasks];
    final index = tasks.indexWhere((p) => p.id == taskId);
    final task = PersonalTask(id: taskId, title: title.trim(), stage: stage);
    if (index == -1) {
      tasks.add(task);
    } else {
      tasks[index] = task;
    }
    final ok = await _commit(
      _state.copy(
        personalTasks: tasks,
        records: {
          ..._state.records,
          taskId: _state.record(taskId).withDetails(note.trim(), date),
        },
      ),
    );
    return ok ? taskId : null;
  }

  Future<bool> deletePersonalTask(String id) async {
    if (!_state.personalTasks.any((p) => p.id == id)) return false;
    return _commit(
      _state.copy(
        personalTasks: _state.personalTasks.where((p) => p.id != id).toList(),
        records: {..._state.records}..remove(id),
      ),
    );
  }

  Future<bool> importBackup(String raw) async {
    if (raw.length > 1000000) throw const FormatException('Backup too large');
    final candidate = AppState.decode(raw);
    if (candidate.profile == null) {
      throw const FormatException('Backup has no profile');
    }
    return _commit(candidate);
  }

  Future<bool> reset() async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await store.clear();
      _state = const AppState();
      recovered = false;
      return true;
    } catch (_) {
      error = 'save';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void dismissError() {
    error = null;
    notifyListeners();
  }
}
