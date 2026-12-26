import '../data/attempt.dart';

/// Each form is consumed at first exposure. The practice player persists
/// interruptions before revealing any help and gives reviews separate IDs.
class ListeningChecks {
  static final _id = RegExp(r'^checkpoint-([ab])-(v[0-9]+)(?:-(.+))?$');
  final _first = <String, Attempt>{};
  final entries = <Attempt>[];

  /// Summary visits the most recent commitment first. Later calls for the
  /// same form restore the earliest evidence, even when it is ineligible.
  void record(Attempt row) {
    final match = _id.firstMatch(row.item ?? '');
    if (match == null || row.area != 'Checkpoint') return;
    entries.add(row);
    final id = 'checkpoint-${match[1]}-${match[2]}';
    _first.remove(id);
    _first[id] = row;
  }

  bool _eligible(Attempt row) {
    final score = row.score;
    return _id.firstMatch(row.item!)![3] == null &&
        !row.assisted &&
        row.total == 8 &&
        score != null &&
        score >= 0 &&
        score <= 8;
  }

  /// Keep one edition. A newer single observation never borrows an older
  /// edition's other form. Preserve submission order across time-zone changes.
  List<Attempt> get comparable {
    final valid = _first.values.where(_eligible);
    if (valid.isEmpty) return const [];
    final edition = valid.first.item!.split('-').last;
    return valid
        .where((row) => row.item!.endsWith('-$edition'))
        .toList()
        .reversed
        .toList();
  }

  String get result {
    final matched = comparable;
    if (matched.isEmpty) {
      return entries.isEmpty ? 'No checks yet' : 'Review only';
    }
    if (matched.length == 1) return 'First check · ${matched.first.score}/8';
    return '${matched.first.score}/8 → ${matched.last.score}/8';
  }

  String get change {
    final matched = comparable;
    if (matched.length != 2) return '';
    final delta = matched.last.score! - matched.first.score!;
    if (delta == 0) return 'Same number correct';
    final count = delta.abs();
    return '${count == 1 ? "One" : count} ${delta > 0 ? "more" : "fewer"} correct ${count == 1 ? "answer" : "answers"}';
  }
}
