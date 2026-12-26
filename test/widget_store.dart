import 'package:flutter_test/flutter_test.dart';
import 'package:voco/data/database.dart';
import 'package:voco/data/store.dart';

// Use Flutter's simulated clock for widget interactions. history_test exercises
// real Drift transactions, filesystem persistence and database reopening.
VocoStore widgetStore() => VocoStore.storage(_Storage());

class _Storage extends Fake implements HistoryDatabase {
  @override
  Future<void> updatePrefs(Map<String, String> changes) async {}
  @override
  Future<void> append(Attempt attempt, Map<String, String> changes) async {}
  @override
  Future<void> reset() async {}
  @override
  Future<void> close() async {}
}
