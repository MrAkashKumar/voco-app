import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:voco/audio.dart';
import 'settings_views.dart';
import 'view_audit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('settings mockups', (t) async {
    await prepareAudio();
    final a = ViewAudit(t);
    await settingsViews(a);
    expect(a.ids, hasLength(27));
    await Future<void>.delayed(const Duration(seconds: 5));
  });
}
