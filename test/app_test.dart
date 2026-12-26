import "widget_store.dart";
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/main.dart';

void main() {
  testWidgets('Skip works without a device plugin and all tabs adapt', (
    tester,
  ) async {
    final store = widgetStore();
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpWidget(Voco(store));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to practice?'), findsOneWidget);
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
