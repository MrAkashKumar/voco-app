import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/data/store.dart';
import 'package:voco/language/language.dart';
import 'package:voco/language/review.dart' show resumedWords;

import 'widget_store.dart';

Future<void> _mount(WidgetTester tester, VocoStore store, Widget page) async {
  await tester.pumpWidget(
    StoreScope(
      store: store,
      child: MaterialApp(key: UniqueKey(), home: page),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('all six stages support speaking without microphone access', (
    tester,
  ) async {
    final store = widgetStore();
    await tester.binding.setSurfaceSize(const Size(375, 667));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final stage in stages) {
      await _mount(tester, store, GrammarPage(stage: stage.number));
      for (final task in stage.situations) {
        await _tap(tester, task.title);
        for (final prompt in task.prompts) {
          expect(find.text(prompt.cue), findsOneWidget);
          await _tap(tester, 'Reveal example');
          await _tap(
            tester,
            prompt == task.prompts.last ? 'Finish situation' : 'Next prompt',
          );
        }
        expect(store.get('done.${task.id}'), 'yes');
        await _tap(tester, 'Done');
      }
      expect(find.text('Start practice'), findsNothing);
      await _tap(tester, 'Stage recap');
      await _tap(tester, 'Challenge');
      await _tap(tester, 'I replied');
      expect(find.text('Practiced'), findsOneWidget);
      await _tap(tester, 'Done');
      expect(find.text('Stage recap'), findsOneWidget);
    }
    expect(store.history.map((event) => event.item).toSet(), hasLength(12));
  });

  testWidgets(
    'each definition fits small landscape phones with enlarged text',
    (tester) async {
      final store = widgetStore();
      await tester.binding.setSurfaceSize(const Size(568, 320));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final word in dictionary) {
        await _mount(
          tester,
          store,
          MediaQuery(
            data: MediaQueryData(
              size: const Size(568, 320),
              textScaler: TextScaler.linear(2),
            ),
            child: WordPage(word),
          ),
        );
        expect(find.text(word.meaning), findsOneWidget);
        expect(tester.takeException(), isNull, reason: word.term);
      }
      expect(store.history, isEmpty);
    },
  );

  testWidgets('one-off practice preserves paused recall and its recap', (
    tester,
  ) async {
    final store = widgetStore();
    final words = dictionary.take(3).toList();
    await _mount(tester, store, WordReviewPage(words));
    await _tap(tester, 'Reveal example');
    await _tap(tester, 'Again');
    await _tap(tester, 'Next word');
    final remaining = words.skip(1).toList();
    expect(resumedWords(store), remaining);
    await _mount(tester, store, WordReviewPage([dictionary.last]));
    await _tap(tester, 'Reveal example');
    await _tap(tester, 'Finish review');
    expect(resumedWords(store), remaining);
    await _mount(tester, store, WordReviewPage(resumedWords(store)));
    expect(find.text('2 of 3'), findsOneWidget);
    await _tap(tester, 'Reveal example');
    await _tap(tester, 'Next word');
    await _tap(tester, 'Reveal example');
    await _tap(tester, 'Finish review');
    expect(find.text('3 words practiced'), findsOneWidget);
    expect(find.text('${words.first.term} · Again'), findsOneWidget);
    expect(resumedWords(store), isEmpty);
    await _tap(tester, 'Practice again');
    expect(resumedWords(store), words);
  });
}
