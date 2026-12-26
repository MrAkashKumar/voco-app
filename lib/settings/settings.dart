import "settings_art.dart";
import 'package:material_ui/material_ui.dart';

import '../audio.dart' show ListenButton, hasClip, previewAudio;
import 'storage.dart';
import '../data/store.dart';
import '../shared/art.dart';
import '../shared/widgets.dart';

const practiceGoals = [
  'Everyday English',
  'Work conversations',
  'Confident speaking',
];

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    return LocalPage('Settings', [
      Choice(
        Icons.track_changes,
        'Practice goals',
        detail:
            '${store.get("goal", practiceGoals.first)} · ${store.get("minutes", "15")} min',
        onTap: () => openPage(context, const _Goals()),
      ),
      Choice(
        Icons.accessibility_new,
        'Accessibility',
        onTap: () => openPage(context, const _Accessibility()),
      ),
      Choice(
        Icons.brightness_6_outlined,
        'Appearance',
        detail: _modes[store.get('appearance', 'system')],
        onTap: () => openPage(context, const _Appearance()),
      ),
      Choice(
        Icons.mic_none,
        'Microphone',
        onTap: () => openPage(context, const _Microphone()),
      ),
      Choice(
        Icons.storage,
        'Storage & data',
        onTap: () => openPage(context, const StoragePage()),
      ),
      Choice(
        Icons.privacy_tip_outlined,
        'Privacy',
        onTap: () => openPage(context, const _Privacy()),
      ),
      Choice(
        Icons.help_outline,
        'Offline help',
        onTap: () => openPage(context, const _Help()),
      ),
      Choice(
        Icons.info_outline,
        'About Voco',
        onTap: () => openPage(context, const _About()),
      ),
      const Text('Version 1.0.0 · Works offline', textAlign: TextAlign.center),
    ], tab: true);
  }
}

class _Goals extends StatelessWidget {
  const _Goals();
  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    return LocalPage('Practice goals', [
      const Heading('What’s your goal?'),
      for (final (i, goal) in practiceGoals.indexed)
        Choice(
          [Icons.chat_bubble_outline, Icons.work_outline, Icons.graphic_eq][i],
          goal,
          selected: store.get('goal', practiceGoals.first) == goal,
          onTap: () => store.set('goal', goal),
        ),
      const Heading('Starting stage'),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (var stage = 1; stage <= 6; stage++)
            ChoiceChip(
              label: Text('Stage $stage'),
              selected: store.get('level', '1') == '$stage',
              onSelected: (chosen) {
                if (!chosen) return;
                final index = (stage - 1) * 2;
                store.setAll({
                  'level': '$stage',
                  'courseIndex': '$index',
                  'courseStep': store.get('lesson-$index', '0'),
                });
              },
            ),
        ],
      ),
      const Heading('Daily practice'),
      for (final minutes in ['5', '15'])
        Choice(
          Icons.timer_outlined,
          '$minutes min',
          selected: store.get('minutes', '15') == minutes,
          onTap: () => store.set('minutes', minutes),
        ),
      const Text(
        'Changing goals keeps your past activities and any workout in progress.',
      ),
    ]);
  }
}

const _modes = {
  'system': 'Use device setting',
  'light': 'Light',
  'dark': 'Dark',
};

class _Appearance extends StatelessWidget {
  const _Appearance();
  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    const phrase = 'Mornings are quieter.';
    final mode = store.get('appearance', 'system');
    return LocalPage('Appearance', [
      const SettingsArt(SettingsScene.appearance),
      for (final option in _modes.entries)
        Choice(
          switch (option.key) {
            'light' => Icons.light_mode_outlined,
            'dark' => Icons.dark_mode_outlined,
            _ => Icons.phone_android,
          },
          option.value,
          selected: mode == option.key,
          onTap: () => store.set('appearance', option.key),
        ),
      Panel([
        Row(
          children: [
            if (hasClip(phrase)) const ListenButton(text: phrase),
            Expanded(
              child: Text(
                phrase,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ]),
      FilledButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Done'),
      ),
    ]);
  }
}

class _About extends StatelessWidget {
  const _About();
  @override
  Widget build(BuildContext context) => LocalPage('About Voco', [
    const VocoArt(Art.chat, height: 184),
    const Text('Version 1.0.0'),
    Text(
      'English practice, wherever you are.',
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w900,
        height: 1.05,
      ),
    ),
    const Marker(),
    Choice(
      Icons.headphones,
      'Voice credits',
      onTap: () => openPage(
        context,
        const LocalPage('Voice credits', [
          if (previewAudio) ...[
            Heading('Synthetic preview voices'),
            Text(
              'Piper speech models · Lessac (US English) and Alba (UK English).',
            ),
            Text(
              'These practice samples do not represent regional accents and cannot verify listening progress.',
            ),
          ] else
            Text(
              'This edition uses written examples. No voice pack is bundled.',
            ),
        ]),
      ),
    ),
    Choice(
      Icons.description_outlined,
      'Open-source licenses',
      onTap: () => showLicensePage(
        context: context,
        applicationName: 'Voco',
        applicationVersion: '1.0.0',
      ),
    ),
    Choice(
      Icons.shield_outlined,
      'Privacy',
      onTap: () => openPage(context, const _Privacy()),
    ),
    const Panel([
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Icon(Icons.verified_user_outlined),
          Flexible(child: Text('Works offline')),
        ],
      ),
    ]),
  ]);
}

class _Accessibility extends StatelessWidget {
  const _Accessibility();
  @override
  Widget build(BuildContext context) {
    final store = VocoStore.of(context);
    final zoom = (int.tryParse(store.get('textMinimum')) ?? 100).clamp(
      100,
      150,
    );
    return LocalPage('Accessibility', [
      Text(
        'Text size · ${zoom == 100 ? 'Device default' : 'At least $zoom%'}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Row(
        children: [
          const ExcludeSemantics(child: Text('A')),
          Expanded(
            child: Slider(
              min: 100,
              max: 150,
              divisions: 5,
              value: zoom.toDouble(),
              semanticFormatterCallback: (v) => '${v.round()} percent minimum',
              onChanged: (value) {
                if (value.round() != zoom) {
                  store.set('textMinimum', '${value.round()}');
                }
              },
            ),
          ),
          const ExcludeSemantics(
            child: Text(
              'A',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),

      Panel([
        ArtPair(
          Art.listener,
          height: 112,
          child: Text(
            'Tap a word to listen.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ]),
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: needsStack(context)
            ? null
            : const Icon(Icons.motion_photos_off_outlined),
        title: const Text('Reduce motion'),
        subtitle: const Text('Keep the recording meter still.'),
        value: store.get('reduceMotion') == 'yes',
        onChanged: (value) => store.set('reduceMotion', value ? 'yes' : 'no'),
      ),
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: needsStack(context) ? null : const Icon(Icons.contrast),
        title: const Text('High contrast'),
        value: store.get('highContrast') == 'yes',
        onChanged: (value) => store.set('highContrast', value ? 'yes' : 'no'),
      ),
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: needsStack(context)
            ? null
            : const Icon(Icons.format_list_bulleted),
        title: const Text('Open word lists automatically'),
        value: store.get('wordLists') == 'yes',
        onChanged: (value) => store.set('wordLists', value ? 'yes' : 'no'),
      ),
      SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: needsStack(context)
            ? null
            : const Icon(Icons.timer_off_outlined),
        title: const Text('Untimed practice'),
        subtitle: const Text('Hide optional speaking timers.'),
        value: store.get('untimed') == 'yes',
        onChanged: (v) => store.set('untimed', v ? 'yes' : 'no'),
      ),
      FilledButton(
        onPressed: () => Navigator.maybePop(context),
        child: const Text('Done'),
      ),
      ...const [
        Heading('Make text easier to read'),
        Text('Voco respects larger text sizes set on your phone.'),
        Text(
          'Open Words & meanings under an example to select one word at a time.',
        ),
        Text(
          'On iPhone, open Settings → Accessibility → Display & Text Size. '
          'On Android, search device Settings for “Font size”.',
        ),
        Heading('Practice at your pace'),
        Text(
          'Pause between steps. Use untimed speaking practice when you want more time. '
          'You can follow written examples without recording.',
        ),
        Heading('Screen readers'),
        Text(
          'Turn on VoiceOver on iPhone or TalkBack on Android in the Accessibility section of your device settings.',
        ),
      ],
    ]);
  }
}

class _Microphone extends StatelessWidget {
  const _Microphone();
  @override
  Widget build(BuildContext context) => const LocalPage('Microphone', [
    Panel([
      ArtPair(
        Art.headphones,
        height: 96,
        child: Text(
          'You can practice without a microphone. Tap Record only when you want to listen back.',
        ),
      ),
    ]),
    Heading('Change your permission'),
    Text(
      'On iPhone, open Settings → Privacy & Security → Microphone and find Voco.',
    ),
    Text(
      'On Android, open Settings → Apps → Voco → Permissions → Microphone. '
      'Names can vary by phone.',
    ),
    Heading('Your recordings'),
    Text(
      'Revoking permission keeps previous recordings. Use Storage & data to remove them.',
    ),
  ]);
}

class _Help extends StatelessWidget {
  const _Help();
  @override
  Widget build(BuildContext context) => LocalPage('Offline help', [
    if (VocoArt.fits(context))
      Image.asset(
        'assets/listener.png',
        height: 158,
        fit: BoxFit.contain,
        alignment: Alignment.bottomRight,
        excludeFromSemantics: true,
      ),
    const _Question(
      'How do I hear a word?',
      'Tap a word in a model reply. Choose slow playback to hear it at 0.75× speed when a recording is available.',
      expanded: true,
    ),
    const _Question(
      'Where should I begin?',
      'Use Today for a daily workout. Open Practice for lessons, speaking prompts, grammar and communication skills. Return to Growth for your next step.',
    ),
    const _Question(
      'What if I can’t hear a model?',
      'Check media volume and headphones. If a recording is unavailable, follow the written example. Voco does not download voices.',
    ),
    const _Question(
      'Can I practice without a mic?',
      'Yes. Speak aloud and continue without recording. To record, close other recording apps, check microphone permission and make space on your phone.',
    ),
    const _Question(
      'How do I save a take?',
      'Tap Record during speaking practice, then stop and choose Save on the take you want to keep. Find it under Growth → Saved recordings.',
    ),
    const _Question(
      'How do I resume a lesson?',
      'Return to Today and choose Continue lesson. You can also find previously started lessons in Practice.',
    ),
    const _Question(
      'What counts as help?',
      'Listening again, slowing playback or reading a transcript marks a listening attempt as assisted. Preview voices always count as assisted practice.',
    ),
    const _Question(
      'How do I save a word?',
      'Tap a word in an example. For supported words, choose Meaning and then Save. Open Saved words in Growth to practice them.',
    ),
    const _Question(
      'How do I export progress?',
      'Choose Storage & data → Export progress. Review the summary and choose a local folder. The CSV is a report and cannot restore progress.',
    ),
    Choice(
      Icons.mic_none,
      'Microphone guidance',
      onTap: () => openPage(context, const _Microphone()),
    ),
    Choice(
      Icons.storage,
      'Storage & data',
      onTap: () => openPage(context, const StoragePage()),
    ),
  ]);
}

class _Privacy extends StatelessWidget {
  const _Privacy();
  @override
  Widget build(BuildContext context) => LocalPage('Privacy', [
    const SettingsArt(SettingsScene.privacy),
    Text(
      'Your practice is private.',
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w900,
        height: 1.05,
      ),
    ),
    const Marker(),
    ...const [
      Choice(
        Icons.devices_outlined,
        'No account needed',
        detail: 'Lessons work offline.',
      ),
      Choice(
        Icons.mic_none,
        'Your recordings',
        detail: 'Only takes you choose to save stay on your phone.',
      ),
      Choice(
        Icons.insights,
        'Your progress',
        detail: 'Your history stays on this device unless you export a report.',
      ),
    ],
    FilledButton(
      onPressed: () => openPage(context, const StoragePage()),
      child: const Text('Manage my data'),
    ),
    ...const [
      Heading('Learning on your device'),
      Text(
        'We keep your goals and preferences, unfinished activities, results, dates, timings and optional self-ratings to resume practice and suggest reviews. '
        'Saved words stay until removed or reset.',
      ),
      Text(
        'Voco does not send your practice to the publisher or an AI provider. '
        'The offline app has no advertising or analytics. We do not sell your information or use your voice for identification or training.',
      ),
      Heading('Microphone choice'),
      Text(
        'Tap Record to request microphone access. You can change permission in device settings. '
        'Save a recording to keep it. Unsaved takes are temporary. You can remove saved takes in Growth.',
      ),
      Heading('Storage and deletion'),
      Text(
        'Use a screen lock on shared phones. Anyone who can open Voco can view your history or play saved takes. '
        'Deleting the app or changing phones can erase your progress. Voco has no cloud recovery. Device transfer and backup behavior may vary.',
      ),
      Text(
        'Use Settings → Storage & data → Reset all data to remove local preferences, history, words and recordings. '
        'Removing an individual recording or saved word leaves completed practice intact.',
      ),
      Heading('Copies outside Voco'),
      Text(
        'If you export a report, your chosen file provider may sync it. Use a local folder to stay offline. '
        'Your CSV excludes recordings and file paths. Reset cannot remove exported copies. '
        'Stores, keyboards and other phone services use their own privacy settings.',
      ),
    ],
  ]);
}

class _Question extends StatelessWidget {
  const _Question(this.title, this.answer, {this.expanded = false});
  final String title, answer;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    return ExpansionTile(
      key: PageStorageKey(title),
      initiallyExpanded: expanded,
      shape: shape,
      collapsedShape: shape,
      backgroundColor: panelColor(context),
      title: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Text(answer)],
    );
  }
}
