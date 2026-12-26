import 'package:material_ui/material_ui.dart';

import 'next_step.dart';
import '../data/store.dart';
import 'summary.dart';
import '../shared/art.dart';
import '../shared/widgets.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage(this.summary, {super.key, this.embedded = false});
  final bool embedded;
  final Summary summary;

  @override
  Widget build(BuildContext context) {
    final byDay = summary.current.byDay;
    final times = {
      for (final entry in byDay.entries)
        entry.key: entry.value.fold<int>(0, (s, item) => s + item.seconds),
    };
    final maximum = times.values.fold<int>(1, (max, s) => s > max ? s : max);
    final days = embedded
        ? (times.keys.toList()..sort((a, b) => b.compareTo(a)))
        : null;
    final period = dateRange(context, summary.start, summary.end);
    return _HistoryList(
      title: 'Practice history',
      embedded: embedded,
      overview: embedded ? null : _HistoryTotals(summary),
      subtitle: embedded
          ? period
          : '$period\n${summary.current.count} ${summary.current.count == 1 ? 'activity' : 'activities'} · ${durationText(summary.current.seconds, exact: true)}',
      count: days?.length ?? summary.end.difference(summary.start).inDays + 1,
      itemBuilder: (context, index) {
        final day = days?[index] ?? summary.end.subtract(Duration(days: index));
        final date = shortDate(context, day);
        final items = byDay[day];
        if (items == null) {
          final since = summary.coverage;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(date),
                Text(
                  since == null || day.isBefore(since)
                      ? 'No history available'
                      : 'No practice',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }
        return _DailyActivity(
          label: date,
          seconds: times[day]!,
          maximum: maximum,
          count: items.length,
          onTap: () => openPage(context, AttemptsPage(date, items)),
        );
      },
    );
  }
}

class _DailyActivity extends StatelessWidget {
  const _DailyActivity({
    required this.label,
    required this.seconds,
    required this.maximum,
    required this.count,
    required this.onTap,
  });
  final String label;
  final int seconds, maximum, count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final time = durationText(seconds, exact: seconds % 60 != 0);
    final chart = ExcludeSemantics(
      child: LinearProgressIndicator(
        value: seconds / maximum,
        borderRadius: BorderRadius.circular(8),
        minHeight: 9,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
    );
    final wide = !needsStack(context);
    return Semantics(
      label: '$count ${count == 1 ? "activity" : "activities"}',
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          backgroundColor: panelColor(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: wide
            ? Row(
                spacing: 8,
                children: [
                  Expanded(flex: 4, child: Text(label)),
                  Expanded(flex: 3, child: chart),
                  Expanded(
                    flex: 3,
                    child: Text(time, textAlign: TextAlign.end),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(label),
                  Text('$count completed · $time'),
                  chart,
                ],
              ),
      ),
    );
  }
}

class AttemptsPage extends StatelessWidget {
  const AttemptsPage(
    this.title,
    this.attempts, {
    this.skill = false,
    super.key,
  });
  final String title;
  final List<Attempt> attempts;
  final bool skill;

  @override
  Widget build(BuildContext context) {
    return _HistoryList(
      title: title,
      subtitle: skill
          ? 'All time · Select an exercise to review it.'
          : 'Practice activities · Select one to try it again.',
      overview: skill && attempts.isNotEmpty && attempts.every((a) => a.isCheck)
          ? Panel([
              ArtPair(
                Art.notes,
                height: 86,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Heading(
                      '${attempts.where((a) => a.correct == true).length} of ${attempts.length} correct',
                    ),
                    const Text('First answers only'),
                  ],
                ),
              ),
            ])
          : null,
      count: attempts.length,
      itemBuilder: (context, i) {
        final item = attempts[i];
        final page = reviewActivity(item);
        return Choice(
          Icons.history,
          item.title,
          detail: [
            '${item.area} · ${shortDate(context, item.date)}',
            if (item.seconds > 0) durationText(item.seconds, exact: true),
            if (item.correct != null)
              item.correct!
                  ? (skill ? 'Correct first choice' : 'Correct answer')
                  : (skill ? 'Review first choice' : 'Review answer'),
            if (item.total != null)
              '${item.assisted ? "With help" : "First listen"} · ${item.score}/${item.total}',
            if (item.rating != null) item.rating!,
            if (item.focus != null) item.focus!,
            if (item.confidence != null) 'Confidence · ${item.confidence}/5',
          ].join('\n'),
          onTap: page == null ? null : () => openPage(context, page),
        );
      },
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.itemBuilder,
    this.overview,
    this.embedded = false,
  });
  final String title, subtitle;
  final Widget? overview;
  final bool embedded;
  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView.separated(
              padding: embedded
                  ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                  : const EdgeInsets.all(16),
              itemCount: 1 + count,
              separatorBuilder: (_, _) => SizedBox(height: embedded ? 3 : 10),
              itemBuilder: (context, index) => index == 0
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (embedded)
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          )
                        else
                          PageHeading(title),
                        Text(subtitle),
                        if (overview != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: overview,
                          ),
                        if (count == 0)
                          const Text(
                            'No results yet. Visit Practice to get started.',
                          ),
                      ],
                    )
                  : itemBuilder(context, index - 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryTotals extends StatelessWidget {
  const _HistoryTotals(this.data);
  final Summary data;

  @override
  Widget build(BuildContext context) {
    final now = data.current;
    final prior = data.previous;
    final length = data.end.difference(data.start).inDays + 1;
    final from = data.start.subtract(Duration(days: length));
    final through = data.start.subtract(const Duration(days: 1));
    final exact =
        prior != null &&
        prior.seconds != now.seconds &&
        durationText(prior.seconds) == durationText(now.seconds);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (length == 7 && prior == null) _WeekStrip(data),
        if (prior != null) ...[
          Text('Compared with ${dateRange(context, from, through)}'),
          Panel([
            _Comparison('Days', '${prior.days}', '${now.days}'),
            _Comparison(
              'Time',
              durationText(prior.seconds, exact: exact),
              durationText(now.seconds, exact: exact),
            ),
            _Comparison('Activities', '${prior.count}', '${now.count}'),
          ]),
        ],
        const Heading('Daily activity'),
      ],
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison(this.label, this.before, this.after);
  final String label, before, after;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label, previously $before, now $after',
    excludeSemantics: true,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 4,
      spacing: 12,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(before),
            const Icon(Icons.arrow_forward_rounded, size: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: panelColor(context, gold: true),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                after,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Distinguish an inactive day from an unknown day before history started.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip(this.data);
  final Summary data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final stacked = needsStack(context);
    return Panel([
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 4,
        runSpacing: 8,
        children: [
          for (var index = 0; index < 7; index++)
            _day(
              context,
              data.start.add(Duration(days: index)),
              colors,
              stacked,
            ),
        ],
      ),
      ArtPair(
        Art.sprout,
        height: 72,
        child: Heading(
          '${data.current.days} practice ${data.current.days == 1 ? "day" : "days"}',
        ),
      ),
    ]);
  }

  Widget _day(
    BuildContext context,
    DateTime day,
    ColorScheme colors,
    bool stacked,
  ) {
    final active = data.current.byDay.containsKey(day);
    final coverage = data.coverage;
    final unknown = !active && (coverage == null || day.isBefore(coverage));
    final initial = MaterialLocalizations.of(
      context,
    ).narrowWeekdays[day.weekday % 7];
    final state = active
        ? 'Practiced'
        : unknown
        ? 'History unavailable'
        : 'No practice';
    return Semantics(
      label: '${shortDate(context, day)} · $state',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(initial, style: Theme.of(context).textTheme.titleSmall),
          Icon(
            active
                ? Icons.check_circle
                : unknown
                ? Icons.remove_circle_outline
                : Icons.circle_outlined,
            size: stacked ? 24 : 28,
            color: active ? colors.primary : colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
