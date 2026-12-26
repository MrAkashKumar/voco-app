import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/data/store.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/practice/world_content.dart';
import 'widget_store.dart';

Future<void> _open(WidgetTester t, VocoStore store, Widget page) async {
  await t.pumpWidget(
    StoreScope(
      store: store,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => page),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await _tap(t, 'Open');
}

Future<void> _tap(WidgetTester t, String text) async {
  final finder = find.text(text);
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a hard three-part twister pauses and hides all guide words', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await _open(t, widgetStore(), activityFor('arena-49')!);
    await _tap(t, 'Practice in chunks');
    await _tap(t, 'Pause guide');
    await t.pump(const Duration(seconds: 5));
    expect(find.text('Say it aloud · 1 of 3'), findsOneWidget);
    await _tap(t, 'Resume guide');
    await t.pump(const Duration(seconds: 3));
    expect(find.text('Say it aloud · 2 of 3'), findsOneWidget);
    await _tap(t, 'Hide words');
    expect(find.text('slipped from six shelves'), findsNothing);
    expect(find.text('Pause guide'), findsNothing);
  });
  testWidgets('reduced motion keeps voice practice manual', (t) async {
    await t.pumpWidget(
      StoreScope(
        store: widgetStore(),
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              size: Size(390, 800),
            ),
            child: activityFor('studio-17')!,
          ),
        ),
      ),
    );
    await _tap(t, 'Practice in chunks');
    await t.pump(const Duration(seconds: 10));
    expect(find.text('Say it aloud · 1 of 3'), findsOneWidget);
    await _tap(t, 'Next phrase');
    await _tap(t, 'Next phrase');
    await _tap(t, 'Finish guide');
    expect(find.text('Practice in chunks'), findsOneWidget);
  });

  testWidgets('finish all lessons independently of a paused workout', (
    t,
  ) async {
    final store = widgetStore();
    await store.set('workoutStep', '2');
    for (var i = 0; i < lessons.length; i++) {
      await _open(t, store, activityFor('course-$i')!);
      for (final label in [
        'Next',
        'Next',
        'I practiced this',
        'I practiced this',
        'I practiced this',
        'Finish lesson',
      ]) {
        await _tap(t, label);
      }
      expect(store.history.first.item, 'course-$i');
      expect(store.get('lesson-$i'), '0');
    }
    expect(store.get('courseDone').split(',').toSet(), hasLength(12));
    expect(store.get('workoutStep'), '2');
  });

  testWidgets('every training passage can be completed with a transcript', (
    t,
  ) async {
    final store = widgetStore();
    for (final (i, passage) in passages.indexed) {
      await _open(t, store, activityFor('world-$i')!);
      for (final q in [passage.main, passage.detail]) {
        if (q == passage.detail) await _tap(t, 'Next question');
        final options = find.widgetWithText(OutlinedButton, q.answers[q.key]);
        final choice = q == passage.main ? options.first : options.last;
        await t.ensureVisible(choice);
        await t.pumpAndSettle();
        await t.tap(choice);
        await t.pumpAndSettle();
      }
      await _tap(t, 'Check both answers');
      expect(store.history.first.score, 2);
      expect(store.history.first.assisted, isTrue);
      await _tap(t, 'Done');
    }
    expect(store.history, hasLength(16));
  });

  for (final area in {
    'arena': arena.length,
    'studio': studio.length,
    'speak': speak.length,
    'connect': connect.length,
  }.entries) {
    testWidgets(
      'every ${area.key} activity supports microphone-free practice',
      (t) async {
        final store = widgetStore();
        for (var i = 0; i < area.value; i++) {
          final id = '${area.key}-$i';
          await _open(t, store, activityFor(id)!);
          if (['speak', 'connect'].contains(area.key)) {
            await _tap(t, 'Show example');
          }
          await _tap(t, 'Mark practice done');
          expect(store.history.first.item, id);
        }
        expect(store.history, hasLength(area.value));
      },
    );
  }

  testWidgets(
    'A retired slot offers recovery without changing earlier history',
    (t) async {
      final store = widgetStore();
      await store.log('Speak', 'First answer', item: 'speak-0');
      await store.setAll({
        'workoutStep': '2',
        'workoutPlan': 'world-89,speak-2',
        'workoutMinutes': '5',
        'workoutDone': '0',
      });
      await _open(t, store, const WorkoutPage());
      await _tap(t, 'Choose a new workout');
      expect(store.history.single.title, 'First answer');
      expect(store.get('workoutStep'), isEmpty);
      expect(find.text('Start workout'), findsOneWidget);
    },
  );
  testWidgets('Short workout retry preserves slot count and completion', (
    t,
  ) async {
    final store = widgetStore();
    await _open(t, store, const WorkoutPage(minutes: 5));
    await _tap(t, 'Start workout');
    await _tap(t, 'Labels');
    await _tap(t, 'Next question');
    await _tap(t, 'Three today');
    await _tap(t, 'Check both answers');
    await _tap(t, 'Done');
    await _tap(t, 'Start Speak');
    await _tap(t, 'Mark practice done');
    expect(find.text('Compare saved takes'), findsOneWidget);
    await _tap(t, 'Retry my reply');
    await _tap(t, 'Mark practice done');
    expect(store.history, hasLength(3));
    expect(find.text('2 of 2 activities complete'), findsOneWidget);
    await _tap(t, 'Finish workout');
    expect(store.get('lastWorkout'), '2/2');
    expect(store.get('workoutStep'), isEmpty);
  });
  testWidgets('A skipped lesson keeps its original step available', (t) async {
    final store = widgetStore();
    await _open(t, store, activityFor('course-0')!);
    await _tap(t, 'Next');
    await _tap(t, 'Skip lesson for now');
    expect(store.get('courseIndex'), '1');
    expect(store.get('lesson-0'), '1');
    expect(store.history, isEmpty);
    expect(find.text('Lesson 2'), findsOneWidget);
  });
  testWidgets('Reply review permits a retry without duplicate attempts', (
    t,
  ) async {
    final store = widgetStore();
    await store.set('lesson-5', '4');
    await _open(t, store, activityFor('course-5')!);
    await _tap(t, 'I practiced this');
    await _tap(t, 'Try my reply again');
    expect(store.history, isEmpty);
    await _tap(t, 'I practiced this');
    await _tap(t, 'Finish lesson');
    expect(store.history.single.item, 'course-5');
    expect(store.get('lesson-5'), '0');
  });
  testWidgets('Studio contrast and Arena memory mode are optional', (t) async {
    final store = widgetStore();
    await _open(t, store, activityFor('studio-4')!);
    await _tap(t, 'Color');
    expect(find.textContaining('Emphasize “blue”'), findsOneWidget);
    await _tap(t, 'Mark practice done');
    await _open(t, store, activityFor('arena-0')!);
    await _tap(t, 'Hide words');
    expect(find.text('Big'), findsNothing);
    await _tap(t, 'Mark practice done');
    expect(store.history.map((a) => a.item), ['arena-0', 'studio-4']);
  });
  testWidgets('Speak timer does not start recording or submit answers', (
    t,
  ) async {
    final store = widgetStore();
    await _open(t, store, activityFor('speak-0')!);
    await _tap(t, 'Prepare · 5 s');
    await _tap(t, 'Start timer');
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    expect(find.textContaining('Time’s up'), findsOneWidget);
    await _tap(t, 'New prompt');
    expect(find.text(speak[1].$1), findsOneWidget);
    expect(store.history, isEmpty);
  });
  testWidgets('Connect checklist and choice do not confer a language grade', (
    t,
  ) async {
    final store = widgetStore();
    await _open(t, store, activityFor('connect-0')!);
    await _tap(t, 'Show example');
    await _tap(t, connect[0].$2);
    await _tap(t, 'Reflect the concern');
    expect(store.history, isEmpty);
    await _tap(t, 'Mark practice done');
    expect(store.history.single.correct, isNull);
  });
}
