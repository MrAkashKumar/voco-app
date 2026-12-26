import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:voco/audio.dart';
import 'view_audit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('a recorded take pauses, resumes, finishes and resets', (
    t,
  ) async {
    await prepareAudio();
    final audit = ViewAudit(t);
    await audit.open(const RecorderPanel(prompt: 'Speak clearly'));
    await audit.tap('Record');
    await t.pump(const Duration(seconds: 3));
    await t.tap(find.textContaining('Stop  ·'));
    await t.pump(const Duration(milliseconds: 600));
    await t.pumpAndSettle();
    Future<void> expectControl(String label) async {
      final button = find.byTooltip(label);
      for (var i = 0; i < 65 && button.evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(button, findsOneWidget);
    }

    Future<void> press(String label) async {
      await expectControl(label);
      await t.tap(find.byTooltip(label));
      await t.pump();
    }

    await press('Play Take 1');
    await expectControl('Pause Take 1');
    await t.pump(const Duration(milliseconds: 450));
    await press('Pause Take 1');
    await expectControl('Resume Take 1');
    await t.pump(const Duration(seconds: 4));
    await press('Resume Take 1');
    await expectControl('Pause Take 1');
    await expectControl('Play Take 1');
    await press('Play Take 1');
    await expectControl('Pause Take 1');
    await press('Stop playback');
    await expectControl('Play Take 1');
    await audit.back();
    await audit.tap('Discard unsaved takes');
  });
}
