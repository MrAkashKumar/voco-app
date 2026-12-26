import 'bloom.dart';
import 'seedling.dart';
import 'package:material_ui/material_ui.dart';

import 'summary.dart';
import '../shared/art.dart';
import '../shared/widgets.dart';

class RangePicker extends StatelessWidget {
  const RangePicker(this.value, this.select, {super.key});
  final int value;
  final ValueChanged<int> select;
  static const labels = {7: '7 days', 28: '28 days', 0: 'All'};

  @override
  Widget build(BuildContext context) {
    if (needsStack(context)) {
      return PopupMenuButton<int>(
        initialValue: value,
        tooltip: 'Activity range',
        onSelected: select,
        itemBuilder: (_) => [
          for (final item in labels.entries)
            CheckedPopupMenuItem(
              value: item.key,
              checked: value == item.key,
              child: Text(item.value),
            ),
        ],
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(value == 0 ? 'All time' : 'Last $value days'),
              ),
              const Icon(Icons.expand_more),
            ],
          ),
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Material(
      shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
      child: Row(
        children: [
          for (final item in labels.entries)
            Expanded(
              child: Semantics(
                selected: value == item.key,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: value == item.key ? scheme.primary : null,
                    foregroundColor: value == item.key
                        ? scheme.onPrimary
                        : scheme.onSurface,
                    textStyle: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => select(item.key),
                  child: Text(item.value, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ActivityOverview extends StatelessWidget {
  const ActivityOverview(
    this.data,
    this.days, {
    super.key,
    this.embedded = false,
  });
  final bool embedded;
  final Summary data;
  final int days;

  @override
  Widget build(BuildContext context) {
    final now = data.current;
    final prior = data.previous;
    final active = now.days > 0;
    final theme = Theme.of(context);
    final short =
        MediaQuery.sizeOf(context).height < 650 || needsStack(context);
    final title = '${now.days} practice ${now.days == 1 ? "day" : "days"}';
    if (embedded) {
      // The adjoining history pane already names the date range.
      return BloomCard(
        compact: true,
        color: panelColor(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: [
            Text(title, style: theme.textTheme.headlineSmall),
            Text(
              '${durationText(now.seconds)} · ${now.count} ${now.count == 1 ? "activity" : "activities"}',
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          dateRange(context, data.start, data.end),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        if (!active)
          Panel([
            const SavedPageArt(),
            Text(
              'No practice in the last $days days',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
            const Marker(),
            const Text('Your earlier progress is still here.'),
          ])
        else
          BloomCard(
            compact: short,
            color: panelColor(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    height: 1.05,
                    fontSize: needsStack(context) ? 26 : 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (!short) const Marker(),
                if (short)
                  Text(
                    '${durationText(now.seconds)} · ${now.count} ${now.count == 1 ? "activity" : "activities"}',
                  ),
                if (prior != null)
                  Text(_change(now.days - prior.days))
                else if (data.coverage == data.end)
                  const Text('History started today.'),
              ],
            ),
          ),
        if (active && !short) _Totals(now, prior),
      ],
    );
  }

  String _change(int delta) {
    final period = 'the prior $days days';
    if (delta == 0) return 'Same number of days as $period';
    final count = delta.abs();
    return '$count ${delta > 0 ? "more" : "fewer"} ${count == 1 ? "day" : "days"} than $period';
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.now, this.prior);
  final Totals now;
  final Totals? prior;
  @override
  Widget build(BuildContext context) {
    final prev = prior;
    final exact =
        prev != null &&
        prev.seconds != now.seconds &&
        durationText(prev.seconds) == durationText(now.seconds);
    final entries = [
      (Icons.schedule, durationText(now.seconds, exact: exact)),
      (
        Icons.layers_outlined,
        '${now.count} ${now.count == 1 ? "activity" : "activities"}',
      ),
    ];
    final stacked = needsStack(context);
    return Flex(
      direction: stacked ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        for (final (icon, label) in entries)
          if (stacked)
            Choice(icon, label)
          else
            Expanded(child: Choice(icon, label)),
      ],
    );
  }
}
