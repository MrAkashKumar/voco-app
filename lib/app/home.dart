import '../shared/art.dart';
import "../audio.dart" show hasClip;
import "../practice/world_content.dart" show passages;
import 'package:material_ui/material_ui.dart';
import '../growth/growth.dart';
import '../settings/settings.dart';
import '../data/store.dart';
import '../shared/components.dart';
import '../language/language.dart';
import '../practice/practice.dart';

class _Sheet extends StatelessWidget {
  const _Sheet(this.children, {this.page});
  final String? page;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: page == 'welcome' || page == 'preferences'
            ? LayoutBuilder(
                builder: (context, bounds) => SingleChildScrollView(
                  key: ValueKey(page),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: bounds.maxHeight),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: bounds.maxWidth < 360 ? 14 : 20,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final child in children)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: child,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : ListView(
                key: ValueKey(page),
                padding: EdgeInsets.all(
                  MediaQuery.sizeOf(context).width < 360 ? 12 : 20,
                ),
                children: [
                  for (final child in children)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: child,
                    ),
                ],
              ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: 'Voco',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: color, size: 34),
            Text(
              ' voco',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: -1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Text _heading(String value, [double size = 32]) => Text(
  value,
  style: TextStyle(
    fontSize: size,
    height: 1.08,
    fontWeight: FontWeight.w900,
    letterSpacing: -.7,
  ),
);

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  bool setup = false;
  int goal = 0, level = 1, minutes = 15;

  void _finish({bool skip = false}) {
    VocoStore.of(context).setAll({
      'goal': practiceGoals[skip ? 0 : goal],
      'level': skip ? '1' : '$level',
      'minutes': skip ? '15' : '$minutes',
      'onboarded': 'yes',
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !setup,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) setState(() => setup = false);
    },
    child: Scaffold(
      body: _Sheet([
        Row(
          children: [
            if (setup)
              BackButton(onPressed: () => setState(() => setup = false))
            else
              const Expanded(child: _Brand()),
            if (setup) const Spacer(),
            TextButton(
              onPressed: () => _finish(skip: true),
              child: const Text('Skip'),
            ),
          ],
        ),
        if (setup)
          ..._preferences()
        else ...[
          if (VocoArt.fits(context))
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/welcome.jpg',
                excludeFromSemantics: true,
              ),
            ),
          _heading(
            'Speak with confidence.',
            MediaQuery.sizeOf(context).width < 360 ? 37 : 48,
          ),
          const Text(
            'Practice real conversations, one step at a time.',
            style: TextStyle(fontSize: 21, height: 1.25),
          ),
          const Row(
            children: [
              Icon(Icons.verified_user_outlined),
              SizedBox(width: 8),
              Expanded(child: Text('Works offline. No account needed.')),
            ],
          ),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.arrow_forward_rounded),
          iconAlignment: IconAlignment.end,
          onPressed: setup
              ? () => _finish()
              : () => setState(() => setup = true),
          label: Text(setup ? 'Continue' : 'Get started'),
        ),
      ], page: setup ? 'preferences' : 'welcome'),
    ),
  );

  List<Widget> _preferences() => [
    CornerAccent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(right: VocoArt.fits(context) ? 52 : 0),
            child: _heading('Make it yours', 36),
          ),
          const Marker(),
        ],
      ),
    ),
    _heading('What’s your goal?', 21),
    for (final (i, title) in practiceGoals.indexed)
      Material(
        color: i == goal
            ? paperColor(context, mint)
            : Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: i == goal
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          leading: Icon(
            [Icons.forum_outlined, Icons.work_outline, Icons.graphic_eq][i],
          ),
          trailing: Icon(
            i == goal ? Icons.radio_button_checked : Icons.radio_button_off,
          ),
          selected: i == goal,
          onTap: () => setState(() => goal = i),
        ),
      ),
    _heading('Starting level', 21),
    Wrap(
      spacing: 6,
      children: [
        for (final (n, label) in [
          (1, 'Beginner'),
          (3, 'Intermediate'),
          (5, 'Advanced'),
        ])
          ChoiceChip(
            label: Text(label),
            selected: level == n,
            onSelected: (_) => setState(() => level = n),
          ),
      ],
    ),
    _heading('Daily practice', 21),
    LayoutBuilder(
      builder: (context, box) {
        final single =
            box.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(16) > 20;
        return Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            for (final n in [5, 15])
              SizedBox(
                width: single ? box.maxWidth : (box.maxWidth - 10) / 2,
                child: Material(
                  color: n == minutes
                      ? paperColor(context, mint)
                      : Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: n == minutes
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    title: Text(
                      '$n min',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(n == 5 ? 'Quick' : 'Full'),
                    selected: n == minutes,
                    trailing: Icon(
                      n == minutes
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    onTap: () => setState(() => minutes = n),
                  ),
                ),
              ),
          ],
        );
      },
    ),
    const Row(
      children: [
        Icon(Icons.phone_iphone_outlined, size: 20),
        SizedBox(width: 8),
        Expanded(child: Text('Your progress stays on this device.')),
      ],
    ),
  ];
}

class Today extends StatelessWidget {
  const Today({super.key});
  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final active = store.get('workoutStep').isNotEmpty;
    return _Sheet([
      const _Brand(),
      _heading(
        'Ready to practice?',
        MediaQuery.sizeOf(context).width < 360 ? 28 : 35,
      ),
      _lesson(context, store),
      _heading('Daily workout', 23),
      if (active)
        StudyLink(
          'Resume ${store.get('workoutMinutes')} min workout',
          () => openStudy(context, const WorkoutPage()),
          highlight: true,
          icon: Icons.play_arrow,
        )
      else
        _workouts(context),
      StudyLink(
        'Find a word or phrase',
        () => openStudy(context, const DictionaryPage()),
        icon: Icons.search,
      ),
      StudyLink(
        "Practice grammar",
        () => openStudy(context, const GrammarPage()),
        icon: Icons.auto_stories_outlined,
      ),
      if (store.savedCount > 0)
        StudyLink(
          'Review saved words (${store.savedCount})',
          () => openStudy(context, const DictionaryPage(saved: true)),
          icon: Icons.bookmark_outline,
        ),
      StudyLink(
        'World listening',
        () => openStudy(context, const WorldPage()),
        icon: Icons.headphones_rounded,
        caption: hasClip(passages.first.transcript)
            ? 'Listen and answer two questions'
            : 'Read a transcript and answer two questions',
      ),
      if (store.history.isNotEmpty) const NextStep(),
    ]);
  }

  Widget _workouts(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow =
          box.maxWidth < 310 || MediaQuery.textScalerOf(context).scale(16) > 20;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final n in [5, 15])
            SizedBox(
              width: narrow ? box.maxWidth : (box.maxWidth - 10) / 2,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: n == 5 ? butter : mint,
                  foregroundColor: ink,
                ),
                onPressed: () => openStudy(context, WorkoutPage(minutes: n)),
                icon: Icon(
                  n == 5 ? Icons.bolt : Icons.timer_outlined,
                  size: 30,
                  color: n == 5
                      ? const Color(0xff935100)
                      : const Color(0xff00695d),
                ),
                label: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$n min'),
                    Text(
                      n == 5 ? 'Quick' : 'Full',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _lesson(BuildContext context, VocoStore store) {
    final stage = int.tryParse(store.get('level')) ?? 1;
    final index = (int.tryParse(store.get('courseIndex')) ?? (stage - 1) * 2)
        .clamp(0, 11);
    final done = store
        .get('courseDone')
        .split(',')
        .where((s) => s.isNotEmpty)
        .toSet();
    final first = done.isEmpty && store.get('courseStep', '0') == '0';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: paperColor(context, mint),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (first &&
              VocoArt.fits(context) &&
              MediaQuery.sizeOf(context).height > 740)
            const VocoArt(Art.chat, height: 168),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: paperColor(context, butter),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Text(
                            'LESSON ${index + 1} OF 12',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _heading(
                      index == 4
                          ? 'Ask for clarification'
                          : lessons[index].title,
                      26,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        children: [
                          for (var i = 0; i < 12; i++)
                            Expanded(
                              child: Container(
                                height: 6,
                                margin: const EdgeInsets.only(right: 3),
                                decoration: BoxDecoration(
                                  color: done.contains('$i')
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(
                                          context,
                                        ).colorScheme.outlineVariant,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if ((!first || MediaQuery.sizeOf(context).height <= 740) &&
                  MediaQuery.sizeOf(context).width >= 360 &&
                  MediaQuery.sizeOf(context).height >= 480 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 19)
                Image.asset(
                  "assets/listener.png",
                  width: MediaQuery.sizeOf(context).width >= 400 ? 140 : 112,
                  height: 156,
                  excludeFromSemantics: true,
                ),
            ],
          ),
          FilledButton.icon(
            icon: const Icon(Icons.arrow_forward_rounded),
            iconAlignment: IconAlignment.end,
            onPressed: () => openStudy(context, activityFor('course-$index')!),
            label: Text(
              done.contains('$index')
                  ? 'Review lesson'
                  : store.get('courseStep', '0') == '0'
                  ? 'Start lesson'
                  : 'Continue lesson',
            ),
          ),
        ],
      ),
    );
  }
}
