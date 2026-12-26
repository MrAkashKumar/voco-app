import "widget_store.dart";
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/main.dart';

void main() {
  testWidgets(
    'compact welcome keeps the primary action above the navigation bar',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(320, 568));
      await tester.pumpWidget(
        Padding(
          padding: const EdgeInsets.only(top: 52, bottom: 48),
          child: Voco(widgetStore()),
        ),
      );
      await tester.pumpAndSettle();
      final action = find.text('Get started');
      final button = find.ancestor(
        of: action,
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(tester.getBottomRight(button).dy, lessThanOrEqualTo(520));
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.text('Make it yours'), findsOneWidget);
    },
  );

  testWidgets('Skip works without a device plugin and all tabs adapt', (
    tester,
  ) async {
    final store = widgetStore();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpWidget(Voco(store));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Start speaking'), findsOneWidget);
    expect(store.get('minutes'), '15');
    for (final size in [
      const Size(390, 844),
      const Size(760, 350),
      const Size(320, 568),
    ]) {
      await tester.binding.setSurfaceSize(size);
      tester.platformDispatcher.textScaleFactorTestValue = size.width == 320
          ? 2
          : 1;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      for (final icon in [
        Icons.forum_outlined,
        Icons.bar_chart_rounded,
        Icons.settings_outlined,
        Icons.home_outlined,
      ]) {
        await tester.tap(find.byIcon(icon).last);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('Today switches to the returning learner heading after a step', (
    tester,
  ) async {
    final store = widgetStore();
    await store.setAll({'onboarded': 'yes', 'courseStep': '1'});
    await tester.pumpWidget(Voco(store));
    await tester.pumpAndSettle();
    expect(find.text('Ready to practice?'), findsOneWidget);
    expect(find.text('Continue lesson'), findsOneWidget);
    expect(find.text('Start speaking'), findsNothing);
  });

  testWidgets('Onboarding chooses a level and starts its first lesson', (
    tester,
  ) async {
    final store = widgetStore();
    await tester.pumpWidget(Voco(store));
    Future<void> choose(String label) async {
      final control = find.textContaining(label).first;
      await tester.ensureVisible(control);
      await tester.tap(control);
      await tester.pumpAndSettle();
    }

    await choose('Get started');
    await choose('Intermediate');
    await choose('5 min');
    await choose('Continue');
    expect(store.get('minutes'), '5');
    expect(find.text('LESSON 5 OF 12'), findsOneWidget);
    await choose('Start lesson');
    expect(store.get('courseIndex'), '4');
    expect(store.history, isEmpty);
  });
}
