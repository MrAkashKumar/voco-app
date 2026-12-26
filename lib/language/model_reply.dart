import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/store.dart';
import '../shared/components.dart';
import 'lesson_words.dart';
import 'content.dart';
import 'lookup.dart';
import 'playback.dart';

/// Keep the selected unit when a phone rotates or a meaning sheet is open.
class ModelReply extends StatefulWidget {
  const ModelReply(
    this.sentence, {
    super.key,
    this.allowMeanings = true,
    this.emphasis,
    this.phraseSize,
  });

  /// Optional base size for exercises where the phrase is the main prompt.
  /// The device's text scaler still applies to every word.
  final double? phraseSize;
  final bool allowMeanings;
  final String sentence;

  /// The answer or expression to highlight until the learner selects a unit.
  final String? emphasis;

  @override
  State<ModelReply> createState() => _ModelReplyState();
}

class _ModelReplyState extends State<ModelReply> {
  late List<String> _groups;
  late List<List<String>> _units;
  final _emphasis = <(int, int)>{};
  String? _selection;
  (int, int)? _position;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void didUpdateWidget(ModelReply oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sentence != widget.sentence ||
        oldWidget.emphasis != widget.emphasis) {
      _reset();
    }
  }

  void _reset() {
    _groups = widget.sentence.split(' / ');
    _units = [for (final group in _groups) speechUnits(group).toList()];
    _markEmphasis();
    _selection = null;
    _position = null;
  }

  void _markEmphasis() {
    _emphasis.clear();
    final phrase = widget.emphasis;
    if (phrase == null || phrase.isEmpty) return;
    final target = speechUnits(phrase).map(normalizeWord).toList();
    if (target.isEmpty) return;
    for (final (i, group) in _units.indexed) {
      final words = group.map(normalizeWord).toList();
      for (var j = 0; j + target.length <= words.length; j++) {
        if (!target.indexed.every((part) => words[j + part.$1] == part.$2)) {
          continue;
        }
        for (var k = 0; k < target.length; k++) {
          _emphasis.add((i, j + k));
        }
        return;
      }
    }
  }

  bool _marked(int i, int j) =>
      _selection == null ? _emphasis.contains((i, j)) : _position == (i, j);

  void _select(String? unit, [(int, int)? position]) {
    setState(() {
      _selection = unit;
      _position = position;
    });
    final phrase = unit ?? _groups.join(' ');
    if (hasClip(phrase)) playClip(context, phrase);
  }

  @override
  Widget build(BuildContext context) {
    final full = _groups.join(' ');
    final selected = _selection;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Note(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _words(),
              const Divider(height: 12),
              if (selected != null) _selectionBar(selected),
              Playback(selected ?? full),
              if (selected != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: OutlinedButton.icon(
                    onPressed: () => _select(null),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      hasClip(full) ? 'Play full example' : 'Show full example',
                    ),
                  ),
                ),
            ],
          ),
        ),
        ExpansionTile(
          key: ValueKey(widget.sentence),
          initiallyExpanded: VocoStore.of(context).get('wordLists') == 'yes',
          tilePadding: EdgeInsets.zero,
          minTileHeight: 48,
          childrenPadding: const EdgeInsets.only(bottom: 6),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: const Icon(Icons.format_list_bulleted_rounded),
          title: Text(
            widget.allowMeanings
                ? 'Words & meanings'
                : hasClip(full)
                ? 'Hear each word'
                : 'Words',
          ),
          children: [
            for (final (i, group) in _groups.indexed) ...[
              if (_groups.length > 1) Note(_unit(group)),
              for (final (j, unit) in _units[i].indexed) ...[
                _unit(unit, (i, j)),
                if (unit.contains(' '))
                  for (final word in unit.split(' ')) _unit(word),
              ],
            ],
          ],
        ),
      ],
    );
  }

  Widget _words() {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final long = widget.sentence.length > 64;
    final fontSize =
        widget.phraseSize ??
        (size.width < 360 || long
            ? 22.0
            : size.height < 480
            ? 24.0
            : 26.0);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, words) in _units.indexed) ...[
          if (i > 0)
            ExcludeSemantics(
              child: Text(
                ' / ',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          for (final (j, unit) in words.indexed)
            Semantics(
              selected: _position == (i, j),
              child: TextButton(
                onPressed: () => _select(unit, (i, j)),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: _marked(i, j) ? butter : null,
                  foregroundColor: _marked(i, j)
                      ? ink
                      : theme.colorScheme.onSurface,
                  textStyle: theme.textTheme.titleMedium?.copyWith(
                    fontSize: fontSize,
                    height: 1.13,
                    letterSpacing: -.55,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                child: Text(
                  unit,
                  semanticsLabel: hasClip(unit) ? 'Hear $unit' : 'Select $unit',
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _selectionBar(String unit) {
    final entry = entryFor(unit);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ValueListenableBuilder<PlayingClip?>(
          valueListenable: activeClip,
          builder: (context, active, _) => Semantics(
            liveRegion: true,
            child: Text(
              active?.text == unit ? 'Playing “$unit”' : 'Selected · $unit',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
        if (widget.allowMeanings && entry != null) _meaningButton(entry),
      ],
    );
  }

  Widget _meaningButton(WordEntry entry) => TextButton.icon(
    onPressed: () => _meaning(entry),
    icon: const Icon(Icons.menu_book_rounded),
    label: Text('Meaning', semanticsLabel: 'Meaning of ${entry.term}'),
  );

  void _meaning(WordEntry entry) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    stopClip();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: MediaQuery.sizeOf(context).height < 480 ? 1 : .85,
        child: WordPage(entry, inLesson: true),
      ),
    );
  }

  Widget _unit(String unit, [(int, int)? position]) {
    final entry = entryFor(unit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
                foregroundColor: _selection == unit && _position == position
                    ? ink
                    : Theme.of(context).colorScheme.onSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: _selection == unit && _position == position
                    ? butter
                    : null,
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => _select(unit, position),
              icon: Icon(
                hasClip(unit) ? Icons.volume_up_outlined : Icons.text_fields,
              ),
              label: Text(unit),
            ),
            ListenButton(text: unit, slow: true),
            if (widget.allowMeanings && entry != null) _meaningButton(entry),
          ],
        ),
        const Divider(height: 1),
      ],
    );
  }
}
