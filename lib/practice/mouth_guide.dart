part of 'practice.dart';

class _SoundLibrary extends StatelessWidget {
  const _SoundLibrary();
  @override
  Widget build(BuildContext context) => StudyPage(
    'Studio',
    'Mouth movements',
    [
      for (final (index, sound) in soundLessons.indexed)
        StudyLink(
          sound.title,
          () => openStudy(
            context,
            _player((_Area.studio, voiceDrills.length + index)),
          ),
          number: index + 1,
          caption: sound.words.replaceAll(' / ', ' · '),
        ),
    ],
    intro: [
      const Text(
        'Pick a sound. Watch the lips and tongue, then try the words aloud.',
      ),
    ],
  );
}

class _MouthGuide extends StatefulWidget {
  const _MouthGuide(this.sound);
  final SoundLesson sound;
  @override
  State<_MouthGuide> createState() => _MouthGuideState();
}

class _MouthGuideState extends State<_MouthGuide>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(vsync: this, upperBound: 2);
  int step = 0;
  bool get reduced => MediaQuery.disableAnimationsOf(context);
  SoundLesson get sound => widget.sound;

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  void _show(int next) {
    setState(() => step = next);
    if (reduced) {
      motion.value = next.toDouble();
      return;
    }
    motion.animateTo(
      next.toDouble(),
      duration: const Duration(milliseconds: 780),
      curve: Curves.easeInOut,
    );
  }

  void _replay() {
    motion.value = (step - 1).toDouble();
    _show(step);
  }

  @override
  Widget build(BuildContext context) {
    final instruction = switch (step) {
      0 =>
        'Relax your jaw and part your lips. The yellow dot marks the tongue tip.',
      1 => sound.form,
      _ => sound.release,
    };
    return Note(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Step ${step + 1} of 3 · ${['Get ready', 'Shape the sound', 'Say the word'][step]}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: AspectRatio(
                aspectRatio: 320 / 140,
                child: RepaintBoundary(
                  child: CustomPaint(painter: MouthArt(sound.shape, motion)),
                ),
              ),
            ),
          ),
          const Row(
            children: [
              Expanded(child: Text('Lips', textAlign: TextAlign.center)),
              Expanded(child: Text('Side view', textAlign: TextAlign.center)),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(liveRegion: true, child: Text(instruction)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => _show((step + 1) % 3),
                child: Text(step == 2 ? 'Start again' : 'Next step'),
              ),
              if (step > 0 && !reduced)
                IconButton.outlined(
                  tooltip: 'Replay movement',
                  onPressed: _replay,
                  icon: const Icon(Icons.replay_rounded),
                ),
              if (hasClip(sound.example))
                ValueListenableBuilder<PlayingClip?>(
                  valueListenable: activeClip,
                  builder: (context, active, _) {
                    final playing =
                        active ==
                        (text: sound.example, slow: false, repeat: false);
                    return OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: playing
                          ? stopClip
                          : () => playClip(context, sound.example),
                      icon: Icon(
                        playing ? Icons.stop_circle : Icons.volume_up_rounded,
                      ),
                      label: Text(playing ? 'Stop' : 'Hear “${sound.example}”'),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
