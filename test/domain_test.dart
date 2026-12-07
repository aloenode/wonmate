import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wonmate/data/state_store.dart';
import 'package:wonmate/domain/app_controller.dart';
import 'package:wonmate/domain/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Guide> guides;
  final now = DateTime(2026, 12, 6, 10);
  const profile = StudentProfile(studentType: 'degree', stayLength: 'over90');

  AppController controller({
    AppState state = const AppState(profile: profile),
    StateStore? store,
  }) => AppController(
    guides: guides,
    state: state,
    store: store ?? MemoryStateStore(state),
    clock: () => now,
  );

  setUpAll(() async {
    final data =
        jsonDecode(await rootBundle.loadString('assets/data/guides.json'))
            as Map<String, dynamic>;
    guides = (data['guides'] as List)
        .map((g) => Guide.fromJson(Map<String, dynamic>.from(g as Map)))
        .toList();
  });

  group('Applicability and retained records', () {
    test('unknown profile leaves conditional tasks visible for checking', () {
      final app = controller(state: const AppState());
      expect(app.tasks.map((t) => t.id), contains('residence-registration'));
      final registration = guides.firstWhere(
        (g) => g.id == 'residence-registration',
      );
      expect(registration.needsApplicabilityCheck(app.profile), isTrue);
      expect(app.profile.studentType, 'unknown');
      expect(app.profile.stayLength, 'unknown');
      app.dispose();
    });

    test(
      'short stay excludes registration without deleting its history',
      () async {
        final app = controller();
        final target = DateTime(2026, 12, 12);
        await app.saveTaskDetails(
          'residence-registration',
          'Submitted in person',
          target,
        );
        await app.setStatus('residence-registration', TaskStatus.done);
        final before = app.state.record('residence-registration');

        expect(
          await app.saveProfile(
            const StudentProfile(
              studentType: 'exchange',
              stayLength: 'short',
              stage: 'arrival',
            ),
          ),
          isTrue,
        );
        expect(
          app.tasks.map((t) => t.id),
          isNot(contains('residence-registration')),
        );
        expect(app.state.record('residence-registration').note, before.note);
        expect(app.state.record('residence-registration').completedAt, now);

        await app.saveProfile(
          const StudentProfile(
            studentType: 'exchange',
            stayLength: 'over90',
            stage: 'arrival',
          ),
        );
        final restored = app.tasks.firstWhere(
          (t) => t.id == 'residence-registration',
        );
        expect(restored.record.status, TaskStatus.done);
        expect(restored.record.targetDate, target);
        expect(restored.record.note, 'Submitted in person');
        app.dispose();
      },
    );

    test(
      'programme and language edits retain hidden and personal records',
      () async {
        final app = controller();
        await app.saveTaskDetails(
          'semester-plan',
          'Ask department',
          DateTime(2027, 2, 1),
        );
        final personalId = await app.savePersonalTask(
          title: '  Collect room key  ',
          stage: 'arrival',
          note: 'Office desk',
        );
        expect(personalId, isNotNull);
        await app.saveProfile(
          const StudentProfile(
            locale: 'ko',
            studentType: 'language',
            stayLength: 'unknown',
            university: 'My university',
            stage: 'arrival',
          ),
        );

        expect(app.locale, 'ko');
        expect(app.tasks.map((t) => t.id), isNot(contains('semester-plan')));
        expect(app.state.record('semester-plan').note, 'Ask department');
        expect(app.state.personalTasks.single.title, 'Collect room key');
        expect(app.state.record(personalId!).note, 'Office desk');
        expect(
          app.tasks.firstWhere((t) => t.id == 'health-coverage').title,
          guides.firstWhere((g) => g.id == 'health-coverage').title.ko,
        );
        app.dispose();
      },
    );
  });

  group('Next actions and progress', () {
    test('no-date plans still offer work for the current stage', () {
      final app = controller(
        state: const AppState(
          profile: StudentProfile(
            studentType: 'degree',
            stayLength: 'over90',
            stage: 'semester',
          ),
        ),
      );
      expect(app.nextTasks, isNotEmpty);
      expect(app.nextTasks.first.stage, 'semester');
      expect(app.scheduled, isEmpty);
      expect(app.progress, 0);
      app.dispose();
    });

    test(
      'targets sort chronologically and finished or skipped work is not next',
      () async {
        final app = controller();
        await app.saveTaskDetails(
          'bank-preparation',
          '',
          DateTime(2026, 12, 15),
        );
        await app.saveTaskDetails('health-coverage', '', DateTime(2026, 12, 8));
        expect(app.nextTasks.take(2).map((t) => t.id), [
          'health-coverage',
          'bank-preparation',
        ]);
        await app.setStatus('health-coverage', TaskStatus.done);
        await app.setStatus('bank-preparation', TaskStatus.skipped);
        expect(
          app.nextTasks.map((t) => t.id),
          isNot(contains('health-coverage')),
        );
        expect(
          app.nextTasks.map((t) => t.id),
          isNot(contains('bank-preparation')),
        );
        expect(app.scheduled, isEmpty);
        app.dispose();
      },
    );

    test(
      'skip changes the denominator and undo restores unfinished work',
      () async {
        final app = controller();
        final originalCount = app.active.length;
        await app.setStatus('admission-pack', TaskStatus.done);
        await app.setStatus('student-visa', TaskStatus.skipped);
        expect(app.completed, 1);
        expect(app.progress, closeTo(1 / (originalCount - 1), 0.00001));
        await app.setStatus('student-visa', TaskStatus.todo);
        expect(app.progress, closeTo(1 / originalCount, 0.00001));
        await app.setStatus('admission-pack', TaskStatus.doing);
        expect(app.completed, 0);
        expect(app.state.record('admission-pack').completedAt, isNull);
        app.dispose();
      },
    );

    test(
      'editing or clearing a target preserves the task status and note',
      () async {
        final app = controller();
        await app.setStatus('housing-plan', TaskStatus.done);
        await app.saveTaskDetails(
          'housing-plan',
          '  Room confirmed  ',
          DateTime(2026, 12, 9),
        );
        await app.saveTaskDetails('housing-plan', 'Room confirmed', null);
        final record = app.state.record('housing-plan');
        expect(record.status, TaskStatus.done);
        expect(record.completedAt, now);
        expect(record.note, 'Room confirmed');
        expect(record.targetDate, isNull);
        app.dispose();
      },
    );
  });

  group('Persistence failures and editing', () {
    test(
      'failed profile, status and personal writes leave the old plan intact',
      () async {
        final store = MemoryStateStore(const AppState(profile: profile));
        final app = controller(store: store);
        await app.saveTaskDetails(
          'housing-plan',
          'Keep this note',
          DateTime(2026, 12, 9),
        );
        final before = app.state.encode();
        store.failWrites = true;
        expect(await app.setStatus('housing-plan', TaskStatus.done), isFalse);
        expect(
          await app.saveProfile(const StudentProfile(locale: 'ko')),
          isFalse,
        );
        expect(
          await app.savePersonalTask(
            title: 'New task',
            stage: 'arrival',
            note: '',
          ),
          isNull,
        );
        expect(app.state.encode(), before);
        expect(store.state.encode(), before);
        expect(app.error, isNotNull);
        expect(app.busy, isFalse);
        app.dispose();
      },
    );

    test(
      'personal task title and stage can change without losing its record',
      () async {
        final app = controller();
        final id = (await app.savePersonalTask(
          title: 'Collect key',
          stage: 'before',
          note: 'Desk',
          date: DateTime(2026, 12, 10),
        ))!;
        await app.setStatus(id, TaskStatus.done);
        expect(
          await app.savePersonalTask(
            id: id,
            title: '  Collect dorm key  ',
            stage: 'arrival',
            note: 'New desk',
            date: null,
          ),
          id,
        );
        expect(app.state.personalTasks.single.title, 'Collect dorm key');
        expect(app.state.personalTasks.single.stage, 'arrival');
        expect(app.state.record(id).status, TaskStatus.done);
        expect(app.state.record(id).completedAt, now);
        expect(app.state.record(id).targetDate, isNull);
        expect(await app.deletePersonalTask(id), isTrue);
        expect(app.state.personalTasks, isEmpty);
        expect(app.state.records.containsKey(id), isFalse);
        expect(await app.deletePersonalTask(id), isFalse);
        app.dispose();
      },
    );

    test(
      'invalid personal edits and unknown IDs do not change the plan',
      () async {
        final store = _CountingStore(const AppState(profile: profile));
        final app = controller(store: store);
        final before = app.state.encode();
        expect(
          await app.savePersonalTask(title: '  ', stage: 'arrival', note: ''),
          isNull,
        );
        expect(
          await app.savePersonalTask(
            title: 'x' * 121,
            stage: 'arrival',
            note: '',
          ),
          isNull,
        );
        expect(
          await app.savePersonalTask(
            title: 'Valid',
            stage: 'invalid',
            note: '',
          ),
          isNull,
        );
        expect(
          await app.savePersonalTask(
            id: 'admission-pack',
            title: 'Wrong identity',
            stage: 'arrival',
            note: '',
          ),
          isNull,
        );
        expect(
          await app.savePersonalTask(
            title: 'Valid title',
            stage: 'arrival',
            note: 'x' * 4001,
          ),
          isNull,
        );
        expect(await app.setStatus('missing-task', TaskStatus.done), isFalse);
        expect(
          await app.saveTaskDetails('missing-task', 'New note', null),
          isFalse,
        );
        expect(
          await app.saveTaskDetails('housing-plan', 'x' * 4001, null),
          isFalse,
        );
        expect(app.state.encode(), before);
        expect(store.saveCalls, 0);
        app.dispose();
      },
    );

    test(
      'an in-flight save rejects another mutation instead of losing updates',
      () async {
        final store = _BlockedStore(const AppState(profile: profile));
        final app = controller(store: store);
        final first = app.saveProfile(
          const StudentProfile(
            locale: 'ko',
            studentType: 'degree',
            stayLength: 'over90',
          ),
        );
        expect(app.busy, isTrue);
        expect(await app.setStatus('admission-pack', TaskStatus.done), isFalse);
        store.gate.complete();
        expect(await first, isTrue);
        expect(app.profile.locale, 'ko');
        expect(app.state.record('admission-pack').status, TaskStatus.todo);
        app.dispose();
      },
    );

    test(
      'reset clears storage; clear failure keeps the visible plan',
      () async {
        final store = _ClearableStore(const AppState(profile: profile));
        final app = controller(store: store);
        await app.saveTaskDetails(
          'housing-plan',
          'Private planning note',
          null,
        );
        final before = app.state.encode();
        store.failClear = true;
        expect(await app.reset(), isFalse);
        expect(app.state.encode(), before);
        expect(store.state.encode(), before);
        store.failClear = false;
        expect(await app.reset(), isTrue);
        expect(store.clearCalls, 2);
        expect(app.state.profile, isNull);
        expect(app.state.records, isEmpty);
        expect((await store.load()).state.records, isEmpty);
        app.dispose();
      },
    );
  });

  group('Backups and reloading', () {
    test('export/import/reload preserves the full editable plan', () async {
      final app = controller();
      await app.saveTaskDetails(
        'bank-preparation',
        'Ask the branch',
        DateTime(2026, 12, 10),
      );
      await app.setStatus('bank-preparation', TaskStatus.done);
      final id = (await app.savePersonalTask(
        title: 'Collect key',
        stage: 'arrival',
        note: 'At reception',
      ))!;
      final raw = app.state.encode();
      final store = MemoryStateStore();
      final restored = controller(state: const AppState(), store: store);
      expect(await restored.importBackup(raw), isTrue);
      final reloaded = await AppController.load(store);
      expect(reloaded.state.encode(), raw);
      expect(reloaded.state.personalTasks.single.id, id);
      expect(reloaded.state.record('bank-preparation').completedAt, now);
      expect(
        reloaded.state.record('bank-preparation').targetDate,
        DateTime(2026, 12, 10),
      );
      expect(reloaded.state.record(id).note, 'At reception');
      app.dispose();
      restored.dispose();
      reloaded.dispose();
    });

    test('invalid backup variants cannot replace an existing plan', () async {
      final app = controller();
      await app.saveTaskDetails('housing-plan', 'Preserve me', null);
      final before = app.state.encode();
      Map<String, dynamic> copy() => jsonDecode(before) as Map<String, dynamic>;
      final noProfile = copy()..['profile'] = null;
      final badStatus = copy();
      (badStatus['records'] as Map)['housing-plan']['status'] = 'approved';
      final duplicate = copy();
      duplicate['personalTasks'] = [
        {'id': 'personal-1', 'title': 'One', 'stage': 'arrival'},
        {'id': 'personal-1', 'title': 'Two', 'stage': 'before'},
      ];
      final future = copy()..['schemaVersion'] = 2;
      for (final raw in [
        'not json',
        '[]',
        jsonEncode(noProfile),
        jsonEncode(badStatus),
        jsonEncode(duplicate),
        jsonEncode(future),
        'x' * 1000001,
      ]) {
        await expectLater(app.importBackup(raw), throwsA(anything));
        expect(app.state.encode(), before);
      }
      app.dispose();
    });

    test(
      'invalid calendar dates and contradictory completion states are rejected',
      () async {
        final app = controller();
        final before = app.state.encode();
        Map<String, dynamic> copy() =>
            jsonDecode(before) as Map<String, dynamic>;
        final invalidTarget = copy();
        (invalidTarget['records'] as Map)['housing-plan'] = {
          'status': 'todo',
          'note': '',
          'targetDate': '2026-02-31T00:00:00.000',
          'completedAt': null,
        };
        final invalidArrival = copy();
        (invalidArrival['profile'] as Map)['arrivalDate'] =
            '2026-13-01T00:00:00.000';
        final doneWithoutDate = copy();
        (doneWithoutDate['records'] as Map)['housing-plan'] = {
          'status': 'done',
          'note': '',
          'targetDate': null,
          'completedAt': null,
        };
        final todoWithCompletion = copy();
        (todoWithCompletion['records'] as Map)['housing-plan'] = {
          'status': 'todo',
          'note': '',
          'targetDate': null,
          'completedAt': '2026-12-06T10:00:00.000',
        };
        for (final raw in [
          invalidTarget,
          invalidArrival,
          doneWithoutDate,
          todoWithCompletion,
        ]) {
          await expectLater(
            app.importBackup(jsonEncode(raw)),
            throwsA(anything),
          );
          expect(app.state.encode(), before);
        }
        app.dispose();
      },
    );

    test('a valid backup is not adopted when its write fails', () async {
      final store = MemoryStateStore(const AppState(profile: profile));
      final app = controller(store: store);
      final before = app.state.encode();
      store.failWrites = true;
      final imported = const AppState(
        profile: StudentProfile(
          locale: 'ko',
          studentType: 'exchange',
          stage: 'arrival',
        ),
      ).encode();
      expect(await app.importBackup(imported), isFalse);
      expect(app.state.encode(), before);
      expect(store.state.encode(), before);
      app.dispose();
    });
  });
}

class _BlockedStore extends MemoryStateStore {
  _BlockedStore(super.state);
  final gate = Completer<void>();

  @override
  Future<void> save(AppState value) async {
    await gate.future;
    await super.save(value);
  }
}

class _ClearableStore extends MemoryStateStore {
  _ClearableStore(super.state);
  bool failClear = false;
  int clearCalls = 0;

  @override
  Future<void> clear() async {
    clearCalls++;
    if (failClear) throw StateError('Clear failed');
    await super.clear();
  }
}

class _CountingStore extends MemoryStateStore {
  _CountingStore(super.state);
  int saveCalls = 0;

  @override
  Future<void> save(AppState value) async {
    saveCalls++;
    state = value;
  }
}
