import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voco/main.dart';
import 'widget_store.dart';

void main() {
  testWidgets('dark mode, contrast and motion persist across tab changes', (
    t,
  ) async {
    final store = widgetStore();
    await store.set('onboarded', 'yes');
    await t.pumpWidget(Voco(store));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.settings_outlined));
    await t.pumpAndSettle();
    await t.tap(find.text('Appearance'));
    await t.pumpAndSettle();
    await t.tap(find.text('Dark'));
    await t.pumpAndSettle();
    expect(Theme.of(t.element(find.text('Done'))).brightness, Brightness.dark);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    await t.tap(find.text('Accessibility'));
    await t.pumpAndSettle();
    final slider = t.widget<Slider>(find.byType(Slider));
    slider.onChanged!(120);
    await t.pumpAndSettle();
    expect(store.get('textMinimum'), '120');
    for (final name in [
      'Reduce motion',
      'High contrast',
      'Open word lists automatically',
      'Untimed practice',
    ]) {
      final toggle = find.text(name);
      await t.ensureVisible(toggle);
      await t.pumpAndSettle();
      await t.tap(toggle);
      await t.pumpAndSettle();
    }
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.home_outlined));
    await t.pumpAndSettle();
    final context = t.element(find.text('Ready to practice?'));
    expect(MediaQuery.disableAnimationsOf(context), isTrue);
    expect(Theme.of(context).colorScheme.outline, Colors.white);
    expect(store.get('wordLists'), 'yes');
    expect(store.get('untimed'), 'yes');
    expect(MediaQuery.textScalerOf(context).scale(20), 24);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(
        t.element(find.text('Ready to practice?')),
      ).scale(20),
      32,
    );
  });
}
