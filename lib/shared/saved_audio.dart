import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import 'widgets.dart';

/// Read file metadata only when this section enters view. Returning from
/// playback can change the count without a database write.
class SavedAudio extends StatefulWidget {
  const SavedAudio({super.key, this.busy = false});
  final bool busy;
  @override
  State<SavedAudio> createState() => _SavedAudioState();
}

class _SavedAudioState extends State<SavedAudio> {
  late Future<({int count, int bytes})> _stats = savedAudioStats();

  @override
  void didUpdateWidget(SavedAudio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.busy && !widget.busy) _stats = savedAudioStats();
  }

  Future<void> _manage() async {
    await openPage(context, const TakesPage());
    if (mounted) setState(() => _stats = savedAudioStats());
  }

  String _description(int count, int bytes) {
    if (count == 0) {
      return 'Record during practice when you want to hear your voice.';
    }
    final size = bytes >= 1048576
        ? '${(bytes / 1048576).toStringAsFixed(1)} MiB'
        : '${(bytes / 1024).ceil()} KiB';
    return '$count ${count == 1 ? "take" : "takes"} · $size\nCompare takes of the same prompt. What sounds clearer?';
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _stats,
    builder: (context, snapshot) {
      final data = snapshot.data;
      return Choice(
        Icons.graphic_eq_rounded,
        'Saved recordings',
        detail: data != null
            ? _description(data.count, data.bytes)
            : snapshot.hasError
            ? 'Open your recordings to check storage.'
            : 'Checking local recordings…',
        onTap: widget.busy ? null : _manage,
      );
    },
  );
}
