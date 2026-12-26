part of 'practice.dart';

/// A silent, learner-controlled rhythm cue, independent of audio speed.
class _PaceGuide extends StatefulWidget {
  const _PaceGuide(this.phrase);
  final String phrase;
  @override
  State<_PaceGuide> createState() => _PaceGuideState();
}

class _PaceGuideState extends State<_PaceGuide> {
  late final groups = widget.phrase.split(' / ');
  int index = -1;
  Timer? timer;
  bool get running => timer != null;
  bool get last => index == groups.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !(ModalRoute.isCurrentOf(context) ?? true)) {
      _pause();
    }
  }

  void _pause() {
    timer?.cancel();
    timer = null;
  }

  void _advance() {
    _pause();
    index = last ? -1 : index + 1;
  }

  void _run() {
    if (index < 0) index = 0;
    final words = groups[index].split(' ').length;
    timer = Timer(Duration(milliseconds: 850 + words * 550), () {
      setState(() {
        _advance();
        if (index >= 0) _run();
      });
    });
  }

  @override
  void dispose() {
    _pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final manual = MediaQuery.disableAnimationsOf(context);
    final label = index < 0
        ? 'Practice in chunks'
        : manual
        ? (last ? 'Finish guide' : 'Next phrase')
        : running
        ? 'Pause guide'
        : 'Resume guide';
    return Note(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (index >= 0) ...[
            Text(
              'Say it aloud · ${index + 1} of ${groups.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < groups.length; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: manual ? 0 : 280),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 7,
                      decoration: BoxDecoration(
                        color: i <= index
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ArtPair(
              [Art.speaker, Art.partner, Art.coach][index % 3],
              height: 80,
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: manual ? 0 : 200),
                child: Text(
                  groups[index],
                  key: ValueKey(index),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ] else
            const Text('Follow the guide. Say one short phrase at a time.'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                icon: Icon(
                  manual
                      ? Icons.arrow_forward_rounded
                      : running
                      ? Icons.pause
                      : Icons.play_arrow_rounded,
                ),
                label: Text(label),
                onPressed: () {
                  unawaited(stopClip());
                  setState(
                    manual
                        ? _advance
                        : running
                        ? _pause
                        : _run,
                  );
                },
              ),
              if (index >= 0)
                TextButton(
                  onPressed: () => setState(() {
                    _pause();
                    index = -1;
                  }),
                  child: const Text('Close guide'),
                ),
            ],
          ),
        ],
      ),
      color: butter,
    );
  }
}
