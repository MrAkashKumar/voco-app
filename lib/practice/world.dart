part of 'practice.dart';

/// Training and assessment share the listening and answer controls. Only
/// training reveals immediate feedback and can contribute practice time.
class _World extends StatefulWidget {
  const _World(this.slot, this.changes, {this.media = const WorldMedia()})
    : form = null,
      position = 0,
      onSubmit = null;
  const _World.check(
    this.form,
    this.position,
    this.onSubmit,
    this.media, {
    super.key,
  }) : slot = null,
       changes = const {};
  final _Slot? slot;
  final Map<String, String> changes;
  final WorldMedia media;
  final _Form? form;
  final int position;
  final Future<bool> Function(_Response)? onSubmit;

  @override
  State<_World> createState() => _WorldState();
}

class _WorldState extends State<_World> with StudyClock {
  late final passage =
      widget.form?.clip(widget.position) ?? passages[widget.slot!.$2];
  late final id = widget.form?.clipId(widget.position) ?? _item(widget.slot!);
  late final available = widget.media.available(passage.transcript);
  final selected = [-1, -1];
  bool restored = false, busy = false, playing = false, submitted = false;
  bool helped = false, heard = false, reading = false, failed = false;
  bool get checking => widget.form != null;
  bool get ready => reading || heard;
  bool get blocked => submitted || busy || playing;
  bool get assisted => helped || !widget.media.verified;
  String get exposure => 'heard-$id';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (restored) return;
    restored = true;
    final store = VocoStore.of(context);
    final status = store.get(exposure);
    heard = status == 'heard' || status == 'replayed';
    reading = status == 'read' || (!checking && !available);
    helped =
        reading ||
        status == 'replayed' ||
        status == 'started' ||
        status == 'help';
    if (!checking && store.history.any((a) => a.item == id)) helped = true;
    final saved = store.get('draft-$id').split(',');
    if (saved.length != 2) return;
    if (status.isEmpty) helped = true; // An older, transcript-only draft.
    for (var i = 0; i < 2; i++) {
      selected[i] = (int.tryParse(saved[i]) ?? -1).clamp(-1, 2);
    }
  }

  @override
  void dispose() {
    unawaited(widget.media.stop());
    super.dispose();
  }

  Future<void> _listen({bool slow = false}) async {
    if (blocked) return;
    final store = VocoStore.of(context);
    final help = slow || helped || ready || store.get(exposure).isNotEmpty;
    setState(() => busy = true);
    // Reserve exposure before the native player can start. A crash in the
    // start window may lose fresh credit, but can never award it twice.
    final saved = await store.set(exposure, help ? 'help' : 'started');
    if (!mounted) return;
    setState(() => busy = false);
    if (!saved) return;
    setState(() {
      playing = true;
      helped = help;
      failed = false;
    });
    final success = await widget.media.play(
      context,
      passage.transcript,
      slow: slow,
    );
    if (!mounted) return;
    final completed = await store.set(
      exposure,
      reading
          ? 'read'
          : success || heard
          ? (help ? 'replayed' : 'heard')
          : 'help',
    );
    if (!mounted) return;
    setState(() {
      playing = false;
      heard = heard || success;
      failed = !success;
      helped = help || !success || !completed;
    });
  }

  Future<void> _transcript() async {
    if (blocked) return;
    setState(() => busy = true);
    final ok = await VocoStore.of(context).set(exposure, 'read');
    if (!mounted) return;
    setState(() {
      busy = false;
      if (ok) {
        reading = true;
        helped = true;
      }
    });
  }

  void _choose(int question, int choice) {
    if (blocked) return;
    setState(() => selected[question] = choice);
    VocoStore.of(context).set('draft-$id', selected.join(','));
  }

  _Response get response => _Response(selected.first, selected.last, assisted);

  Future<void> _submit() async {
    if (blocked || !ready || selected.contains(-1)) return;
    setState(() => busy = true);
    final ok = checking
        ? await widget.onSubmit!(response)
        : await _commitTraining();
    if (!mounted) return;
    setState(() {
      submitted = ok && !checking;
      busy = false;
    });
  }

  Future<bool> _commitTraining() => VocoStore.of(context).log(
    'World',
    _title(widget.slot!),
    item: id,
    assisted: assisted,
    score: response.score(passage),
    total: 2,
    seconds: clock.elapsed.inSeconds,
    changes: {...widget.changes, 'draft-$id': '', exposure: ''},
  );

  @override
  Widget build(BuildContext context) => StudyPage(
    checking
        ? 'Form ${widget.form!.label} · Clip ${widget.position + 1} of 4'
        : 'World · Practice',
    submitted
        ? 'Answer review'
        : checking
        ? 'Listen carefully'
        : _title(widget.slot!),
    submitted ? _review() : _exercise(),
    key: ValueKey((id, submitted)),
    intro: [
      if (checking) _StepTrack(widget.position + 1, 4),
      if (!submitted) ..._playerControls(),
    ],
  );

  List<Widget> _playerControls() => [
    if (widget.media.preview)
      const Text('Synthetic practice voice · No accent assessment'),
    if (available)
      Note(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArtPair(
              checking ? Art.headphones : Art.listener,
              height: 94,
              child: FilledButton.icon(
                onPressed: playing
                    ? widget.media.stop
                    : busy
                    ? null
                    : () => _listen(),
                icon: Icon(
                  playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(
                  playing
                      ? 'Stop'
                      : heard || failed
                      ? 'Replay'
                      : 'Play clip',
                ),
              ),
            ),
            if (playing)
              const LinearProgressIndicator(semanticsLabel: 'Playing'),
            if (failed)
              const Text(
                'Playback stopped. Replay with help or read the transcript.',
              ),
          ],
        ),
      )
    else
      const Text('Audio unavailable. You can read and practice with help.'),
    Text(
      helped
          ? 'With help · Practice mode'
          : available
          ? 'Replay, slow audio and transcript count as help.'
          : 'Transcript practice · With help',
    ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (available)
          OutlinedButton.icon(
            onPressed: blocked ? null : () => _listen(slow: true),
            icon: const Icon(Icons.slow_motion_video),
            label: const Text('Slow 0.75×'),
          ),
        if (!reading)
          OutlinedButton.icon(
            onPressed: blocked ? null : _transcript,
            icon: const Icon(Icons.subject),
            label: const Text('Transcript'),
          ),
      ],
    ),
    if (reading)
      checking
          ? Note(Text(passage.transcript))
          : ModelReply(passage.transcript),
  ];

  List<Widget> _exercise() => ready
      ? [
          ..._question(passage.main, 0),
          ..._question(passage.detail, 1),
          FilledButton(
            onPressed: blocked || selected.contains(-1) ? null : _submit,
            child: Text(
              checking
                  ? (widget.position == 3 ? 'Finish form' : 'Next clip')
                  : 'Check both answers',
            ),
          ),
        ]
      : [
          const Text(
            'Listen for the main idea and one detail. Answer both questions before checking.',
          ),
        ];

  List<Widget> _question(Question question, int i) => [
    Align(
      alignment: Alignment.centerLeft,
      child: Tag('Question ${i + 1} of 2'),
    ),
    Text(question.prompt, style: Theme.of(context).textTheme.titleLarge),
    for (final (choice, answer) in question.answers.indexed)
      Semantics(
        selected: selected[i] == choice,
        child: OutlinedButton(
          onPressed: blocked ? null : () => _choose(i, choice),
          style: OutlinedButton.styleFrom(
            backgroundColor: selected[i] == choice
                ? paperColor(context, mint)
                : null,
            disabledForegroundColor: Theme.of(context).colorScheme.onSurface,
            alignment: Alignment.centerLeft,
          ),
          child: Row(
            children: [
              Icon(
                selected[i] == choice
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${selected[i] == choice ? "✓ " : ""}$answer',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: selected[i] == choice
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
  ];

  List<Widget> _review() => [
    Note(
      ArtPair(
        Art.notes,
        height: 86,
        child: Text(
          '${assisted ? "With help" : "First listen"} · ${response.score(passage)} of 2 correct',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      color: butter,
    ),
    if (reading) const Text('You used the transcript.'),
    ..._explanations(passage, response),
    FilledButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('Done'),
    ),
    if (widget.changes.isEmpty)
      OutlinedButton(onPressed: _next, child: const Text('Practice another')),
  ];

  void _next() {
    final next = (widget.slot!.$2 + regions.length) % passages.length;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            _World((_Area.world, next), const {}, media: widget.media),
      ),
    );
  }
}

List<Widget> _explanations(Passage passage, _Response response) => [
  ModelReply(passage.transcript),
  for (final (q, answer) in [
    (passage.main, response.main),
    (passage.detail, response.detail),
  ]) ...[
    Text(q.prompt, style: const TextStyle(fontWeight: FontWeight.w800)),
    Note(
      Text(
        '${q.key == answer ? "Correct" : "You chose: ${q.answers[answer]}"}\n${q.answers[q.key]}. ${q.reason}',
      ),
      color: q.key == answer ? mint : butter,
    ),
  ],
];

class WorldPage extends StatefulWidget {
  const WorldPage({super.key});
  @override
  State<WorldPage> createState() => _WorldPageState();
}

class _WorldPageState extends State<WorldPage> {
  int region = 0;
  @override
  Widget build(BuildContext context) {
    final practiced = VocoStore.of(context).history
        .where((row) => row.area == 'World')
        .map((row) => row.item)
        .toSet();
    return StudyPage(
      'World',
      'Global listening',
      [
        for (var i = region; i < passages.length; i += regions.length)
          _clipLink(context, i, practiced.contains('world-$i')),
      ],
      intro: [
        const VocoArt(Art.world, height: 176),
        Text(
          previewAudio
              ? 'Synthetic voices for practice. Regions describe the scenarios, not the accents.'
              : verifiedWorldAudio
              ? 'Listen to individual speakers from four regions. Every voice is different.'
              : 'Choose a region and practice with the transcript.',
        ),
        Text('Choose a region', style: Theme.of(context).textTheme.titleLarge),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (i, name) in regions.indexed)
              ChoiceChip(
                label: Text(name),
                selected: region == i,
                showCheckmark: false,
                selectedColor: paperColor(context, butter),
                onSelected: (_) => setState(() => region = i),
              ),
          ],
        ),
      ],
    );
  }

  Widget _clipLink(BuildContext context, int i, bool practiced) {
    final audio = hasClip(passages[i].transcript);
    return StudyLink(
      topics[passages[i].topic],
      () => openStudy(context, _player((_Area.world, i))),
      icon: audio ? Icons.play_arrow_rounded : Icons.article_outlined,
      caption: practiced
          ? 'Review · Previously practiced'
          : audio
          ? 'Listen · 2 questions'
          : 'Transcript · 2 questions',
    );
  }
}
