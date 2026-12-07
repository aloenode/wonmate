import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wonmate/data/state_store.dart';
import 'package:wonmate/domain/models.dart';

void main() {
  const key = 'wonmate.test.state';
  const oldState = AppState(
    profile: StudentProfile(university: 'Earlier plan'),
    records: {'housing-plan': TaskRecord(note: 'Earlier note')},
  );
  const currentState = AppState(
    profile: StudentProfile(locale: 'ko', university: 'Current plan'),
    records: {'housing-plan': TaskRecord(note: 'Current note')},
  );
  late _PreferencesFake preferences;

  PreferencesStateStore makeStore() =>
      PreferencesStateStore(preferences: preferences, key: key);

  setUp(() => preferences = _PreferencesFake());

  test('a new installation starts empty', () async {
    final result = await makeStore().load();
    expect(result.recovered, isFalse);
    expect(result.state.profile, isNull);
    expect(result.state.records, isEmpty);
    expect(preferences.values, isEmpty);
  });

  test(
    'saved plans survive store recreation and retain the last valid snapshot',
    () async {
      final store = makeStore();
      await store.load();
      await store.save(oldState);
      await store.save(currentState);
      expect(preferences.values[key], currentState.encode());
      expect(preferences.values['$key.previous'], oldState.encode());
      final reloaded = await makeStore().load();
      expect(reloaded.state.encode(), currentState.encode());
      expect(reloaded.recovered, isFalse);
    },
  );

  test(
    'malformed current data can recover a valid prior plan without erasing raw data',
    () async {
      preferences.values[key] = '{damaged';
      preferences.values['$key.previous'] = oldState.encode();
      final result = await makeStore().load();
      expect(result.recovered, isTrue);
      expect(result.state.encode(), oldState.encode());
      expect(preferences.values[key], '{damaged');
      expect(preferences.values['$key.previous'], oldState.encode());
    },
  );

  test(
    'two unreadable snapshots cause an error and remain available for recovery',
    () async {
      preferences.values[key] = '{current damaged';
      preferences.values['$key.previous'] = '[previous damaged';
      final before = Map<String, String>.from(preferences.values);
      await expectLater(makeStore().load(), throwsA(anything));
      expect(preferences.values, before);
    },
  );

  test(
    'a newer schema never silently rolls back to an older valid snapshot',
    () async {
      final newer = jsonDecode(currentState.encode()) as Map<String, dynamic>;
      newer['schemaVersion'] = 2;
      newer['futureOnlyData'] = {'important': 'Do not discard'};
      preferences.values[key] = jsonEncode(newer);
      preferences.values['$key.previous'] = oldState.encode();
      final before = Map<String, String>.from(preferences.values);
      await expectLater(makeStore().load(), throwsA(anything));
      expect(preferences.values, before);
    },
  );

  test(
    'a future-version recovery snapshot is not treated as an empty plan',
    () async {
      final newer = jsonDecode(currentState.encode()) as Map<String, dynamic>;
      newer['schemaVersion'] = 2;
      preferences.values['$key.previous'] = jsonEncode(newer);
      final before = Map<String, String>.from(preferences.values);
      await expectLater(makeStore().load(), throwsA(anything));
      expect(preferences.values, before);
    },
  );

  test('a failed main write leaves the current plan reloadable', () async {
    preferences.values[key] = oldState.encode();
    final store = makeStore();
    await store.load();
    preferences.failSetKey = key;
    await expectLater(store.save(currentState), throwsA(isA<StateError>()));
    expect(preferences.values[key], oldState.encode());
    preferences.failSetKey = null;
    expect((await makeStore().load()).state.encode(), oldState.encode());
  });

  test(
    'clear removes both snapshots while keeping other application preferences',
    () async {
      final store = makeStore();
      await store.load();
      await store.save(oldState);
      await store.save(currentState);
      preferences.values['another-app'] = 'Keep';
      await store.clear();
      expect(preferences.values, {'another-app': 'Keep'});
      expect((await makeStore().load()).state.profile, isNull);
      await store.save(
        const AppState(profile: StudentProfile(university: 'Fresh')),
      );
      expect(preferences.values.containsKey('$key.previous'), isFalse);
      expect(preferences.values[key], isNot(contains('Earlier note')));
      expect(preferences.values[key], isNot(contains('Current note')));
    },
  );

  test(
    'a failed clear leaves the latest plan available, never only stale recovery data',
    () async {
      for (final failedKey in ['$key.previous', key]) {
        preferences = _PreferencesFake();
        preferences.values[key] = currentState.encode();
        preferences.values['$key.previous'] = oldState.encode();
        final store = makeStore();
        await store.load();
        preferences.failRemoveKey = failedKey;
        await expectLater(store.clear(), throwsA(isA<StateError>()));
        expect(preferences.values[key], currentState.encode());
        preferences.failRemoveKey = null;
        expect(
          (await makeStore().load()).state.encode(),
          currentState.encode(),
        );
      }
    },
  );
}

/// Models only the preferences methods used by StateStore. No platform plugin
/// instance or SDK writes are needed to test snapshot and error behavior.
class _PreferencesFake implements SharedPreferencesAsync {
  final values = <String, String>{};
  final _failures = <String, String?>{};
  String? get failSetKey => _failures['set'];
  set failSetKey(String? value) => _failures['set'] = value;
  String? get failRemoveKey => _failures['remove'];
  set failRemoveKey(String? value) => _failures['remove'] = value;

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    if (key == failSetKey) throw StateError('Preference write failed');
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    if (key == failRemoveKey) throw StateError('Preference removal failed');
    values.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
