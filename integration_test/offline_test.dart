import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/audio.dart';
import 'package:voco/data/store.dart';
import 'package:voco/language/language.dart';
import 'package:voco/main.dart' show Voco;
import 'package:voco/practice/practice.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('offline learner journey using platform audio and SQLite', (
    t,
  ) async {
    final temp = await Directory.systemTemp.createTemp('voco-fixture');
    await prepareAudio();
    final store = await VocoStore.open(directory: temp.path);
    addTearDown(() async {
      await stopClip();
      await store.close();
      await temp.delete(recursive: true);
    });
    await t.pumpWidget(Voco(store));
    await t.pumpAndSettle();

    Future<void> touch(Finder target) async {
      if (target.evaluate().isEmpty) {
        final list = find.byType(ListView);
        if (list.evaluate().isNotEmpty) {
          await t.scrollUntilVisible(
            target,
            240,
            scrollable: find
                .descendant(of: list.last, matching: find.byType(Scrollable))
                .first,
            maxScrolls: 10,
          );
        }
      }
      expect(target, findsWidgets);
      await t.ensureVisible(target.first);
      await t.pumpAndSettle();
      await t.tap(target.first);
      await t.pumpAndSettle();
    }

    Future<void> tap(String text) async {
      debugPrint('QA tap $text');
      await touch(find.text(text));
    }

    Future<void> back() async {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }

    Future<void> waitFor(bool Function() condition) async {
      for (int i = 0; i < 150 && !condition(); i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
      expect(condition(), isTrue);
      await t.pumpAndSettle();
    }

    await tap('Get started');
    await tap('Work conversations');
    await tap('5 min');
    await tap('Continue');
    await waitFor(() => store.get('onboarded') == 'yes');
    expect(store.get('minutes'), '5');
    await tap('Start lesson');
    final opening = lessons.first.opening;
    final answer = lessons.first.model.replaceAll(' / ', ' ');
    if (hasClip(opening) && hasClip(answer)) {
      final sequence = <String>[];
      void trackLine() {
        final line = activeClip.value;
        if (line != null) sequence.add(line.text);
      }

      activeClip.addListener(trackLine);
      try {
        await tap('Replay exchange');
        await waitFor(() => sequence.length >= 2 && activeClip.value == null);
        expect(sequence, [opening, answer]);
      } finally {
        activeClip.removeListener(trackLine);
      }
    } else {
      expect(previewAudio, isFalse);
      expect(find.text('Replay exchange'), findsNothing);
    }
    expect(store.history, isEmpty);
    for (final button in [
      'Next',
      'Next',
      'I practiced this',
      'I practiced this',
      'I practiced this',
      'Finish lesson',
    ]) {
      await tap(button);
    }
    await waitFor(() => store.history.isNotEmpty);
    await tap('Communication skills');
    await tap('Ask for specifics');
    await tap('confirm');
    await tap('Meaning');
    await tap('Save');
    await waitFor(() => store.savedCount == 1);
    if (previewAudio) {
      expect(hasClip('confirm'), isTrue);
      final context = t.element(find.byType(WordPage));
      expect(
        await playClip(context, 'confirm', slow: true, repeat: true),
        isTrue,
      );
    }
    await tap('Back to lesson');
    await tap('Try it aloud');
    await tap('Check my reply');
    await tap('Comfortable');
    await waitFor(() => store.get('skill-5') == 'Comfortable');
    await back();
    await tap('World listening');
    await tap('Delivery');
    if (previewAudio) {
      await tap('Play clip');
      await waitFor(() => find.text('Labels').evaluate().isNotEmpty);
    }
    await tap('Labels');
    await tap('Next question');
    await tap('Three today');
    await tap('Check both answers');
    await waitFor(() => store.history.first.area == 'World');
    expect(store.history.first.score, 2);
    expect(store.history.first.assisted, isTrue);
    await tap('Done');
    await back();
    await touch(find.byIcon(Icons.forum_outlined));
    await tap('Grammar Studio');
    await tap('Open stage');
    await tap(stages.first.situations.first.title);
    await tap('Reveal example');
    await back();
    await back();
    await back();
    for (final entry in [
      ('Studio', studio.first.$1),
      ('Arena', arena.first.replaceAll(' / ', ' ')),
      ('Speak', speak.first.$1),
      ('Connect', connect.first.$1),
    ]) {
      await tap(entry.$1);
      await tap(entry.$2);
      await tap('Mark practice done');
      await waitFor(() => store.history.first.area == entry.$1);
      await back();
    }
    await touch(find.byIcon(Icons.bar_chart_rounded));
    await tap('28 days');
    await tap('View history');
    await back();
    await touch(find.byIcon(Icons.settings_outlined));
    for (final label in [
      'Practice goals',
      'Accessibility',
      'Microphone',
      'Storage & data',
      'Privacy',
      'Offline help',
    ]) {
      await tap(label);
      if (label == 'Storage & data') {
        await tap('Export progress');
        await back();
        await tap('Reset all data');
        await tap('Cancel');
      }
      await back();
    }
    expect(store.history.length, greaterThanOrEqualTo(6));
    await t.pumpWidget(const SizedBox.shrink());
    await store.close();
    final reopened = await VocoStore.open(directory: temp.path);
    expect(reopened.savedCount, 1);
    expect(reopened.get('skill-5'), 'Comfortable');
    expect(reopened.history.length, store.history.length);
    await reopened.close();
  });
}
