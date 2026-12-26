import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:voco/data/report.dart';
import 'package:voco/data/store.dart';
import 'package:voco/growth/summary.dart';

DateTime june(int day) => DateTime(2026, 6, day);

Attempt sample(
  int day, {
  String area = 'Speak',
  String item = 'speak-0',
  int seconds = 0,
  bool? correct,
  String? rating,
  bool assisted = false,
  int? score,
  int? total,
}) => Attempt(
  area: area,
  title: 'Private title',
  date: june(day),
  item: item,
  seconds: seconds,
  correct: correct,
  rating: rating,
  assisted: assisted,
  score: score,
  total: total,
);

void main() {
  test(
    'Matched checks follow first exposure in either order, outside the activity range',
    () {
      final rows = [
        sample(
          14,
          area: 'Checkpoint',
          item: 'checkpoint-b-v1',
          score: 8,
          total: 8,
        ),
        sample(
          12,
          area: 'Checkpoint',
          item: 'checkpoint-a-v1',
          score: 6,
          total: 8,
        ),
        sample(
          1,
          area: 'Checkpoint',
          item: 'checkpoint-b-v1',
          score: 5,
          total: 8,
        ),
      ];
      final summary = Summary(rows, today: june(14), days: 7);
      expect(summary.current.days, 0);
      expect(summary.listening, isEmpty);
      expect(summary.checks.change, 'One more correct answer');
      expect(summary.checks.comparable.map((row) => row.item), [
        'checkpoint-b-v1',
        'checkpoint-a-v1',
      ]);
      expect(summary.checks.result, '5/8 → 6/8');
    },
  );

  test(
    'Incompatible, repeated, interrupted, mixed and assisted checks never pair',
    () {
      for (final row in [
        sample(2, area: 'World', item: 'checkpoint-b-v1', score: 8, total: 8),
        sample(
          2,
          area: 'Checkpoint',
          item: 'checkpoint-b-v2',
          score: 8,
          total: 8,
        ),
        sample(
          2,
          area: 'Checkpoint',
          item: 'checkpoint-b-v1',
          score: 5,
          total: 6,
        ),
        sample(
          2,
          area: 'Checkpoint',
          item: 'checkpoint-b-v1',
          score: 6,
          total: 8,
          assisted: true,
        ),
        for (final status in ['interrupted', 'review', 'assisted', 'preview'])
          sample(
            2,
            area: 'Checkpoint',
            item: 'checkpoint-b-v1-$status',
            score: 6,
            total: 8,
          ),
      ]) {
        final data = Summary(
          [
            row,
            sample(
              1,
              area: 'Checkpoint',
              item: 'checkpoint-a-v1',
              score: 5,
              total: 8,
            ),
          ],
          today: june(14),
          days: 7,
        );
        expect(data.checks.comparable, hasLength(1));
        expect(data.checks.change, isEmpty);
      }
    },
  );

  test(
    'An interrupted first observation cannot be overwritten by later success',
    () {
      final data = Summary(
        [
          sample(
            5,
            area: 'Checkpoint',
            item: 'checkpoint-a-v1',
            score: 8,
            total: 8,
          ),
          sample(
            2,
            area: 'Checkpoint',
            item: 'checkpoint-a-v1-interrupted',
            score: 1,
            total: 2,
          ),
        ],
        today: june(14),
        days: 7,
      );
      expect(data.checks.comparable, isEmpty);
    },
  );

  test('Growth compares fully observed local dates only', () {
    final rows = [
      for (final (day, minutes, count) in [
        (14, 15, 3),
        (12, 5, 1),
        (10, 12, 3),
        (8, 10, 2),
        (7, 12, 3),
        (4, 10, 2),
        (1, 8, 2),
      ])
        for (var n = 0; n < count; n++)
          sample(day, seconds: minutes * 60 ~/ count),
    ];
    final week = Summary(rows, today: june(14), days: 7, coverage: june(1));
    expect(week.current.days, 4);
    expect(week.current.count, 9);
    expect(week.current.seconds, 2520);
    expect(week.previous?.days, 3);
    expect(week.previous?.count, 7);
    expect(week.previous?.seconds, 1800);
    expect(
      Summary(rows, today: june(14), days: 7, coverage: june(4)).previous,
      isNull,
    );
    final month = Summary(rows, today: june(14), days: 28, coverage: june(1));
    expect(month.current.count, 16);
    expect(month.current.days, 7);
    expect(month.current.seconds, 4320);
    expect(month.previous, isNull);
  });

  test(
    'Clock rollback preserves later dates in All and suppresses comparisons',
    () {
      final rows = [sample(17), sample(14)];
      final week = Summary(rows, today: june(14), days: 7, coverage: june(1));
      expect(week.previous, isNull);
      expect(week.current.days, 1);
      final all = Summary(rows, today: june(14), days: 0);
      expect(all.current.days, 2);
      expect(all.end, calendarDay(june(17)));
    },
  );

  test(
    'First choices and assisted practice remain separate from training time',
    () {
      final rows = [
        sample(12, area: 'Grammar', item: 'check-1', correct: true),
        sample(11, area: 'World', assisted: true, score: 2, total: 2),
        sample(10, area: 'World', score: 5, total: 6),
        sample(1, area: 'Grammar', item: 'check-1', correct: false),
      ];
      final data = Summary(rows, today: june(14), days: 7);
      expect(data.grammarResult, '0 of 1 first answers correct');
      expect(data.missed, isEmpty);
      expect(data.current.count, 2);
      expect(data.listeningResult, 'First listen 5/6 · With help 2/2');
    },
  );

  test('A later explicit rating resolves Again, skipping does not', () {
    final rows = [sample(10), sample(9, rating: 'Again')];
    Summary read() => Summary(rows, today: june(14), days: 7);
    expect(read().revisit, hasLength(1));
    rows.insert(0, sample(12, rating: 'Comfortable'));
    expect(read().revisit, isEmpty);
    rows.insert(0, sample(14, rating: 'Again'));
    expect(read().revisit, isEmpty);
    expect(durationText(59), '<1 min');
    expect(durationText(90), '2 min');
  });

  test('CSV orders attempts, escapes unsafe IDs and excludes titles', () {
    final text = utf8.decode(
      exportReport([
        sample(3, item: '=1+1'),
        sample(
          1,
          item: 'world-0',
          area: 'World',
          score: 1,
          total: 2,
          assisted: true,
        ),
      ]),
    );
    expect(text, isNot(contains('Private title')));
    expect(text, isNot(contains('=1+1')));
    expect(
      text.split('\r\n')[1],
      '"2026-06-01","World","world-0","0","1","2","yes","",""',
    );
  });

  test(
    'Failed attempt rolls back progress and a later reset clears all state',
    () async {
      final store = await VocoStore.memory();
      addTearDown(store.close);
      expect(
        await store.setAll({'onboarded': 'yes', 'courseStep': '2'}),
        isTrue,
      );
      expect(store.get('coverage'), isNotEmpty);
      expect(
        await store.log(
          'Course',
          'Lesson',
          seconds: -1,
          changes: {'courseStep': '3'},
        ),
        isFalse,
      );
      expect(store.history, isEmpty);
      expect(store.get('courseStep'), '2');
      expect(store.error, isNotNull);
      await Future.wait([
        store.log('Studio', 'A'),
        store.log('Studio', 'B'),
        store.reset(),
      ]);
      expect(store.history, isEmpty);
      expect(store.get('coverage'), isEmpty);
      expect(store.error, isNull);
    },
  );

  test(
    'Preferences, attempt order and atomic progress survive reopening',
    () async {
      final temp = await Directory.systemTemp.createTemp('voco-test-');
      addTearDown(() => temp.delete(recursive: true));
      final first = await VocoStore.open(directory: temp.path);
      await first.set('savedWords', '["confirm"]');
      await first.log('Grammar', 'A', correct: false, item: 'check-1');
      await first.log(
        'Speak',
        'B',
        seconds: 25,
        confidence: 4,
        changes: {'workoutStep': '2'},
      );
      await first.close();
      final second = await VocoStore.open(directory: temp.path);
      addTearDown(second.close);
      expect(second.get('workoutStep'), '2');
      expect(second.savedCount, 1);
      expect(second.history.first.title, 'B');
      expect(second.history.first.confidence, 4);
      expect(second.history.last.correct, isFalse);
    },
  );
}
