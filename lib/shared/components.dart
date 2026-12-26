import 'package:material_ui/material_ui.dart';
import 'art.dart';

const mint = Color(0xFFD8F6E6);
const butter = Color(0xFFFFEDAD);
const ink = Color(0xFF102D27);

Color paperColor(BuildContext context, Color color) {
  if (Theme.of(context).brightness == Brightness.light) return color;
  return color == butter ? const Color(0xFF50431A) : const Color(0xFF114C43);
}

Future<void> openStudy(BuildContext context, Widget page) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));

class StudyPage extends StatelessWidget {
  const StudyPage(
    this.section,
    this.title,
    this.children, {
    super.key,
    this.intro = const [],
  });
  final String section, title;
  final List<Widget> intro, children;

  @override
  Widget build(BuildContext pageContext) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final short = constraints.maxHeight < 480;
          final typing = MediaQuery.viewInsetsOf(pageContext).bottom > 0;
          final gap = width < 360
              ? 12.0
              : width < 600
              ? 16.0
              : 24.0;
          final wide =
              width >= 720 && MediaQuery.textScalerOf(context).scale(16) <= 21;
          final heading = [
            CornerAccent(
              child: Row(
                children: [
                  if (Navigator.canPop(context)) const BackButton(),
                  Expanded(
                    child: Text(
                      typing ? title : section,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (VocoArt.fits(context) && width >= 360)
                    const SizedBox(width: 60),
                ],
              ),
            ),
            Offstage(
              offstage: typing,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            fontSize: width < 360 ? 31 : 38,
                            height: 1.08,
                            letterSpacing: -1.1,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  if (!short) const Marker(),
                ],
              ),
            ),
            ...intro,
          ];
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              gap,
              short ? 0 : 8,
              gap,
              short ? 12 : 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 960 : 540),
                // Keep the same element tree across rotation. A recorder, text
                // field or revealed example must survive a width change.
                child: Flex(
                  direction: wide ? Axis.horizontal : Axis.vertical,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(flex: 4, child: _stack(heading, short)),
                    SizedBox(width: wide ? gap : 0),
                    Flexible(flex: 5, child: _stack(children, short)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _stack(List<Widget> items, bool short) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in items)
        Padding(
          padding: EdgeInsets.only(
            bottom: item is Offstage && item.offstage
                ? 0
                : short
                ? 8
                : 10,
          ),
          child: item,
        ),
    ],
  );
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = butter});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: paperColor(context, color),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class Note extends StatelessWidget {
  const Note(this.child, {super.key, this.color = mint});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: paperColor(context, color),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: DefaultTextStyle(
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        child: child,
      ),
    ),
  );
}

class StudyLink extends StatelessWidget {
  const StudyLink(
    this.title,
    this.onTap, {
    super.key,
    this.caption,
    this.number,
    this.icon,
    this.highlight = false,
  });
  final String title;
  final String? caption;
  final int? number;
  final IconData? icon;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Material(
    color: highlight ? paperColor(context, mint) : Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: highlight ? Colors.white : mint,
              foregroundColor: ink,
              child: number == null
                  ? Icon(icon)
                  : FittedBox(fit: BoxFit.scaleDown, child: Text('$number')),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (caption != null) Text(caption!),
                ],
              ),
            ),
            if (MediaQuery.textScalerOf(context).scale(16) < 24)
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}

class Reflection extends StatelessWidget {
  const Reflection(this.value, this.update, {super.key});
  final String? value;
  final ValueChanged<String?> update;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'How did it feel? (optional)',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final label in ['Again', 'Comfortable'])
            ChoiceChip(
              label: Text(label),
              selectedColor: paperColor(context, butter),
              selected: label == value,
              onSelected: (selected) => update(selected ? label : null),
            ),
        ],
      ),
    ],
  );
}

mixin StudyClock<T extends StatefulWidget> on State<T> {
  final clock = Stopwatch();
  late final AppLifecycleListener _lifecycle;
  bool _visible = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _foreground = state == AppLifecycleState.resumed;
        _syncClock();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = ModalRoute.isCurrentOf(context) ?? true;
    _syncClock();
  }

  void _syncClock() {
    if (_visible && _foreground) {
      clock.start();
    } else {
      clock.stop();
    }
  }

  @override
  void dispose() {
    clock.stop();
    _lifecycle.dispose();
    super.dispose();
  }
}
