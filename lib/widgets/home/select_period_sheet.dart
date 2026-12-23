// lib/widgets/home/select_period_sheet.dart
// Shared Home/Insights period picker: All Time, Cycle (every N week/month/
// year from a beginning date), Past Days, or a Date Range. The choice is
// stored in settings and applies to Home and Insights together.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../shared_widgets.dart';
import '../../theme/glass.dart';
import '../../theme/ember.dart';
import '../../utils/numerals.dart';
import '../motion.dart';

/// Opens the Select Period sheet. Applies the choice straight to settings.
Future<void> showSelectPeriodSheet(BuildContext context) {
  return showGlassSheet(
      context,
    builder: (_) => const _SelectPeriodSheet(),
  );
}

/// Human label for the current period, e.g. "All Time", "Past 30 days",
/// "Nov 1 - Today".
String periodLabel(BuildContext context, AppProvider app) {
  final l10n = AppLocalizations.of(context)!;
  final st = app.settings;
  switch (st.periodType) {
    case 'pastDays':
      return l10n.period_pastNDays(st.periodPastDays, Numerals.count(st.periodPastDays));
    case 'range':
      final r = app.periodRange;
      final fmt = AppDate('d MMM');
      if (r.from != null && r.to != null) {
        return '${fmt.format(r.from!)} - ${fmt.format(r.to!)}';
      }
      if (r.from != null) return '${l10n.period_from} ${fmt.format(r.from!)}';
      if (r.to != null) return '${l10n.period_to} ${fmt.format(r.to!)}';
      return l10n.period_dateRange;
    case 'cycle':
      final r = app.periodRange;
      if (r.from != null && r.to != null) {
        final sameYear = r.from!.year == r.to!.year;
        final fFmt = AppDate(sameYear ? 'd MMM' : 'd MMM yyyy');
        final tFmt = AppDate('d MMM');
        final today = DateTime.now();
        final isToday = r.to!.year == today.year &&
            r.to!.month == today.month &&
            r.to!.day == today.day;
        return '${fFmt.format(r.from!)} - ${isToday ? l10n.period_today : tFmt.format(r.to!)}';
      }
      return l10n.period_cycle;
    case 'all':
    default:
      return l10n.period_allTime;
  }
}

class _SelectPeriodSheet extends StatefulWidget {
  const _SelectPeriodSheet();

  @override
  State<_SelectPeriodSheet> createState() => _SelectPeriodSheetState();
}

class _SelectPeriodSheetState extends State<_SelectPeriodSheet> {
  late String _type;
  late final TextEditingController _cycleValCtrl;
  late String _cycleUnit;
  DateTime? _cycleStart;
  late final TextEditingController _pastDaysCtrl;
  DateTime? _rangeFrom;
  DateTime? _rangeTo;

  @override
  void initState() {
    super.initState();
    final st = context.read<AppProvider>().settings;
    _type = st.periodType;
    _cycleValCtrl =
        TextEditingController(text: st.periodCycleVal.toString());
    _cycleUnit = st.periodCycleUnit;
    _cycleStart = DateTime.tryParse(st.periodCycleStart);
    _pastDaysCtrl =
        TextEditingController(text: st.periodPastDays.toString());
    _rangeFrom = DateTime.tryParse(st.periodRangeFrom);
    _rangeTo = DateTime.tryParse(st.periodRangeTo);
  }

  @override
  void dispose() {
    _cycleValCtrl.dispose();
    _pastDaysCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime? d) =>
      d == null ? '—' : AppDate('d MMM yyyy').format(d);

  Future<void> _pickDate({
    required DateTime? initial,
    required void Function(DateTime) onPicked,
  }) async {
    final p = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (p != null) setState(() => onPicked(p));
  }

  Future<void> _apply() async {
    final app = context.read<AppProvider>();
    await app.setPeriod(
      type: _type,
      cycleVal: int.tryParse(_cycleValCtrl.text) ?? 1,
      cycleUnit: _cycleUnit,
      cycleStart: _cycleStart?.toIso8601String() ?? '',
      pastDays: int.tryParse(_pastDaysCtrl.text) ?? 30,
      rangeFrom: _rangeFrom?.toIso8601String() ?? '',
      rangeTo: _rangeTo?.toIso8601String() ?? '',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    Widget modeChip(String id, String label) => ChoiceChip(
          label: Text(label),
          selected: _type == id,
          onSelected: (_) => setState(() => _type = id),
        );

    Widget valueTile(String label, String value, VoidCallback onTap,
            {Widget? trailing}) =>
        PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(label,
              style: TextStyle(
                  fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6))),
          subtitle: Text(value,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          trailing: trailing,
          onTap: onTap,
        ));

    return SheetShell(
      showHandle: true,
      title: l10n.period_selectPeriod,
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          modeChip('all', l10n.period_allTime),
          modeChip('cycle', l10n.period_cycle),
          modeChip('pastDays', l10n.period_pastDays),
          modeChip('range', l10n.period_dateRange),
        ]),
        const SizedBox(height: 12),

        if (_type == 'cycle') ...[
          Row(children: [
            Text(l10n.period_every, style: const TextStyle(fontSize: 15)),
            const SizedBox(width: 8),
            SizedBox(
              width: 70,
              child: TextField(
                controller: _cycleValCtrl,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 12)),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppDropdownFormField<String>(
                value: _cycleUnit,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                items: [
                  DropdownMenuItem(
                      value: 'weeks', child: Text(l10n.recurring_weeks)),
                  DropdownMenuItem(
                      value: 'months', child: Text(l10n.recurring_months)),
                  DropdownMenuItem(
                      value: 'years', child: Text(l10n.recurring_years)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _cycleUnit = v);
                },
              ),
            ),
          ]),
          valueTile(
            l10n.period_beginning,
            _fmt(_cycleStart),
            () => _pickDate(
                initial: _cycleStart,
                onPicked: (d) => _cycleStart = d),
          ),
          Builder(builder: (ctx) {
            final val = int.tryParse(_cycleValCtrl.text) ?? 1;
            final start = _cycleStart ?? DateTime.now();
            final probe = AppSettings(
              periodType: 'cycle',
              periodCycleVal: val < 1 ? 1 : val,
              periodCycleUnit: _cycleUnit,
              periodCycleStart: start.toIso8601String(),
            );
            final r = AppProvider.periodRangeFor(probe);
            if (r.from == null || r.to == null) {
              return const SizedBox.shrink();
            }
            final l10n = AppLocalizations.of(ctx)!;
            final today = DateTime.now();
            final isToday = r.to!.year == today.year &&
                r.to!.month == today.month &&
                r.to!.day == today.day;
            final sameYear = r.from!.year == r.to!.year;
            final text =
                '${AppDate(sameYear ? 'd MMM' : 'd MMM yyyy').format(r.from!)} - '
                '${isToday ? l10n.period_today : AppDate('d MMM').format(r.to!)}';
            return Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(
                text,
                style: TextStyle(
                    fontSize: 12,
                    color: cs.primary,
                    fontWeight: FontWeight.w600),
              ),
            );
          }),
        ],

        if (_type == 'pastDays') ...[
          valueTile(
            l10n.period_pastDays,
            _pastDaysCtrl.text,
            () {},
          ),
          TextField(
            controller: _pastDaysCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              isDense: true,
              suffixText: l10n.recurring_days,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
        ],

        if (_type == 'range') ...[
          valueTile(l10n.period_from, _fmt(_rangeFrom),
              () => _pickDate(
                  initial: _rangeFrom, onPicked: (d) => _rangeFrom = d)),
          valueTile(l10n.period_to, _fmt(_rangeTo),
              () => _pickDate(
                  initial: _rangeTo, onPicked: (d) => _rangeTo = d)),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() {
                _rangeFrom = null;
                _rangeTo = null;
              }),
              child: Text(l10n.period_clear),
            ),
          ),
        ],

        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: sheetActionStyle(),
            onPressed: _apply,
            child: Text(l10n.period_apply),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
