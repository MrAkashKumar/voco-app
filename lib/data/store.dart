import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'attempt.dart';
import 'database.dart';

export 'attempt.dart';

class StoreScope extends InheritedNotifier<VocoStore> {
  const StoreScope({super.key, required VocoStore store, required super.child})
    : super(notifier: store);
}

/// Keep chronological inserts cheap, exposing a read-only newest-first view.
class _NewestFirst extends ListBase<Attempt> {
  _NewestFirst(this._rows);
  final List<Attempt> _rows;
  @override
  int get length => _rows.length;
  @override
  Attempt operator [](int index) => _rows[length - index - 1];
  @override
  set length(int value) => throw UnsupportedError('Read-only history');
  @override
  void operator []=(int index, Attempt value) =>
      throw UnsupportedError('Read-only history');
}

class VocoStore extends ChangeNotifier {
  VocoStore._(this._database, this._prefs, this._rows);
  @visibleForTesting
  VocoStore.storage(HistoryDatabase database) : this._(database, {}, []);
  final HistoryDatabase _database;
  final Map<String, String> _prefs;
  final List<Attempt> _rows;
  late final List<Attempt> history = _NewestFirst(_rows);
  Future<void> _pending = Future.value();
  Future<void>? _closing;
  String? error;
  int revision = 0;

  static VocoStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  static Future<VocoStore> open({String? directory}) async =>
      _load(await HistoryDatabase.open(directory: directory));

  static Future<VocoStore> memory() => _load(HistoryDatabase.memory());

  static Future<VocoStore> _load(HistoryDatabase database) async {
    try {
      final prefs = await database.preferences();
      final attempts = await database.attempts();
      return VocoStore._(database, prefs, attempts);
    } catch (_) {
      await database.close();
      rethrow;
    }
  }

  String get(String key, [String fallback = '']) => _prefs[key] ?? fallback;

  int get savedCount {
    try {
      final values = jsonDecode(get('savedWords', '[]'));
      return values is List ? values.length : 0;
    } on FormatException {
      return 0;
    }
  }

  Future<bool> set(String key, String value) => setAll({key: value});

  /// Read inside the write queue so simultaneous bookmark taps compose.
  Future<bool> update(String key, String Function(String current) transform) =>
      _commit(() async {
        final next = transform(get(key));
        await _database.updatePrefs({key: next});
        _prefs[key] = next;
      });

  Future<bool> setAll(Map<String, String> values) => _commit(() async {
    final changes = {...values};
    if (changes['onboarded'] == 'yes' && get('coverage').isEmpty) {
      changes['coverage'] = dateKey(DateTime.now());
    }
    await _database.updatePrefs(changes);
    _prefs.addAll(changes);
  });

  Future<bool> log(
    String area,
    String title, {
    String? item,
    bool? correct,
    bool assisted = false,
    String? rating,
    int seconds = 0,
    int? confidence,
    String? focus,
    int? score,
    int? total,
    Map<String, String> changes = const {},
  }) {
    final now = DateTime.now();
    final localOffset = now.timeZoneOffset;
    final attempt = Attempt(
      area: area,
      title: title,
      item: item,
      correct: correct,
      assisted: assisted,
      rating: rating,
      seconds: seconds,
      confidence: confidence,
      focus: focus,
      date: now.toUtc().add(localOffset),
      score: score,
      total: total,
      offsetMinutes: localOffset.inMinutes,
    );
    return _commit(() async {
      await _database.append(attempt, changes);
      _prefs.addAll(changes);
      _rows.add(attempt);
    });
  }

  Future<bool> reset() => _commit(() async {
    await _database.reset();
    _rows.clear();
    _prefs.clear();
    error = null;
  });

  /// Serialize mutations so a prior write cannot race a later reset. Publish
  /// each change only after SQLite commits. Keep the interface usable on failure.
  Future<bool> _commit(Future<void> Function() change) {
    if (_closing != null) return Future.value(false);
    final result = _pending.then((_) async {
      bool success = false;
      try {
        await change();
        revision++;
        success = true;
      } catch (_) {
        error = 'Could not save this change. Check free space and try again.';
      }
      if (_closing == null) notifyListeners();
      return success;
    });
    _pending = result;
    return result;
  }

  void dismissError() {
    error = null;
    notifyListeners();
  }

  Future<void> close() => _closing ??= _pending.then((_) => _database.close());

  @override
  void dispose() {
    unawaited(close());
    super.dispose();
  }
}
