import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'attempt.dart';

/// Drift manages the background connection and transaction boundaries. There
/// are no generated model classes or writable copies of the learning library.
class HistoryDatabase extends GeneratedDatabase {
  HistoryDatabase._(super.executor);

  static Future<HistoryDatabase> open({String? directory}) async {
    final folder = directory ?? (await getApplicationSupportDirectory()).path;
    return HistoryDatabase._(
      NativeDatabase.createInBackground(File('$folder/voco.sqlite')),
    );
  }

  HistoryDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(
        'CREATE TABLE preferences (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      );
      await customStatement('''
        CREATE TABLE attempts (
          id INTEGER PRIMARY KEY, area TEXT NOT NULL, title TEXT NOT NULL,
          wall_micros INTEGER NOT NULL, item TEXT, correct INTEGER, assisted INTEGER NOT NULL,
          rating TEXT, seconds INTEGER NOT NULL CHECK (seconds >= 0),
          confidence INTEGER CHECK (confidence BETWEEN 1 AND 5), focus TEXT,
          offset_minutes INTEGER NOT NULL, score INTEGER, total INTEGER,
          CHECK (score BETWEEN 0 AND total)
        )
      ''');
      await customStatement('CREATE INDEX by_date ON attempts(wall_micros)');
      await customStatement('CREATE INDEX by_item ON attempts(area, item, id)');
    },
  );

  Future<Map<String, String>> preferences() async {
    final rows = await customSelect('SELECT key, value FROM preferences').get();
    return {
      for (final row in rows)
        row.read<String>('key'): row.read<String>('value'),
    };
  }

  Future<List<Attempt>> attempts() async {
    // Bound the temporary SQL rows crossing from the worker isolate.
    const pageSize = 512;
    final result = <Attempt>[];
    var after = 0;
    while (true) {
      final rows = await customSelect(
        'SELECT * FROM attempts WHERE id > ? ORDER BY id LIMIT $pageSize',
        variables: [Variable.withInt(after)],
      ).get();
      result.addAll(rows.map((row) => Attempt.fromRow(row.data)));
      if (rows.length < pageSize) return result;
      after = rows.last.read<int>('id');
    }
  }

  Future<void> _write(Map<String, String> changes) async {
    for (final entry in changes.entries) {
      await customStatement(
        'INSERT OR REPLACE INTO preferences VALUES (?, ?)',
        [entry.key, entry.value],
      );
    }
  }

  Future<void> updatePrefs(Map<String, String> changes) =>
      transaction(() => _write(changes));

  Future<void> append(Attempt attempt, Map<String, String> changes) =>
      transaction(() async {
        await _write(changes);
        await customStatement('''
          INSERT INTO attempts
          (area, title, wall_micros, item, correct, assisted, rating, seconds,
           confidence, focus, offset_minutes, score, total)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', attempt.values);
      });

  Future<void> reset() => transaction(() async {
    await customStatement('DELETE FROM preferences');
    await customStatement('DELETE FROM attempts');
  });
}
