import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/data/store.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/practice/world_content.dart';
import 'widget_store.dart';

class _Media extends WorldMedia {
  const _Media({this.preview = false, this.success = true});
  @override
  final bool preview;
  final bool success;
  @override
  bool get verified => !preview;
  @override
  bool available(String text) => true;
  @override
  Future<bool> play(
    BuildContext context,
    String text, {
    bool slow = false,
  }) async => success;
  @override
  Future<void> stop() async {}
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _mount(WidgetTester t, VocoStore store, Widget page) async {
  await t.pumpWidget(
    StoreScope(
      store: store,
      child: MaterialApp(home: page),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _finishClip(
  WidgetTester t,
  int i, {
  bool replay = false,
  bool wrong = false,
}) async {
  final clip = checkpoints[i];
  expect(find.text(clip.transcript), findsNothing);
  await _tap(t, 'Play clip');
  if (replay) await _tap(t, 'Replay');
  for (final q in [clip.main, clip.detail]) {
    if (q == clip.detail) await _tap(t, 'Next question');
    await _tap(t, q.answers[(q.key + (wrong ? 1 : 0)) % 3]);
  }
  expect(find.textContaining(clip.main.reason), findsNothing);
  await _tap(t, i % 4 == 3 ? 'Finish form' : 'Next clip');
}

void main() {
  testWidgets(
    'each illustrated region opens its own clips on a compact phone',
    (t) async {
      final store = widgetStore();
      await t.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await _mount(t, store, const WorldPage());
      for (final (index, region) in regions.indexed) {
        await _tap(t, region);
        expect(find.text('$region · Practice').hitTestable(), findsOneWidget);
        final firstClip = topics[passages[index].topic];
        await _tap(t, firstClip);
        expect(find.text('$firstClip · $region'), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
      expect(store.history, isEmpty);
    },
  );

  test('24 unique clips and reserved forms outside training', () {
    expect(checkpoints, hasLength(8));
    expect(
      [...passages, ...checkpoints].map((p) => p.transcript).toSet(),
      hasLength(24),
    );
    for (final (i, clip) in checkpoints.indexed) {
      expect(activityFor('world-${i + 16}'), isNull);
      expect(activityFor('checkpoint-$i'), isNull);
      for (final q in [clip.main, clip.detail]) {
        expect(q.answers.toSet(), hasLength(3));
        expect(q.answers[q.key], isNotEmpty);
        expect(q.reason, isNotEmpty);
      }
    }
  });

  for (final action in ['Play clip', 'Replay', 'Slow 0.75×', 'Transcript']) {
    testWidgets('World uses correct assistance after $action', (t) async {
      final store = widgetStore();
      await _mount(t, store, activityFor('world-0', media: const _Media())!);
      expect(find.text(passages.first.transcript), findsNothing);
      expect(find.text('Labels'), findsNothing);
      if (action == 'Replay') await _tap(t, 'Play clip');
      await _tap(t, action);
      await _tap(t, 'Labels');
      await _tap(t, 'Next question');
      await _tap(t, 'Three today');
      await _tap(t, 'Check both answers');
      expect(store.history.single.assisted, action != 'Play clip');
      expect(store.history.single.score, 2);
      expect(find.textContaining(passages.first.main.reason), findsOneWidget);
    });
  }

  testWidgets('Preview cannot be counted as verified listening', (t) async {
    final store = widgetStore();
    await _mount(
      t,
      store,
      activityFor('world-0', media: const _Media(preview: true))!,
    );
    await _tap(t, 'Play clip');
    await _tap(t, 'Boxes');
    await _tap(t, 'Next question');
    await _tap(t, 'Thursday');
    await _tap(t, 'Check both answers');
    expect(store.history.single.assisted, isTrue);
    expect(store.history.single.score, 0);
  });

  testWidgets('Playback failure keeps transcript available at large text', (
    t,
  ) async {
    final store = widgetStore();
    addTearDown(() => t.binding.setSurfaceSize(null));
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.binding.setSurfaceSize(const Size(320, 568));
    t.platformDispatcher.textScaleFactorTestValue = 2;
    await _mount(
      t,
      store,
      activityFor('world-0', media: const _Media(success: false))!,
    );
    await _tap(t, 'Play clip');
    expect(find.text('Labels'), findsNothing);
    await _tap(t, 'Transcript');
    await _tap(t, 'Labels');
    await _tap(t, 'Next question');
    await _tap(t, 'Three today');
    await _tap(t, 'Check both answers');
    expect(store.history.single.assisted, isTrue);
  });

  for (final scenario in ['clean', 'mixed', 'preview', 'interrupted']) {
    testWidgets('Reserved form · $scenario', (t) async {
      final store = widgetStore();
      final page = CheckpointPage(
        media: _Media(preview: scenario == 'preview'),
      );
      await _mount(t, store, page);
      await _tap(t, 'Form B');
      await _tap(t, 'Cancel');
      expect(store.get('heard-checkpoint-b-v1-0'), isEmpty);
      await _tap(t, 'Form B');
      await _tap(t, 'Start form');
      await _finishClip(t, 4);
      if (scenario == 'interrupted') {
        await t.pageBack();
        await t.pumpAndSettle();
        await _tap(t, 'Form B');
      }
      for (var i = 5; i < 8; i++) {
        await _finishClip(
          t,
          i,
          replay: scenario == 'mixed' && i == 6,
          wrong: scenario == 'mixed' && i == 5,
        );
      }
      final row = store.history.single;
      expect(row.area, 'Checkpoint');
      expect(row.isTraining, isFalse);
      expect(row.total, 8);
      expect(row.score, scenario == 'mixed' ? 6 : 8);
      final suffix = switch (scenario) {
        'clean' => '',
        'mixed' => '-assisted',
        _ => '-$scenario',
      };
      expect(row.item, 'checkpoint-b-v1$suffix');
      if (scenario == 'mixed') {
        expect(find.text('First listen · 4/6 correct'), findsOneWidget);
        expect(find.text('With help · 2/2 correct'), findsOneWidget);
      }
      await _tap(t, 'Back to checkpoints');
      await _tap(t, 'Form B');
      expect(find.text('Your results'), findsOneWidget);
      expect(store.history, hasLength(1));
    });
  }
}
