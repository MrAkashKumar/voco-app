import "widget_store.dart";
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voco/data/store.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/practice/world_content.dart';

void main() {
  test('all practice activities have stable routes and unique text', () {
    expect(topics, hasLength(7));
    expect(courseStages, hasLength(6));
    expect(lessons.map((l) => l.transfer).toSet(), hasLength(12));
    expect(studio.map((d) => d.$2).toSet(), hasLength(30));
    expect(arena.toSet(), hasLength(50));
    expect(arena.length, arenaCues.length * 5);
    expect(arena.every((text) => text.contains(' / ')), isTrue);
    expect(speak.map((task) => task.$1).toSet(), hasLength(14));
    expect(connect.map((task) => task.$1).toSet(), hasLength(8));
    for (final pair in {
      'course': lessons.length,
      'studio': studio.length,
      'arena': arena.length,
      'world': passages.length,
      'speak': speak.length,
      'connect': connect.length,
    }.entries) {
      for (var i = 0; i < pair.value; i++) {
        expect(activityFor('${pair.key}-$i'), isNotNull);
      }
      expect(activityFor('${pair.key}-${pair.value}'), isNull);
    }
    expect(activityFor('checkpoint-0'), isNull);
  });

  test('training offers each theme and two keyed questions per passage', () {
    expect(passages.map((p) => p.transcript).toSet(), hasLength(16));
    for (var i = 0; i < topics.length; i++) {
      expect(
        passages.where((p) => p.topic == i).length,
        greaterThanOrEqualTo(2),
      );
    }
    for (final passage in passages) {
      for (final q in [passage.main, passage.detail]) {
        expect(q.answers.toSet(), hasLength(3));
        expect(q.answers[q.key], isNotEmpty);
        expect(q.reason, isNotEmpty);
      }
    }
  });

  testWidgets(
    'assisted World answers persist over rotation and earn one attempt',
    (tester) async {
      final store = widgetStore();
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(320, 640));
      await tester.pumpWidget(
        StoreScope(
          store: store,
          child: MaterialApp(home: activityFor('world-0')),
        ),
      );
      await _tap(tester, 'Labels');
      expect(store.history, isEmpty);
      await tester.binding.setSurfaceSize(const Size(740, 340));
      await tester.pumpAndSettle();
      expect(find.text('✓ Labels'), findsOneWidget);
      await _tap(tester, 'Next question');
      expect(find.text('Question 2 of 2'), findsOneWidget);
      await _tap(tester, 'Three today');
      await _tap(tester, 'Previous question');
      expect(find.text('✓ Labels'), findsOneWidget);
      await _tap(tester, 'Next question');
      expect(find.text('✓ Three today'), findsOneWidget);
      expect(store.history, isEmpty);
      await _tap(tester, 'Check both answers');
      expect(store.history.single.item, 'world-0');
      expect(store.history.single.assisted, isTrue);
      expect(store.history.single.score, 2);
      expect(store.history.single.total, 2);
      expect(find.text('Check both answers'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('short workout resumes at response after the first submission', (
    tester,
  ) async {
    final store = widgetStore();
    Widget app() => StoreScope(
      store: store,
      child: const MaterialApp(home: WorkoutPage(minutes: 5)),
    );
    await tester.pumpWidget(app());
    await _tap(tester, 'Start workout');
    await _tap(tester, 'Boxes');
    await _tap(tester, 'Next question');
    await _tap(tester, 'Tomorrow morning');
    await _tap(tester, 'Check both answers');
    expect(store.get('workoutStep'), '1');
    expect(store.history.single.score, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Start Speak'), findsOneWidget);
    await _tap(tester, 'Skip this step');
    expect(find.text('1 of 2 activities complete'), findsOneWidget);
    expect(store.history, hasLength(1));
  });

  testWidgets('course remembers the last finished step without early credit', (
    tester,
  ) async {
    final store = widgetStore();
    Widget lesson() => StoreScope(
      store: store,
      child: MaterialApp(home: activityFor('course-4')),
    );
    await tester.pumpWidget(lesson());
    await _tap(tester, 'Next');
    expect(store.get('courseIndex'), '4');
    expect(store.get('courseStep'), '1');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(lesson());
    await tester.pumpAndSettle();
    expect(find.text('Break it down'), findsOneWidget);
    expect(store.history, isEmpty);
  });
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}
