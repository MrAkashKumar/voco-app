import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/store.dart';
import '../shared/components.dart';
import '../shared/art.dart';
import 'content.dart';
import 'study_art.dart';
import 'model_reply.dart';
import 'lookup.dart' show localDay;
import 'playback.dart';

part 'grammar_check.dart';

class GrammarPage extends StatelessWidget {
  const GrammarPage({super.key, this.stage});
  final int? stage;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final number = stage;
    if (number != null && number >= 1 && number <= stages.length) {
      return _StagePage(stages[number - 1]);
    }
    final resume = store.get('grammarResume');
    final revisit = _revisit(store);
    final level = int.tryParse(store.get('level')) ?? 1;
    final current =
        stages
            .where((stage) => stage.situations.any((item) => item.id == resume))
            .firstOrNull ??
        stages[level.clamp(1, 6) - 1];
    final next = current.situations
        .where((item) => item.id == resume)
        .firstOrNull;
    final index = next == null ? 0 : _step(store, next);
    return StudyPage(
      'Practice',
      'Grammar Studio',
      [
        if (revisit != null && revisit.task != next)
          StudyLink(
            'Review ${revisit.task.title}',
            () => _start(context, revisit.stage, revisit.task),
            icon: Icons.replay_rounded,
            caption: 'You marked this situation Again.',
          ),
        Text('All stages', style: Theme.of(context).textTheme.titleLarge),
        for (final item in stages)
          StudyLink(
            item.title,
            () => openStudy(context, _StagePage(item)),
            number: item.number,
            highlight: item == current,
            caption: _progress(store, item),
          ),
      ],
      intro: [
        Note(
          Row(
            children: [
              if (MediaQuery.sizeOf(context).width >= 360 &&
                  VocoArt.fits(context)) ...[
                const VocoArt(Art.coach, height: 116),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stage ${current.number} · ${current.title}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    if (next != null) ...[
                      Text(next.title),
                      const SizedBox(height: 8),
                    ],
                    FilledButton(
                      onPressed: () => next == null
                          ? openStudy(context, _StagePage(current))
                          : _start(context, current, next),
                      child: Text(
                        next == null
                            ? 'Open stage'
                            : 'Resume prompt ${index + 1}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// A skipped rating never erases an earlier request to rehearse again.
({GrammarStage stage, Situation task})? _revisit(VocoStore store) {
  final today = localDay(DateTime.now());
  final seen = <String>{};
  ({GrammarStage stage, Situation task})? oldest;
  for (final row in store.history) {
    final id = row.item;
    if (row.area != 'Grammar' ||
        id == null ||
        row.rating == null ||
        !seen.add(id)) {
      continue;
    }
    if (row.rating != 'Again' || localDay(row.date) >= today) continue;
    for (final stage in stages) {
      final task = stage.situations.where((task) => task.id == id).firstOrNull;
      if (task != null) oldest = (stage: stage, task: task);
    }
  }
  return oldest;
}

String? _progress(VocoStore store, GrammarStage stage) {
  var finished = 0;
  for (final task in stage.situations) {
    finished += store.get('done.${task.id}') == 'yes'
        ? task.prompts.length
        : _step(store, task);
  }
  return finished == 0 ? null : '$finished of 6 prompts practiced';
}

int _step(VocoStore store, Situation task) {
  final index = int.tryParse(store.get('step.${task.id}')) ?? 0;
  return index >= 0 && index < task.prompts.length ? index : 0;
}

Future<void> _start(
  BuildContext context,
  GrammarStage stage,
  Situation task,
) async {
  final store = VocoStore.of(context);
  final saved = await store.set('grammarResume', task.id);
  if (saved && context.mounted && ModalRoute.isCurrentOf(context) == true) {
    await openStudy(context, _Prompts(stage, task, _step(store, task)));
  }
}

String _nextUnfinished(VocoStore store, String completedId) {
  for (final stage in stages) {
    for (final task in stage.situations) {
      if (task.id != completedId && _step(store, task) > 0) return task.id;
    }
  }
  return '';
}

Art _stageArt(int number) => switch (number) {
  1 => Art.chat,
  2 => Art.headphones,
  3 => Art.calendar,
  4 => Art.notes,
  5 => Art.cafe,
  _ => Art.station,
};

String _stageGoal(int number) => switch (number) {
  1 => 'Introduce yourself and describe your routine.',
  2 => 'Keep the conversation going.',
  3 => 'Ask for details politely.',
  4 => 'Connect a cause to its result.',
  5 => 'Offer an idea politely.',
  _ => 'Agree on a plan and a backup.',
};

class _StagePage extends StatefulWidget {
  const _StagePage(this.stage);
  final GrammarStage stage;

  @override
  State<_StagePage> createState() => _StagePageState();
}

class _StagePageState extends State<_StagePage> {
  GrammarStage get stage => widget.stage;
  bool _comparing = false;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final next =
        stage.situations
            .where((task) => task.id == store.get('grammarResume'))
            .firstOrNull ??
        stage.situations.where((task) => _step(store, task) > 0).firstOrNull ??
        stage.situations
            .where((task) => store.get('done.${task.id}') != 'yes')
            .firstOrNull;
    return StudyPage(
      _comparing ? 'Stage ${stage.number} · ${stage.title}' : 'Grammar Studio',
      _comparing && stage.number == 3 ? 'Polite questions' : stage.title,
      [
        for (final task in stage.situations)
          StudyLink(
            task.title,
            () => _start(context, stage, task),
            icon: switch (task.id) {
              '3A' => Icons.calendar_month_rounded,
              '3B' => Icons.local_shipping_outlined,
              '4B' => Icons.directions_outlined,
              '5B' => Icons.checklist_rounded,
              _ => Icons.chat_bubble_outline,
            },
            highlight: task.id == store.get('grammarResume'),
            caption: _caption(store, task),
          ),
        StudyLink(
          'Quick check',
          () => openStudy(context, GrammarCheckPage(stage)),
          icon: Icons.fact_check_outlined,
        ),
        StudyLink(
          'Real-life challenge',
          () => openStudy(context, _Transfer(stage)),
          icon: Icons.flag_outlined,
        ),
        if (next != null)
          FilledButton.icon(
            onPressed: () => _start(context, stage, next),
            icon: const Icon(Icons.arrow_forward_rounded),
            iconAlignment: IconAlignment.end,
            label: Text(
              _step(store, next) > 0 ? 'Continue practice' : 'Start practice',
            ),
          ),
        if (_progress(store, stage) != null ||
            store.get('challenge.${stage.number}') == 'yes' ||
            store.history.any((event) => event.item == stage.checkId))
          OutlinedButton(
            onPressed: () => openStudy(context, _Recap(stage)),
            child: const Text('Stage recap'),
          ),
      ],
      intro: [
        Offstage(
          offstage: _comparing,
          child: ArtPair(
            _stageArt(stage.number),
            height: 128,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Tag('Stage ${stage.number}'),
                const SizedBox(height: 6),
                Text(
                  _stageGoal(stage.number),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        ExpansionTile(
          minTileHeight: 48,
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          collapsedShape: const Border(),
          onExpansionChanged: (open) => setState(() => _comparing = open),
          title: const Text('Compare examples'),
          leading: _comparing && VocoArt.fits(context)
              ? const SizedBox.square(
                  dimension: 48,
                  child: VocoArt(Art.headphones, height: 48),
                )
              : const Icon(Icons.headphones_rounded),
          children: [
            for (final pattern in stage.patterns) ...[
              Align(alignment: Alignment.centerLeft, child: Tag(pattern.label)),
              const SizedBox(height: 8),
              ModelReply(
                pattern.sentence,
                phraseSize: 22,
                emphasis: stage.number == 3 && pattern.label == 'Polite'
                    ? 'when it starts'
                    : null,
              ),
              const SizedBox(height: 4),
            ],
            Note(
              Row(
                children: [
                  const Icon(Icons.menu_book_rounded),
                  const SizedBox(width: 10),
                  Expanded(child: Text(stage.focus)),
                ],
              ),
              color: butter,
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () =>
                  _start(context, stage, next ?? stage.situations.first),
              child: const Text('Try it aloud'),
            ),
          ],
        ),
      ],
    );
  }

  String _caption(VocoStore store, Situation task) {
    final step = _step(store, task);
    if (step == 0 && store.get('done.${task.id}') == 'yes') {
      return 'Completed · Practice again';
    }
    return '$step of ${task.prompts.length} prompts';
  }
}

/// Pair a speaker and a calendar for the scheduling prompt. Use the same
/// bundled tiles as the stage overview so the scene stays sharp at any width.
class _PromptScene extends StatelessWidget {
  const _PromptScene(this.stage);
  final int stage;

  @override
  Widget build(BuildContext context) {
    if (stage != 3 || !VocoArt.fits(context)) {
      return VocoArt(_stageArt(stage), height: 166);
    }
    return LayoutBuilder(
      builder: (context, bounds) {
        final side = (bounds.maxWidth * .49).clamp(0.0, 175.0);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            VocoArt(Art.speaker, height: side),
            VocoArt(Art.calendar, height: side * .88),
          ],
        );
      },
    );
  }
}

class _Prompts extends StatefulWidget {
  const _Prompts(this.stage, this.task, this.step);
  final GrammarStage stage;
  final Situation task;
  final int step;

  @override
  State<_Prompts> createState() => _PromptsState();
}

class _PromptsState extends State<_Prompts> with StudyClock {
  late int _index = widget.step;
  bool _revealed = false, _busy = false;
  String? _rating;
  bool get _last => _index == widget.task.prompts.length - 1;

  void _reveal(bool value) {
    stopClip();
    setState(() {
      _revealed = value;
      if (!value) _rating = null;
    });
  }

  Future<void> _pause() async {
    stopClip();
    final leave = await _sheet<bool>(
      context,
      'Pause practice?',
      (sheet) => [
        const StudyArt(StudyScene.pause, height: 130),
        Note(
          Text(
            '${widget.task.title} · Prompt ${_index + 1} of ${widget.task.prompts.length}',
          ),
          color: butter,
        ),
        const Text('Your place is saved. Resume from Grammar Studio.'),
        FilledButton(
          onPressed: () => Navigator.pop(sheet, false),
          child: const Text('Keep practicing'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(sheet, true),
          child: const Text('Leave practice'),
        ),
      ],
    );
    if (mounted && leave == true) Navigator.pop(context);
  }

  Future<void> _advance() async {
    if (_busy) return;
    setState(() => _busy = true);
    stopClip();
    final store = VocoStore.of(context);
    final id = widget.task.id;
    final seconds =
        (int.tryParse(store.get('seconds.$id')) ?? 0) + clock.elapsed.inSeconds;
    final saved = _last
        ? await store.log(
            'Grammar',
            widget.task.title,
            item: id,
            rating: _rating,
            seconds: seconds,
            changes: {
              'grammarResume': _nextUnfinished(store, id),
              'step.$id': '0',
              'seconds.$id': '0',
              'done.$id': 'yes',
            },
          )
        : await store.setAll({
            'grammarResume': id,
            'step.$id': '${_index + 1}',
            'seconds.$id': '$seconds',
          });
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!saved) return;
      _index++;
      _revealed = false;
      clock.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    if (_index >= task.prompts.length) {
      return StudyPage(task.title, 'Situation complete', [
        const Note(
          Text(
            'You practiced three replies. Check the pattern or return to practice.',
          ),
        ),
        FilledButton(
          onPressed: () => openStudy(context, GrammarCheckPage(widget.stage)),
          child: const Text('Quick check'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ]);
    }
    final prompt = task.prompts[_index];
    return StudyPage(
      task.title,
      _revealed ? 'One way to say it' : 'Say it first',
      [
        if (!_revealed) _PromptScene(widget.stage.number),
        if (!_revealed && task.id == '3A' && _index == 1)
          const Text('You heard “ten”.'),
        Text(prompt.cue, style: Theme.of(context).textTheme.titleLarge),
        if (!_revealed) ...[
          Note(Playback(prompt.cue, label: 'Hear prompt')),
          RecorderPanel(prompt: prompt.cue),
        ],
        if (!_revealed)
          FilledButton(
            onPressed: () => _reveal(true),
            child: const Text('Reveal example'),
          )
        else ...[
          ModelReply(
            prompt.model,
            emphasis: task.id == '3A' && _index == 1 ? 'in the morning' : null,
          ),
          const Text('Different words can work too. Try changing one detail.'),
          OutlinedButton(
            onPressed: _busy ? null : () => _reveal(false),
            child: const Text('Try again'),
          ),
          if (_last)
            Reflection(_rating, (rating) => setState(() => _rating = rating)),
          FilledButton(
            onPressed: _busy ? null : _advance,
            child: Text(_last ? 'Finish situation' : 'Next prompt'),
          ),
        ],
      ],
      key: ValueKey(_index),
      intro: [
        LinearProgressIndicator(
          value: (_index + 1) / task.prompts.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Tag('Prompt ${_index + 1} of ${task.prompts.length}'),
            TextButton.icon(
              onPressed: _busy ? null : _pause,
              icon: const Icon(Icons.pause_rounded),
              label: const Text('Pause'),
            ),
          ],
        ),
        ExpansionTile(
          leading: const Icon(Icons.lightbulb_outline_rounded),
          title: const Text('Grammar tip'),
          children: [Note(Text(widget.stage.focus), color: butter)],
        ),
      ],
    );
  }
}

Future<void> showLessonTip(BuildContext context, int number, String example) {
  final stage = stages[number - 1];
  stopClip();
  return _sheet<void>(
    context,
    'Grammar tip',
    (sheet) => [
      if (number == 3) ...[
        Text('Talking about time', style: Theme.of(sheet).textTheme.titleLarge),
        for (final item in [
          ('on', 'a day', 'on Friday'),
          ('at', 'a clock time', 'at four'),
          ('in', 'a part of the day', 'in the afternoon'),
          if (example.contains('by noon')) ('by', 'a deadline', 'by noon'),
        ])
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(switch (item.$1) {
                    'on' => Icons.calendar_today_outlined,
                    'at' => Icons.access_time_rounded,
                    'in' => Icons.wb_twilight_rounded,
                    _ => Icons.event_available_outlined,
                  }, color: Theme.of(sheet).colorScheme.primary),
                  const SizedBox(width: 8),
                  Flexible(child: Text('Use ${item.$1} for ${item.$2}.')),
                ],
              ),
              Tag(item.$3),
            ],
          ),
      ] else
        Note(Text(stage.focus), color: butter),
      ModelReply(example),
      OutlinedButton(
        onPressed: () => openStudy(sheet, GrammarPage(stage: number)),
        child: Text('Practice ${stage.title}'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(sheet),
        child: const Text('Back to lesson'),
      ),
    ],
  );
}

Future<T?> _sheet<T>(
  BuildContext context,
  String title,
  List<Widget> Function(BuildContext) items,
) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(
              sheet,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          for (final child in items(sheet))
            Padding(padding: const EdgeInsets.only(top: 12), child: child),
        ],
      ),
    ),
  ),
);
