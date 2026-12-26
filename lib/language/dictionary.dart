import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/store.dart';
import '../shared/components.dart';
import '../shared/art.dart';
import 'content.dart';
import 'grammar.dart';
import 'lookup.dart';
import 'model_reply.dart';
import 'playback.dart';
import 'review.dart';

export 'review.dart' show WordReviewPage;
part 'word_entry.dart';

enum _Tab { search, browse, saved }

class DictionaryPage extends StatefulWidget {
  const DictionaryPage({super.key, this.query, this.saved = false});
  final String? query;
  final bool saved;

  @override
  State<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends State<DictionaryPage> {
  late final _search = TextEditingController(text: widget.query);
  late _Tab _tab = widget.saved ? _Tab.saved : _Tab.search;
  int? _stage;
  bool get _typing => MediaQuery.viewInsetsOf(context).bottom > 0;
  bool get _empty => normalizeWord(_search.text).isEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(_Tab tab, [int? stage]) {
    FocusScope.of(context).unfocus();
    setState(() {
      _tab = tab;
      _stage = stage;
      _search.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final queue = resumedWords(store);
    return StudyPage(
      'Practice',
      'Dictionary',
      [
        if (_tab == _Tab.browse && _stage == null)
          ..._browser()
        else if (_tab == _Tab.saved)
          ..._saved(store)
        else
          ..._results(store),
      ],
      intro: [
        Offstage(
          offstage: _typing || _tab != _Tab.search || !_empty,
          child: Text('${dictionary.length} words & phrases · Offline'),
        ),
        _searchBox(),
        _tabs(),
        if (queue.isNotEmpty && !_typing)
          StudyLink(
            'Resume word review',
            () => openStudy(context, WordReviewPage(queue)),
            caption: '${queue.length} remaining',
            icon: Icons.play_arrow_rounded,
            highlight: true,
          ),
      ],
    );
  }

  Widget _tabs() => LayoutBuilder(
    builder: (context, box) {
      final theme = Theme.of(context);
      final stacked =
          box.maxWidth < 250 || MediaQuery.textScalerOf(context).scale(16) > 21;
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.colorScheme.outlineVariant),
          color: theme.colorScheme.surface,
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Wrap(
            runSpacing: 4,
            children: [
              for (final option in _Tab.values)
                SizedBox(
                  width: stacked ? box.maxWidth - 6 : (box.maxWidth - 6.1) / 3,
                  child: Semantics(
                    selected: _tab == option,
                    child: TextButton(
                      onPressed: () => _select(option),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        textStyle: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                        foregroundColor: theme.colorScheme.onSurface,
                        backgroundColor: _tab == option
                            ? paperColor(context, mint)
                            : null,
                      ),
                      child: Text(['Search', 'Browse', 'Saved'][option.index]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _searchBox() => TextField(
    key: const ValueKey('dictionary-input'),
    controller: _search,
    enableSuggestions: false,
    autocorrect: false,
    enableIMEPersonalizedLearning: false,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      labelText: _tab == _Tab.saved
          ? 'Search saved'
          : _stage == null
          ? 'Search words'
          : 'Stage $_stage',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _search.text.isEmpty
          ? null
          : IconButton(
              onPressed: () => setState(_search.clear),
              tooltip: 'Clear search',
              icon: const Icon(Icons.close),
            ),
    ),
    onChanged: (_) => setState(() {
      if (_stage == null && _tab != _Tab.saved) _tab = _Tab.search;
    }),
  );

  Widget _heading(String value) => Semantics(
    header: true,
    liveRegion: true,
    child: Text(
      value,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -.55,
      ),
    ),
  );

  List<Widget> _browser() => [
    _heading('Browse by stage'),
    for (final stage in stages)
      StudyLink(
        stage.title,
        () => _select(_Tab.browse, stage.number),
        number: stage.number,
        highlight: VocoStore.of(context).get('level', '1') == '${stage.number}',
      ),
  ];

  List<Widget> _saved(VocoStore store) {
    final terms = _savedTerms(store);
    final words = dictionary
        .where((word) => terms.contains(word.term))
        .toList();
    if (words.isEmpty) {
      return [
        if (!_typing) const VocoArt(Art.book, height: 164),
        _heading('No saved words yet'),
        const Text('Tap a bookmark to keep a word here.'),
        _WordRow(entryFor('confirm')!),
        FilledButton(
          onPressed: () => _select(_Tab.browse),
          child: const Text('Browse words'),
        ),
      ];
    }
    final matches = lookup(_search.text, source: words);
    return [
      _heading(
        matches.suggested ? 'Did you mean…' : '${matches.entries.length} saved',
      ),
      if (matches.entries.isEmpty)
        const Note(Text('No saved word matches this search.'), color: butter),
      for (final word in matches.entries) _WordRow(word),
      if (matches.entries.isNotEmpty && !matches.suggested)
        _reviewButton(store, matches.entries),
    ];
  }

  List<Widget> _results(VocoStore store) {
    if (_empty && _stage == null) {
      return [
        if (!_typing && MediaQuery.sizeOf(context).height >= 480)
          const VocoArt(Art.book, height: 164),
        _heading('Try a word'),
        for (final term in ['confirm', 'usually', 'follow up'])
          _WordRow(entryFor(term)!),
      ];
    }
    final hits = lookup(_search.text, stage: _stage);
    return [
      if (_stage != null)
        ArtPair(
          Art.calendar,
          height: 96,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(stages[_stage! - 1].title),
              const SizedBox(height: 6),
              Text(
                'Stage $_stage · ${hits.entries.length} ${hits.entries.length == 1 ? "entry" : "entries"}',
              ),
            ],
          ),
        ),
      if (hits.entries.isEmpty) ...[
        if (!_typing) const VocoArt(Art.telescope, height: 164),
        _heading('No match yet'),
        Note(
          Text(
            _stage == null
                ? 'This word isn’t in the included dictionary yet.'
                : 'No match in this stage.',
          ),
          color: butter,
        ),
      ] else if (hits.suggested) ...[
        _heading('Did you mean…'),
        for (final word in hits.entries) _WordRow(word),
        Note(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Try this spelling',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _search.text = hits.entries.first.term);
                },
                child: Text('Search “${hits.entries.first.term}”'),
              ),
            ],
          ),
          color: butter,
        ),
        if (!_typing) const VocoArt(Art.book, height: 162),
      ] else if (hits.entries.length == 1) ...[
        _heading('1 match'),
        _match(hits.entries.first),
        if (!_typing)
          Note(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hits.entries.first.example),
                Playback(hits.entries.first.example, label: 'Hear example'),
              ],
            ),
            color: butter,
          ),
      ] else ...[
        if (_stage == null) _heading('${hits.entries.length} matches'),
        for (final word in hits.entries) _WordRow(word),
        if (_stage != null) _reviewButton(store, hits.entries),
      ],
      if (hits.entries.isEmpty || _stage != null)
        OutlinedButton(
          onPressed: () => _select(_Tab.browse),
          child: const Text('Browse all stages'),
        ),
      if (hits.entries.isEmpty)
        TextButton(
          onPressed: () => _select(_Tab.search),
          child: const Text('Clear search'),
        ),
    ];
  }

  Widget _match(WordEntry word) {
    final form = normalizeWord(_search.text);
    return Note(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WordRow(word),
          const SizedBox(height: 12),
          if (word.forms.contains(form))
            Text('“$form” is a form of “${word.term}”.'),
          Text(word.meaning),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _openWord(context, word),
            child: const Text('Open entry'),
          ),
        ],
      ),
    );
  }

  Widget _reviewButton(VocoStore store, List<WordEntry> words) => FilledButton(
    onPressed: () =>
        openStudy(context, WordReviewPage(nextWords(store, words))),
    child: Text(
      'Practice ${words.length.clamp(1, 5)} ${words.length == 1 ? 'word' : 'words'}',
    ),
  );
}
