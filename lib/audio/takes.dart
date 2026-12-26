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
                const VocoArt(Art.headphones, height: 170),
                const SizedBox(height: 16),
                Text(
                  'No saved takes yet',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Record and save a take during speaking practice. You can also practice without recording.',
                    textAlign: TextAlign.center,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text('Go back'),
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
              return _TakeRow(
                take,
                take.prompt,
                null,
                delete: () => _delete(take),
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
  @override
  Widget build(BuildContext context) => Card(
    color: !alternate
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
          _Waveform(take.levels),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton.filled(
                tooltip: 'Play $label',
                onPressed: () => _play(context, take.path),
                icon: const Icon(Icons.play_arrow),
              ),
              IconButton(
                tooltip: 'Stop playback',
                onPressed: _silence,
                icon: const Icon(Icons.stop),
              ),
              if (delete != null)
                IconButton(
                  tooltip: 'Delete take',
                  onPressed: delete,
                  icon: const Icon(Icons.delete_outline),
                )
              else
                TextButton(
                  onPressed: save,
                  child: Text(take.saved ? 'Saved' : 'Save $label'),
                ),
            ],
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
      child: SizedBox(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final value in levels)
              Expanded(
                child: Center(
                  child: Container(
                    width: 4,
                    height: 3 + value * 41,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
