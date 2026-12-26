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
            ? _onboarding(context)
            : ListView(
                key: ValueKey(page),
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width < 360 ? 12 : 16,
                  vertical: 8,
                ),
                children: [
                  for (final child in children)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: child,
                    ),
                ],
              ),
      ),
    ),
  );

  Widget _onboarding(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 680;
    final pinAction =
        page == 'welcome' &&
        size.height >= 480 &&
        MediaQuery.textScalerOf(context).scale(16) <= 20;
    final content = pinAction ? children.take(children.length - 1) : children;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: size.width < 360 ? 14 : 20,
        vertical: compact ? 6 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, bounds) => SingleChildScrollView(
                key: ValueKey(page),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: bounds.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final child in content)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: compact ? 2 : 5,
                          ),
                          child: child,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (pinAction) ...[SizedBox(height: compact ? 6 : 16), children.last],
        ],
      ),
    );
  }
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
              const Flexible(child: _Brand()),
            const Spacer(),
            TextButton(
              onPressed: () => _finish(skip: true),
              child: const Text('Skip'),
            ),
          ],
        ),
        if (setup)
          ..._preferences()
        else ...[
          LayoutBuilder(
            builder: (context, bounds) {
              final height = MediaQuery.sizeOf(context).height;
              if (height >= 680) {
                return ConversationArt(ratio: height > 780 ? 1.22 : 1.55);
              }
              // Leave room for the action, system bars and preview banner.
              final imageHeight = (height - 438).clamp(96.0, 190.0);
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: imageHeight * 2.15),
                  child: ConversationArt(
                    ratio: (bounds.maxWidth / imageHeight).clamp(1.55, 2.15),
                  ),
                ),
              );
            },
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(
                'Speak with confidence.',
                MediaQuery.sizeOf(context).height < 680
                    ? 36
                    : MediaQuery.sizeOf(context).width < 360
                    ? 38
                    : 52,
              ),
              const Marker(),
            ],
          ),
          Text(
            'Practice real conversations, one step at a time.',
            style: TextStyle(
              fontSize: MediaQuery.sizeOf(context).height < 680 ? 18 : 21,
              height: 1.25,
            ),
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
    LayoutBuilder(
      builder: (context, box) {
        final stacked =
            box.maxWidth < 334 ||
            MediaQuery.textScalerOf(context).scale(14) > 15;
        return SegmentedButton<int>(
          direction: stacked ? Axis.vertical : Axis.horizontal,
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            selectedBackgroundColor: paperColor(context, mint),
            selectedForegroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          segments: const [
            ButtonSegment(value: 1, label: Text('Beginner')),
            ButtonSegment(value: 3, label: Text('Intermediate')),
            ButtonSegment(value: 5, label: Text('Advanced')),
          ],
          selected: {level},
          onSelectionChanged: (selection) =>
              setState(() => level = selection.single),
        );
      },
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
    final newLearner =
        store.history.isEmpty &&
        store.get('courseDone').isEmpty &&
        store.get('courseStep', '0') == '0' &&
        !active;
    return _Sheet([
      const _Brand(),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(
            newLearner ? 'Start speaking' : 'Ready to practice?',
            MediaQuery.sizeOf(context).width < 360 ? 28 : 37,
          ),
          if (newLearner) const Marker(),
        ],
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
        'Communication skills',
        () => openStudy(context, const CommunicationPage()),
        caption: skillProgress(store),
        icon: Icons.forum_rounded,
        highlight: true,
      ),
      if (store.savedCount > 0)
        StudyLink(
          'Review saved words (${store.savedCount})',
          () => openStudy(context, const SavedWordsPage()),
          icon: Icons.bookmark_outline,
        ),
      StudyLink(
        'Practice grammar',
        () => openStudy(context, const GrammarPage()),
        icon: Icons.auto_stories_outlined,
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
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ConversationArt(ratio: 1.96),
            ),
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
                      padding: const EdgeInsets.symmetric(vertical: 13),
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
                  width: MediaQuery.sizeOf(context).width >= 400 ? 144 : 110,
                  height: 150,
                  alignment: Alignment.bottomRight,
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
