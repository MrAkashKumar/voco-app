import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/store.dart';
import '../shared/components.dart';
import '../shared/art.dart';
import 'content.dart';
import 'study_art.dart';
import 'lookup.dart';
import 'playback.dart';
import 'model_reply.dart';

List<WordEntry> resumedWords(VocoStore store) {
  final words = {for (final word in dictionary) word.id: word};
  return store
      .get('wordResume')
      .split(',')
      .map((id) => words[id])
      .whereType<WordEntry>()
      .toSet()
      .take(5)
      .toList();
}

List<WordEntry> nextWords(VocoStore store, List<WordEntry> entries) {
  final records = <String, ReviewStamp>{};
  final rated = <String>{};
  for (final event in store.history) {
    final id = event.item;
    if ((event.area != 'Dictionary' && event.area != 'Word review') ||
        id == null) {
      continue;
    }
    final stamp =
        records[id] ??
        (last: event.date.microsecondsSinceEpoch, againDay: null);
    if (event.rating != null && rated.add(id)) {
      records[id] = (
        last: stamp.last,
        againDay: event.rating == 'Again' ? localDay(event.date) : null,
      );
    } else {
      records[id] = stamp;
    }
  }
  return reviewQueue(entries, records, DateTime.now());
}

class WordReviewPage extends StatefulWidget {
  WordReviewPage(this.words, {super.key})
    : assert(words.isNotEmpty && words.length <= 5);
  final List<WordEntry> words;

  @override
  State<WordReviewPage> createState() => _WordReviewPageState();
}

class _WordReviewPageState extends State<WordReviewPage> with StudyClock {
  final _ratings = <String, String?>{};
  int _index = 0;
  bool _revealed = false, _busy = false;
  String? _rating;

  String _remaining(int start) => _words.skip(start).map((e) => e.id).join(',');

  late final List<WordEntry> _words;
  bool _ready = false, _isolated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final store = VocoStore.of(context);
    final remaining = resumedWords(store);
    final resume =
        remaining.isNotEmpty &&
        remaining.map((e) => e.id).join(',') ==
            widget.words.map((e) => e.id).join(',');
    // A one-off practice opened from a definition must leave a paused set intact.
    _isolated = !resume && remaining.isNotEmpty && widget.words.length == 1;
    final completed = resume ? _restore(store) : <WordEntry>[];
    _words = [...completed, ...widget.words];
    _index = completed.length;
    if (!resume && !_isolated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) store.setAll(_checkpoint(0, {}));
      });
    }
  }

  List<WordEntry> _restore(VocoStore store) {
    final completed = <WordEntry>[];
    try {
      final raw = jsonDecode(store.get('wordReviewDone', '{}'));
      if (raw is! Map<String, dynamic> ||
          raw.length + widget.words.length > 5) {
        return completed;
      }
      for (final entry in raw.entries) {
        final word = dictionary.where((w) => w.id == entry.key).firstOrNull;
        final value = entry.value;
        if (word == null || widget.words.contains(word)) continue;
        if (value != null && value is! String) continue;
        completed.add(word);
        _ratings[word.term] = value as String?;
      }
    } on FormatException {
      // A previous version may have saved just the remaining words.
    }
    return completed;
  }

  Map<String, String> _checkpoint(int next, Map<String, String?> ratings) {
    if (_isolated) return {};
    return {
      'wordResume': _remaining(next),
      'wordReviewDone': next == _words.length
          ? ''
          : jsonEncode({
              for (final word in _words.take(next)) word.id: ratings[word.term],
            }),
    };
  }

  Future<void> _advance(WordEntry word) async {
    if (_busy) return;
    stopClip();
    final rating = _rating;
    setState(() => _busy = true);
    final saved = await VocoStore.of(context).log(
      'Word review',
      word.term,
      item: word.id,
      seconds: clock.elapsed.inSeconds,
      rating: rating,
      changes: _checkpoint(_index + 1, {..._ratings, word.term: rating}),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!saved) return;
      _ratings[word.term] = rating;
      _index++;
      _revealed = false;
      _rating = null;
      clock.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_index == _words.length) return _summary();
    final word = _words[_index];
    return StudyPage(
      'Word review',
      _revealed ? 'Compare your reply' : 'Use it aloud',
      [
        if (!_revealed)
          Text(word.prompt, style: Theme.of(context).textTheme.titleLarge),
        if (!_revealed && hasClip(word.prompt)) ListenButton(text: word.prompt),
        if (!_revealed)
          RecorderPanel(key: ValueKey(word.id), prompt: word.prompt),
        if (!_revealed)
          FilledButton(
            onPressed: () => setState(() => _revealed = true),
            child: const Text('Reveal example'),
          )
        else ...[
          ModelReply(word.example, emphasis: word.term),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ListenButton(text: word.term),
              ListenButton(text: word.term, slow: true),
              TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(word.term),
                    content: SingleChildScrollView(child: Text(word.meaning)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Meaning'),
              ),
            ],
          ),
          Reflection(_rating, (rating) => setState(() => _rating = rating)),
          OutlinedButton(
            onPressed: _busy
                ? null
                : () {
                    stopClip();
                    setState(() {
                      _revealed = false;
                      _rating = null;
                    });
                  },
            child: const Text('Try again'),
          ),
          FilledButton(
            onPressed: _busy ? null : () => _advance(word),
            child: Text(
              _index + 1 == _words.length ? 'Finish review' : 'Next word',
            ),
          ),
        ],
      ],
      key: ValueKey(word.id),
      intro: [
        LinearProgressIndicator(
          value: (_index + 1) / _words.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),

        Align(
          alignment: Alignment.centerLeft,
          child: Tag('${_index + 1} of ${_words.length}'),
        ),
        if (!_revealed) const VocoArt(Art.cafe, height: 204),
        if (!_revealed)
          Note(
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  word.term,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Playback(word.term),
              ],
            ),
          ),
      ],
    );
  }

  Widget _summary() => StudyPage(
    'Review complete',
    _index == 1 ? '1 word practiced' : '$_index words practiced',
    [
      Text('Your ratings', style: Theme.of(context).textTheme.titleLarge),
      for (final result in _ratings.entries)
        Note(
          Row(
            children: [
              Icon(switch (result.value) {
                'Again' => Icons.replay_rounded,
                'Comfortable' => Icons.check_circle_outline_rounded,
                _ => Icons.remove_circle_outline_rounded,
              }),
              const SizedBox(width: 10),
              Expanded(
                child: Text('${result.key} · ${result.value ?? 'Not rated'}'),
              ),
            ],
          ),
          color: butter,
        ),
      if (_ratings.containsValue('Again'))
        Note(
          Text(
            'Review “${_ratings.entries.firstWhere((entry) => entry.value == "Again").key}” next time.',
          ),
        ),
      OutlinedButton(
        onPressed: () {
          setState(() {
            _index = 0;
            _ratings.clear();
            clock.reset();
          });
          if (!_isolated) VocoStore.of(context).setAll(_checkpoint(0, {}));
        },
        child: const Text('Practice again'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Done'),
      ),
    ],
    intro: const [StudyArt(StudyScene.completed, height: 144)],
  );
}
