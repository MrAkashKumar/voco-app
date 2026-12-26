import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:voco/practice/world_content.dart';
import '../tool/voice_catalog.dart';

void main() {
  test(
    'Preview has local files for every word, phrase, lesson and World clip',
    () {
      final index =
          jsonDecode(File('assets/preview/index.json').readAsStringSync())
              as Map;
      expect(index.keys.toSet(), voiceCatalog());
      for (final name in index.values.toSet()) {
        expect(name, matches(RegExp(r'^[a-f0-9]{20}\.mp3$')));
        expect(File('assets/preview/$name').lengthSync(), greaterThan(900));
      }
      final clips = [
        ...passages,
        ...checkpoints,
      ].map((p) => index[p.transcript]).toSet();
      expect(clips, hasLength(24));
      expect(clips, isNot(contains(null)));
    },
  );
  test('No preview audio can be resolved from the human pack', () {
    final human =
        jsonDecode(File('assets/voice/index.json').readAsStringSync()) as Map;
    final samples =
        jsonDecode(File('assets/preview/index.json').readAsStringSync()) as Map;
    for (final name in human.values) {
      expect(name, isNot(contains('/')));
      expect(samples.values, isNot(contains(name)));
      expect(File('assets/voice/$name').existsSync(), isTrue);
    }
  });
}
