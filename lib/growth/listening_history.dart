import 'package:material_ui/material_ui.dart';

import '../practice/practice.dart';
import 'history.dart';
import 'summary.dart';
import '../data/store.dart';
import '../shared/art.dart';
import '../shared/widgets.dart';

class ListeningHistory extends StatefulWidget {
  const ListeningHistory({super.key});
  @override
  State<ListeningHistory> createState() => _ListeningHistoryState();
}

class _ListeningHistoryState extends State<ListeningHistory> {
  late Summary data;
  int revision = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = VocoStore.of(context);
    if (revision == store.revision) return;
    revision = store.revision;
    data = Summary(store.history, today: DateTime.now(), days: 0);
  }

  @override
  Widget build(BuildContext context) {
    final checks = data.checks;
    final matched = checks.comparable;
    return LocalPage('Listening progress', [
      const VocoArt(Art.headphones, height: 162),
      const Heading('All time · Matched checks'),
      if (matched.isEmpty)
        const Panel([
          Heading('No matched results yet'),
          Text(
            'A fresh check needs four new clips and eight answers in one sitting without help.',
          ),
        ])
      else ...[
        for (final row in matched)
          Choice(
            Icons.assignment_turned_in_outlined,
            '${shortDate(context, row.date)} · Form ${row.item!.split("-")[1].toUpperCase()}',
            detail: '${row.score}/8 correct · First listen',
          ),
        if (matched.length == 2)
          Panel([
            Heading(checks.change),
            const Text(
              'Both checks were completed without help in the same edition.',
            ),
          ], gold: true)
        else
          const Text(
            'A comparison needs the other fresh form from the same edition.',
          ),
      ],
      if (checks.entries.length > matched.length)
        const Text(
          'Assisted, interrupted, preview and repeated checks stay out of this comparison.',
        ),
      OutlinedButton.icon(
        onPressed: () => openPage(context, const CheckpointPage()),
        icon: const Icon(Icons.headphones),
        label: Text(
          checks.entries.isEmpty
              ? 'Explore listening checks'
              : 'View checks and answers',
        ),
      ),
      const Heading('World practice'),
      const Text('Training results are separate from matched checks.'),
      if (data.listening.isNotEmpty)
        Choice(
          Icons.history,
          'Listening practice',
          detail: data.listeningResult,
          onTap: () => openPage(
            context,
            AttemptsPage('Listening practice', data.listening, skill: true),
          ),
        ),
      FilledButton.icon(
        icon: const Icon(Icons.play_arrow_rounded),
        onPressed: () => openPage(context, const WorldPage()),
        label: const Text('Practice listening'),
      ),
    ]);
  }
}
