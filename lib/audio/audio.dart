import '../shared/art.dart';
import 'clip_index.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

part 'recorder.dart';
part 'takes.dart';
part 'playback.dart';

const _device = MethodChannel('voco/device');
const previewAudio = appFlavor == 'preview';
const _folderName = previewAudio ? 'assets/preview' : 'assets/voice';
ClipIndex _clips = ClipIndex(const {});

// Human recordings require a separate editorial and reserved-speaker review.
const verifiedWorldAudio = false;
bool hasClip(String text) => _clips[text] != null;

Future<void> prepareAudio() async {
  await _device.invokeMethod<void>('prepare');
  await _clear(await _folder(false));
  final raw = await rootBundle.loadString('$_folderName/index.json');
  _clips = ClipIndex(Map<String, String>.from(jsonDecode(raw)));
  WidgetsBinding.instance.addObserver(_AudioLifecycle());
}

class _AudioLifecycle extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_silence());
  }
}

void _message(BuildContext context, String text) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Recording choices keep the same back, safe-area and large-text behavior.
Future<T?> _audioSheet<T>(
  BuildContext context,
  List<Widget> Function(BuildContext) content,
) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: content(sheet),
      ),
    ),
  ),
);
