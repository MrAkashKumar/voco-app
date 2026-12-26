part of 'audio.dart';

// A monotonically increasing request ID prevents a slow load from playing
// after a later word was tapped, a route closed or the app went to sleep.
int _generation = 0;
AudioPlayer? _player;
final _activeTake = ValueNotifier<({String path, bool loading})?>(null);
typedef PlayingClip = ({String text, bool slow, bool repeat});
final _selection = ValueNotifier<PlayingClip?>(null);
ValueListenable<PlayingClip?> get activeClip => _selection;

Future<void> stopClip() => _silence();

Future<void> _silence() async {
  _generation++;
  _activeTake.value = null;
  _selection.value = null;
  await _player?.stop();
}

Future<bool> playClip(
  BuildContext context,
  String text, {
  bool slow = false,
  bool repeat = false,
}) async {
  final file = _clips[text.trim()];
  if (file == null) {
    _message(
      context,
      'This sample is unavailable. You can still practice with the text.',
    );
    return false;
  }
  _activeTake.value = null;
  final token = ++_generation;
  _selection.value = (text: text, slow: slow, repeat: repeat);
  bool current() => token == _generation && context.mounted;
  try {
    final player = _player ??= AudioPlayer();
    await player.pause();
    if (!current()) return false;
    await player.setAsset('$_folderName/$file');
    if (!current()) return false;
    await player.setSpeed(slow ? 0.75 : 1);
    for (int i = 0; i < (repeat ? 2 : 1); i++) {
      if (!current()) return false;
      if (i > 0) await player.seek(Duration.zero);
      if (!current()) return false;
      await player.play();
      if (!current() || player.processingState != ProcessingState.completed) {
        return false;
      }
      if (repeat && i == 0) {
        // just_audio can stay in playing state at end-of-stream. Pause
        // before seeking so the second play future tracks completion.
        await player.pause();
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    }
    return true;
  } catch (_) {
    if (token == _generation && context.mounted) {
      _message(
        context,
        'Couldn’t play this recording. You can keep practicing.',
      );
    }
    return false;
  } finally {
    if (token == _generation) _selection.value = null;
  }
}

// A paused take keeps its source and position. A new source invalidates any
// pending load or completion from the previous one.
Future<void> _toggleTake(BuildContext context, String path) async {
  final same = _activeTake.value?.path == path;
  if (same && _activeTake.value!.loading) return;
  final token = ++_generation;
  bool current() => token == _generation && context.mounted;
  try {
    final player = _player ??= AudioPlayer();
    if (same &&
        player.playing &&
        player.processingState != ProcessingState.completed) {
      await player.pause();
      return;
    }
    if (!same || player.processingState == ProcessingState.completed) {
      _selection.value = null;
      _activeTake.value = (path: path, loading: true);
      await player.stop();
      if (!current()) return;
      await player.setFilePath(path);
      if (!current()) return;
      await player.setSpeed(1);
      if (!current()) return;
      _activeTake.value = (path: path, loading: false);
    }
    await player.play();
    if (current() && player.processingState == ProcessingState.completed) {
      _activeTake.value = null;
    }
  } catch (_) {
    if (token == _generation) {
      _activeTake.value = null;
      if (context.mounted) {
        _message(context, 'Couldn’t play this take. Try again.');
      }
    }
  }
}

class ListenButton extends StatelessWidget {
  const ListenButton({
    super.key,
    required this.text,
    this.slow = false,
    this.repeat = false,
    this.onPlayed,
  });
  final String text;
  final bool slow, repeat;
  final VoidCallback? onPlayed;

  @override
  Widget build(BuildContext context) {
    if (!hasClip(text)) return const SizedBox.shrink();
    final label = repeat
        ? 'Repeat twice'
        : slow
        ? 'Play slowly'
        : 'Listen';
    return ValueListenableBuilder<PlayingClip?>(
      valueListenable: activeClip,
      builder: (context, value, _) {
        final playing = value == (text: text, slow: slow, repeat: repeat);
        return IconButton(
          isSelected: playing,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(
            repeat
                ? Icons.repeat
                : slow
                ? Icons.slow_motion_video
                : Icons.volume_up_outlined,
          ),
          selectedIcon: const Icon(Icons.stop_circle),
          tooltip: playing ? 'Stop audio' : '$label · $text',
          onPressed: playing
              ? stopClip
              : () async {
                  final completed = await playClip(
                    context,
                    text,
                    slow: slow,
                    repeat: repeat,
                  );
                  if (completed && context.mounted) onPlayed?.call();
                },
        );
      },
    );
  }
}
