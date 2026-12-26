import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/store.dart';
import '../shared/components.dart';
import '../shared/art.dart';
import 'content.dart';
import 'study_art.dart';
import 'grammar.dart';
import 'lookup.dart';
import 'model_reply.dart';
import 'playback.dart';
import 'review.dart';

export 'review.dart' show WordReviewPage;
part 'word_entry.dart';

class SavedWordsPage extends StatefulWidget {
  const SavedWordsPage({super.key});
  @override
  State<SavedWordsPage> createState() => _SavedWordsPageState();
}

class _SavedWordsPageState extends State<SavedWordsPage> {
  final _search = TextEditingController();
  bool get _typing => MediaQuery.viewInsetsOf(context).bottom > 0;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final queue = resumedWords(store);
    return StudyPage(
      'Practice',
      'Saved words',
      _saved(store),
      intro: [
        if (store.savedCount > 0) _searchBox(),
        if (queue.isNotEmpty && !_typing)
          ArtPair(
            Art.notes,
            height: 90,
            child: StudyLink(
              'Resume word review',
              () => openStudy(context, WordReviewPage(queue)),
              caption: '${queue.length} remaining',
              icon: Icons.play_arrow_rounded,
              highlight: true,
            ),
          ),
      ],
    );
  }

  Widget _searchBox() => TextField(
    key: const ValueKey('saved-input'),
    controller: _search,
    enableSuggestions: false,
    autocorrect: false,
    enableIMEPersonalizedLearning: false,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      labelText: 'Search saved',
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
    onChanged: (_) => setState(() {}),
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

  List<Widget> _saved(VocoStore store) {
    final terms = _savedTerms(store);
    final words = dictionary
        .where((word) => terms.contains(word.term))
        .toList();
    if (words.isEmpty) {
      return [
        if (!_typing) const StudyArt(StudyScene.saved, height: 182),
        Center(child: _heading('No saved words yet')),
        const Text(
          'Tap a word in a lesson. If Meaning is available, open it and tap Save.',
          textAlign: TextAlign.center,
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

  Widget _reviewButton(VocoStore store, List<WordEntry> words) => FilledButton(
    onPressed: () =>
        openStudy(context, WordReviewPage(nextWords(store, words))),
    child: Text(
      'Practice ${words.length.clamp(1, 5)} ${words.length == 1 ? 'word' : 'words'}',
    ),
  );
}
