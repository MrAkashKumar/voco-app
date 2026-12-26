import 'language_audit_test.dart' as language;
import 'practice_audit_test.dart' as practice;
import 'recording_audit_test.dart' as recording;
import 'settings_audit_test.dart' as settings;

/// On a dedicated test device with microphone access, run all four suites
/// in a single preview installation to keep setup reproducible.
void main() {
  recording.main();
  settings.main();
  language.main();
  practice.main();
}
