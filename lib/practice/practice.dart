import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/store.dart';
import '../shared/components.dart';
import '../shared/art.dart';
import '../language/language.dart' show GrammarPage, showLessonTip;
import '../language/model_reply.dart';
import 'curriculum.dart';
import 'practice_art.dart';
import 'mouth_art.dart';

import 'world_content.dart';

export 'curriculum.dart';

part 'course.dart';
part 'communication.dart';
part 'drills.dart';
part 'pace_guide.dart';
part 'mouth_guide.dart';
part 'workout.dart';
part 'world.dart';
part 'checkpoint.dart';
part 'world_state.dart';
part 'explore.dart';

enum _Area {
  studio('Studio', Icons.mic_rounded),
  arena('Arena', Icons.campaign_rounded),
  world('World', Icons.public_rounded),
  speak('Speak', Icons.bolt_rounded),
  connect('Connect', Icons.forum_rounded);

  const _Area(this.label, this.icon);
  final String label;
  final IconData icon;
}

extension on _Area {
  int get count => switch (this) {
    _Area.studio => studio.length,
    _Area.arena => arena.length,
    _Area.world => passages.length,
    _Area.speak => speak.length,
    _Area.connect => connect.length,
  };
}

typedef _Slot = (_Area, int);

String _item(_Slot slot) => '${slot.$1.name}-${slot.$2}';

String _title(_Slot slot) {
  final i = slot.$2;
  return switch (slot.$1) {
    _Area.studio => studio[i].$1,
    _Area.arena => arena[i].replaceAll(' / ', ' '),
    _Area.world => '${topics[passages[i].topic]} · ${regions[i % 4]}',
    _Area.speak => speak[i].$1,
    _Area.connect => connect[i].$1,
  };
}

Widget? activityFor(String item, {WorldMedia media = const WorldMedia()}) {
  final parts = item.split('-');
  if (parts.length != 2) return null;
  final i = int.tryParse(parts.last);
  if (i == null || i < 0) return null;
  if (parts.first == 'skill' && i < speakingSkills.length) return _SkillPage(i);
  if (parts.first == 'course' && i < lessons.length) return _LessonPage(i);
  for (final area in _Area.values) {
    if (area.name == parts.first && i < area.count) {
      return area == _Area.world
          ? _World((area, i), const {}, media: media)
          : _player((area, i));
    }
  }
  return null;
}

Widget _player(_Slot slot, [Map<String, String> changes = const {}]) =>
    slot.$1 == _Area.world ? _World(slot, changes) : _DrillPage(slot, changes);

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 360 ? 12 : 16,
          ),
          children: [
            const _PracticeHeader(),
            const SizedBox(height: 10),
            _PracticeLink(
              'Learn step by step',
              Art.chat,
              () => openStudy(context, const CoursePage()),
              highlight: true,
            ),
            const SizedBox(height: 12),
            _languageTiles(context),
            const SizedBox(height: 10),
            _PracticeLink(
              'Mouth movements',
              Art.speaker,
              () => openStudy(context, const _SoundLibrary()),
            ),
            const _Explore(),
            for (final area in _Area.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _PracticeLink(
                  area.label,
                  _artFor(area),
                  () => openStudy(
                    context,
                    area == _Area.world ? const WorldPage() : _Library(area),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _languageTiles(BuildContext context) {
    final sideBySide =
        MediaQuery.textScalerOf(context).scale(18) < 25 &&
        MediaQuery.sizeOf(context).width >= 320;
    final tiles = [
      _tile(context, 'Grammar Studio', butter, Art.notes, const GrammarPage()),
      _tile(
        context,
        'Speaking skills',
        mint,
        Art.partner,
        const CommunicationPage(),
      ),
    ];
    return sideBySide
        ? IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles.first),
                const SizedBox(width: 10),
                Expanded(child: tiles.last),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [tiles.first, const SizedBox(height: 10), tiles.last],
          );
  }

  Widget _tile(
    BuildContext context,
    String label,
    Color color,
    Art art,
    Widget page,
  ) => Material(
    color: paperColor(context, color),
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openStudy(context, page),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (VocoArt.fits(context))
              SizedBox(height: 68, width: 96, child: VocoArt(art, height: 68)),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
            ),
          ],
        ),
      ),
    ),
  );
}

Art _artFor(_Area area) => switch (area) {
  _Area.studio => Art.listener,
  _Area.arena => Art.headphones,
  _Area.world => Art.world,
  _Area.speak => Art.beach,
  _Area.connect => Art.cafe,
};

class _PracticeLink extends StatelessWidget {
  const _PracticeLink(
    this.label,
    this.art,
    this.onTap, {
    this.highlight = false,
  });
  final String label;
  final Art art;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: highlight ? paperColor(context, mint) : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: highlight
              ? Colors.transparent
              : theme.colorScheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              if (!highlight && VocoArt.fits(context))
                SizedBox(
                  width: 60,
                  height: 50,
                  child: VocoArt(art, height: 50),
                ),
              if (!highlight && VocoArt.fits(context))
                const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (highlight && VocoArt.fits(context))
                SizedBox(
                  width: 84,
                  height: 64,
                  child: VocoArt(art, height: 64),
                ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticeHeader extends StatelessWidget {
  const _PracticeHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final compact = MediaQuery.sizeOf(context).height < 480;
    final showAccent =
        !compact &&
        MediaQuery.sizeOf(context).width >= 340 &&
        MediaQuery.textScalerOf(context).scale(16) < 20;
    return Stack(
      children: [
        if (showAccent) ...[
          const Positioned(
            right: -28,
            top: 16,
            child: CircleAvatar(radius: 60, backgroundColor: Color(0xFFFFD345)),
          ),
          Positioned(
            right: -56,
            top: 38,
            child: CircleAvatar(radius: 62, backgroundColor: primary),
          ),
          Positioned(
            right: 12,
            top: 66,
            child: CircleAvatar(
              radius: 64,
              backgroundColor: theme.scaffoldBackgroundColor,
            ),
          ),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!compact)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(Icons.graphic_eq_rounded, color: primary, size: 32),
                  Text(
                    ' voco',
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
                    ),
                  ),
                ],
              ),
            Semantics(
              header: true,
              child: const Text(
                'Practice',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 34),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Library extends StatefulWidget {
  const _Library(this.area, {this.level});
  final int? level;
  final _Area area;
  @override
  State<_Library> createState() => _LibraryState();
}

class _LibraryState extends State<_Library> {
  late int? selected = widget.level;
  _Area get area => widget.area;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final isArena = area == _Area.arena;
    final suggestion = isArena ? _arenaLevel(store) : 0;
    final filter = selected ?? suggestion;
    final choices = List.generate(arenaCues.length, (i) => '${i + 1}');
    final attempted = store.history
        .where((row) => row.area == area.label)
        .map((row) => row.item)
        .toSet();
    return StudyPage(
      area.label,
      switch (area) {
        _Area.studio => 'Voice practice',
        _Area.arena => 'Tongue twisters',
        _Area.world => 'World conversations',
        _Area.speak => 'Quick response',
        _Area.connect => 'Listen & respond',
      },
      [
        if (area == _Area.studio)
          Text(
            'Voice foundations',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        if (isArena)
          Text(
            'Level ${filter + 1} · ${arenaCues[filter]}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        for (var i = 0; i < area.count; i++) ...[
          if (area == _Area.studio && i == voiceDrills.length)
            Text(
              'Mouth movements',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          if (area == _Area.studio && i == 12)
            Text(
              'Everyday expression',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          if (!isArena || i ~/ 5 == filter)
            StudyLink(
              _title((area, i)),
              () => openStudy(context, _player((area, i))),
              icon: attempted.contains(_item((area, i)))
                  ? Icons.check_circle_rounded
                  : area.icon,
              caption: attempted.contains(_item((area, i)))
                  ? 'Practice again'
                  : null,
            ),
        ],
      ],
      intro: [
        if (isArena)
          Note(Text(_arenaReason(store, suggestion)))
        else if (area == _Area.studio)
          const ArtPair(
            Art.speaker,
            child: Text(
              'Try one phrase at a time. Record a take, listen back and change one thing.',
            ),
          )
        else
          VocoArt(_artFor(area), height: 104),
        if (isArena)
          Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < choices.length; i++)
                ChoiceChip(
                  label: Text(choices[i]),
                  selected: i == filter,
                  showCheckmark: false,
                  selectedColor: paperColor(context, butter),
                  onSelected: (_) => setState(() => selected = i),
                ),
            ],
          ),
      ],
    );
  }
}

Map<int, Attempt> _arenaRatings(VocoStore store) {
  final latest = <int, Attempt>{};
  for (final attempt in store.history) {
    if (attempt.area != 'Arena' || attempt.rating == null) continue;
    final index = int.tryParse(attempt.item?.split('-').last ?? '');
    if (index != null && index >= 0 && index < arena.length) {
      latest.putIfAbsent(index, () => attempt);
    }
  }
  return latest;
}

String _arenaReason(VocoStore store, int level) {
  final initial = (_number(store, 'level', 1) - 1).clamp(
    0,
    arenaCues.length - 1,
  );
  final prefix = 'Suggested level ${level + 1}.';
  if (level == initial) {
    return '$prefix Based on your starting preference. Try two different phrases on separate days and mark each Comfortable when ready.';
  }
  final dates = <String, int>{};
  for (final entry in _arenaRatings(store).entries) {
    if (entry.key ~/ 5 == level - 1 && entry.value.rating == 'Comfortable') {
      dates.putIfAbsent(dateKey(entry.value.date), () => entry.key % 5 + 1);
    }
  }
  return '$prefix You marked phrases ${dates.values.take(2).join(' and ')} at level $level Comfortable on different days.';
}

int _arenaLevel(VocoStore store) {
  var level = (_number(store, 'level', 1) - 1).clamp(0, arenaCues.length - 1);
  final latest = _arenaRatings(store);
  while (level + 1 < arenaCues.length) {
    final dates = latest.entries
        .where((e) => e.key ~/ 5 == level && e.value.rating == 'Comfortable')
        .map((e) => dateKey(e.value.date))
        .toSet();
    if (dates.length < 2) break;
    level++;
  }
  return level;
}

/// Keep the tappable phrase prominent without fighting system text scaling.
double _phraseSize(BuildContext context, double preferred) {
  final size = MediaQuery.sizeOf(context);
  if (size.width < 360 ||
      size.height < 480 ||
      MediaQuery.textScalerOf(context).scale(16) > 20) {
    return 22;
  }
  return preferred;
}

class _Review extends StatefulWidget {
  const _Review(this.onFinish, this.label, {this.focusFirst = false});
  final bool focusFirst;
  final Future<bool> Function(String?, String?, int?) onFinish;
  final String label;
  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  String? rating, focus;
  int? confidence;
  bool busy = false;

  Future<void> _finish() async {
    if (busy) return;
    setState(() => busy = true);
    final ok = await widget.onFinish(rating, focus, confidence);
    if (!mounted) return;
    if (ok && ModalRoute.isCurrentOf(context) == true) {
      Navigator.pop(context);
    } else {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Reflection(rating, (v) => setState(() => rating = v)),
      if (!widget.focusFirst) _submit(),
      ExpansionTile(
        minTileHeight: 48,
        shape: const Border(),
        collapsedShape: const Border(),
        title: const Text('Focus & confidence'),
        tilePadding: EdgeInsets.zero,
        children: [
          Wrap(
            spacing: 6,
            children: [
              for (final f in ['Pauses', 'Clarity', 'Emphasis', 'Follow-up'])
                ChoiceChip(
                  label: Text(f),
                  selected: f == focus,
                  onSelected: (v) => setState(() => focus = v ? f : null),
                ),
            ],
          ),
          const Text('Confidence · 1 low to 5 high'),
          Wrap(
            spacing: 6,
            children: [
              for (var i = 1; i <= 5; i++)
                ChoiceChip(
                  showCheckmark: false,
                  label: Text('$i'),
                  selected: i == confidence,
                  onSelected: (v) => setState(() => confidence = v ? i : null),
                ),
            ],
          ),
        ],
      ),
      if (widget.focusFirst) _submit(),
    ],
  );

  Widget _submit() => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: FilledButton(
      onPressed: busy ? null : _finish,
      child: Text(widget.label),
    ),
  );
}
