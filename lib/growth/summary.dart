import '../data/attempt.dart';
import 'listening.dart';

String durationText(int seconds, {bool exact = false}) {
  if (exact) return '${seconds ~/ 60} min ${seconds % 60} s';
  if (seconds > 0 && seconds < 60) return '<1 min';
  return '${(seconds + 30) ~/ 60} min';
}

class Totals {
  final byDay = <DateTime, List<Attempt>>{};
  int count = 0;
  int seconds = 0;
  int get days => byDay.length;

  void add(DateTime day, Attempt row) {
    (byDay[day] ??= []).add(row);
    count++;
    seconds += row.seconds;
  }
}

/// Keep practice dates separate from lifetime skill evidence. Process events
/// newest first, using submission order even after a time zone change.
class Summary {
  Summary(
    List<Attempt> rows, {
    required DateTime today,
    required int days,
    DateTime? coverage,
  }) : _today = calendarDay(today),
       _all = days == 0,
       coverage = coverage == null ? null : calendarDay(coverage) {
    _setPeriod(days);
    for (final row in rows) {
      final day = calendarDay(row.date);
      _recordDate(day);
      _recordSkill(row);
      if (row.isTraining) _recordPractice(row, day);
    }
    _collectReviews();
  }

  final DateTime _today;
  final bool _all;
  final DateTime? coverage;
  late DateTime start;
  late DateTime end;
  late final DateTime _prior;
  final current = Totals();
  Totals? previous;
  bool hasTraining = false;
  Attempt? confidence;
  String? latestFocus;
  final _visits = <String, int>{};

  /// Larger indexes are older. Prefer previously unseen activities.
  String oldestOf(List<String> items) => items.reduce(
    (a, b) => (_visits[a] ?? double.infinity) >= (_visits[b] ?? double.infinity)
        ? a
        : b,
  );
  final checks = ListeningChecks();
  final listening = <Attempt>[];
  final grammar = <Attempt>[];
  final revisit = <Attempt>[];
  final missed = <Attempt>[];
  final _latestRating = <String, Attempt>{};
  final _firstChecks = <String, Attempt>{};
  final _passed = <String>{};
  final _listeningScores = <bool, (int, int)>{};

  void _setPeriod(int days) {
    end = _today;
    start = _all ? end : end.subtract(Duration(days: days - 1));
    _prior = start.subtract(Duration(days: days));
    if (coverage == null) return;
    if (_all && coverage!.isBefore(start)) start = coverage!;
    if (!_all && !coverage!.isAfter(_prior)) previous = Totals();
  }

  void _recordDate(DateTime day) {
    if (day.isAfter(_today)) previous = null;
    if (_all && day.isBefore(start)) start = day;
    if (_all && day.isAfter(end)) end = day;
  }

  void _recordSkill(Attempt row) {
    if (row.area == 'Checkpoint') {
      checks.record(row);
      return;
    }
    final id = row.item;
    if (row.isCheck && id != null) {
      // Reinsert the earliest occurrence so reverse-order retries do not
      // reorder the original checks in the review list.
      _firstChecks.remove(id);
      _firstChecks[id] = row;
      if (row.correct == true) _passed.add(id);
    }
    if (row.area != 'World' || row.score == null || row.total == null) return;
    listening.add(row);
    final (right, total) = _listeningScores[row.assisted] ?? (0, 0);
    _listeningScores[row.assisted] = (right + row.score!, total + row.total!);
  }

  void _recordPractice(Attempt row, DateTime day) {
    hasTraining = true;
    latestFocus ??= row.focus;
    final id = row.item;
    if (id != null) _visits.putIfAbsent(id, () => _visits.length);
    if (row.confidence != null) confidence ??= row;
    if (row.item != null && row.rating != null) {
      _latestRating.putIfAbsent('${row.area}/${row.item}', () => row);
    }
    if (!day.isBefore(start) && !day.isAfter(end)) {
      current.add(day, row);
    } else if (!day.isBefore(_prior) && day.isBefore(start)) {
      previous?.add(day, row);
    }
  }

  void _collectReviews() {
    grammar.addAll(_firstChecks.values);
    missed.addAll(grammar.where((row) => !_passed.contains(row.item)));
    for (final row in _latestRating.values) {
      if (row.rating == 'Again' && calendarDay(row.date).isBefore(_today)) {
        revisit.add(row);
      }
    }
  }

  String get grammarResult => grammar.isEmpty
      ? 'No checks yet'
      : '${grammar.where((e) => e.correct == true).length} of ${grammar.length} first answers correct';

  String get listeningResult {
    if (listening.isEmpty) return 'No practice yet';
    final groups = <String>[];
    for (final assisted in [false, true]) {
      final (score, total) = _listeningScores[assisted] ?? (0, 0);
      if (total > 0) {
        groups.add('${assisted ? "With help" : "First listen"} $score/$total');
      }
    }
    return groups.join(' · ');
  }
}
