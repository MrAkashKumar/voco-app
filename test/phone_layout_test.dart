import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/app/home.dart';
import 'package:voco/app/theme.dart';
import 'package:voco/data/store.dart';
import 'package:voco/growth/growth.dart';
import 'package:voco/language/language.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/settings/settings.dart';
import 'package:voco/settings/storage.dart';
import 'widget_store.dart';

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    for (final size in [
      const Size(320, 568),
      const Size(393, 852),
      const Size(844, 390),
    ]) {
      testWidgets(
        '$platform $size · screen families, safe areas and text scaling',
        (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.binding.setSurfaceSize(size);
          final ios = platform == TargetPlatform.iOS;
          final inset = ios
              ? (size.width > size.height
                    ? const EdgeInsets.fromLTRB(48, 0, 48, 21)
                    : const EdgeInsets.only(top: 47, bottom: 34))
              : const EdgeInsets.only(top: 24, bottom: 24);
          final store = widgetStore();
          await store.log(
            'Grammar',
            'Making plans',
            item: 'grammar-check-1-v1',
            correct: false,
          );
          final screens = <Widget>[
            const Welcome(),
            const Today(),
            const PracticePage(),
            const CoursePage(),
            const WorkoutPage(),
            const GrammarPage(),
            const GrammarPage(stage: 1),
            const CommunicationPage(),
            const SavedWordsPage(),
            WordPage(dictionary.first),
            const WorldPage(),
            const CheckpointPage(),
            const GrowthPage(),
            const SettingsPage(),
            const StoragePage(),
            for (final area in [
              'studio',
              'arena',
              'speak',
              'connect',
              'world',
              'course',
            ])
              activityFor('$area-0')!,
          ];
          try {
            for (final screen in screens) {
              await tester.pumpWidget(
                StoreScope(
                  store: store,
                  child: MaterialApp(
                    theme: vocoTheme(),
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(
                          size.width == 320 ? 2 : 1,
                        ),
                        padding: inset,
                        viewPadding: inset,
                      ),
                      child: child!,
                    ),
                    home: Scaffold(body: screen),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: screen.runtimeType.toString(),
              );
            }
          } finally {
            debugDefaultTargetPlatformOverride = null;
            await tester.pumpWidget(const SizedBox.shrink());
          }
        },
      );
    }
  }
}
