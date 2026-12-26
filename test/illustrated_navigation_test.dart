import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/data/store.dart';
import 'package:voco/practice/practice.dart';
import 'package:voco/shared/art.dart';
import 'widget_store.dart';

void main() {
  testWidgets('Explore opens a level and a topic without replacing progress', (
    t,
  ) async {
    final store = widgetStore();
    await store.setAll({'workoutStep': '2', 'level': '1'});
    await t.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      StoreScope(
        store: store,
        child: const MaterialApp(home: Scaffold(body: PracticePage())),
      ),
    );
    Future<void> tap(String text) async {
      final target = find.text(text);
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap('Level');
    await tap('Level 2');
    expect(find.text('Tongue twisters'), findsOneWidget);
    expect(find.text(arena[5].replaceAll(' / ', ' ')), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap('Topic');
    await tap(topics.first);
    expect(find.text(speak.first.$1), findsOneWidget);
    expect(find.text(connect.first.$1), findsOneWidget);
    expect(store.get('workoutStep'), '2');
    expect(store.get('level'), '1');
    expect(store.history, isEmpty);
  });
  testWidgets('decorations yield to the keyboard, landscape and large text', (
    t,
  ) async {
    for (final entry in [
      (const Size(393, 852), 1.0, 0.0, true),
      (const Size(320, 568), 2.0, 0.0, false),
      (const Size(844, 390), 1.0, 0.0, false),
      (const Size(393, 852), 1.0, 300.0, false),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: entry.$1,
              textScaler: TextScaler.linear(entry.$2),
              viewInsets: EdgeInsets.only(bottom: entry.$3),
            ),
            child: const ArtPair(Art.trophy, child: Text('Practice recap')),
          ),
        ),
      );
      expect(find.text('Practice recap'), findsOneWidget);
      expect(find.byType(Image), entry.$4 ? findsOneWidget : findsNothing);
    }
  });
}
