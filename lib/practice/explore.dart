part of 'practice.dart';

/// Open a focused collection without editing the learner’s course level or
/// replacing a paused workout.
class _Explore extends StatelessWidget {
  const _Explore();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      spacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Explore',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        Wrap(
          spacing: 6,
          children: [
            _menu(
              context,
              'Level',
              'Arena level',
              List.generate(arenaCues.length, (i) => 'Level ${i + 1}'),
              (i) => _Library(_Area.arena, level: i),
            ),
            _menu(
              context,
              'Topic',
              'Conversation topic',
              topics,
              (i) => _TopicPage(i),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _menu(
    BuildContext context,
    String label,
    String heading,
    List<String> options,
    Widget Function(int) page,
  ) => PopupMenuButton<int>(
    tooltip: heading,
    position: PopupMenuPosition.under,
    onSelected: (i) => openStudy(context, page(i)),
    itemBuilder: (_) => [
      PopupMenuItem<int>(enabled: false, child: Text(heading)),
      for (final (i, option) in options.indexed)
        PopupMenuItem<int>(value: i, child: Text(option)),
    ],
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        widthFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const Icon(Icons.expand_more_rounded, size: 20),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _TopicPage extends StatelessWidget {
  const _TopicPage(this.topic);
  final int topic;

  @override
  Widget build(BuildContext context) => StudyPage('Practice', topics[topic], [
    for (final entry in [
      for (final (i, passage) in passages.indexed)
        if (passage.topic == topic) (_Area.world, i),
      for (final i in [topic * 2, topic * 2 + 1]) (_Area.speak, i),
      (_Area.connect, topic),
      if (topic == 0) (_Area.connect, 7),
    ])
      StudyLink(
        _title(entry),
        () => openStudy(context, _player(entry)),
        caption: entry.$1.label,
        icon: entry.$1.icon,
      ),
  ]);
}
