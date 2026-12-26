part of 'lesson_words.dart';

Set<String> _savedTerms(VocoStore store) =>
    _decodeSaved(store.get('savedWords'));

Set<String> _decodeSaved(String raw) {
  if (raw.isEmpty) return {};
  try {
    final value = jsonDecode(raw);
    if (value is List) return value.whereType<String>().toSet();
  } on FormatException {
    return {};
  }
  return {};
}

Future<void> _openWord(BuildContext context, WordEntry word) {
  FocusScope.of(context).unfocus();
  return openStudy(context, WordPage(word));
}

class _Bookmark extends StatefulWidget {
  const _Bookmark(this.word, {super.key, this.labelled = false});
  final WordEntry word;
  final bool labelled;

  @override
  State<_Bookmark> createState() => _BookmarkState();
}

class _BookmarkState extends State<_Bookmark> {
  bool _busy = false;

  Future<bool> _confirm() async =>
      await showModalBottomSheet<bool>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ActionArt(Icons.bookmark_remove_outlined),
                Text(
                  'Remove “${widget.word.term}”?',
                  textAlign: TextAlign.center,
                  style: Theme.of(sheet).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Your practice history stays. You can save this word again.',
                    textAlign: TextAlign.center,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(sheet, false),
                  child: const Text('Keep saved'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(sheet).colorScheme.error,
                  ),
                  onPressed: () => Navigator.pop(sheet, true),
                  child: const Text('Remove bookmark'),
                ),
              ],
            ),
          ),
        ),
      ) ??
      false;

  Future<void> _toggle(VocoStore store, bool active) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (active) {
        FocusScope.of(context).unfocus();
        if (!await _confirm()) return;
      }
      if (!mounted) return;
      final term = widget.word.term;
      await store.update('savedWords', (current) {
        final saved = _decodeSaved(current);
        if (active) {
          saved.remove(term);
        } else {
          saved.add(term);
        }
        return jsonEncode(saved.toList());
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final active = _savedTerms(store).contains(widget.word.term);
    final icon = Icon(
      active ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
    );
    final action = _busy ? null : () => _toggle(store, active);
    if (widget.labelled) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: active ? paperColor(context, mint) : null,
        ),
        onPressed: action,
        icon: icon,
        label: Text(active ? 'Saved' : 'Save'),
      );
    }
    return IconButton(
      tooltip: active
          ? 'Unsave ${widget.word.term}'
          : 'Save ${widget.word.term}',
      icon: icon,
      onPressed: action,
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow(this.word);
  final WordEntry word;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: LayoutBuilder(
        builder: (context, box) {
          final controls = [
            DecoratedBox(
              decoration: BoxDecoration(
                color: paperColor(context, mint),
                shape: BoxShape.circle,
              ),
              child: ListenButton(text: word.term),
            ),
            _Bookmark(word, key: ValueKey(word.id)),
          ];
          final label = InkWell(
            onTap: () => _openWord(context, word),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      word.term,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                      ),
                    ),
                    Tag(word.type, color: mint),
                  ],
                ),
              ),
            ),
          );
          if (box.maxWidth < 230 ||
              MediaQuery.textScalerOf(context).scale(16) > 22) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                Wrap(alignment: WrapAlignment.spaceBetween, children: controls),
              ],
            );
          }
          return Row(
            children: [
              controls.first,
              const SizedBox(width: 8),
              Expanded(child: label),
              controls.last,
            ],
          );
        },
      ),
    ),
  );
}

class WordPage extends StatelessWidget {
  const WordPage(this.word, {super.key, this.inLesson = false});
  final WordEntry word;
  final bool inLesson;

  Widget _practiceActions(BuildContext context) {
    final practice = FilledButton.icon(
      onPressed: () => openStudy(context, WordReviewPage([word])),
      iconAlignment: IconAlignment.end,
      icon: inLesson ? null : const Icon(Icons.arrow_forward_rounded),
      label: Text(
        word.term.contains(' ') ? 'Practice this phrase' : 'Practice this word',
      ),
    );
    if (!inLesson) return practice;
    final back = OutlinedButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('Back to lesson'),
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 350 ||
            MediaQuery.textScalerOf(context).scale(16) > 18) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [practice, const SizedBox(height: 8), back],
          );
        }
        return Row(
          children: [
            Expanded(child: practice),
            const SizedBox(width: 8),
            Expanded(child: back),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => StudyPage(
    'Lesson words',
    word.term,
    [
      ModelReply(
        word.example,
        allowMeanings: false,
        emphasis: word.term,
        phraseSize: 22,
      ),
      if (!inLesson)
        Note(
          Row(
            children: [
              const Icon(Icons.lightbulb_outline_rounded),
              const SizedBox(width: 10),
              Expanded(child: Text(word.usage)),
            ],
          ),
          color: butter,
        ),
      if (!inLesson)
        StudyLink(
          'Stage ${word.stage} · ${stages[word.stage - 1].title}',
          () => openStudy(context, GrammarPage(stage: word.stage)),
          icon: Icons.format_list_bulleted_rounded,
        ),
      _practiceActions(context),
      if (inLesson) Note(Text(word.usage), color: butter),
      if (word.forms.isNotEmpty)
        ExpansionTile(
          title: const Text('Other forms'),
          children: [
            for (final form in word.forms)
              Row(
                children: [
                  ListenButton(text: form),
                  Expanded(child: Text(form)),
                  ListenButton(text: form, slow: true),
                ],
              ),
          ],
        ),
    ],
    intro: [
      ArtPair(
        word.term.contains(' ') ? Art.reading : Art.respondent,
        height: inLesson ? 56 : 92,
        child: Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Tag(word.type, color: mint),
            _Bookmark(word, labelled: true),
          ],
        ),
      ),
      Note(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              word.stress,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Playback(word.term),
          ],
        ),
      ),
      Text(word.meaning, style: Theme.of(context).textTheme.titleLarge),
    ],
  );
}
