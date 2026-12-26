part of 'audio.dart';

class RecorderPanel extends StatelessWidget {
  const RecorderPanel({super.key, required this.prompt});
  final String prompt;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => _Session(prompt)),
        ),
        icon: const Icon(Icons.mic_none),
        label: const Text('Record'),
      ),
      TextButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => TakesPage(prompt: prompt)),
        ),
        child: const Text('Saved takes'),
      ),
    ],
  );
}

class _Session extends StatefulWidget {
  const _Session(this.prompt);
  final String prompt;
  @override
  State<_Session> createState() => _SessionState();
}

class _SessionState extends State<_Session> with WidgetsBindingObserver {
  final recorder = AudioRecorder();
  final drafts = <_Take>[];
  final clock = Stopwatch();
  Timer? timer;
  final levels = ValueNotifier<List<double>>(const []);
  StreamSubscription<Amplitude>? meter;
  final envelope = <double>[];

  void _measure() {
    envelope.clear();
    levels.value = const [];
    try {
      meter = recorder
          .onAmplitudeChanged(const Duration(milliseconds: 120))
          .listen(
            (reading) {
              if (!mounted || !active || !reading.current.isFinite) return;
              envelope.add(((reading.current + 60) / 60).clamp(0.0, 1.0));
              levels.value = envelope
                  .skip(envelope.length > 42 ? envelope.length - 42 : 0)
                  .toList();
            },
            onError: (Object _) {
              // Timing and recording are independent of meter availability.
              if (mounted) levels.value = const [];
            },
          );
    } catch (_) {
      // Some platform backends can capture audio without a level meter.
      meter = null;
    }
  }

  StreamSubscription<AudioInterruptionEvent>? interruptions;
  bool busy = false, active = false, denied = false, leaving = false;
  String? issue;
  bool readyToRecord = false, lowSpace = false;
  int seconds = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _start();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && active) _stop();
  }

  Future<void> _start() async {
    if (busy || active) return;
    setState(() {
      busy = true;
      issue = null;
      lowSpace = false;
      readyToRecord = false;
      denied = false;
    });
    try {
      await _silence();
      final free = await _device.invokeMethod<int>('freeBytes');
      if (free == null || free < 20 * 1024 * 1024) {
        lowSpace = true;
        issue = 'Free at least 20 MiB on your phone before recording.';
        return;
      }
      if (!await recorder.hasPermission(request: false)) {
        if (!mounted ||
            WidgetsBinding.instance.lifecycleState !=
                AppLifecycleState.resumed) {
          return;
        }
        readyToRecord = await recorder.hasPermission();
        denied = !readyToRecord;
        issue = denied
            ? 'Microphone access is off. You can practice aloud without recording.'
            : 'Microphone access granted. Start when you’re ready.';
        return;
      }
      final session = await AudioSession.instance;
      interruptions ??= session.interruptionEventStream.listen((event) {
        if (event.begin && active) _stop();
      });
      final path =
          '${(await _folder(false)).path}/${DateTime.now().millisecondsSinceEpoch}.m4a';
      if (!mounted ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 44100,
          numChannels: 1,
          audioInterruption: AudioInterruptionMode.none,
        ),
        path: path,
      );
      if (!mounted) return;
      active = true;
      _measure();
      clock
        ..reset()
        ..start();
      seconds = 0;
      timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final elapsed = clock.elapsed.inSeconds;
        if (elapsed != seconds && mounted) setState(() => seconds = elapsed);
        if (elapsed >= 120) _stop();
      });
    } catch (_) {
      issue =
          'Couldn’t start recording. Try again or practice without a recording.';
    } finally {
      busy = false;
      if (mounted) setState(() {});
      if (mounted && (denied || lowSpace)) await _recovery();
      if (active &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        _stop();
      }
    }
  }

  Future<void> _recovery() async {
    final action = await _audioSheet<String>(
      context,
      (sheet) => [
        ActionArt(
          lowSpace ? Icons.folder_off_outlined : Icons.mic_off_outlined,
        ),
        Text(
          lowSpace ? 'Low storage' : 'Microphone is off',
          textAlign: TextAlign.center,
          style: Theme.of(sheet).textTheme.headlineSmall,
        ),
        Text(
          lowSpace
              ? 'Free at least 20 MiB to record a new take.'
              : 'You can still practice aloud. Turn on microphone access to record.',
          textAlign: TextAlign.center,
        ),
        FilledButton(
          onPressed: () => Navigator.pop(sheet, 'leave'),
          child: const Text('Practice without recording'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(sheet, 'manage'),
          child: Text(lowSpace ? 'Manage recordings' : 'Open phone settings'),
        ),
      ],
    );
    if (!mounted || action == null) return;
    if (action == 'leave') return _exit();
    if (lowSpace) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const TakesPage()),
      );
      return;
    }
    try {
      await _device.invokeMethod<void>('settings');
    } catch (_) {
      if (mounted) _message(context, 'Open Voco in your phone settings.');
    }
  }

  Future<void> _stop() async {
    if (!active || busy) return;
    timer?.cancel();
    clock.stop();
    setState(() {
      active = false;
      busy = true;
    });
    try {
      unawaited(meter?.cancel());
      meter = null;
      final file = await recorder.stop();
      if (file == null || !await File(file).exists()) {
        throw const FileSystemException();
      }
      drafts.add(
        _Take(
          file,
          widget.prompt,
          clock.elapsedMilliseconds,
          levels: summarizeLevels(envelope),
        ),
      );
    } catch (_) {
      issue = 'Couldn’t finish this take. Earlier takes are safe.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _save(_Take take) async {
    setState(() => busy = true);
    try {
      await _silence();
      await take.save();
      if (mounted) _message(context, 'Saved on this phone.');
    } catch (_) {
      issue = 'Couldn’t save. Check free space and try again.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  bool get unsaved => drafts.any((t) => !t.saved);

  Future<void> _exit() async {
    if (busy || leaving) return;
    if (active) await _stop();
    if (!mounted) return;
    if (unsaved) {
      await _silence();
      if (!mounted) return;
      final choice = await _audioSheet<String>(
        context,
        (sheet) => [
          const VocoArt(Art.headphones, height: 108),
          Text(
            'Keep your recordings?',
            style: Theme.of(sheet).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const Text(
            'Unsaved takes are removed when you leave. Saved takes stay on this phone.',
            textAlign: TextAlign.center,
          ),
          FilledButton(
            onPressed: () => Navigator.pop(sheet, 'save'),
            child: const Text('Save all on device'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(sheet, 'stay'),
            child: const Text('Keep practicing'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(sheet).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(sheet, 'discard'),
            child: const Text('Discard unsaved takes'),
          ),
        ],
      );
      if (!mounted || choice == null || choice == 'stay') return;
      if (choice == 'save') {
        for (final take in drafts.where((take) => !take.saved)) {
          await _save(take);
          if (!mounted || !take.saved) return;
        }
      }
    }
    if (!mounted) return;
    setState(() => leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    interruptions?.cancel();
    meter?.cancel();
    levels.dispose();
    unawaited(recorder.dispose());
    unawaited(_silence());
    for (final take in drafts.where((t) => !t.saved)) {
      unawaited(take.discard());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: leaving,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _exit();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _exit),
        title: const Text('Your voice'),
        actions: [
          if (!active && drafts.isNotEmpty)
            TextButton(
              onPressed: busy ? null : _exit,
              child: const Text('Done'),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton.icon(
            icon: Icon(active ? Icons.stop_rounded : Icons.mic_none_rounded),
            style: active
                ? FilledButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onError,
                    backgroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            onPressed: busy
                ? null
                : active
                ? _stop
                : _start,
            label: Text(
              active
                  ? 'Stop  ·  ${seconds}s'
                  : busy
                  ? 'One moment…'
                  : readyToRecord
                  ? 'Start recording'
                  : drafts.isEmpty
                  ? 'Try recording again'
                  : 'Record again',
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
          children: [
            if (active || drafts.isNotEmpty) ...[
              Text(
                active
                    ? 'Record your reply'
                    : drafts.length > 1
                    ? 'Compare takes'
                    : 'Your take',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const Marker(),
              const SizedBox(height: 10),
            ],
            if (active)
              const _RecordingPair()
            else if (lowSpace || denied)
              VocoArt(lowSpace ? Art.storage : Art.headphones, height: 128),
            if (active || drafts.isEmpty)
              _RecordingStatus(
                prompt: widget.prompt,
                active: active,
                seconds: seconds,
                levels: levels,
              ),
            if (active || drafts.isEmpty) const SizedBox(height: 16),
            if (active)
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined),
                  SizedBox(width: 8),
                  Flexible(child: Text('Only on this device')),
                ],
              ),
            if (!active && drafts.isNotEmpty)
              ArtPair(
                Art.shadowing,
                height: 120,
                child: Text(
                  widget.prompt,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            if (issue != null) ...[
              Text(issue!, style: Theme.of(context).textTheme.titleMedium),
              if (lowSpace || denied)
                OutlinedButton(
                  onPressed: _recovery,
                  child: const Text('Review options'),
                ),
            ],
            if (!active)
              for (final (i, take) in drafts.indexed)
                _TakeRow(
                  take,
                  'Take ${i + 1}',
                  busy || take.saved ? null : () => _save(take),
                  alternate: i.isOdd,
                ),
            if (!active && drafts.length > 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Which sounds clearer?',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Listen to each take, then save the ones you want to keep.',
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _RecordingStatus extends StatelessWidget {
  const _RecordingStatus({
    required this.prompt,
    required this.active,
    required this.seconds,
    required this.levels,
  });
  final String prompt;
  final bool active;
  final int seconds;
  final ValueListenable<List<double>> levels;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              prompt,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (active && !MediaQuery.disableAnimationsOf(context))
              ValueListenableBuilder<List<double>>(
                valueListenable: levels,
                builder: (_, values, _) => _Waveform(values),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  active ? Icons.fiber_manual_record : Icons.mic_off_outlined,
                  size: active ? 14 : 22,
                  color: active ? colors.error : colors.primary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      active ? 'Recording on this phone' : 'Microphone off',
                    ),
                  ),
                ),
              ],
            ),
            if (active) ...[
              const SizedBox(height: 6),
              Text(
                '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} / 2:00',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: seconds / 120,
                minHeight: 6,
                borderRadius: BorderRadius.circular(8),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecordingPair extends StatelessWidget {
  const _RecordingPair();
  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Flexible(child: VocoArt(Art.shadowing, height: 176)),
          Icon(
            Icons.more_horiz_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 30,
          ),
          const Flexible(child: VocoArt(Art.respondent, height: 176)),
        ],
      ),
    );
  }
}
