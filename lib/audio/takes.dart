part of 'audio.dart';

Future<Directory> _folder(bool saved) async {
  final root = await getApplicationSupportDirectory();
  return Directory(
    '${root.path}/${saved ? 'takes' : 'drafts'}',
  ).create(recursive: true);
}

Future<void> _clear(Directory dir) async {
  if (await dir.exists()) await dir.delete(recursive: true);
}

Future<void> deleteAllTakes() async {
  await _silence();
  await _clear(await _folder(true));
  await _clear(await _folder(false));
}

Future<bool> _confirmDelete(BuildContext context, _Take take) async {
  final colors = Theme.of(context).colorScheme;
  return await _audioSheet<bool>(
        context,
        (sheet) => [
          const ActionArt(Icons.delete_outline_rounded, warning: true),
          Text(
            'Delete this take?',
            textAlign: TextAlign.center,
            style: Theme.of(sheet).textTheme.headlineSmall,
          ),
          Text('${take.prompt} · ${take.date}', textAlign: TextAlign.center),
          const Text(
            'Your practice history stays. This recording cannot be recovered.',
            textAlign: TextAlign.center,
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(sheet, true),
            child: const Text('Delete'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(sheet, false),
            child: const Text('Cancel'),
          ),
        ],
      ) ??
      false;
}

class _Take {
  _Take(
    this.path,
    this.prompt,
    this.ms, {
    this.saved = false,
    this.bytes = 0,
    this.levels = const [],
  });
  String path;
  final String prompt;
  final int ms;
  final int bytes;
  final List<double> levels;
  bool saved;
  String get name => path.split('/').last;
  String dayLabel(BuildContext context) {
    final stamp = DateTime.tryParse(date);
    if (stamp == null) return 'Unknown date';
    final now = DateTime.now();
    if (DateUtils.isSameDay(stamp, now)) return 'Today';
    if (DateUtils.isSameDay(
      stamp,
      DateTime(now.year, now.month, now.day - 1),
    )) {
      return 'Yesterday';
    }
    return MaterialLocalizations.of(context).formatMediumDate(stamp);
  }

  String get date {
    final stamp = int.tryParse(name.split('.').first);
    if (stamp == null || stamp.abs() > 8640000000000000) return 'Unknown date';
    return DateTime.fromMillisecondsSinceEpoch(
      stamp,
    ).toString().substring(0, 16);
  }

  Future<void> save() async {
    final dest = '${(await _folder(true)).path}/$name';
    final meta = File('$dest.json');
    await meta.writeAsString(
      jsonEncode({'prompt': prompt, 'duration': ms, 'levels': levels}),
      flush: true,
    );
    try {
      await File(path).rename(dest);
    } on FileSystemException {
      if (await meta.exists()) await meta.delete();
      rethrow;
    }
    path = dest;
    saved = true;
  }

  Future<void> discard() async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Startup also clears abandoned drafts.
    }
  }

  Future<void> remove() async {
    await _silence();
    await File(path).delete();
    final meta = File('$path.json');
    if (await meta.exists()) await meta.delete();
  }
}

Future<List<_Take>> _loadTakes(String? prompt) async {
  final items = <_Take>[];
  await for (final file in (await _folder(true)).list()) {
    if (file is! File || !file.path.endsWith('.m4a')) continue;
    try {
      final data = jsonDecode(await File('${file.path}.json').readAsString());
      if (prompt == null || data['prompt'] == prompt) {
        items.add(
          _Take(
            file.path,
            data['prompt'],
            data['duration'],
            levels: (data['levels'] as List? ?? const [])
                .whereType<num>()
                .take(42)
                .map((v) => v.clamp(0, 1).toDouble())
                .toList(),
            saved: true,
            bytes: await file.length(),
          ),
        );
      }
    } catch (_) {
      if (prompt == null) {
        items.add(
          _Take(
            file.path,
            'Recovered recording',
            0,
            saved: true,
            bytes: await file.length(),
          ),
        );
      }
    }
  }
  return items..sort((a, b) => b.name.compareTo(a.name));
}

class TakesPage extends StatefulWidget {
  const TakesPage({super.key, this.prompt});
  final String? prompt;
  @override
  State<TakesPage> createState() => _TakesState();
}

class _TakesState extends State<TakesPage> {
  String query = '';
  late Future<List<_Take>> items = _loadTakes(widget.prompt);
  @override
  void dispose() {
    unawaited(_silence());
    super.dispose();
  }

  Future<void> _delete(_Take take) async {
    if (!await _confirmDelete(context, take)) return;
    try {
      await take.remove();
    } catch (_) {
      if (mounted) _message(context, 'Couldn’t fully remove this take.');
    }
    if (mounted) setState(() => items = _loadTakes(widget.prompt));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved takes')),
    body: SafeArea(
      child: FutureBuilder(
        future: items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Couldn’t read recordings.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.requireData;
          if (all.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                const _MicrophoneArt(),
                const SizedBox(height: 16),
                Text(
                  'No saved takes yet',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Record a take during speaking practice, then tap Save. You can always practice without recording.',
                    textAlign: TextAlign.center,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(
                    widget.prompt == null ? 'Go back' : 'Back to practice',
                  ),
                ),
              ],
            );
          }
          final takes = all
              .where((take) => take.prompt.toLowerCase().contains(query))
              .toList();
          final bytes = all.fold(0, (n, t) => n + t.bytes);
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: takes.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Search by prompt',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (term) {
                        unawaited(_silence());
                        setState(() => query = term.trim().toLowerCase());
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        takes.isEmpty
                            ? 'No matches. Try another prompt.'
                            : '${all.length} saved · ${(bytes / 1048576).toStringAsFixed(2)} MiB',
                      ),
                    ),
                  ],
                );
              }
              final take = takes[i - 1];
              final day = take.dayLabel(context);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (i == 1 || takes[i - 2].dayLabel(context) != day)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                      child: Semantics(
                        header: true,
                        child: Text(
                          day,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  _TakeRow(
                    take,
                    take.prompt,
                    null,
                    delete: () => _delete(take),
                  ),
                ],
              );
            },
          );
        },
      ),
    ),
  );
}

class _TakeRow extends StatelessWidget {
  const _TakeRow(
    this.take,
    this.label,
    this.save, {
    this.delete,
    this.alternate = false,
  });
  final bool alternate;
  final _Take take;
  final String label;
  final VoidCallback? save, delete;
  Widget _toggle(BuildContext context, String action, IconData icon) =>
      IconButton.filled(
        tooltip: '$action $label',
        onPressed: () => _toggleTake(context, take.path),
        icon: Icon(icon),
      );
  @override
  Widget build(BuildContext context) => Card(
    color: delete != null
        ? Theme.of(context).colorScheme.surface
        : !alternate
        ? Theme.of(context).colorScheme.secondaryContainer
        : Theme.of(context).colorScheme.tertiaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          Text(
            '${delete == null ? '' : '${take.date} · '}${(take.ms / 1000).toStringAsFixed(1)} s',
          ),
          if (MediaQuery.sizeOf(context).width < 350) _Waveform(take.levels),
          ValueListenableBuilder(
            valueListenable: _activeTake,
            builder: (context, active, _) {
              final selected = active?.path == take.path;
              return Row(
                children: [
                  if (selected && active!.loading)
                    IconButton.filled(
                      tooltip: 'Cancel loading',
                      onPressed: _silence,
                      icon: const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else if (selected)
                    StreamBuilder<PlayerState>(
                      stream: _player!.playerStateStream,
                      initialData: _player!.playerState,
                      builder: (context, snapshot) {
                        final state = snapshot.requireData;
                        final playing =
                            state.playing &&
                            state.processingState != ProcessingState.completed;
                        return _toggle(
                          context,
                          playing ? 'Pause' : 'Resume',
                          playing ? Icons.pause : Icons.play_arrow,
                        );
                      },
                    )
                  else
                    _toggle(context, 'Play', Icons.play_arrow),
                  if (MediaQuery.sizeOf(context).width >= 350)
                    Expanded(child: _Waveform(take.levels)),
                  IconButton(
                    tooltip: 'Stop playback',
                    onPressed: selected ? _silence : null,
                    icon: const Icon(Icons.stop),
                  ),
                  if (delete != null)
                    IconButton(
                      tooltip: 'Delete take',
                      onPressed: delete,
                      icon: const Icon(Icons.delete_outline),
                    )
                  else
                    Flexible(
                      child: TextButton(
                        onPressed: save,
                        child: Text(
                          take.saved ? 'Saved' : 'Save $label',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    ),
  );
}

Future<({int count, int bytes})> savedAudioStats() async {
  var count = 0, bytes = 0;
  await for (final file in (await _folder(true)).list()) {
    if (file is File && file.path.endsWith('.m4a')) {
      count++;
      bytes += await file.length();
    }
  }
  return (count: count, bytes: bytes);
}

/// Keep a small peak envelope for the library, never raw microphone samples.
List<double> summarizeLevels(List<double> samples) {
  if (samples.length <= 42) return List.of(samples);
  return List.generate(42, (index) {
    final start = index * samples.length ~/ 42;
    final end = (index + 1) * samples.length ~/ 42;
    var peak = 0.0;
    for (var i = start; i < end; i++) {
      if (samples[i] > peak) peak = samples[i];
    }
    return peak;
  });
}

class _Waveform extends StatelessWidget {
  const _Waveform(this.levels);
  final List<double> levels;
  @override
  Widget build(BuildContext context) {
    if (levels.isEmpty) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size(double.infinity, 48),
          painter: _LevelBars(levels, Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}

class _LevelBars extends CustomPainter {
  const _LevelBars(this.samples, this.color);
  final List<double> samples;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty || size.isEmpty) return;
    final pitch = size.width / samples.length;
    final pen = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (pitch * .58).clamp(1.0, 5.0);
    final mid = size.height / 2;
    for (final (index, value) in samples.indexed) {
      final x = (index + .5) * pitch;
      final radius = (mid - 3) * value.clamp(0.0, 1.0);
      canvas.drawLine(Offset(x, mid - radius), Offset(x, mid + radius), pen);
    }
  }

  @override
  bool shouldRepaint(_LevelBars old) =>
      samples != old.samples || color != old.color;
}

/// Decorative sound bars are kept separate from measured take waveforms.
class _MicrophoneArt extends StatelessWidget {
  const _MicrophoneArt();

  @override
  Widget build(BuildContext context) {
    if (!VocoArt.fits(context)) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 344,
          height: 205,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 12,
                child: CircleAvatar(
                  radius: 84,
                  backgroundColor: colors.secondaryContainer,
                ),
              ),
              for (final side in [-1.0, 1.0])
                Align(
                  alignment: Alignment(side, 0),
                  child: Icon(
                    Icons.graphic_eq_rounded,
                    color: colors.primary,
                    size: 76,
                  ),
                ),
              Positioned(
                top: 0,
                child: Icon(
                  Icons.headphones_rounded,
                  size: 188,
                  color: colors.primary,
                ),
              ),
              Positioned(
                bottom: 0,
                child: Icon(
                  Icons.mic_rounded,
                  color: colors.onSurface,
                  size: 124,
                ),
              ),
              const Positioned(
                top: 4,
                right: 56,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xffffbf21),
                  size: 38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
