import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:voco/growth/growth.dart';
import 'package:voco/growth/history.dart';
import 'package:voco/growth/listening_history.dart';
import 'package:voco/growth/next_step.dart';
import 'package:voco/settings/settings.dart';
import 'package:voco/data/store.dart';
import 'package:voco/growth/summary.dart';
import 'widget_store.dart';

void main() {
  testWidgets('Growth resumes the first lesson before any activity is logged', (
    tester,
  ) async {
    final store = widgetStore();
    await store.setAll({'courseStep': '2', 'courseIndex': '1'});
    await tester.pumpWidget(
      StoreScope(
        store: store,
        child: const MaterialApp(home: GrowthPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Resume lesson'), findsOneWidget);
    expect(find.text('Start a lesson'), findsNothing);
    expect(store.history, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('Retired situations do not displace an unfinished lesson', () async {
    final store = widgetStore();
    await store.setAll({
      'grammarResume': '2-retired',
      'courseIndex': '0',
      'courseDone': '0,1',
    });
    final data = Summary(store.history, today: DateTime.now(), days: 7);
    expect(pendingActivities(store), isEmpty);
    expect(suggestions(store, data).first.reason, 'Your next guided lesson.');
  });

  testWidgets('Changing stage opens its existing step and keeps earlier work', (
    tester,
  ) async {
    final store = widgetStore();
    await store.setAll({
      'courseIndex': '0',
      'lesson-0': '4',
      'lesson-6': '2',
      'workoutStep': '1',
    });
    await tester.pumpWidget(
      StoreScope(
        store: store,
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.tap(find.text('Practice goals'));
    await tester.pumpAndSettle();
    final stage = find.text('Stage 4');
    await tester.ensureVisible(stage);
    await tester.pumpAndSettle();
    await tester.tap(stage);
    await tester.pumpAndSettle();
    expect(store.get('courseIndex'), '6');
    expect(store.get('courseStep'), '2');
    expect(store.get('lesson-0'), '4');
    expect(store.get('workoutStep'), '1');
  });

  test(
    'Personal focus uses new practice first without overriding an unfinished workout',
    () async {
      final store = widgetStore();
      await store.log(
        'Studio',
        'Phrase breaks',
        item: 'studio-0',
        focus: 'Pauses',
      );
      final data = Summary(store.history, today: DateTime.now(), days: 7);
      expect(data.oldestOf(['studio-0', 'studio-5']), 'studio-5');
      expect(suggestions(store, data).first.title, 'Practice pauses');
      await store.set('workoutStep', '1');
      expect(suggestions(store, data).first.title, 'Resume workout');
    },
  );
  testWidgets('Growth shows only completed practice and matched results', (
    tester,
  ) async {
    final store = widgetStore();
    await store.log(
      'Checkpoint',
      'Form B',
      item: 'checkpoint-b-v1',
      score: 5,
      total: 8,
    );
    await store.log(
      'Checkpoint',
      'Form A',
      item: 'checkpoint-a-v1',
      score: 6,
      total: 8,
    );
    await store.log(
      'World',
      'Delivery',
      item: 'world-0',
      score: 2,
      total: 2,
      assisted: true,
    );
    await tester.pumpWidget(
      StoreScope(
        store: store,
        child: const MaterialApp(home: GrowthPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 practice day'), findsOneWidget);
    await tester.tap(find.text('28 days'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Listening'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Listening'));
    await tester.pumpAndSettle();
    expect(find.text('One more correct answer'), findsOneWidget);
    expect(find.textContaining('5/8 correct'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Compact range picker works with doubled text and rotation', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = widgetStore();
    await store.log('Studio', 'Warm-up', seconds: 60);
    await tester.pumpWidget(
      StoreScope(
        store: store,
        child: const MaterialApp(home: GrowthPage()),
      ),
    );
    await tester.tap(find.text('Last 7 days'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is CheckedPopupMenuItem<int> && widget.value == 28,
      ),
    );
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(const Size(760, 340));
    await tester.pumpAndSettle();
    expect(find.text('Last 28 days'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Settings, history and checks remain scrollable at 200 percent', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = widgetStore();
    final now = DateTime.now();
    await store.log('World', 'Meeting', seconds: 85);
    final data = Summary(
      store.history,
      today: now,
      days: 7,
      coverage: now.subtract(const Duration(days: 21)),
    );
    for (final page in [
      const SettingsPage(),
      HistoryPage(data),
      const ListeningHistory(),
    ]) {
      await tester.pumpWidget(
        StoreScope(
          store: store,
          child: MaterialApp(key: UniqueKey(), home: page),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -390));
        await tester.pumpAndSettle();
      }
    }
  });
}
