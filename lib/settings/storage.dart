import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../audio.dart';
import '../data/report.dart';
import '../shared/saved_audio.dart';
import '../data/store.dart';
import '../shared/art.dart';
import '../shared/widgets.dart';

class StoragePage extends StatefulWidget {
  const StoragePage({super.key});
  @override
  State<StoragePage> createState() => _StoragePageState();
}

class _StoragePageState extends State<StoragePage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    return PopScope(
      canPop: !_busy,
      child: LocalPage('Storage & data', [
        const VocoArt(Art.storage, height: 158),
        Panel([SavedAudio(busy: _busy)]),
        const Text(
          'Deleting a recording keeps completed practice in your history.',
        ),
        Choice(
          Icons.file_upload_outlined,
          'Export progress',
          detail: 'CSV summary only',
          onTap: _busy ? null : () => openPage(context, const _Export()),
        ),
        const Text(
          'Removing Voco or replacing your phone can erase your data. Voco has no cloud recovery.',
        ),
        Choice(
          Icons.mic_off_outlined,
          'Delete all recordings',
          danger: true,
          onTap: _busy ? null : () => _clear(store, reset: false),
        ),
        Choice(
          Icons.delete_outline,
          'Reset all data',
          danger: true,
          onTap: _busy ? null : () => _clear(store, reset: true),
        ),
        if (_busy) const LinearProgressIndicator(),
      ]),
    );
  }

  Future<void> _clear(VocoStore store, {required bool reset}) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _RemovalConfirmation(reset: reset),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await deleteAllTakes();
      if (reset && !await store.reset()) {
        if (mounted) {
          _notice(context, 'Audio deleted. Progress reset failed. Try again.');
        }
        return;
      }
      if (!mounted) return;
      if (reset) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        _notice(context, 'Saved recordings deleted.');
      }
    } catch (_) {
      if (mounted) {
        _notice(
          context,
          'Could not delete every recording. Check your saved takes.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

void _notice(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

class _Export extends StatefulWidget {
  const _Export();
  @override
  State<_Export> createState() => _ExportState();
}

class _ExportState extends State<_Export> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final history = VocoStore.of(context).history;
    final latest = history.firstOrNull;
    return LocalPage('Export progress', [
      const VocoArt(Art.notes, height: 142),
      Panel([
        const Heading('CSV summary'),
        Text(
          '${history.length} completed ${history.length == 1 ? 'attempt' : 'attempts'}',
        ),
      ]),
      if (latest != null)
        Choice(
          Icons.event_available,
          'Latest row · ${dateKey(latest.date)}',
          detail:
              '${latest.area} · ${latest.item ?? "No exercise ID"}'
              '\n${latest.seconds} seconds · ${latest.assisted ? "With help" : "No help"}',
        ),
      const Choice(
        Icons.schedule,
        'Active seconds, first answers and help used',
      ),
      const Choice(Icons.mood, 'Self-review and confidence'),
      const Text(
        'No audio, search text, file paths or private notes. This report cannot restore your progress.',
      ),
      const Panel([
        Text(
          'Choose a local folder. A cloud provider may sync your file. Resetting Voco cannot remove this copy.',
        ),
      ], gold: true),
      FilledButton(
        onPressed: _busy || history.isEmpty ? null : () => _save(history),
        child: Text(_busy ? 'Saving…' : 'Choose destination'),
      ),
      OutlinedButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      if (history.isEmpty)
        const Text('Finish a practice activity to export a report.'),
    ]);
  }

  Future<void> _save(List<Attempt> history) async {
    setState(() => _busy = true);
    try {
      final bytes = await compute(exportReport, history.toList());
      if (!mounted) return;
      final result = await FilePicker.platform.saveFile(
        fileName: 'voco-${dateKey(DateTime.now())}.csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: bytes,
      );
      if (mounted && result != null) _notice(context, 'Your report was saved.');
    } catch (_) {
      if (mounted) {
        _notice(
          context,
          'Could not save your report. Try a local folder with free space.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _RemovalConfirmation extends StatelessWidget {
  const _RemovalConfirmation({required this.reset});
  final bool reset;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            if (MediaQuery.sizeOf(context).height >= 540)
              Center(
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: colors.errorContainer,
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: colors.onErrorContainer,
                    size: 58,
                  ),
                ),
              ),
            Text(
              reset ? 'Reset all data?' : 'Delete all recordings?',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              reset
                  ? 'This removes your practice history, saved words, recordings, goals and settings from Voco. Exported copies stay where you saved them. You can’t undo this.'
                  : 'This removes every saved take. Your practice history, words and settings will stay. You can’t undo this.',
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              child: Text(reset ? 'Reset all data' : 'Delete recordings'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
