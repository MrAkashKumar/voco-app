import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../practice/practice.dart';
import 'listening_history.dart';
import 'overview.dart';
import '../shared/saved_audio.dart';
import '../language/language.dart';
import 'history.dart';
import 'next_step.dart';
import '../data/store.dart';
import 'summary.dart';
import 'seedling.dart';
import '../shared/widgets.dart';

export 'next_step.dart' show NextStep;

class GrowthPage extends StatefulWidget {
  const GrowthPage({super.key});
  @override
  State<GrowthPage> createState() => _GrowthPageState();
}

class _GrowthPageState extends State<GrowthPage> with WidgetsBindingObserver {
  late int _days =
      (PageStorage.maybeOf(
            context,
          )?.readState(context, identifier: 'growth-range')
          as int?) ??
      7;
  Timer? _midnight;
  late Summary _data;
  int _revision = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleRollover();
  }

  void _scheduleRollover() {
    _midnight?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _refresh);
  }

  void _refresh() {
    _scheduleRollover();
    setState(() => _revision = -1);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    if (_revision != store.revision) {
      _data = Summary(
        store.history,
        today: DateTime.now(),
        days: _days,
        coverage: DateTime.tryParse(store.get('coverage')),
      );
      _revision = store.revision;
    }
    final pending = pendingActivities(store).isNotEmpty;
    final size = MediaQuery.sizeOf(context);
    final split =
        _data.current.count > 0 &&
        size.height < 480 &&
        size.width - MediaQuery.paddingOf(context).horizontal >= 720 &&
        MediaQuery.textScalerOf(context).scale(16) <= 19;
    final dashboard = LocalPage('Growth', [
      if (_data.hasTraining)
        ..._activity(split)
      else if (!pending)
        ..._firstStep(),
      if (pending || store.history.isNotEmpty)
        NextStep(
          summary: _data,
          compact: split || size.height < 650 || needsStack(context),
        ),
      if (_data.hasTraining ||
          _data.checks.entries.isNotEmpty ||
          _data.grammar.isNotEmpty)
        ..._skills(),
      ..._library(store),
    ], tab: true);
    if (!split) return dashboard;
    // Apply the notch insets once to the whole landscape, not to each pane.
    return SafeArea(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: dashboard),
          const VerticalDivider(width: 1),
          Expanded(child: HistoryPage(_data, embedded: true)),
        ],
      ),
    );
  }

  List<Widget> _firstStep() => [
    const Seedling(),
    Text(
      'Your first step',
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
    ),
    const Text(
      'Finish a practice activity to start your history.',
      textAlign: TextAlign.center,
    ),
    FilledButton(
      onPressed: () => openPage(context, const CoursePage()),
      child: const Text('Start a lesson'),
    ),
    if (_data.checks.entries.isEmpty)
      Choice(
        Icons.headphones,
        'Try a listening check',
        onTap: () => openPage(context, const CheckpointPage()),
      ),
  ];

  List<Widget> _activity(bool split) => [
    RangePicker(_days, _select),
    ActivityOverview(_data, _days, embedded: split),
    if (_data.current.count == 0)
      OutlinedButton(
        onPressed: () => _select(0),
        child: const Text('View all activity'),
      )
    else if (!split)
      Choice(
        Icons.history,
        'View history',
        onTap: () => openPage(context, HistoryPage(_data)),
      ),
  ];

  List<Widget> _skills() => [
    const Heading('Skill history · All time'),
    Choice(
      Icons.headphones,
      'Listening',
      detail: _data.checks.entries.isEmpty
          ? _data.listeningResult
          : _data.checks.result,
      onTap: () => openPage(context, const ListeningHistory()),
    ),
    Choice(
      Icons.fact_check_outlined,
      'Grammar checks',
      detail: _data.grammarResult,
      onTap: () => openPage(
        context,
        AttemptsPage('Grammar checks', _data.grammar, skill: true),
      ),
    ),
  ];

  List<Widget> _library(VocoStore store) {
    final confidence = _data.confidence;
    return [
      const Heading('Your library'),
      const SavedAudio(),
      Choice(
        Icons.bookmarks_outlined,
        'Saved words · ${store.savedCount}',
        onTap: () => openPage(context, const SavedWordsPage()),
      ),
      Choice(
        Icons.mood,
        'Confidence',
        detail: confidence == null
            ? 'Not rated'
            : '${confidence.confidence}/5 · ${shortDate(context, confidence.date)} · Self-rating',
      ),
    ];
  }

  void _select(int days) {
    PageStorage.maybeOf(
      context,
    )?.writeState(context, days, identifier: 'growth-range');
    setState(() {
      _days = days;
      _revision = -1;
    });
  }
}
