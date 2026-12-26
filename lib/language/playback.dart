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
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      _control(
        context,
        label,
        Icons.volume_up_rounded,
        onNormal ?? () => playClip(context, text),
      ),
      _control(
        context,
        'Slow 0.75×',
        Icons.slow_motion_video_rounded,
        () => playClip(context, text, slow: true),
      ),
      ValueListenableBuilder<String?>(
        valueListenable: activeClip,
        builder: (context, active, control) => DecoratedBox(
          decoration: BoxDecoration(
            color: active == text
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                foregroundColor: active == text
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            child: control!,
          ),
        ),
        child: ListenButton(text: text, repeat: true, slow: slow),
      ),
    ],
  );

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
