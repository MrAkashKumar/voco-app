part of 'practice.dart';

bool _practiced(VocoStore store, int i) => store.get('skill-$i').isNotEmpty;

String skillProgress(VocoStore store) {
  final count = speakingSkills.indexed
      .where((pair) => _practiced(store, pair.$1))
      .length;
  return count == 0
      ? '12 short challenges · 6 levels'
      : '$count of ${speakingSkills.length} practiced';
}

class CommunicationPage extends StatelessWidget {
  const CommunicationPage({super.key});
  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final next = speakingSkills.indexed
        .where((pair) => !_practiced(store, pair.$1))
        .firstOrNull
        ?.$1;
    return StudyPage(
      'Practice',
      'Communication skills',
      [
        for (final (i, stage) in courseStages.indexed) ...[
          Text(
            'Level ${i + 1} · $stage',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final index in [2 * i, 2 * i + 1])
            _link(context, store, index, index == next),
        ],
      ],
      intro: [
        ArtPair(
          Art.partner,
          height: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                skillProgress(store),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              const Text('Read a reply, try your own and check how it felt.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _link(BuildContext context, VocoStore store, int i, bool next) =>
      StudyLink(
        speakingSkills[i].title,
        () => openStudy(context, _SkillPage(i)),
        highlight: next,
        icon: _practiced(store, i) ? Icons.check_circle_outline_rounded : null,
        number: _practiced(store, i) ? null : i + 1,
        caption: next
            ? 'Up next'
            : switch (store.get('skill-$i')) {
                'Again' => 'Try again',
                'Comfortable' => 'Comfortable',
                _ => null,
              },
      );
}

class _SkillPage extends StatefulWidget {
  const _SkillPage(this.index);
  final int index;
  @override
  State<_SkillPage> createState() => _SkillPageState();
}

class _SkillPageState extends State<_SkillPage> with StudyClock {
  int step = 0;
  bool busy = false;
  SpeakingSkill get skill => speakingSkills[widget.index];
  Lesson get lesson => lessons[widget.index];
  Future<void> _finish(String rating) async {
    if (busy) return;
    setState(() => busy = true);
    final id = 'skill-${widget.index}';
    final saved = await VocoStore.of(context).log(
      'Communication',
      skill.title,
      item: id,
      rating: rating,
      seconds: clock.elapsed.inSeconds,
      changes: {id: rating},
    );
    if (!mounted) return;
    if (saved) {
      Navigator.pop(context);
      return;
    }
    setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: ValueKey(step),
    child: StudyPage(
      'Level ${widget.index ~/ 2 + 1} · Step ${step + 1} of 3',
      skill.title,
      switch (step) {
        0 => [
          Note(Text(skill.tip), color: butter),
          Text(
            '“${lesson.opening}”',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (hasClip(lesson.opening)) ListenButton(text: lesson.opening),
          ModelReply(lesson.model),
          FilledButton(
            onPressed: () => setState(() => step = 1),
            child: const Text('Try it aloud'),
          ),
        ],
        1 => [
          ArtPair(
            Art.speaker,
            child: Text(
              skill.prompt,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (hasClip(skill.prompt)) ListenButton(text: skill.prompt),
          Note(Text(skill.tip), color: butter),
          RecorderPanel(prompt: skill.title),
          FilledButton(
            onPressed: () => setState(() => step = 2),
            child: const Text('Check my reply'),
          ),
          OutlinedButton(
            onPressed: () => setState(() => step = 0),
            child: const Text('See example'),
          ),
        ],
        _ => [
          ArtPair(
            Art.coach,
            child: Text(
              skill.check,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Text('How did it feel? Save your choice to finish.'),
          FilledButton(
            onPressed: busy ? null : () => _finish('Comfortable'),
            child: const Text('Comfortable'),
          ),
          OutlinedButton(
            onPressed: busy ? null : () => _finish('Again'),
            child: const Text('Review later'),
          ),
          TextButton(
            onPressed: busy ? null : () => setState(() => step = 1),
            child: const Text('Try once more'),
          ),
        ],
      },
    ),
  );
}
