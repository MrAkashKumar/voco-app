import 'dart:convert';
import 'dart:typed_data';

import 'attempt.dart';

const _columns = [
  'local_date',
  'module',
  'exercise_id',
  'duration_seconds',
  'first_correct',
  'first_total',
  'help_used',
  'self_review',
  'confidence',
];

/// IDs only. Never substitute the title, free text, or a filesystem path.
String _safeId(String? value) =>
    value != null && RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9_.-]*$').hasMatch(value)
    ? value
    : '';

String _csvRow(List<Object?> cells) =>
    cells.map((cell) => '"${cell ?? ''}"').join(',');

Uint8List exportReport(List<Attempt> newestFirst) {
  final result = StringBuffer(_csvRow(_columns))..write('\r\n');
  for (final row in newestFirst.reversed) {
    final hasAnswer = row.correct != null;
    final fields = [
      dateKey(row.date),
      _safeId(row.area),
      _safeId(row.item),
      row.seconds,
      hasAnswer ? (row.correct! ? 1 : 0) : row.score,
      hasAnswer ? 1 : row.total,
      row.assisted ? 'yes' : 'no',
      const {'Again', 'Comfortable'}.contains(row.rating) ? row.rating : null,
      row.confidence,
    ];
    result
      ..write(_csvRow(fields))
      ..write('\r\n');
  }
  return utf8.encode(result.toString());
}
