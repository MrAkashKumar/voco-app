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
  int questionIndex = 0;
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
              height: 80,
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
          ..._question(
            questionIndex == 0 ? passage.main : passage.detail,
            questionIndex,
          ),
          if (questionIndex == 0)
            FilledButton.icon(
              onPressed: blocked || selected.first < 0
                  ? null
                  : () => setState(() => questionIndex = 1),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Next question'),
            )
          else ...[
            FilledButton(
              onPressed: blocked || selected.contains(-1) ? null : _submit,
              child: Text(
                checking
                    ? (widget.position == 3 ? 'Finish form' : 'Next clip')
                    : 'Check both answers',
              ),
            ),
            TextButton.icon(
              onPressed: blocked
                  ? null
                  : () => setState(() => questionIndex = 0),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous question'),
            ),
          ],
        ]
      : [
          const Text(
            'Listen for the main idea and one detail. Answer both questions before checking.',
          ),
        ];

  List<Widget> _question(Question question, int i) => [
    Align(
      alignment: Alignment.centerLeft,
      child: Semantics(liveRegion: true, child: Tag('Question ${i + 1} of 2')),
    ),
    Text(question.prompt, style: Theme.of(context).textTheme.headlineSmall),
    for (final (choice, answer) in question.answers.indexed)
      Semantics(
        selected: selected[i] == choice,
        child: OutlinedButton(
          onPressed: blocked ? null : () => _choose(i, choice),
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: selected[i] == choice
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outlineVariant,
              width: selected[i] == choice ? 1.5 : 1,
            ),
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
                size: 22,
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

double _phraseSizeForTranscript(Passage passage) =>
    passage.transcript.length > 100 ? 18 : 20;

List<Widget> _explanations(Passage passage, _Response response) => [
  ModelReply(passage.transcript, phraseSize: _phraseSizeForTranscript(passage)),
  for (final (q, answer) in [
    (passage.main, response.main),
    (passage.detail, response.detail),
  ]) ...[
    Text(q.prompt, style: const TextStyle(fontWeight: FontWeight.w800)),
    Note(
      Text(
        '${q.key == answer ? "✓ " : "You chose: ${q.answers[answer]}\n"}${q.answers[q.key]}. ${q.reason}',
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
  final _clipsStart = GlobalKey();

  void _selectRegion(int index) {
    setState(() => region = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _clipsStart.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: .15,
        duration: MediaQuery.disableAnimationsOf(target)
            ? Duration.zero
            : const Duration(milliseconds: 230),
      );
    });
  }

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
        Semantics(
          key: _clipsStart,
          header: true,
          liveRegion: true,
          child: Text(
            '${regions[region]} · Practice',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        for (var i = region; i < passages.length; i += regions.length)
          _clipLink(context, i, practiced.contains('world-$i')),
      ],
      intro: [
        const VocoArt(Art.world, height: 166),
        Text(
          previewAudio
              ? 'Synthetic voices for practice. Regions describe the scenarios, not the accents.'
              : verifiedWorldAudio
              ? 'Listen to individual speakers from four regions. Every voice is different.'
              : 'Choose a region and practice with the transcript.',
        ),
        Text('Choose a region', style: Theme.of(context).textTheme.titleLarge),
        for (final (i, name) in regions.indexed)
          _RegionButton(
            index: i,
            label: name,
            selected: region == i,
            onTap: () => _selectRegion(i),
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

class _RegionButton extends StatelessWidget {
  const _RegionButton({
    required this.index,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final int index;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          foregroundColor: theme.colorScheme.onSurface,
          backgroundColor: selected ? paperColor(context, mint) : null,
          side: BorderSide(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
        ),
        onPressed: onTap,
        child: Row(
          children: [
            if (VocoArt.fits(context)) ...[
              ExcludeSemantics(
                child: CustomPaint(
                  size: const Size(76, 46),
                  painter: _Skyline(index),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.arrow_circle_right_rounded,
              color: theme.colorScheme.primary,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiny vector landmarks share a 76 × 46 canvas and the same waterline.
class _Skyline extends CustomPainter {
  const _Skyline(this.region);
  final int region;
  static const _sea = Color(0xff008b78);
  static const _gold = Color(0xffffc535);
  static const _pine = Color(0xff034f47);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(const Offset(38, 23), 21, Paint()..color = mint);
    canvas.drawCircle(const Offset(54, 14), 8, Paint()..color = _gold);
    switch (region) {
      case 0:
        _marina(canvas);
      case 1:
        _church(canvas);
      case 2:
        _clockTower(canvas);
      case 3:
        _skyline(canvas);
    }
    _block(canvas, 2, 37, 72, 3, _pine);
    _block(canvas, 11, 41, 30, 2, _sea);
    _block(canvas, 46, 41, 14, 2, _sea);
  }

  void _block(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
    Color color,
  ) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);
  }

  void _marina(Canvas canvas) {
    for (final x in [10.0, 23.0, 36.0]) {
      _block(canvas, x, 15, 8, 22, _sea);
      _block(canvas, x, 15, 3, 22, _pine);
      for (var y = 19.0; y < 35; y += 4) {
        _block(canvas, x + 4, y, 3, 1, mint);
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(3, 12)
        ..quadraticBezierTo(30, 13, 51, 9)
        ..quadraticBezierTo(49, 18, 8, 17)
        ..close(),
      Paint()..color = _pine,
    );
    for (final x in [54.0, 65.0]) {
      _block(canvas, x, 24, 3, 14, _pine);
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, 21)
          ..lineTo(x + 9, 21)
          ..lineTo(x + 2, 31)
          ..close(),
        Paint()..color = _sea,
      );
    }
  }

  void _church(Canvas canvas) {
    for (final x in [17.0, 49.0]) {
      _block(canvas, x, 17, 10, 20, _gold);
      canvas.drawPath(
        Path()
          ..moveTo(x - 2, 17)
          ..lineTo(x + 5, 6)
          ..lineTo(x + 12, 17)
          ..close(),
        Paint()..color = _pine,
      );
      _block(canvas, x + 3, 20, 4, 6, _pine);
    }
    _block(canvas, 27, 21, 22, 16, _sea);
    _block(canvas, 35, 28, 6, 9, _pine);
    canvas.drawPath(
      Path()
        ..moveTo(24, 22)
        ..lineTo(38, 11)
        ..lineTo(52, 22)
        ..close(),
      Paint()..color = _pine,
    );
    canvas.drawCircle(const Offset(38, 19), 2, Paint()..color = mint);
    for (final x in [8.0, 67.0]) {
      _block(canvas, x, 28, 2, 9, _pine);
      canvas.drawCircle(Offset(x + 1, 27), 6, Paint()..color = _sea);
    }
  }

  void _clockTower(Canvas canvas) {
    _block(canvas, 6, 24, 60, 13, _sea);
    for (var x = 8.0; x < 67; x += 6) {
      _block(canvas, x, 21, 3, 16, _pine);
      _block(canvas, x, 27, 2, 6, _gold);
    }
    _block(canvas, 28, 13, 15, 24, _gold);
    canvas.drawPath(
      Path()
        ..moveTo(26, 14)
        ..lineTo(35.5, 0)
        ..lineTo(45, 14)
        ..close(),
      Paint()..color = _pine,
    );
    canvas.drawCircle(const Offset(35.5, 20), 5, Paint()..color = _pine);
    canvas.drawCircle(const Offset(35.5, 20), 4, Paint()..color = Colors.white);
    canvas.drawPath(
      Path()
        ..moveTo(35.5, 17)
        ..lineTo(35.5, 20)
        ..lineTo(38, 21),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = _pine,
    );
  }

  void _skyline(Canvas canvas) {
    for (final (i, y) in [24.0, 16.0, 23.0, 11.0, 19.0, 14.0, 27.0].indexed) {
      final x = 5.0 + i * 9;
      _block(canvas, x, y, 9, 37 - y, i.isEven ? _sea : _pine);
      for (var row = y + 3; row < 35; row += 5) {
        _block(canvas, x + 2, row, 2, 2, _gold);
        _block(canvas, x + 5, row, 2, 2, mint);
      }
    }
    _block(canvas, 34, 7, 5, 5, _pine);
    _block(canvas, 36, 1, 1, 7, _pine);
  }

  @override
  bool shouldRepaint(_Skyline oldDelegate) => oldDelegate.region != region;
}
