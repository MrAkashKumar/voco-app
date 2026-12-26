part of 'practice.dart';

/// Only Growth links here. No held-out clip is resolved by activityFor().
class CheckpointPage extends StatelessWidget {
  const CheckpointPage({super.key, this.media = const WorldMedia()});
  final WorldMedia media;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    return StudyPage(
      'Growth',
      'Listening checkpoint',
      [
        for (final form in _Form.values) _entry(context, store, form),
        StudyLink(
          'Practice World',
          () => openStudy(context, const WorldPage()),
          icon: Icons.public_rounded,
        ),
      ],
      intro: [
        const VocoArt(Art.world, height: 158),
        const Center(child: Tag('4 clips · 8 questions per form', color: mint)),
        if (!media.verified)
          Note(
            Text(
              media.preview
                  ? 'Synthetic voice preview. These forms are practice only and cannot count toward a matched listening result.'
                  : 'Text practice only. Matched results require verified recordings.',
            ),
            color: butter,
          ),
        const Text(
          'Each form is new only once on this phone. Replay, slower playback and the transcript count as help. Interrupted forms are kept separate.',
        ),
      ],
    );
  }

  Widget _entry(BuildContext context, VocoStore store, _Form form) {
    final count = form.answers(store).length;
    final used = form.used(store);
    return StudyLink(
      'Form ${form.label}',
      () => _open(context, form, used, count),
      icon: count == 4 ? Icons.fact_check_outlined : Icons.headphones_rounded,
      caption: count == 4
          ? 'Review answers'
          : used
          ? 'Resume · ${count * 2}/8 answered · Interrupted'
          : 'Not started',
      highlight: used && count < 4,
    );
  }

  Future<void> _open(
    BuildContext context,
    _Form form,
    bool used,
    int count,
  ) async {
    if (count == 4) {
      await openStudy(context, _Results(form, media));
      return;
    }
    if (!used) {
      final agreed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text('Start form ${form.label}?'),
          content: const Text(
            'Opening the first transcript or playing the first clip uses this form. Save the other form for another day.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Start form'),
            ),
          ],
        ),
      );
      if (!context.mounted || agreed != true) return;
    }
    await openStudy(context, _FormRun(form, media, used));
  }
}

class _FormRun extends StatefulWidget {
  const _FormRun(this.form, this.media, this.resuming);
  final _Form form;
  final WorldMedia media;
  final bool resuming;
  @override
  State<_FormRun> createState() => _FormRunState();
}

class _FormRunState extends State<_FormRun> {
  _Form get form => widget.form;
  late final AppLifecycleListener lifecycle;
  late final store = VocoStore.of(context);
  late final answers = form.answers(store);
  late bool interrupted = widget.resuming;
  bool initialized = false;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onInactive: _interrupt);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    interrupted = widget.resuming || form.paused(store);
    if (interrupted) store.set('${form.id}-paused', '1');
  }

  void _interrupt() {
    if (!mounted ||
        !initialized ||
        interrupted ||
        answers.length >= 4 ||
        !form.used(store)) {
      return;
    }
    setState(() => interrupted = true);
    store.set('${form.id}-paused', '1');
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  Future<bool> _commit(_Response response) async {
    final i = answers.length;
    final changes = {
      form.resultKey(i): response.encode(),
      'draft-${form.clipId(i)}': '',
      if (interrupted) '${form.id}-paused': '1',
    };
    final ok = i == 3
        ? await _finish([...answers, response], changes)
        : await store.setAll(changes);
    if (ok && mounted) setState(() => answers.add(response));
    return ok;
  }

  Future<bool> _finish(List<_Response> submitted, Map<String, String> changes) {
    final result = _Breakdown(form, submitted);
    final (first, _) = result.tally(false);
    final (supported, helped) = result.tally(true);
    final suffix = !widget.media.verified
        ? '-preview'
        : interrupted
        ? '-interrupted'
        : helped > 0
        ? '-assisted'
        : '';
    return store.log(
      'Checkpoint',
      'Listening · Form ${form.label}',
      item: '${form.id}$suffix',
      score: first + supported,
      total: 8,
      assisted: helped > 0 || !widget.media.verified,
      changes: changes,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (answers.length == 4) return _Results(form, widget.media);
    return _World.check(
      form,
      answers.length,
      _commit,
      widget.media,
      key: ValueKey(answers.length),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.form, this.media);
  final _Form form;
  final WorldMedia media;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final answers = form.answers(store);
    final result = _Breakdown(form, answers);
    final other = form == _Form.a ? _Form.b : _Form.a;
    return StudyPage(
      'Form ${form.label}',
      'Your results',
      [
        for (final (i, response) in answers.indexed)
          ExpansionTile(
            key: PageStorageKey(form.clipId(i)),
            title: Text('Clip ${i + 1} · ${response.score(form.clip(i))}/2'),
            subtitle: Text(response.assisted ? 'With help' : 'First listen'),
            tilePadding: EdgeInsets.zero,
            children: [
              for (final row in _explanations(form.clip(i), response))
                Padding(padding: const EdgeInsets.only(bottom: 12), child: row),
            ],
          ),
        if (!other.used(store))
          Text('Form ${other.label} is still new. Try it another day.'),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back to checkpoints'),
        ),
      ],
      intro: [
        if (!media.verified)
          const Text('Practice only · No matched comparison'),
        if (form.paused(store))
          const Text('Interrupted · Excluded from comparisons'),
        Note(
          ArtPair(
            Art.headphones,
            height: 86,
            child: Text(
              'First listen · ${result.describe(false)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        Note(
          ArtPair(
            Art.listener,
            height: 86,
            child: Text(
              'With help · ${result.describe(true)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          color: butter,
        ),
        const Text('Open a clip to review your answers and the transcript.'),
      ],
    );
  }
}
