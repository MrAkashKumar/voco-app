import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:voco/audio.dart';
import 'package:voco/language/model_reply.dart';
import 'package:voco/practice/practice.dart';
import 'view_audit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('mouth positions and local playback on Android or iOS', (
    t,
  ) async {
    await prepareAudio();
    final a = ViewAudit(t);
    await a.open(const PracticePage());
    await a.tap('Mouth movements');
    await a.shot('sounds', 'Mouth movements');
    await a.tap('TH · thought');
    await a.shot('ready', 'Resting position');
    await a.tap('Next step');
    await a.shot('shape', 'Tongue placement');
    await a.tap('Next step');
    await a.shot('release', 'Release into the vowel');
    await a.tap('Start again');
    if (!previewAudio) return;
    final context = t.element(find.byType(ModelReply));
    final heard = <PlayingClip>[];
    void remember() {
      final clip = activeClip.value;
      if (clip != null) heard.add(clip);
    }

    activeClip.addListener(remember);
    addTearDown(() => activeClip.removeListener(remember));
    await a.tap('Hear “thought”');
    await a.tap('thin');
    await a.tap('Slow 0.75×');
    expect(heard.last, (text: 'thin', slow: true, repeat: false));
    await a.tap('Play full example');
    expect(heard.last.text, 'thought thin three');
    for (final word in [
      ...soundLessons.map((s) => s.example),
      '“CONFIRM!”',
      'follow up',
      speak.first.$1,
      speakingSkills.first.prompt,
    ]) {
      expect(await playClip(context, word), isTrue, reason: word);
    }
    expect(await playClip(context, 'thin', repeat: true, slow: true), isTrue);
    expect(activeClip.value, isNull);
  });
}
