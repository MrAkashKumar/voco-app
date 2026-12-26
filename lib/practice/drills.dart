part of 'practice.dart';

class _DrillPage extends StatefulWidget {
  const _DrillPage(this.slot, this.changes);
  final _Slot slot;
  final Map<String, String> changes;

  @override
  State<_DrillPage> createState() => _DrillState();
}

class _DrillState extends State<_DrillPage> with StudyClock {
  bool hidden = false, revealed = false;
  int? answer, contrast;
  final checks = <String>{};

  void _another() {
    unawaited(stopClip());
    final page = _player((area, (i + 1) % area.count));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  void _changeLevel(int level) {
    if (level == i ~/ 5) return;
    unawaited(stopClip());
    final next = (_Area.arena, level * 5 + i % 5);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => _player(next)),
    );
  }

  _Area get area => widget.slot.$1;
  int get i => widget.slot.$2;
  String get title => _title(widget.slot);

  Future<bool> _finish(String? rating, String? focus, int? confidence) =>
      VocoStore.of(context).log(
        area.label,
        title,
        item: _item(widget.slot),
        rating: rating,
        focus: focus,
        confidence: confidence,
        seconds: clock.elapsed.inSeconds,
        changes: widget.changes,
      );

  @override
  Widget build(BuildContext context) {
    final free = area == _Area.speak || area == _Area.connect;
    return StudyPage(
      area.label,
      switch (area) {
        _Area.arena => 'Tongue twisters',
        _Area.speak => 'Quick response',
        _Area.connect =>
          revealed
              ? 'Ways to respond'
              : i == 2
              ? 'A change of plans'
              : 'A thoughtful reply',
        _ => title,
      },
      [
        if (free) ..._respond() else ..._read(),
        RecorderPanel(prompt: title),
        if (free) ..._example(),
        if (area == _Area.connect) _checklist(),
        _Review(_finish, 'Mark practice done'),
        if (widget.changes.isEmpty && free)
          TextButton.icon(
            icon: const Icon(Icons.shuffle),
            label: Text(area == _Area.speak ? 'New prompt' : 'New scenario'),
            onPressed: _another,
          ),
      ],
    );
  }

  List<Widget> _read() {
    final twister = area == _Area.arena;
    return [
      if (twister && widget.changes.isEmpty)
        Wrap(
          spacing: 4,
          children: [
            for (var level = 0; level < arenaCues.length; level++)
              ChoiceChip(
                label: Text(
                  '${level + 1}',
                  semanticsLabel: 'Level ${level + 1}',
                ),
                selected: level == i ~/ 5,
                showCheckmark: false,
                selectedColor: paperColor(context, butter),
                onSelected: (_) => _changeLevel(level),
              ),
          ],
        ),
      if (!twister) ...[
        if (i >= voiceDrills.length)
          _MouthGuide(soundLessons[i - voiceDrills.length]),
        if (i < 12) const PracticeArt(PracticeScene.listen),
        if (i < voiceDrills.length)
          Text(studio[i].$3, style: Theme.of(context).textTheme.titleMedium),
      ] else
        Align(
          alignment: Alignment.centerLeft,
          child: Tag('Level ${i ~/ 5 + 1} · Phrase ${i % 5 + 1}'),
        ),
      if (!hidden)
        ModelReply(
          twister ? arena[i] : studio[i].$2,
          phraseSize: _phraseSize(context, twister ? 32 : 25),
          emphasis: !twister && i == 4 ? (contrast == 1 ? 'I' : 'blue') : null,
        ),
      if (!twister && i >= voiceDrills.length)
        Text(
          'Your turn · ${studio[i].$3}',
          style: Theme.of(context).textTheme.titleMedium,
        )
      else if (!hidden)
        _PaceGuide(twister ? arena[i] : studio[i].$2),
      if (!twister && [4, 10, 11].contains(i))
        _Contrast(i, contrast, (v) => setState(() => contrast = v)),

      if (twister)
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(
            hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          title: const Text('Hide words'),
          value: hidden,
          onChanged: (v) => setState(() => hidden = v),
        ),
      if (twister) Text(arenaCues[i ~/ 5]),
      if (hidden)
        const Text(
          'Try the phrase from memory. Then reveal it and check the sounds.',
        ),
    ];
  }

  Art get _promptArt => area == _Area.connect
      ? switch (i) {
          0 || 7 => Art.storage,
          2 => Art.message,
          4 || 6 => Art.calendar,
          _ => Art.chat,
        }
      : switch (i) {
          0 || 1 => Art.storage,
          3 || 13 => Art.beach,
          4 || 12 => Art.calendar,
          5 => Art.station,
          8 || 10 => Art.notes,
          11 => Art.cafe,
          _ => Art.chat,
        };

  List<Widget> _respond() => [
    if (area == _Area.connect) ...[
      _scenarioCard(),
      if (!revealed) ...[
        Text(
          'Reply in your own words.',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text('Acknowledge the concern. ${_objectives[i]}'),
      ],
    ] else ...[
      Note(
        Row(
          children: [
            if (VocoArt.fits(context) &&
                MediaQuery.sizeOf(context).width >= 360)
              SizedBox(width: 120, child: VocoArt(_promptArt, height: 116)),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ],
        ),
        color: butter,
      ),
      if (hasClip(title)) ListenButton(text: title),
      if (VocoStore.of(context).get('untimed') == 'yes')
        const Text('Speak at your own pace.')
      else ...[
        const _Pacer(),
      ],
    ],
  ];

  Widget _scenarioCard() {
    final prompt = Note(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('“$title”', style: Theme.of(context).textTheme.titleLarge),
          if (hasClip(title)) ListenButton(text: title),
        ],
      ),
    );
    if (revealed || !VocoArt.fits(context)) return prompt;
    if (MediaQuery.sizeOf(context).width < 360) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [VocoArt(_promptArt, height: 140), prompt],
      );
    }
    return Row(
      children: [
        Expanded(flex: 5, child: VocoArt(_promptArt, height: 174)),
        Expanded(flex: 6, child: prompt),
      ],
    );
  }

  List<Widget> _example() => [
    OutlinedButton(
      onPressed: () => setState(() => revealed = !revealed),
      child: Text(revealed ? 'Hide example' : 'Show example'),
    ),
    if (revealed && area == _Area.speak) ...[
      ModelReply(speak[i].$2),
      Text(speak[i].$3),
    ],
    if (revealed && area == _Area.connect) ...[
      ModelReply(connect[i].$5),
      const Text('Say it once warmly, then try a firmer tone.'),
      Text(
        'Which reply invites a useful next step?',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      for (var j = 0; j < 2; j++)
        StudyLink(
          j == i % 2 ? connect[i].$2 : connect[i].$3,
          () => setState(() => answer = j),
          number: j + 1,
          highlight: answer == j,
        ),
      if (answer != null && hasClip(connect[i].$2))
        ListenButton(text: answer == i % 2 ? connect[i].$2 : connect[i].$3),
      if (answer != null)
        Note(
          Text(
            '${answer == i % 2 ? "That opens the conversation." : "Try the other reply."} ${connect[i].$4}',
          ),
        ),
    ],
  ];

  Widget _checklist() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Did you…', style: Theme.of(context).textTheme.titleLarge),
      for (final label in [
        'Reflect the concern',
        _objectives[i],
        'Invite a follow-up',
      ])
        CheckboxListTile(
          title: Text(label),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.trailing,
          secondary: Icon(
            label == _objectives[i]
                ? Icons.tips_and_updates_outlined
                : label == 'Reflect the concern'
                ? Icons.hearing_rounded
                : Icons.forum_outlined,
          ),
          value: checks.contains(label),
          onChanged: (v) => setState(() {
            if (v == true) {
              checks.add(label);
            } else {
              checks.remove(label);
            }
          }),
        ),
    ],
  );
}

const _objectives = [
  'Confirm the update time.',
  'Offer an introduction.',
  'Suggest an afternoon time.',
  'Check which step needs clarification.',
  'Offer to cover the calls.',
  'Suggest a compromise.',
  'Clarify the remaining decision.',
  'Ask what the customer needs next.',
];

class _Contrast extends StatelessWidget {
  const _Contrast(this.index, this.choice, this.onSelect);
  final int index;
  final int? choice;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final options = switch (index) {
      4 => ['Color', 'Person'],
      10 => ['Curiosity', 'Firm request'],
      _ => ['Surprise', 'Relief'],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          index == 4
              ? 'What do you want to emphasize?'
              : 'Choose a tone to practice.',
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (j, label) in options.indexed)
              ChoiceChip(
                label: Text(label),
                selected: choice == j,
                onSelected: (_) => onSelect(j),
              ),
          ],
        ),
        if (choice != null)
          Text(
            index == 4
                ? 'Emphasize “${choice == 0 ? 'blue' : 'I'}”. Now switch and compare.'
                : 'Say it with ${options[choice!].toLowerCase()}. Try the same words with ${options[1 - choice!].toLowerCase()}.',
          ),
      ],
    );
  }
}

/// A cue only. It never starts recording or submits an attempt.
class _Pacer extends StatefulWidget {
  const _Pacer();
  @override
  State<_Pacer> createState() => _PacerState();
}

class _PacerState extends State<_Pacer> {
  Timer? timer;
  int seconds = 0, remaining = 0;
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onInactive: _pause);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false && timer != null) {
      timer?.cancel();
      timer = null;
    }
  }

  @override
  void dispose() {
    lifecycle.dispose();
    timer?.cancel();
    super.dispose();
  }

  void _pause() {
    timer?.cancel();
    if (mounted) setState(() => timer = null);
  }

  void _start() {
    setState(() {
      if (remaining == 0) remaining = seconds;
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => remaining--);
        if (remaining == 0) _pause();
      });
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          for (final option in const {
            0: 'Untimed',
            5: 'Prepare · 5 s',
            30: 'Explain · 30 s',
            60: 'Story · 60 s',
          }.entries)
            ChoiceChip(
              label: Text(option.value),
              selected: seconds == option.key,
              onSelected: (_) {
                _pause();
                setState(() => seconds = remaining = option.key);
              },
            ),
        ],
      ),
      if (seconds != 0) ...[
        Padding(
          padding: const EdgeInsets.all(12),
          child: Semantics(
            liveRegion: remaining == 0,
            child: remaining == 0
                ? const Text(
                    'Time’s up · keep going if you like',
                    textAlign: TextAlign.center,
                  )
                : MediaQuery.sizeOf(context).height < 480 ||
                      MediaQuery.textScalerOf(context).scale(16) > 22
                ? Text(
                    '$remaining s',
                    style: Theme.of(context).textTheme.headlineMedium,
                  )
                : Center(
                    child: SizedBox.square(
                      dimension: 148,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: CircularProgressIndicator(
                              value: remaining / seconds,
                              backgroundColor: paperColor(context, mint),
                              strokeWidth: 9,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
                                semanticsLabel: '$remaining seconds remaining',
                                style: Theme.of(context).textTheme.headlineLarge
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
        FilledButton.icon(
          onPressed: timer == null ? _start : _pause,
          icon: Icon(
            timer == null ? Icons.play_arrow_rounded : Icons.pause_rounded,
          ),
          label: Text(
            timer != null
                ? 'Pause timer'
                : remaining > 0 && remaining < seconds
                ? 'Resume timer'
                : 'Start timer',
          ),
        ),
      ],
    ],
  );
}
