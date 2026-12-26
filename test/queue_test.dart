import 'package:flutter_test/flutter_test.dart';
import 'package:voco/data/store.dart';
import 'package:voco/audio.dart';

void main() {
  test('queued preference edits compose and recover from failures', () async {
    final store = await VocoStore.memory();
    addTearDown(store.close);
    final outcomes = await Future.wait([
      store.update('selection', (current) => '${current}A'),
      store.update('selection', (_) => throw StateError('failed edit')),
      store.update('selection', (current) => '${current}B'),
    ]);
    expect(outcomes, [true, false, true]);
    expect(store.get('selection'), 'AB');
  });

  test(
    'recording envelope preserves first and last peaks in bounded space',
    () {
      final samples = List.filled(1001, 0.1)
        ..first = 0.75
        ..last = 1.0;
      final peaks = summarizeLevels(samples);
      expect(peaks, hasLength(42));
      expect(peaks.first, .75);
      expect(peaks.last, 1);
      expect(summarizeLevels([]), isEmpty);
    },
  );
}
