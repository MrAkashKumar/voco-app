import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/data/store.dart';
import 'package:voco/audio/clip_index.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/practice/mouth_art.dart';
import 'widget_store.dart';

void main() {
  test(
    'typographic variation preserves unique recordings and exact readings',
    () {
      final index = ClipIndex({
        'I’m ready.': 'a',
        'Read': 'b',
        'read': 'c',
        'follow up': 'd',
      });
      expect(index["I'm   ready!"], 'a');
      expect(index['Read'], 'b');
      expect(index['READ!'], isNull);
      expect(index['follow / up'], 'd');
      expect(index['following'], isNull);
    },
  );
  for (final manual in [true, false]) {
    testWidgets(
      'all sound positions fit a compact screen, reduced motion $manual',
      (t) async {
        await t.binding.setSurfaceSize(const Size(320, 568));
        addTearDown(() => t.binding.setSurfaceSize(null));
        final store = widgetStore();
        for (final (i, sound) in soundLessons.indexed) {
          await t.pumpWidget(
            StoreScope(
              store: store,
              child: MaterialApp(
                key: ValueKey(i),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations: manual,
                    textScaler: TextScaler.linear(2),
                  ),
                  child: child!,
                ),
                home: activityFor('studio-${voiceDrills.length + i}')!,
              ),
            ),
          );
          await t.pumpAndSettle();
          final paint = find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is MouthArt,
          );
          final diagram = t.widget<CustomPaint>(paint).painter as MouthArt;
          expect(diagram.shape, sound.shape);
          for (final target in [1, 2, 0]) {
            final next = find.text(target == 0 ? 'Start again' : 'Next step');
            await t.ensureVisible(next);
            await t.pumpAndSettle();
            await t.tap(next);
            await t.pump();
            await t.pump(const Duration(milliseconds: 350));
            if (!manual && target > 0) {
              expect(diagram.phase.value, inExclusiveRange(target - 1, target));
            }
            await t.pumpAndSettle();
            expect(diagram.phase.value, target);
            expect(t.takeException(), isNull);
          }
        }
      },
    );
  }
}
