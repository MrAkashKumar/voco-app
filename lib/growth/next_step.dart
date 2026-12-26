import 'package:material_ui/material_ui.dart';

import '../language/language.dart';
import '../language/review.dart' show resumedWords;
import '../practice/practice.dart' show WorkoutPage, activityFor, lessons;
import '../data/store.dart';
import 'summary.dart';
import '../shared/widgets.dart';

typedef Suggestion = ({String title, String reason, Widget page});

Widget? reviewActivity(Attempt attempt) {
  final item = attempt.item;
  if (item == null) return null;
  if (attempt.area == 'Grammar') {
    for (final stage in stages) {
      if (stage.checkId == item) {
        return GrammarCheckPage(stage, firstCorrect: attempt.correct);
      }
      if (stage.situations.any((s) => s.id == item)) {
        return GrammarPage(stage: stage.number);
      }
    }
    return null;
  }
  if (attempt.area == 'Word review' || attempt.area == 'Dictionary') {
    final entry = dictionary.where((e) => e.id == item).firstOrNull;
    return entry == null ? null : WordReviewPage([entry]);
  }
  return activityFor(item);
}

Iterable<Suggestion> pendingActivities(VocoStore store) sync* {
  if (store.get('workoutStep').isNotEmpty) {
    yield (
      title: 'Resume workout',
      reason: 'Continue from your last step.',
      page: const WorkoutPage(),
    );
  }
  final stage = int.tryParse(store.get('level')) ?? 1;
  final index = store.get('courseIndex', '${(stage - 1) * 2}');
  final lesson = activityFor('course-$index');
  if (lesson != null && (int.tryParse(store.get('courseStep')) ?? 0) > 0) {
    yield (
      title: 'Resume lesson',
      reason: 'Finish your guided practice.',
      page: lesson,
    );
  }
  final grammar = store.get('grammarResume');
  if (grammar.isNotEmpty) {
    final stage = stages
        .where((stage) => stage.situations.any((task) => task.id == grammar))
        .firstOrNull;
    if (stage != null) {
      yield (
        title: 'Resume Grammar Studio',
        reason: 'Continue your situation.',
        page: GrammarPage(stage: stage.number),
      );
    }
  }
  final queue = resumedWords(store);
  if (queue.isNotEmpty) {
    yield (
      title: 'Resume word review',
      reason: 'You have words left to recall.',
      page: WordReviewPage(queue),
    );
  }
}

Iterable<Suggestion> suggestions(VocoStore store, Summary data) sync* {
  yield* pendingActivities(store);
  for (final row in data.revisit.reversed) {
    final page = reviewActivity(row);
    if (page != null) {
      yield (
        title: row.title,
        reason: 'You marked this for another try.',
        page: page,
      );
    }
  }
  for (final row in data.missed.reversed) {
    final page = reviewActivity(row);
    if (page != null) {
      yield (
        title: row.title,
        reason: 'You missed this grammar check.',
        page: page,
      );
    }
  }
  final focus = data.latestFocus;
  final options = switch (focus) {
    'Pauses' => ['studio-0', 'studio-5'],
    'Clarity' => ['studio-8', 'studio-1', 'studio-2'],
    'Emphasis' => ['studio-4', 'studio-10'],
    'Follow-up' => ['connect-0', 'connect-1', 'connect-2'],
    _ => <String>[],
  };
  if (options.isNotEmpty) {
    final page = activityFor(data.oldestOf(options));
    if (page != null) {
      yield (
        title: 'Practice ${focus!.toLowerCase()}',
        reason: 'You chose this focus in your self-review.',
        page: page,
      );
    }
  }
  if (store.get('goal') == 'Work conversations') {
    final page = activityFor('course-5');
    if (page != null) {
      yield (
        title: 'A delivery change',
        reason: 'Practice a work conversation.',
        page: page,
      );
    }
  }
  if (store.get('goal') == 'Confident speaking') {
    final page = activityFor('speak-0');
    if (page != null) {
      yield (
        title: 'Practice speaking',
        reason: 'Build confidence with a short answer.',
        page: page,
      );
    }
  }
  final done = store.get('courseDone').split(',').toSet();
  final start = ((int.tryParse(store.get('level')) ?? 1) - 1) * 2;
  final current = int.tryParse(store.get('courseIndex')) ?? start;
  final next = Iterable.generate(
    lessons.length,
    (offset) => (current + offset) % lessons.length,
  ).where((index) => !done.contains('$index')).firstOrNull;
  final target = next == null
      ? data.oldestOf([for (var i = 0; i < lessons.length; i++) 'course-$i'])
      : 'course-$next';
  yield (
    title: lessons[int.parse(target.split('-').last)].title,
    reason: next == null
        ? 'Try a lesson you haven’t practiced recently.'
        : 'Your next guided lesson.',
    page: activityFor(target)!,
  );
  yield (
    title: 'Daily workout',
    reason: 'Practice speaking in short steps.',
    page: const WorkoutPage(),
  );
}

class NextStep extends StatefulWidget {
  const NextStep({super.key, this.summary, this.compact = false});
  final bool compact;
  final Summary? summary;
  @override
  State<NextStep> createState() => _NextStepState();
}

class _NextStepState extends State<NextStep> {
  int _index = 0;
  int _revision = -1;
  DateTime? _today;
  late List<Suggestion> _options;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final today = calendarDay(DateTime.now());
    if (store.revision != _revision || _today != today) {
      final summary =
          widget.summary ?? Summary(store.history, today: today, days: 7);
      _options = suggestions(store, summary).take(8).toList();
      _index = 0;
      _revision = store.revision;
      _today = today;
    }
    final action = _options[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.compact) ...[
          const Heading('Your next step'),
          const SizedBox(height: 8),
        ],
        Choice(
          highlight: true,
          Icons.assignment_outlined,
          action.title,
          detail: widget.compact ? null : action.reason,
          onTap: () => openPage(context, action.page),
        ),
        if (widget.compact) Text(action.reason),
        TextButton(
          onPressed: () =>
              setState(() => _index = (_index + 1) % _options.length),
          child: const Text('Another suggestion'),
        ),
      ],
    );
  }
}
