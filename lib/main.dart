import 'package:material_ui/material_ui.dart';
import 'audio.dart';
import 'data/store.dart';
import 'app/voco.dart';

export 'app/voco.dart' show Voco;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await prepareAudio();
    runApp(Voco(await VocoStore.open()));
  } catch (_) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Voco couldn’t open your local library. Check available storage, then try again.',
                  ),
                  FilledButton(onPressed: main, child: const Text('Try again')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
