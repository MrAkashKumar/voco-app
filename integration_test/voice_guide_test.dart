import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:voco/audio.dart';
import 'package:voco/practice/practice.dart';
import 'view_audit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('illustrated voice practice and expert tongue twisters', (
    t,
  ) async {
    await prepareAudio();
    final audit = ViewAudit(t);
    for (final route in ['studio-17', 'arena-49']) {
      await audit.open(activityFor(route)!);
      await audit.tap('Practice in chunks');
      await audit.tap('Pause guide');
      await t.ensureVisible(find.text('Say it aloud · 1 of 3'));
      await t.pumpAndSettle();
      await audit.shot(route, 'Paused phrase guide');
      await audit.tap('Resume guide');
      await t.pump(const Duration(seconds: 3));
      expect(find.text('Say it aloud · 2 of 3'), findsOneWidget);
      await audit.tap('Close guide');
    }
    await Future<void>.delayed(const Duration(seconds: 3));
  });
}
