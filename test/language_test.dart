import 'package:voco/practice/practice.dart';
import 'widget_store.dart';
import 'package:voco/language/model_reply.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voco/data/store.dart';
import 'package:voco/language/language.dart';
import 'package:voco/language/review.dart' show nextWords, resumedWords;

void main() {
  test('all authored entries, situations and checks have stable IDs', () {
    expect(stages, hasLength(6));
    expect(dictionary.map((word) => word.id).toSet(), hasLength(36));
    expect(stages.map((stage) => stage.checkId).toSet(), hasLength(6));
    final ids = <String>{};
    for (final stage in stages) {
      expect(dictionary.where((w) => w.stage == stage.number), hasLength(6));
      expect(stage.situations, hasLength(2));
      expect(stage.question, contains('___'));
      expect(stage.choices[stage.answer], isNotEmpty);
      expect(stage.explanation, isNotEmpty);
      for (final task in stage.situations) {
        expect(ids.add(task.id), isTrue);
        expect(task.prompts, hasLength(3));
      }
    }
  });

  test('local search ranks exact entries, forms and explicit suggestions', () {
    for (final word in dictionary) {
      for (final spelling in [word.term, ...word.forms]) {
        expect(entryFor(spelling.toUpperCase()), word);
        expect(lookup(spelling).entries.first, word);
      }
    }
    expect(lookup('   ConFIRming!!').entries.first.term, 'confirm');
    expect(lookup('follow-up?').entries.first.term, 'follow up');
    expect(lookup('confim').suggested, isTrue);
    expect(lookup('confim').entries.single.term, 'confirm');
    expect(lookup('confim', stage: 2).entries, isEmpty);
    expect(lookup('unlisted example').entries, isEmpty);
    expect(normalizeWord('I’m'), normalizeWord("I'm"));
    expect(lookup('why' * 500).entries, isEmpty);
  });

  test('speech units preserve phrases and respect sentence breaks', () {
    expect(speechUnits('I’ll follow up tomorrow.'), [
      'I’ll',
      'follow up',
      'tomorrow.',
    ]);
    expect(speechUnits('Follow. Up.'), ['Follow.', 'Up.']);
    expect(speechUnits('Nice to meet you, Sam.'), [
      'Nice to meet you,',
      'Sam.',
    ]);
  });

  test(
    'short recall orders unresolved earlier days before unseen and oldest',
    () {
      final words = dictionary.take(6).toList();
      final queue = reviewQueue(words, {
        words[0].id: (last: 5, againDay: 20260611),
        words[1].id: (last: 4, againDay: 20260610),
        words[2].id: (last: 1, againDay: null),
        words[3].id: (last: 2, againDay: null),
        words[4].id: (last: 3, againDay: null),
      }, DateTime(2026, 6, 11));
      expect(queue, [words[1], words[5], words[2], words[3], words[4]]);
    },
  );

  test(
    'recall respects explicit ratings and ignores retired word IDs',
    () async {
      final store = await VocoStore.memory();
      addTearDown(store.close);
      final words = dictionary.take(6).toList();
      final first = words.first;
      await store.set('wordResume', 'retired-id,${first.id}');
      expect(resumedWords(store), [first]);
      await store.log(
        'Dictionary',
        first.term,
        item: first.id,
        rating: 'Again',
        changes: {'wordResume': words.last.id},
      );
      expect(resumedWords(store), [words.last]);
      expect(nextWords(store, words), isNot(contains(first)));
      await store.set('savedWords', '[]');
      expect(store.history.single.item, first.id);
      await store.reset();
      expect(resumedWords(store), isEmpty);
      expect(store.history, isEmpty);
    },
  );

  testWidgets('all speaking challenges can be completed without recording', (
    tester,
  ) async {
    final store = widgetStore();
    await _compact(tester, store, const CommunicationPage());
    for (var i = 0; i < 12; i++) {
      final next = find.text('Up next');
      await _press(tester, next);
      expect(
        tester.widget<ModelReply>(find.byType(ModelReply)).sentence,
        lessons[i].model,
      );
      await _press(tester, find.text('Try it aloud'));
      await _press(tester, find.text('Check my reply'));
      await _press(tester, find.text('Comfortable'));
      expect(store.history.first.item, 'skill-$i');
    }
    expect(find.text('Up next'), findsNothing);
    expect(skillProgress(store), '12 of 12 practiced');
    await store.reset();
    expect(skillProgress(store), contains('short challenges'));
  });
  testWidgets('speaking skills keep progress across rotation and retries', (
    tester,
  ) async {
    final store = widgetStore();
    await _compact(tester, store, const CommunicationPage());
    expect(find.text('Dictionary'), findsNothing);
    await _press(tester, find.text('Invite a reply'));
    await _press(tester, find.text('Try it aloud'));
    await tester.binding.setSurfaceSize(const Size(760, 350));
    await tester.pumpAndSettle();
    await _press(tester, find.text('Check my reply'));
    await _press(tester, find.text('Try once more'));
    expect(store.history, isEmpty);
    await _press(tester, find.text('Check my reply'));
    await _press(tester, find.text('Review later'));
    expect(store.history.single.item, 'skill-0');
    expect(store.history.single.rating, 'Again');
    expect(find.text('1 of 12 practiced'), findsOneWidget);
    expect(activityFor('skill-11'), isNotNull);
    expect(activityFor('skill-12'), isNull);
  });
  testWidgets(
    'grammar keeps a missed first answer and records a retry separately',
    (tester) async {
      final store = widgetStore();
      await tester.pumpWidget(
        StoreScope(
          store: store,
          child: MaterialApp(home: GrammarCheckPage(stages.first)),
        ),
      );
      for (final label in [
        'work',
        'Check answer',
        'Try again',
        'works',
        'Check answer',
      ]) {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }
      expect(store.history.map((event) => event.correct), [true, false]);
      expect(store.history.every((event) => event.isCheck), isTrue);
      expect(store.history.map((event) => event.item).toSet(), {
        stages.first.checkId,
      });
    },
  );
  testWidgets('saved search only returns saved terms and confirms removal', (
    tester,
  ) async {
    final store = widgetStore();
    await store.set('savedWords', '["confirm","by"]');
    await _compact(tester, store, const SavedWordsPage());
    await tester.enterText(find.byType(TextField), 'conf');
    await tester.pumpAndSettle();
    expect(find.text('confirm'), findsOneWidget);
    expect(find.text('by'), findsNothing);
    expect(find.text('clarify'), findsNothing);
    await _press(tester, find.byTooltip('Unsave confirm'));
    await _press(tester, find.text('Keep saved'));
    expect(store.savedCount, 2);
    await _press(tester, find.byTooltip('Unsave confirm'));
    await _press(tester, find.text('Remove bookmark'));
    expect(store.savedCount, 1);
    expect(store.history, isEmpty);
  });

  testWidgets('tappable expression keeps meaning and selection over rotation', (
    tester,
  ) async {
    final store = widgetStore();
    await _compact(
      tester,
      store,
      const Scaffold(
        body: SingleChildScrollView(
          child: ModelReply('I’ll follow up with the supplier.'),
        ),
      ),
    );
    await _press(tester, find.text('follow up'));
    expect(find.text('Selected · follow up'), findsOneWidget);
    await _press(tester, find.text('Meaning'));
    await tester.binding.setSurfaceSize(const Size(760, 350));
    await tester.pumpAndSettle();
    expect(find.text(entryFor('follow up')!.meaning), findsOneWidget);
    await _press(tester, find.text('Back to lesson'));
    expect(find.text("Back to lesson"), findsNothing);
    expect(find.text('Selected · follow up'), findsOneWidget);
    expect(store.history, isEmpty);
  });

  testWidgets('keyboard and large text preserve query and exact inflection', (
    tester,
  ) async {
    final store = widgetStore();
    await store.set('savedWords', '["confirm"]');
    await _compact(tester, store, const SavedWordsPage());
    await tester.enterText(find.byType(TextField), 'confirming');
    tester.view.viewInsets = const FakeViewPadding(bottom: 230);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.text('confirm'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('confirming'), findsOneWidget);
    await _press(tester, find.text('confirm'));
    expect(find.text(entryFor('confirm')!.meaning), findsOneWidget);
  });

  testWidgets('large text grammar prompts resume and log only when complete', (
    tester,
  ) async {
    final store = widgetStore();
    await _compact(tester, store, const GrammarPage(stage: 3));
    await _press(tester, find.text('Appointment'));
    await _press(tester, find.text('Reveal example'));
    await _press(tester, find.text('Next prompt'));
    expect(store.history, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _press(tester, find.text('Appointment'));
    expect(find.text('Prompt 2 of 3'), findsOneWidget);
    await _press(tester, find.text('Reveal example'));
    await _press(tester, find.text('Next prompt'));
    await _press(tester, find.text('Reveal example'));
    await _press(tester, find.text('Finish situation'));
    expect(store.history.single.item, '3A');
    expect(store.get('grammarResume'), isEmpty);
  });
}

Future<void> _compact(
  WidgetTester tester,
  VocoStore store,
  Widget child,
) async {
  await tester.binding.setSurfaceSize(const Size(320, 568));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    StoreScope(
      store: store,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: child,
      ),
    ),
  );
}

Future<void> _press(WidgetTester tester, Finder control) async {
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}
