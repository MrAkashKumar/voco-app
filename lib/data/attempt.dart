/// An event's calendar date belongs to the place where it was completed.
/// UTC here is a calendar key, not the instant at which an event occurred.
DateTime calendarDay(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

String dateKey(DateTime value) => value.toIso8601String().split('T').first;

class Attempt {
  const Attempt({
    required this.area,
    required this.title,
    required this.date,
    this.item,
    this.correct,
    this.assisted = false,
    this.rating,
    this.seconds = 0,
    this.confidence,
    this.score,
    this.total,
    this.focus,
    this.offsetMinutes = 0,
  });

  final String area;
  final String title;

  /// Original wall clock fields in a fixed zone. Converting each attempt
  /// through the phone's current zone would move activities across dates.
  final DateTime date;
  final String? item;
  final bool? correct;
  final bool assisted;
  final String? rating;
  final int seconds;
  final int? confidence;
  final int? score;
  final int? total;
  final String? focus;
  final int offsetMinutes;

  bool get isCheck => area == 'Grammar' && correct != null;
  bool get isTraining => !isCheck && area != 'Checkpoint';

  factory Attempt.fromRow(Map<String, Object?> row) => Attempt(
    area: row['area'] == 'Dictionary' ? 'Word review' : row['area'] as String,
    title: row['title'] as String,
    date: DateTime.fromMicrosecondsSinceEpoch(
      row['wall_micros'] as int,
      isUtc: true,
    ),
    item: row['item'] as String?,
    correct: row['correct'] == null ? null : row['correct'] == 1,
    assisted: row['assisted'] == 1,
    rating: row['rating'] as String?,
    seconds: row['seconds'] as int,
    confidence: row['confidence'] as int?,
    score: row['score'] as int?,
    total: row['total'] as int?,
    focus: row['focus'] as String?,
    offsetMinutes: row['offset_minutes'] as int,
  );

  List<Object?> get values => [
    area,
    title,
    date.microsecondsSinceEpoch,
    item,
    _bit(correct),
    _bit(assisted),
    rating,
    seconds,
    confidence,
    focus,
    offsetMinutes,
    score,
    total,
  ];

  static int? _bit(bool? value) => value == null ? null : (value ? 1 : 0);
}
