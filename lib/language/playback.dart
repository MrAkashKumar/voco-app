import 'package:material_ui/material_ui.dart';

import '../audio.dart';

/// Each action uses the same offline player. Replaying a selection never
/// changes the learner's answer or submits another attempt.
class Playback extends StatelessWidget {
  const Playback(
    this.text, {
    super.key,
    this.label = 'Normal',
    this.slow = false,
    this.onNormal,
  });
  final String text, label;
  final bool slow;
  final VoidCallback? onNormal;

  @override
  Widget build(BuildContext context) {
    if (!hasClip(text)) {
      return const Text('Text practice · No recording in this edition.');
    }
    return ValueListenableBuilder<PlayingClip?>(
      valueListenable: activeClip,
      builder: (context, active, _) {
        final normal = active == (text: text, slow: false, repeat: false);
        final slower = active == (text: text, slow: true, repeat: false);
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _control(
              context,
              normal ? 'Stop' : label,
              normal ? Icons.stop_circle : Icons.volume_up_rounded,
              normal ? stopClip : onNormal ?? () => playClip(context, text),
            ),
            _control(
              context,
              slower ? 'Stop' : 'Slow 0.75×',
              slower ? Icons.stop_circle : Icons.slow_motion_video_rounded,
              slower ? stopClip : () => playClip(context, text, slow: true),
            ),
            ListenButton(text: text, repeat: true, slow: slow),
          ],
        );
      },
    );
  }

  Widget _control(
    BuildContext context,
    String name,
    IconData icon,
    VoidCallback action,
  ) => TextButton.icon(
    style: TextButton.styleFrom(
      backgroundColor: Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      textStyle: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    onPressed: action,
    icon: Icon(icon, size: 20),
    label: Text(name),
  );
}
