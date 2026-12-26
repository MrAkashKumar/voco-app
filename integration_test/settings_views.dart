import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voco/app/home.dart';
import 'package:voco/audio.dart';
import 'package:voco/data/database.dart';
import 'package:voco/data/store.dart';
import 'package:voco/growth/growth.dart';
import 'package:voco/growth/listening_history.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/settings/settings.dart';
import 'package:voco/settings/storage.dart';

import 'view_audit.dart';

Future<void> settingsViews(ViewAudit a) async {
  await a.store.reset();
  await a.store.log(
    'Course',
    'Check a time',
    item: 'course-4',
    seconds: 150,
    confidence: 4,
  );
  await a.open(const GrowthPage());
  await a.show(find.text('Listening'));
  await a.shot(
    '09a',
    'Skill history and library',
    note: 'Uses the current Growth design on board 27',
  );
  await _saved(a);
  await a.open(const SettingsPage());
  await a.shot('11a', 'Settings');
  await a.tap('Storage & data');
  await a.shot('11b', 'Storage and data');
  await a.tap('Export progress');
  await a.shot('11c', 'CSV preview');
  await a.open(const StoragePage());
  await a.tap('Reset all data');
  await a.shot('12c', 'Confirm data reset');
  await a.tap('Cancel');
  expect(a.store.history, isNotEmpty);
  await a.open(const SettingsPage());
  await a.tap('Accessibility');
  await a.tap('Reduce motion');
  expect(a.store.get('reduceMotion'), 'yes');
  await a.shot(
    '13a',
    'Accessibility',
    note: 'Text size can be increased above the device default',
  );
  await a.open(const SettingsPage());
  await a.tap('Appearance');
  await a.tap('Dark');
  expect(a.store.get('appearance'), 'dark');
  await a.shot('13b', 'Theme selection');
  await _player(a, landscape: false);
  await a.store.set('appearance', 'system');
  for (final entry in [
    ('14a', 'Privacy'),
    ('14b', 'Offline help'),
    ('14c', 'About Voco'),
  ]) {
    await a.open(const SettingsPage());
    await a.tap(entry.$2);
    await a.shot(entry.$1, entry.$2);
  }
  await a.store.reset();
  await a.open(const Today());
  await a.shot('15a', 'First Today visit');
  await a.open(const GrowthPage());
  await a.shot('15b', 'First Growth visit');
  await a.open(const TakesPage(prompt: 'Empty audit fixture'));
  await a.shot('15c', 'No saved takes');
  await _history(a);
  await _player(a, landscape: true);
  await a.store.reset();
  await a.open(const GrowthPage());
  await a.shot('30a', 'No practice history');
  await a.store.set('coverage', dateKey(DateTime.now()));
  await a.store.log('Course', 'New teammate', item: 'course-0', seconds: 150);
  await a.store.log('Speak', 'First practice', item: 'speak-0', seconds: 150);
  await a.store.log(
    'Checkpoint',
    'First check',
    item: 'checkpoint-a-v1',
    score: 5,
    total: 8,
  );
  await a.open(const GrowthPage());
  await a.shot('30b', 'One day of activity', note: 'Fixture history only');
  await _history(a, inactive: true);
}

Future<void> _player(ViewAudit a, {required bool landscape}) async {
  await a.store.set('lesson-4', '1');
  final page = activityFor('course-4')!;
  if (landscape) {
    await a.open(page, size: const Size(844, 390));
  } else {
    await a.open(page, dark: true);
  }
  await a.tap('afternoon?');
  await a.shot(
    landscape ? '29b' : '13c',
    landscape ? 'Landscape playback' : 'Dark lesson player',
  );
  await stopClip();
}

// Only metadata is under test. Never access or delete a learner's recordings.
Future<void> _saved(ViewAudit a) async {
  final dir = await getApplicationSupportDirectory();
  final folder = await Directory('${dir.path}/takes').create(recursive: true);
  final files = <File>[];
  final stamp = DateTime.now().millisecondsSinceEpoch;
  const prompt = 'Check a time · Repeat aloud';
  try {
    for (var i = 0; i < 2; i++) {
      final audio = File('${folder.path}/${stamp + i}.m4a');
      final json = File('${audio.path}.json');
      for (final file in [audio, json]) {
        await file.create(exclusive: true);
        files.add(file);
      }
      await json.writeAsString(
        jsonEncode({
          'prompt': prompt,
          'duration': 14000 + i * 4000,
          'levels': List.generate(42, (j) => ((j * 13 + i) % 17) / 17),
        }),
      );
    }
    await a.open(TakesPage(prompt: prompt));
    await a.shot(
      '09b',
      'Saved takes',
      note: 'Two generated waveform fixtures, playback excluded',
    );
    await a.t.tap(find.byTooltip('Delete take').first);
    await a.t.pumpAndSettle();
    await a.shot('09c', 'Delete one take');
    await a.tap('Cancel');
  } finally {
    for (final file in files) {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}

Future<void> _history(ViewAudit a, {bool inactive = false}) async {
  final dir = await Directory.systemTemp.createTemp('audit-history');
  final db = await HistoryDatabase.open(directory: dir.path);
  final now = calendarDay(DateTime.now());
  DateTime day(int n) => now.subtract(Duration(days: n));
  final prefs = {
    'coverage': dateKey(day(14)),
    if (inactive) ...{'courseStep': '1', 'courseIndex': '4', 'lesson-4': '1'},
  };
  try {
    final minutesByDay = {
      12: [5, 5],
      10: [5, 5],
      8: [4, 3, 3],
      if (!inactive) ...{
        6: [5, 5],
        4: [6, 6],
        2: [2, 3],
        0: [5, 5, 5],
      },
    };
    for (final entry in minutesByDay.entries) {
      for (final minutes in entry.value) {
        await db.append(
          Attempt(
            area: 'Course',
            item: 'course-4',
            title: 'Check a time',
            date: day(entry.key),
            seconds: minutes * 60,
          ),
          prefs,
        );
      }
    }
    if (!inactive) {
      for (final form in ['a', 'b']) {
        await db.append(
          Attempt(
            area: 'Checkpoint',
            item: 'checkpoint-$form-v1',
            title: 'Listening',
            date: day(form == 'a' ? 10 : 0),
            score: form == 'a' ? 5 : 6,
            total: 8,
          ),
          {},
        );
      }
    }
  } finally {
    await db.close();
  }
  final store = await VocoStore.open(directory: dir.path);
  Widget page(Widget child) => StoreScope(store: store, child: child);
  final previous = a.store;
  a.store = store;
  const dashboard = GrowthPage();
  try {
    await a.open(dashboard);
    if (inactive) {
      await a.shot(
        '30c',
        'Inactive week',
        note: 'Seeded previous week and unfinished lesson',
      );
      return;
    }
    await a.shot('27a', 'Growth dashboard', note: 'Seeded two-week history');
    await a.tap('View history');
    await a.shot('27b', 'Daily activity comparison');
    await a.open(page(const ListeningHistory()));
    await a.shot(
      '27c',
      'Listening progress',
      note:
          'Fixture scores for two unassisted checks, unrelated to preview audio',
    );
    await a.open(dashboard, size: const Size(320, 568));
    await a.shot('28a', 'Compact Android dashboard');
    await a.open(dashboard, size: const Size(393, 852), ios: true);
    await a.shot(
      '28b',
      'iPhone geometry',
      note: 'Simulated on ${Platform.operatingSystem}',
    );
    await a.open(dashboard, scale: 2.0);
    await a.shot('28c', 'Large text dashboard');
    await a.open(dashboard, size: const Size(844, 390));
    await a.shot('29a', 'Landscape dashboard');
  } finally {
    await a.open(const GrowthPage());
    a.store = previous;
    await store.close();
    await dir.delete(recursive: true);
  }
}
