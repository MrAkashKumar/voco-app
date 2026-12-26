import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/app/home.dart';
import 'package:voco/audio.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/practice/world_content.dart';

import 'view_audit.dart';

// Deterministic completion without a timed dependency on the emulator's player.
// These responses are isolated from real learner history.
class _PanelMedia extends WorldMedia {
  const _PanelMedia();
  @override
  bool get verified => false;
  @override
  bool get preview => true;
  @override
  bool available(String text) => true;
  @override
  Future<bool> play(
    BuildContext context,
    String text, {
    bool slow = false,
  }) async => true;
  @override
  Future<void> stop() async {}
}

Future<void> practiceViews(ViewAudit a) async {
  await a.store.reset();
  await a.open(const Welcome());
  await a.shot('01a', 'First launch');
  await a.tap('Get started');
  await a.shot('01b', 'Learning preferences');
  await a.store.setAll({
    'courseDone': '0,1,2,3',
    'courseIndex': '4',
    'courseStep': '1',
    'lesson-4': '1',
    'savedWords': '["confirm","afternoon","meeting"]',
  });
  await a.open(const Today());
  await a.shot('01c', 'Returning learner', note: 'Seeded lesson and bookmarks');
  await a.open(const CoursePage());
  await a.shot('02a', 'Learning path');
  await _lesson(a, 0, '02b', 'Conversation');
  await _lesson(a, 1, '02c', 'Select an individual word', action: 'afternoon?');
  await stopClip();
  await _lesson(a, 2, '03a', 'Repeat aloud');
  await _lesson(a, 3, '03b', 'Change the example', action: 'Show example');
  await _lesson(a, 4, '03c', 'Independent reply');
  await a.open(const PracticePage());
  await a.shot('04a', 'Practice library');
  await a.store.setAll({
    'workoutPlan': 'studio-0,arena-0,world-0,studio-10,speak-0',
    'workoutStep': '2',
    'workoutMinutes': '15',
    'workoutDone': '0,1',
  });
  await a.open(const WorkoutPage());
  await a.shot('04b', 'Workout in progress', note: 'Seeded third activity');
  await a.store.setAll({'workoutStep': '5', 'workoutDone': '0,1,2,3,4'});
  await a.open(const WorkoutPage());
  await a.tap('Comfortable');
  await a.tap('Focus & confidence');
  await a.tap('Pauses');
  await a.tap('4');
  await a.show(find.text('How did it feel? (optional)'));
  await a.shot('04c', 'Workout recap', note: 'Seeded completed slots');
  await a.tap('Finish workout');
  expect(a.store.get('lastWorkout'), '5/5');
  expect(a.store.get('lastWorkoutConfidence'), '4');
  await a.open(activityFor('studio-4')!);
  await a.tap('Color');
  await a.show(find.text('Word stress'));
  await a.shot('05a', 'Studio stress contrast');
  await a.open(activityFor('arena-7')!);
  await a.shot('05b', 'Arena level two');
  await a.open(activityFor('speak-3')!);
  await a.tap('Prepare · 5 s');
  await a.show(find.text('Quick response'));
  await a.shot('05c', 'Timed speaking prompt');
  await a.open(const WorldPage());
  await a.shot('06a', 'Choose a region');
  await a.open(activityFor('world-0', media: const _PanelMedia())!);
  await a.tap('Play clip');
  await a.tap('Labels');
  await a.shot(
    '06b',
    'World listening question',
    note: 'Simulated playback completion',
  );
  await a.tap('Next question');
  await a.tap('Three today');
  await a.tap('Check both answers');
  expect(a.store.history.first.assisted, isTrue);
  await a.shot(
    '06c',
    'Assisted answer review',
    note: 'Synthetic preview scoring',
  );
  await a.open(activityFor('connect-2')!);
  await a.shot('07a', 'Connect scenario');
  await a.tap('Show example');
  await a.tap(connect[2].$2);
  await a.show(find.text('Which reply invites a useful next step?'));
  await a.shot(
    '07b',
    'Compare responses',
    note: 'Choice with feedback and checklist',
  );
  await _lesson(a, 5, '07c', 'Review and reflection', action: 'Show example');
  await a.store.reset();
  await a.open(const CheckpointPage(media: _PanelMedia()));
  await a.shot('10a', 'Listening checkpoint');
  await a.tap('Form A');
  await a.tap('Start form');
  await a.tap('Play clip');
  final question = checkpoints.first.main;
  await a.tap(question.answers[question.key]);
  await a.shot(
    '10b',
    'Checkpoint question',
    note: 'Simulated playback completion',
  );
  await a.store.setAll({
    for (final (i, clip) in checkpoints.take(4).indexed)
      'result-checkpoint-a-v1-$i': '${clip.main.key},${clip.detail.key},1',
    'heard-checkpoint-a-v1-0': '1',
  });
  await a.open(const CheckpointPage(media: _PanelMedia()));
  await a.tap('Form A');
  expect(find.text('Your results'), findsOneWidget);
  await a.shot(
    '10c',
    'Checkpoint breakdown',
    note: 'Seeded answers, preview always assisted',
  );
  await a.store.reset();
}

Future<void> _lesson(
  ViewAudit a,
  int index,
  String id,
  String title, {
  String? action,
}) async {
  await a.store.set('lesson-4', '$index');
  await a.open(activityFor('course-4')!);
  if (action != null) {
    await a.tap(action);
    await a.show(find.text('Lesson 5'));
  }
  await a.shot(id, title);
}
