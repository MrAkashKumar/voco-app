part of 'grammar.dart';

class GrammarCheckPage extends StatefulWidget {
  const GrammarCheckPage(this.stage, {super.key, this.firstCorrect});
  final bool? firstCorrect;
  final GrammarStage stage;

  @override
  State<GrammarCheckPage> createState() => _GrammarCheckPageState();
}

class _GrammarCheckPageState extends State<GrammarCheckPage> {
  int? _selection;
  bool _busy = false;
  bool _submitted = false;

  bool _review = false;

  @override
  void initState() {
    super.initState();
    final correct = widget.firstCorrect;
    final stage = widget.stage;
    // History stores correctness only. A binary choice is reconstructible.
    if (correct == null || stage.choices.length != 2) return;
    _review = _submitted = true;
    _selection = correct ? stage.answer : 1 - stage.answer;
  }

  String get _example => widget.stage.question.replaceFirst(
    '___',
    widget.stage.choices[widget.stage.answer],
  );

  Future<void> _confirm() async {
    if (_busy || _selection == null || _submitted) return;
    setState(() => _busy = true);
    final stage = widget.stage;
    final saved = await VocoStore.of(context).log(
      'Grammar',
      stage.title,
      item: stage.checkId,
      correct: _selection == stage.answer,
    );
    if (mounted) {
      setState(() {
        _submitted = saved;
        _busy = false;
      });
    }
  }

  void _retry() {
    stopClip();
    setState(() {
      _submitted = _review = false;
      _selection = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.stage;
    final correct = _selection == stage.answer;
    if (_submitted) {
      return StudyPage(
        'Stage ${stage.number}',
        _review
            ? stage.title
            : correct
            ? 'That’s right!'
            : 'Try this instead',
        [
          Note(
            ArtPair(
              Art.coach,
              height: 94,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Why it works',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(stage.explanation),
                ],
              ),
            ),
            color: butter,
          ),
          RecorderPanel(prompt: _example),
          OutlinedButton(onPressed: _retry, child: const Text('Try again')),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
        key: const ValueKey('correction'),
        intro: [
          if (_review) ...[
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: correct
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your first answer',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            Note(
              Text(
                stage.question.replaceFirst('___', stage.choices[_selection!]),
              ),
              color: correct ? mint : butter,
            ),
          ] else if (!correct)
            Note(
              Text('You chose “${stage.choices[_selection!]}”'),
              color: butter,
            ),
          if (correct && !_review)
            const Row(
              children: [
                Icon(Icons.check_circle_rounded),
                SizedBox(width: 8),
                Expanded(child: Text('Try saying this aloud')),
              ],
            )
          else
            const Text('Try saying this aloud'),
          ModelReply(_example, emphasis: stage.choices[stage.answer]),
        ],
      );
    }

    return StudyPage(
      'Stage ${stage.number}',
      'Quick check',
      [
        for (var i = 0; i < stage.choices.length; i++) _choice(i),
        FilledButton(
          onPressed: _busy || _selection == null ? null : _confirm,
          child: const Text('Check answer'),
        ),
      ],
      intro: [
        VocoArt(
          stage.number == 3 ? Art.station : _stageArt(stage.number),
          height: 208,
        ),
        const Text('Choose the missing words. Growth keeps your first answer.'),
        Text(
          stage.question,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
      ],
    );
  }

  Widget _choice(int i) {
    final active = _selection == i;
    return Semantics(
      selected: active,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: active ? paperColor(context, mint) : null,
          padding: const EdgeInsets.all(14),
        ),
        onPressed: _busy ? null : () => setState(() => _selection = i),
        child: Row(
          children: [
            Icon(active ? Icons.radio_button_checked : Icons.radio_button_off),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.stage.choices[i],
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Transfer extends StatelessWidget {
  const _Transfer(this.stage, {this.fromRecap = false});
  final GrammarStage stage;
  final bool fromRecap;

  Future<void> _finish(BuildContext context) async {
    final saved = await VocoStore.of(
      context,
    ).set('challenge.${stage.number}', 'yes');
    if (saved && context.mounted && ModalRoute.isCurrentOf(context) == true) {
      if (fromRecap) {
        Navigator.pop(context);
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => _Recap(stage)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => StudyPage(
    'Stage ${stage.number}',
    'Real-life challenge',
    [
      RecorderPanel(prompt: stage.transfer),
      ExpansionTile(
        title: const Text('Reveal one possible reply'),
        children: [ModelReply(stage.sample)],
      ),
      ExpansionTile(
        title: const Text('Review the pattern'),
        children: [Note(Text(stage.focus), color: butter)],
      ),
      FilledButton(
        onPressed: () => _finish(context),
        child: const Text('I replied'),
      ),
    ],
    intro: [
      VocoArt(
        stage.number == 3 ? Art.station : _stageArt(stage.number),
        height: 208,
      ),
      Note(Text(stage.transfer)),
      if (hasClip(stage.transfer)) ListenButton(text: stage.transfer),
    ],
  );
}

/// Stage completion remains independent from course progress and practice time.
class _Recap extends StatelessWidget {
  const _Recap(this.stage);
  final GrammarStage stage;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final latest = store.history
        .where((row) => row.item == stage.checkId && row.isCheck)
        .firstOrNull;
    final practiced = store.get('challenge.${stage.number}') == 'yes';
    return StudyPage(
      'Grammar Studio',
      'Stage ${stage.number} recap',
      [
        for (final task in stage.situations)
          StudyLink(
            task.title,
            () => _start(context, stage, task),
            icon: Icons.chat_outlined,
            caption: store.get('done.${task.id}') == 'yes'
                ? '3 of 3 practiced'
                : '${_step(store, task)} of 3 practiced',
          ),
        StudyLink(
          'Quick check',
          () => openStudy(context, GrammarCheckPage(stage)),
          icon: Icons.fact_check_outlined,
          caption: switch (latest?.correct) {
            null => 'Not tried',
            true => 'Latest answer correct',
            false => 'Review the pattern',
          },
        ),
        StudyLink(
          'Challenge',
          () => openStudy(context, _Transfer(stage, fromRecap: true)),
          icon: Icons.flag_outlined,
          caption: practiced ? 'Practiced' : 'Not tried',
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
      intro: [
        const StudyArt(StudyScene.completed, height: 118),
        Note(Text(stage.focus), color: butter),
      ],
    );
  }
}
