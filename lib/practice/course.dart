part of 'practice.dart';

const _steps = [
  'Hear the exchange',
  'Break it down',
  'Repeat aloud',
  'Make it yours',
  'Reply on your own',
  'Review your reply',
];

Set<int> _done(VocoStore store, String key) =>
    store.get(key).split(',').map(int.tryParse).whereType<int>().toSet();

int _number(VocoStore store, String key, [int fallback = 0]) =>
    int.tryParse(store.get(key)) ?? fallback;

class CoursePage extends StatelessWidget {
  const CoursePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final done = _done(store, 'courseDone');
    final start = (_number(store, 'level', 1) - 1) * 2;
    final current = _number(
      store,
      'courseIndex',
      start,
    ).clamp(0, lessons.length - 1);
    return StudyPage(
      'Course',
      'Your learning path',
      [
        for (var i = 0; i < courseStages.length; i++)
          _StageTile(stage: i, current: current, done: done),
        FilledButton.icon(
          onPressed: () => openStudy(context, _LessonPage(current)),
          icon: const Icon(Icons.arrow_forward_rounded),
          iconAlignment: IconAlignment.end,
          label: Text('Continue · ${lessons[current].title}'),
        ),
      ],
      intro: [
        Text('${done.length} of ${lessons.length} lessons complete'),
        LinearProgressIndicator(
          value: done.length / lessons.length,
          minHeight: 10,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.stage,
    required this.current,
    required this.done,
  });
  final int stage, current;
  final Set<int> done;

  @override
  Widget build(BuildContext context) {
    final first = stage * 2;
    final complete = done.contains(first) && done.contains(first + 1);
    final active = current ~/ 2 == stage;
    final theme = Theme.of(context);
    final store = VocoStore.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        color: active
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant,
      ),
    );
    return ExpansionTile(
      key: PageStorageKey((stage, current ~/ 2)),
      initiallyExpanded: active,
      shape: shape,
      collapsedShape: shape,
      clipBehavior: Clip.antiAlias,
      backgroundColor: paperColor(context, mint),
      minTileHeight: 52,
      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
      childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      leading: CircleAvatar(
        radius: 17,
        backgroundColor: complete
            ? theme.colorScheme.primary
            : theme.colorScheme.secondaryContainer,
        foregroundColor: complete
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSecondaryContainer,
        child: complete
            ? const Icon(Icons.check_rounded, semanticLabel: 'Stage complete')
            : FittedBox(child: Text('${stage + 1}')),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              courseStages[stage],
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (active &&
              VocoArt.fits(context) &&
              MediaQuery.sizeOf(context).width >= 360)
            const SizedBox(width: 50, child: VocoArt(Art.calendar, height: 46)),
        ],
      ),
      children: [
        for (var n = first; n < first + 2; n++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: StudyLink(
              lessons[n].title,
              () => openStudy(context, _LessonPage(n)),
              caption: done.contains(n)
                  ? 'Complete · Practice again'
                  : 'Lesson ${n + 1} · Step ${_number(store, 'lesson-$n') + 1} of 6',
              highlight: n == current,
              icon: done.contains(n)
                  ? Icons.check_circle_rounded
                  : Icons.forum_rounded,
            ),
          ),
      ],
    );
  }
}

class _LessonPage extends StatefulWidget {
  const _LessonPage(this.index);
  final int index;
  @override
  State<_LessonPage> createState() => _LessonState();
}

class _LessonState extends State<_LessonPage> with StudyClock {
  late final index = widget.index;
  late final lesson = lessons[index];
  late final stage = index ~/ 2;
  bool initialized = false, reveal = false, busy = false;
  int step = 0, previousSeconds = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final store = VocoStore.of(context);
    step = _number(store, 'lesson-$index').clamp(0, 5);
    previousSeconds = _number(store, 'time-$index');
    store.setAll({'courseIndex': '$index', 'courseStep': '$step'});
  }

  int get elapsed => previousSeconds + clock.elapsed.inSeconds;

  Future<void> _move(int next) async {
    if (busy) return;
    setState(() => busy = true);
    unawaited(stopClip());
    final ok = await VocoStore.of(context).setAll({
      'lesson-$index': '$next',
      'courseStep': '$next',
      'courseIndex': '$index',
      'time-$index': '$elapsed',
    });
    if (!mounted) return;
    setState(() {
      busy = false;
      if (ok) {
        step = next;
        reveal = false;
      }
    });
  }

  Future<void> _skip() async {
    if (busy) return;
    final store = VocoStore.of(context);
    final completed = _done(store, 'courseDone');
    final next =
        Iterable.generate(
          lessons.length - 1,
          (offset) => (index + offset + 1) % lessons.length,
        ).where((i) => !completed.contains(i)).firstOrNull ??
        (index + 1) % lessons.length;
    setState(() => busy = true);
    final ok = await store.setAll({
      'courseIndex': '$next',
      'courseStep': store.get('lesson-$next', '0'),
      'time-$index': '$elapsed',
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (ok && ModalRoute.isCurrentOf(context) == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => _LessonPage(next)),
      );
    }
  }

  Future<bool> _finish(String? rating, String? focus, int? confidence) {
    final store = VocoStore.of(context);
    final done = _done(store, 'courseDone')..add(index);
    final remaining = Iterable<int>.generate(
      lessons.length,
    ).where((i) => !done.contains(i));
    final resume =
        remaining.where((i) => i > index).firstOrNull ??
        remaining.firstOrNull ??
        _revisit(store, rating);
    return store.log(
      'Course',
      lesson.title,
      item: 'course-$index',
      rating: rating,
      focus: focus,
      confidence: confidence,
      seconds: elapsed,
      changes: {
        'lesson-$index': '0',
        'courseDone': done.join(','),
        'courseIndex': '$resume',
        'courseStep': resume == index ? '0' : store.get('lesson-$resume', '0'),
        'time-$index': '0',
      },
    );
  }

  int _revisit(VocoStore store, String? rating) {
    final recent = <int>{index};
    final reviews = <int, String>{index: ?rating};
    for (final row in store.history) {
      if (row.area != 'Course') continue;
      final i = int.tryParse(row.item?.split('-').last ?? '');
      if (i == null || i < 0 || i >= lessons.length) continue;
      recent.add(i);
      if (row.rating != null) reviews.putIfAbsent(i, () => row.rating!);
    }
    return reviews.keys.lastWhere(
      (i) => reviews[i] == 'Again',
      orElse: () => recent.last,
    );
  }

  @override
  Widget build(BuildContext context) => StudyPage(
    'Lesson ${index + 1}',
    switch (step) {
      4 => 'Your turn',
      5 => 'Quick review',
      _ => _steps[step],
    },
    [
      ..._body(),
      if (step >= 2)
        RecorderPanel(prompt: '${lesson.title} · ${_steps[step.clamp(2, 4)]}'),
      if (step == 5) ...[
        OutlinedButton.icon(
          onPressed: busy ? null : () => _move(4),
          icon: const Icon(Icons.replay),
          label: const Text('Try my reply again'),
        ),
        _Review(_finish, 'Finish lesson'),
      ] else
        FilledButton.icon(
          onPressed: busy ? null : () => _move(step + 1),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(step < 2 ? 'Next' : 'I practiced this'),
        ),
      Wrap(
        alignment: WrapAlignment.spaceEvenly,
        children: [
          TextButton(
            onPressed: busy ? null : _skip,
            child: const Text('Skip lesson for now'),
          ),
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: const Text('Leave for later'),
          ),
        ],
      ),
    ],
    key: ValueKey(step),
    intro: [
      Row(
        children: [
          Flexible(child: Tag('${step + 1} of ${_steps.length}')),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: _StepTrack(step + 1, _steps.length)),
        ],
      ),
    ],
  );

  List<Widget> _body() => switch (step) {
    0 => [
      const _SpeakerLabel('They say', Art.chat),
      ModelReply(lesson.opening),
      const _SpeakerLabel('You could say', Art.listener, reply: true),
      ModelReply(lesson.model),
      Note(Text(lesson.cue), color: butter),
    ],
    1 || 2 => [
      if (step == 1)
        const Text('Tap a word or phrase to hear it on its own.')
      else
        const VocoArt(Art.listener, height: 152),
      ModelReply(lesson.model, emphasis: lesson.emphasis),
      Note(Text(lesson.cue), color: butter),
    ],
    3 => [
      if (lesson.changes.isNotEmpty) ...[
        const VocoArt(Art.calendar, height: 124),
        Text(lesson.change, style: Theme.of(context).textTheme.titleLarge),
        for (final (from, to) in lesson.changes) _SwapCue(from, to),
      ] else
        Note(ArtPair(Art.calendar, height: 100, child: Text(lesson.change))),
      ..._sample(lesson.example),
      OutlinedButton.icon(
        onPressed: () => showLessonTip(context, stage + 1, lesson.example),
        icon: const Icon(Icons.lightbulb_outline_rounded),
        label: const Text('Grammar tip'),
      ),
    ],
    4 => [
      Note(
        ArtPair(
          Art.chat,
          height: 98,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lesson.transfer,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (hasClip(lesson.transfer)) ListenButton(text: lesson.transfer),
            ],
          ),
        ),
        color: butter,
      ),
      OutlinedButton.icon(
        onPressed: () => setState(() => reveal = !reveal),
        icon: const Icon(Icons.lightbulb_outline_rounded),
        label: Text(reveal ? 'Hide hint' : 'Show hint'),
      ),
      if (reveal) Text(reflections[stage]),
    ],
    _ => [
      Note(
        ArtPair(
          Art.notes,
          height: 112,
          child: Text(
            reflections[stage],
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      ..._sample(lesson.response),
    ],
  };

  List<Widget> _sample(String text) => [
    OutlinedButton(
      onPressed: () => setState(() => reveal = !reveal),
      child: Text(reveal ? 'Hide example' : 'Show example'),
    ),
    if (reveal) ModelReply(text),
  ];
}

class _SpeakerLabel extends StatelessWidget {
  const _SpeakerLabel(this.text, this.art, {this.reply = false});
  final String text;
  final Art art;
  final bool reply;

  @override
  Widget build(BuildContext context) => Row(
    textDirection: reply ? TextDirection.rtl : TextDirection.ltr,
    children: [
      if (VocoArt.fits(context))
        SizedBox(width: 72, child: VocoArt(art, height: 72)),
      Flexible(child: Tag(text, color: reply ? mint : butter)),
    ],
  );
}

class _SwapCue extends StatelessWidget {
  const _SwapCue(this.from, this.to);
  final String from, to;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Tag(from, color: mint)),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Icon(Icons.arrow_forward_rounded),
      ),
      Expanded(child: Tag(to)),
    ],
  );
}

class _StepTrack extends StatelessWidget {
  const _StepTrack(this.current, this.total);
  final int current, total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Progress',
      value: '$current of $total',
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: i < current ? colors.primary : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
