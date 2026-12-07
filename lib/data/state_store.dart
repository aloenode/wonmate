import 'package:shared_preferences/shared_preferences.dart';
import '../domain/models.dart';

class LoadResult {
  const LoadResult(this.state, {this.recovered = false});
  final AppState state;
  final bool recovered;
}

abstract class StateStore {
  Future<LoadResult> load();
  Future<void> save(AppState state);
  Future<void> clear();
}

/// Small, non-sensitive planning data only. The last valid snapshot is retained.
class PreferencesStateStore implements StateStore {
  PreferencesStateStore({
    SharedPreferencesAsync? preferences,
    this.key = 'wonmate.state.v1',
  }) : _preferences = preferences ?? SharedPreferencesAsync();
  final SharedPreferencesAsync _preferences;
  final String key;
  String? _lastGood;
  @override
  Future<LoadResult> load() async {
    final current = await _preferences.getString(key);
    final previous = await _preferences.getString('$key.previous');
    if (current == null && previous == null) {
      return const LoadResult(AppState());
    }
    if (current != null) {
      try {
        final state = AppState.decode(current);
        _lastGood = current;
        return LoadResult(state);
      } on UnsupportedBackupVersion {
        rethrow; // A newer app's data must never be rolled back by this version.
      } catch (_) {
        /* Preserve the raw value and try the last valid snapshot. */
      }
    }
    if (previous != null) {
      try {
        final state = AppState.decode(previous);
        _lastGood = previous;
        return LoadResult(state, recovered: true);
      } on UnsupportedBackupVersion {
        rethrow;
      } catch (_) {
        /* Caller must explicitly resolve damaged data. */
      }
    }
    throw const FormatException(
      'Saved plan could not be read. Existing data has not been removed.',
    );
  }

  @override
  Future<void> save(AppState state) async {
    final value = state.encode();
    if (_lastGood != null) {
      await _preferences.setString('$key.previous', _lastGood!);
    }
    await _preferences.setString(key, value);
    _lastGood = value;
  }

  @override
  Future<void> clear() async {
    await _preferences.remove('$key.previous');
    await _preferences.remove(key);
    _lastGood = null;
  }

  Future<String?> recoveryText() async =>
      await _preferences.getString(key) ??
      await _preferences.getString('$key.previous');
}

class MemoryStateStore implements StateStore {
  MemoryStateStore([this.state = const AppState()]);
  AppState state;
  bool failWrites = false;
  @override
  Future<LoadResult> load() async => LoadResult(state);
  @override
  Future<void> save(AppState value) async {
    if (failWrites) throw StateError('Storage is unavailable');
    state = AppState.decode(value.encode());
  }

  @override
  Future<void> clear() async => state = const AppState();
}
