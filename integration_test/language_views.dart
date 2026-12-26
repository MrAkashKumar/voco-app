import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:voco/growth/growth.dart';
import 'package:voco/language/language.dart';
import 'package:voco/practice/practice.dart';
import 'view_audit.dart';

Future<void> languageViews(ViewAudit a) async {
  await a.store.reset();
  await _grammar(a);
  await _dictionary(a);
  await _history(a);
  await _dark(a);
}

Future<void> _grammar(ViewAudit a) async {
  final stage = stages[2];
  final first = stage.situations.first;
  await a.store.setAll({
    'grammarResume': first.id,
    'step.${first.id}': '1',
    'level': '3',
  });
  await a.open(const GrammarPage());
  await a.shot('16a', 'Resume Grammar Studio');
  await a.tap(stage.title);
  await a.shot('16b', 'Clarify stage');
  await a.tap('Compare examples');
  await a.show(find.text('Direct'));
  await a.shot(
    '16c',
    'Compare direct and polite questions',
    note: 'Examples expand inline.',
  );
  await a.tap('Try it aloud');
  expect(find.text('Prompt 2 of 3'), findsOneWidget);
  await a.shot('17a', 'Appointment prompt');
  await a.tap('Reveal example');
  await a.shot(
    '17b',
    'Spoken example',
    note: 'Optional rating appears after the final prompt.',
  );
  await a.store.set('lesson-4', '3');
  await a.open(activityFor('course-4')!);
  await a.tap('Grammar tip');
  await a.shot('17c', 'Lesson tip sheet');
  await a.tap('Back to lesson');
  expect(find.text('Make it yours'), findsOneWidget);

  await a.open(GrammarCheckPage(stage));
  await a.tap(stage.choices[stage.answer]);
  await a.shot('18a', 'Selected quick check');
  await a.tap('Check answer');
  expect(find.text('That’s right!'), findsOneWidget);
  await a.shot('18b', 'Correct explanation');
  await a.tap('Try again');
  await a.tap(stage.choices[1 - stage.answer]);
  await a.tap('Check answer');
  expect(find.text('Try this instead'), findsOneWidget);
  await a.shot('18c', 'Correction after a retry');

  await a.open(const GrammarPage(stage: 3));
  await a.tap('Real-life challenge');
  await a.shot('19a', 'Station challenge');
  await a.tap('I replied');
  await a.shot(
    '19b',
    'Stage recap',
    note: 'Shows the actual partial progress of this fixture.',
  );
  await a.tap(first.title);
  await a.tap('Pause');
  await a.shot('19c', 'Pause and resume prompt');
  await a.tap('Keep practicing');
  expect(find.text('Prompt 2 of 3'), findsOneWidget);
}

Future<void> _dictionary(ViewAudit a) async {
  await a.open(const DictionaryPage());
  await a.shot('20a', 'Offline dictionary');
  await a.tap('Browse');
  await a.shot('20b', 'Browse stages');
  await a.tap('Clarify');
  await a.shot('20c', 'Clarify vocabulary');
  await a.open(const DictionaryPage(query: 'confirming'));
  expect(find.text('“confirming” is a form of “confirm”.'), findsOneWidget);
  await a.shot('21a', 'Inflected search');
  await a.open(const DictionaryPage(query: 'confim'));
  expect(find.text('Did you mean…'), findsOneWidget);
  await a.shot('21b', 'Spelling suggestion');
  await a.open(const DictionaryPage(query: 'telescope'));
  expect(find.text('No match yet'), findsOneWidget);
  await a.shot('21c', 'No local result');

  final words = [
    'confirm',
    'afternoon',
    'follow up',
  ].map((term) => entryFor(term)!).toList();
  await a.open(WordPage(words.first));
  await a.shot('22a', 'Word definition');
  await a.store.set('lesson-4', '1');
  await a.open(activityFor('course-4')!);
  await a.tap('afternoon?');
  await a.tap('Meaning');
  expect(find.text(words[1].meaning), findsOneWidget);
  await a.shot('22b', 'Meaning over lesson');
  await a.tap('Back to lesson');
  await a.open(WordPage(words.last));
  await a.tap('Save');
  await a.shot('22c', 'Saved phrase entry');
  await a.store.set('savedWords', '[]');
  await a.open(const DictionaryPage(saved: true));
  await a.shot('23a', 'Empty bookmarks');
  await a.store.set(
    'savedWords',
    jsonEncode(words.map((word) => word.term).toList()),
  );
  await a.open(WordReviewPage(words));
  await a.tap('Reveal example');
  await a.tap('Comfortable');
  await a.tap('Next word');
  await a.open(const DictionaryPage(saved: true));
  await a.shot('23b', 'Bookmarks with paused review');
  final unsave = find.byTooltip('Unsave confirm');
  await a.show(unsave);
  await a.t.tap(unsave);
  await a.t.pumpAndSettle();
  await a.shot(
    '23c',
    'Confirm bookmark removal',
    note: 'Bookmark confirmation sheet.',
  );
  await a.tap('Keep saved');
  await a.tap('Resume word review');
  expect(find.text('2 of 3'), findsOneWidget);
  await a.shot('24a', 'Recall a word');
  await a.tap('Reveal example');
  await a.shot('24b', 'Compare a reply');
  await a.tap('Again');
  await a.tap('Next word');
  await a.tap('Reveal example');
  await a.tap('Comfortable');
  await a.tap('Finish review');
  expect(find.text('3 words practiced'), findsOneWidget);
  await a.shot('24c', 'Review ratings');
}

Future<void> _history(ViewAudit a) async {
  await a.store.reset();
  await a.store.log('Studio', 'Practice', item: 'studio-0', seconds: 180);
  for (final stage in stages.take(3)) {
    await a.store.log(
      'Grammar',
      stage.title,
      item: stage.checkId,
      correct: stage.number != 2,
    );
  }
  await a.open(const GrowthPage());
  await a.tap('View history');
  await a.shot(
    '25a',
    'Seven-day practice history',
    note: 'Fixture practices on one day.',
  );
  await a.open(const GrowthPage());
  await a.tap('Grammar checks');
  await a.shot('25b', 'First answers by stage');
  await a.tap(stages[1].title);
  expect(find.text('Your first answer'), findsOneWidget);
  await a.shot('25c', 'First-choice correction');
  expect(a.store.history, hasLength(4));
}

Future<void> _dark(ViewAudit a) async {
  await a.open(const DictionaryPage(query: 'cl'), dark: true);
  await a.shot(
    '26a',
    'Dark dictionary search',
    note: 'OS keyboard is outside the Flutter capture.',
  );
  await a.open(activityFor('course-4')!, dark: true);
  await a.tap('Next');
  await a.tap('Words & meanings');
  final target = find.text('afternoon?').last;
  await a.show(target);
  await a.t.tap(target);
  await a.t.pumpAndSettle();
  await a.show(find.text('three').last);
  await a.shot(
    '26b',
    'Dark word list',
    note: 'Word targets expand inside the lesson.',
  );
  await a.open(const GrammarPage(stage: 3), dark: true);
  await a.tap('Compare examples');
  await a.show(find.text('Direct'));
  await a.shot('26c', 'Dark Grammar Studio');
}
