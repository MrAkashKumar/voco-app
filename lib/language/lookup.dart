import 'dart:math';

import 'content.dart';

final _apostrophes = RegExp("['‘’]");
final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _boundary = RegExp(r'[.!?,;/]');

// Load once on first lookup. Headwords take precedence over alternate forms.
final _forms = <String, WordEntry>{
  for (final word in dictionary)
    for (final form in word.forms) form: word,
  for (final word in dictionary) word.term: word,
};

String normalizeWord(String query) => query
    .toLowerCase()
    .replaceAll(_apostrophes, '')
    .replaceAll(_separators, ' ')
    .trim();

WordEntry? entryFor(String query) => _forms[normalizeWord(query)];

class SearchHits {
  const SearchHits(this.entries, {this.suggested = false});
  final List<WordEntry> entries;
  final bool suggested;
}

SearchHits lookup(
  String query, {
  int? stage,
  Iterable<WordEntry> source = dictionary,
}) {
  final text = normalizeWord(query);
  final exact = <WordEntry>[], forms = <WordEntry>[], prefixes = <WordEntry>[];
  final nearby = <WordEntry>[];
  var best = text.length >= 7 ? 2 : 1;

  for (final word in source) {
    if (stage != null && word.stage != stage) continue;
    if (word.term == text) {
      exact.add(word);
    } else if (word.forms.contains(text)) {
      forms.add(word);
    } else if (word.term.startsWith(text) ||
        word.forms.any((f) => f.startsWith(text))) {
      prefixes.add(word);
    } else if (text.length >= 3 &&
        (word.term.length - text.length).abs() <= best) {
      final distance = _distance(word.term, text);
      if (distance < best) nearby.clear();
      if (distance <= best) {
        nearby.add(word);
        best = distance;
      }
    }
  }
  final matches = [...exact, ...forms, ...prefixes];
  if (matches.isNotEmpty || nearby.isEmpty) return SearchHits(matches);
  return SearchHits(nearby.take(3).toList(), suggested: true);
}

// Work is bounded by the longest included headword plus two letters.
int _distance(String a, String b) {
  var previous = List.generate(b.length + 1, (i) => i);
  for (var row = 1; row <= a.length; row++) {
    final next = [row];
    for (var col = 1; col <= b.length; col++) {
      final change = a[row - 1] == b[col - 1] ? 0 : 1;
      next.add(
        min(previous[col - 1] + change, 1 + min(previous[col], next.last)),
      );
    }
    previous = next;
  }
  return previous.last;
}

typedef ReviewStamp = ({int last, int? againDay});

int localDay(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

List<WordEntry> reviewQueue(
  Iterable<WordEntry> source,
  Map<String, ReviewStamp> history,
  DateTime today,
) {
  final day = localDay(today);
  int priority(WordEntry entry) {
    final record = history[entry.id];
    if (record == null) return 1;
    if (record.againDay != null && record.againDay! < day) return 0;
    return 2;
  }

  final ordered = source.toList()
    ..sort((a, b) {
      final group = priority(a).compareTo(priority(b));
      if (group != 0) return group;
      final date = (history[a.id]?.last ?? 0).compareTo(
        history[b.id]?.last ?? 0,
      );
      return date != 0 ? date : a.term.compareTo(b.term);
    });
  return ordered.take(5).toList();
}

// Resolve multi-word expressions before single words. Do not cross sentence
// boundaries, even when the last and first words happen to form a phrase.
Iterable<String> speechUnits(String sentence) sync* {
  final tokens = sentence.trim().split(RegExp(r'\s+'));
  var i = 0;
  while (i < tokens.length) {
    var end = i + 1;
    for (var j = end; j < tokens.length && j < i + 4; j++) {
      if (_boundary.hasMatch(tokens[j - 1])) break;
      if (entryFor(tokens.sublist(i, j + 1).join(' ')) != null) end = j + 1;
    }
    final unit = tokens.sublist(i, end).join(' ');
    if (normalizeWord(unit).isNotEmpty) yield unit;
    i = end;
  }
}
