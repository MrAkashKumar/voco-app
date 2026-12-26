part of 'practice.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key, this.minutes});
  final int? minutes;
  @override
  State<WorkoutPage> createState() => _WorkoutState();
}

class _WorkoutState extends State<WorkoutPage> {
  late VocoStore store;
  bool initialized = false, busy = false, outdated = false;
  int topic = 0, minutes = 15;
  late List<_Slot> plan;
  bool get active => store.get('workoutStep').isNotEmpty;
  int get step => _number(store, 'workoutStep');
  Set<int> get done => _done(store, 'workoutDone');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    store = VocoStore.of(context);
    if (initialized) return;
    initialized = true;
    topic = _number(
      store,
      active ? 'workoutTopic' : 'nextTopic',
    ).clamp(0, topics.length - 1);
    final requested = active
        ? _number(store, 'workoutMinutes', 15)
        : widget.minutes ?? _number(store, 'minutes', 15);
    minutes = requested == 5 ? 5 : 15;
    if (!active) {
      plan = _recipe();
      return;
    }
    final saved = _restore();
    outdated = saved == null;
    plan = saved ?? _recipe();
  }

  // An older content pack may reference a removed prompt. Never attach
  // already-earned credit to a replacement or index a retired slot.
  List<_Slot>? _restore() {
    final slots = <_Slot>[];
    for (final raw in store.get('workoutPlan').split(',')) {
      final parts = raw.split('-');
      if (parts.length != 2) return null;
      final area = _Area.values.where((a) => a.name == parts.first).firstOrNull;
      final id = int.tryParse(parts.last);
      if (area == null || id == null || id < 0 || id >= area.count) return null;
      slots.add((area, id));
    }
    if (slots.length != (minutes == 5 ? 2 : 5) ||
        step < 0 ||
        step > slots.length ||
        done.any((i) => i < 0 || i >= step)) {
      return null;
    }
    final expected = minutes == 5
        ? [_Area.world]
        : [_Area.studio, _Area.arena, _Area.world, _Area.studio];
    for (final (i, area) in expected.indexed) {
      if (slots[i].$1 != area) return null;
    }
    if (![_Area.speak, _Area.connect].contains(slots.last.$1)) return null;
    return slots;
  }

  Future<void> _fresh() async {
    if (busy) return;
    setState(() => busy = true);
    final ok = await store.setAll({
      'workoutStep': '',
      'workoutDone': '',
      'workoutPlan': '',
    });
    if (!mounted) return;
    setState(() {
      busy = false;
      if (ok) {
        outdated = false;
        plan = _recipe();
      }
    });
  }

  List<_Slot> _recipe() {
    final short = minutes == 5;
    final level = _arenaLevel(store);
    final last = store.history
        .where(
          (row) =>
              row.item == 'speak-${topic * 2}' || row.item == 'connect-$topic',
        )
        .firstOrNull;
    return [
      if (!short) ...[
        (_Area.studio, topic),
        (_Area.arena, level * 5 + topic % 5),
      ],
      (_Area.world, _choosePassage()),
      if (!short) (_Area.studio, 10 + topic % 2),
      last?.area == 'Speak' ? (_Area.connect, topic) : (_Area.speak, topic * 2),
    ];
  }

  /// Unseen passages first, then the least practiced region and the
  /// longest interval since the last attempt. Keep editorial order for ties.
  int _choosePassage() {
    final visits = List.filled(regions.length, 0);
    final latest = <int, int>{};
    for (final (offset, attempt) in store.history.indexed) {
      if (attempt.area != 'World') continue;
      final index = int.tryParse(attempt.item?.split('-').last ?? '');
      if (index == null || index < 0 || index >= passages.length) continue;
      visits[index % regions.length]++;
      latest.putIfAbsent(index, () => offset);
    }
    final choices = [
      for (var i = 0; i < passages.length; i++)
        if (passages[i].topic == topic) i,
    ];
    choices.sort((a, b) {
      if (latest.containsKey(a) != latest.containsKey(b)) {
        return latest.containsKey(a) ? 1 : -1;
      }
      final region = visits[a % regions.length].compareTo(
        visits[b % regions.length],
      );
      if (region != 0) return region;
      final recency = (latest[b] ?? 0).compareTo(latest[a] ?? 0);
      return recency != 0 ? recency : a.compareTo(b);
    });
    return choices.first;
  }

  Map<String, String> _settings() => {
    'workoutMinutes': '$minutes',
    'workoutTopic': '$topic',
    'workoutPlan': plan.map(_item).join(','),
  };

  Future<void> _start() async {
    if (busy) return;
    setState(() => busy = true);
    final ok = await store.setAll({
      ..._settings(),
      'workoutStep': '0',
      'workoutDone': '',
    });
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) _launch(0);
  }

  void _launch(int i) {
    if (busy) return;
    final completed = done..add(i);
    final next = i == step ? step + 1 : step;
    openStudy(
      context,
      _player(plan[i], {
        'workoutDone': completed.join(','),
        'workoutStep': '$next',
      }),
    );
  }

  Future<void> _swap(int i) async {
    if (busy) return;
    final slot = plan[i];
    plan[i] = switch (slot.$1) {
      _Area.speak => (_Area.connect, topic),
      _Area.connect => (_Area.speak, topic * 2),
      _Area.world => (_Area.world, _nextPassage(slot.$2)),
      _Area.arena => (_Area.arena, slot.$2 ~/ 5 * 5 + (slot.$2 + 1) % 5),
      _Area.studio => (
        _Area.studio,
        slot.$2 >= 10 ? 21 - slot.$2 : (slot.$2 + 1) % 10,
      ),
    };
    if (active) {
      setState(() => busy = true);
      final ok = await store.setAll(_settings());
      if (!mounted) return;
      if (!ok) plan[i] = slot;
    }
    setState(() => busy = false);
  }

  int _nextPassage(int index) {
    var next = (index + 1) % passages.length;
    while (passages[next].topic != topic) {
      next = (next + 1) % passages.length;
    }
    return next;
  }

  Future<bool> _end(String? rating, String? focus, int? confidence) async {
    if (busy) return false;
    setState(() => busy = true);
    final ok = await store.setAll({
      'workoutStep': '',
      'workoutDone': '',
      'workoutPlan': '',
      'nextTopic': done.isEmpty ? '$topic' : '${(topic + 1) % topics.length}',
      if (done.isNotEmpty) ...{
        'lastWorkout': '${done.length}/${plan.length}',
        'lastWorkoutRating': rating ?? '',
        'lastWorkoutFocus': focus ?? '',
        'lastWorkoutConfidence': confidence?.toString() ?? '',
      },
    });
    if (!ok && mounted) setState(() => busy = false);
    return ok;
  }

  bool get reviewing => active && step == plan.length;

  String _previousReview() {
    final details = [
      'Last workout · ${store.get('lastWorkout')} complete',
      if (store.get('lastWorkoutRating').isNotEmpty)
        store.get('lastWorkoutRating'),
      if (store.get('lastWorkoutFocus').isNotEmpty)
        'Focus on ${store.get('lastWorkoutFocus').toLowerCase()}',
      if (store.get('lastWorkoutConfidence').isNotEmpty)
        'Confidence ${store.get('lastWorkoutConfidence')}/5',
    ];
    return details.join(' · ');
  }

  @override
  Widget build(BuildContext context) => outdated
      ? StudyPage('Today', 'Refresh your workout', [
          const Note(
            Text(
              'An exercise in your saved plan is unavailable. Your completed activities stay in Growth.',
            ),
          ),
          FilledButton(
            onPressed: busy ? null : _fresh,
            child: const Text('Choose a new workout'),
          ),
        ])
      : StudyPage(
          'Today',
          reviewing
              ? (done.length == plan.length ? 'Nice work!' : 'Workout recap')
              : 'Daily workout',
          [
            if (reviewing) ..._recap(),
            if (reviewing)
              Text(
                'Practice again',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            for (var i = 0; i < plan.length; i++) _row(i),
            if (!reviewing) ..._actions(),
          ],
          key: ValueKey(reviewing),
          intro: [
            if (!active) ..._setup(),
            Text(
              '${topics[topic]} · $minutes min',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (!active)
              const Text('Go at your own pace. Take a break at any time.'),
            if (active && step < plan.length)
              Text(
                'Activity ${step + 1} of ${plan.length} · ${_purpose(step)}',
              ),
            if (active && !reviewing) _StepTrack(step + 1, plan.length),
          ],
        );

  List<Widget> _setup() => [
    if (store.get('lastWorkout').isNotEmpty) Note(Text(_previousReview())),
    Wrap(
      spacing: 8,
      children: [
        for (final value in [5, 15])
          ChoiceChip(
            label: Text('$value min'),
            selected: minutes == value,
            onSelected: (_) => setState(() {
              minutes = value;
              plan = _recipe();
            }),
          ),
      ],
    ),
    Wrap(
      spacing: 6,
      children: [
        for (var i = 0; i < topics.length; i++)
          ChoiceChip(
            label: Text(topics[i]),
            selected: i == topic,
            selectedColor: paperColor(context, butter),
            onSelected: (_) => setState(() {
              topic = i;
              plan = _recipe();
            }),
          ),
      ],
    ),
  ];

  String _purpose(int i) => switch (plan[i].$1) {
    _Area.world => 'Listening',
    _Area.studio => i == 0 ? 'Warm up' : 'Expression',
    _Area.arena => 'Tongue twister',
    _Area.speak => 'Speak',
    _Area.connect => 'Connect',
  };

  String _detail(_Slot slot) {
    final title = _title(slot);
    if (slot.$1 == _Area.world &&
        store.history.any((row) => row.item == _item(slot))) {
      return '$title · Previously practiced';
    }
    return title;
  }

  Widget _activityLink(_Slot slot, bool illustrated, Widget link) {
    if (!illustrated || !VocoArt.fits(context)) return link;
    return Row(
      children: [
        SizedBox(width: 62, child: VocoArt(_artFor(slot.$1), height: 62)),
        const SizedBox(width: 8),
        Expanded(child: link),
      ],
    );
  }

  Widget _row(int i) {
    final slot = plan[i];
    final complete = done.contains(i);
    final current = i == step;
    final duration = minutes == 5 ? 2 : const [2, 2, 3, 2, 3][i];
    final caption = complete
        ? 'Complete'
        : i < step
        ? 'Skipped'
        : '$duration min';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (active && (complete || i <= step))
          _activityLink(
            slot,
            current && !complete,
            StudyLink(
              '${_purpose(i)} · $caption',
              () => _launch(i),
              icon: complete ? Icons.check_circle_rounded : slot.$1.icon,
              caption: complete ? null : _detail(slot),
              highlight: current,
            ),
          )
        else
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                child: FittedBox(child: Text('${i + 1}')),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_purpose(i)} · $caption',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (!active) Text(_detail(slot)),
                  ],
                ),
              ),
            ],
          ),
        if (!active || (current && !complete))
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _swap(i),
              child: Text(
                slot.$1 == _Area.speak || slot.$1 == _Area.connect
                    ? 'Switch response'
                    : 'Change exercise',
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _actions() => [
    Text(
      minutes == 5
          ? 'Review & recap · 1 min'
          : 'Compare or retry · 2 min\nReflect · 1 min',
    ),
    FilledButton(
      onPressed: busy
          ? null
          : active
          ? () => _launch(step)
          : _start,
      child: Text(active ? 'Start ${plan[step].$1.label}' : 'Start workout'),
    ),
    if (active) ...[
      OutlinedButton(
        onPressed: busy ? null : () => store.set('workoutStep', '${step + 1}'),
        child: const Text('Skip this step'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Pause workout'),
      ),
      TextButton(
        onPressed: busy
            ? null
            : () => store.set('workoutStep', '${plan.length}'),
        child: const Text('End early & review'),
      ),
    ],
  ];

  List<Widget> _recap() => [
    Note(
      ArtPair(
        done.length == plan.length ? Art.trophy : Art.sprout,
        height: 80,
        child: Text(
          '${done.length} of ${plan.length} activities complete',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      color: butter,
    ),
    if (done.isNotEmpty)
      const Text('Did you name the key detail and leave room for a reply?')
    else
      const Text('No practice credit yet. Pick a step below to try it.'),
    if (done.isNotEmpty)
      _Review(_end, 'Finish workout')
    else
      FilledButton(
        onPressed: busy
            ? null
            : () async {
                final ok = await _end(null, null, null);
                if (mounted && ok) Navigator.pop(context);
              },
        child: const Text('Finish workout'),
      ),
    if (done.contains(plan.length - 1)) ...[
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          OutlinedButton.icon(
            label: const Text('Compare saved takes'),
            onPressed: () =>
                openStudy(context, TakesPage(prompt: _title(plan.last))),
            icon: const Icon(Icons.headphones_rounded),
          ),
          OutlinedButton(
            onPressed: busy ? null : () => _launch(plan.length - 1),
            child: const Text('Retry my reply'),
          ),
        ],
      ),
    ],
  ];
}
