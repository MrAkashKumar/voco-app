import 'package:material_ui/material_ui.dart';
import '../audio.dart';
import '../growth/growth.dart';
import '../settings/settings.dart';
import '../data/store.dart';
import 'home.dart';
import '../shared/components.dart';
import '../practice/practice.dart';

import 'theme.dart';

class _PlaybackObserver extends NavigatorObserver {
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    if (previousTopRoute != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        stopClip();
      });
    }
  }
}

class Voco extends StatelessWidget {
  const Voco(this.store, {super.key});
  final VocoStore store;
  @override
  Widget build(BuildContext context) => StoreScope(
    store: store,
    child: ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: previewAudio ? 'Voco Preview' : 'Voco',
        navigatorObservers: [_PlaybackObserver()],
        debugShowCheckedModeBanner: false,
        theme: store.get('highContrast') == 'yes'
            ? contrastTheme(vocoTheme())
            : vocoTheme(),
        darkTheme: store.get('highContrast') == 'yes'
            ? contrastTheme(vocoDarkTheme())
            : vocoDarkTheme(),
        themeMode: switch (store.get('appearance')) {
          'dark' => ThemeMode.dark,
          'light' => ThemeMode.light,
          _ => ThemeMode.system,
        },
        builder: (context, child) {
          final state = VocoStore.of(context);
          final media = MediaQuery.of(context);
          final minimum = (int.tryParse(state.get('textMinimum')) ?? 100).clamp(
            100,
            150,
          );
          return MediaQuery(
            data: media.copyWith(
              textScaler: minimum == 100
                  ? media.textScaler
                  : media.textScaler.clamp(minScaleFactor: minimum / 100),
              disableAnimations:
                  media.disableAnimations || state.get('reduceMotion') == 'yes',
            ),
            child: Column(
              children: [
                if (previewAudio)
                  const Material(
                    color: butter,
                    child: SafeArea(
                      bottom: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 3,
                            horizontal: 8,
                          ),
                          child: Text(
                            'PREVIEW  ·  Synthetic voices',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (state.error != null)
                  Material(
                    color: paperColor(context, butter),
                    child: SafeArea(
                      bottom: false,
                      child: Row(
                        children: [
                          Expanded(child: Text(state.error!)),
                          CloseButton(onPressed: state.dismissError),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Builder(
                    builder: (context) => MediaQuery.removePadding(
                      context: context,
                      removeTop: previewAudio || state.error != null,
                      child: child!,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        home: Builder(
          builder: (context) => VocoStore.of(context).get('onboarded') == 'yes'
              ? const VocoTabs()
              : const Welcome(),
        ),
      ),
    ),
  );
}

class VocoTabs extends StatefulWidget {
  const VocoTabs({super.key, this.initialIndex = 0});
  final int initialIndex;
  @override
  State<VocoTabs> createState() => _VocoTabsState();
}

class _VocoTabsState extends State<VocoTabs> {
  late int tab = widget.initialIndex;
  static const pages = [Today(), PracticePage(), GrowthPage(), SettingsPage()];
  static const destinations = [
    ('Today', Icons.home_outlined),
    ('Practice', Icons.forum_outlined),
    ('Growth', Icons.bar_chart_rounded),
    ('Settings', Icons.settings_outlined),
  ];
  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.textScalerOf(context).scale(12) > 15 ||
        MediaQuery.sizeOf(context).height < 480;
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: paperColor(context, mint),
        height: compact ? 56 : 76,
        labelBehavior: compact
            ? NavigationDestinationLabelBehavior.alwaysHide
            : NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: tab,
        onDestinationSelected: (value) {
          if (tab == value) return;
          stopClip();
          setState(() => tab = value);
        },
        destinations: [
          for (final (name, icon) in destinations)
            NavigationDestination(icon: Icon(icon), label: name, tooltip: name),
        ],
      ),
    );
  }
}
