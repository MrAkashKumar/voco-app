import 'art.dart';
import 'package:material_ui/material_ui.dart';

Future<void> openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

bool needsStack(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ||
    MediaQuery.textScalerOf(context).scale(16) > 21;

class LocalPage extends StatelessWidget {
  const LocalPage(this.title, this.children, {this.tab = false, super.key});
  final String title;
  final List<Widget> children;
  final bool tab;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final inset = bounds.maxWidth < 360
                  ? 12.0
                  : bounds.maxWidth < 600
                  ? 16.0
                  : 24.0;
              return ListView.builder(
                key: PageStorageKey(title),
                padding: EdgeInsets.fromLTRB(inset, 8, inset, 32),
                itemCount: children.length + 1,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: index == 0
                      ? PageHeading(title, tab: tab)
                      : children[index - 1],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.tab = false});
  final String title;
  final bool tab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).height < 480;
    return CornerAccent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!tab)
            const BackButton()
          else if (!compact)
            Semantics(
              label: 'Voco',
              excludeSemantics: true,
              child: Row(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 34,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'voco',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: EdgeInsets.only(top: compact ? 0 : 10, bottom: 3),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  fontSize: MediaQuery.sizeOf(context).width < 360 ? 32 : 38,
                  letterSpacing: -.7,
                ),
              ),
            ),
          ),
          if (!compact && !tab) const Marker(),
        ],
      ),
    );
  }
}

class Heading extends StatelessWidget {
  const Heading(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
    ),
  );
}

Color panelColor(BuildContext context, {bool gold = false}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return gold
      ? (dark ? const Color(0xff50431a) : const Color(0xfffff2b9))
      : (dark ? const Color(0xff114c43) : const Color(0xffd6f8e6));
}

class Panel extends StatelessWidget {
  const Panel(this.children, {super.key, this.gold = false});
  final List<Widget> children;
  final bool gold;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(needsStack(context) ? 14 : 18),
    decoration: BoxDecoration(
      color: panelColor(context, gold: gold),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: children,
    ),
  );
}

class Choice extends StatelessWidget {
  const Choice(
    this.icon,
    this.label, {
    super.key,
    this.detail,
    this.onTap,
    this.danger = false,
    this.selected,
    this.highlight = false,
  });
  final IconData icon;
  final String label;
  final String? detail;
  final VoidCallback? onTap;
  final bool danger, highlight;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = danger ? scheme.error : scheme.onSurface;
    final radius = BorderRadius.circular(16);
    final large = needsStack(context);
    final selectedOrHighlighted = highlight || selected == true;
    final text = Text(
      label,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
    return Material(
      color: selectedOrHighlighted
          ? panelColor(context, gold: highlight)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selectedOrHighlighted
              ? Colors.transparent
              : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Semantics(
          button: onTap != null,
          selected: selected,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Icon(icon, color: danger ? scheme.error : scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          text,
                          if (!large && detail != null)
                            Text(detail!, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    if (onTap != null)
                      Icon(
                        selected == null
                            ? Icons.chevron_right
                            : selected!
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: selected == true ? scheme.primary : color,
                      ),
                  ],
                ),
                if (large && detail != null)
                  Text(detail!, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String shortDate(BuildContext context, DateTime day) =>
    MaterialLocalizations.of(context).formatShortDate(day);

String dateRange(BuildContext context, DateTime first, DateTime last) {
  if (first == last) return shortDate(context, first);
  final prefix = first.year == last.year
      ? MaterialLocalizations.of(context).formatMediumDate(first)
      : shortDate(context, first);
  return '$prefix – ${shortDate(context, last)}';
}
