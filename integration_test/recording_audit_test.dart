import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:voco/audio.dart';
import 'view_audit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('recording and recovery mockups', (t) async {
    await prepareAudio();
    final a = ViewAudit(t);
    Future<void> enter() async {
      await a.open(
        const RecorderPanel(
          prompt: 'Check a time · Ask if it’s ten in the morning.',
        ),
      );
      await a.tap('Record');
      await t.pump(const Duration(milliseconds: 600));
    }

    Future<void> stop() async {
      await t.tap(find.textContaining('Stop  ·'));
      await t.pump(const Duration(milliseconds: 600));
      await t.pumpAndSettle();
    }

    await enter();
    expect(find.text('Recording on this phone'), findsOneWidget);
    await a.shot(
      '08a',
      'Private timed recording',
      note: Platform.isIOS
          ? 'iPhone Simulator microphone.'
          : 'Android virtual microphone. Host sound disabled.',
    );
    await stop();
    await a.tap('Record again');
    await t.pump(const Duration(milliseconds: 900));
    await stop();
    expect(find.text('Take 2'), findsOneWidget);
    await a.shot('08b', 'Compare two unsaved takes');
    await a.back();
    await a.shot('08c', 'Save or discard recordings');
    await a.tap('Discard unsaved takes');
    const record = MethodChannel('com.llfbandit.record/messages');
    const device = MethodChannel('voco/device');
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      record,
      (call) async => call.method == 'hasPermission' ? false : null,
    );
    await enter();
    expect(find.text('Open phone settings'), findsOneWidget);
    await a.shot(
      '12a',
      'Microphone denied',
      note: 'Simulated OS permission response',
    );
    await a.tap('Practice without recording');
    messenger.setMockMethodCallHandler(
      device,
      (call) async => call.method == 'freeBytes' ? 1 : null,
    );
    await enter();
    expect(find.text('Manage recordings'), findsOneWidget);
    await a.shot(
      '12b',
      'Insufficient storage',
      note: 'Simulated one byte available',
    );
    await a.tap('Practice without recording');
    expect(a.ids, hasLength(5));
    await Future<void>.delayed(const Duration(seconds: 5));
  });
}
