// lib/screens/outlook_screen.dart
// note: Rolling three-month cash-flow outlook. Shows what is genuinely free to
// spend now, then walks the next three months from scheduled commitments and
// real spending history. All maths lives in lib/providers/forecast.dart.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../providers/forecast.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

class OutlookScreen extends StatefulWidget {
  const OutlookScreen({super.key});

  @override
  State<OutlookScreen> createState() => _OutlookScreenState();
}

class _OutlookScreenState extends State<OutlookScreen> {
  final Set<int> _expanded = {0};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final currency = app.settings.currency;
    String fmt(double v) => formatAmount(v, currency);

    final plan = app.buildOutlook();
    final first = plan.isNotEmpty ? plan.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.outlook_title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _summaryCard(context, l10n, cs, app, first, fmt),
          const SizedBox(height: 16),
          for (var i = 0; i < plan.length; i++) ...[
            _monthCard(context, l10n, cs, plan[i], i, fmt),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l10n.outlook_estimateNote,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    AppProvider app,
    ForecastMonth? first,
    String Function(double) fmt,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.outlook_availableNow,
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.4,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            fmt(app.availableCashNow),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _stat(
                  cs,
                  l10n.outlook_safeToSpend,
                  fmt(first?.safeToSpend ?? 0),
                  accent: true,
                ),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _editReserve(context, l10n, app, cs),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: _stat(
                      cs,
                      l10n.outlook_reserve,
                      fmt(app.settings.minCashReserve),
                      hint: l10n.outlook_editReserve,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(
    ColorScheme cs,
    String label,
    String value, {
    bool accent = false,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: accent ? cs.primary : cs.onSurface,
          ),
        ),
        if (hint != null)
          Text(
            hint,
            style: TextStyle(
              fontSize: 10.5,
              color: cs.primary.withValues(alpha: 0.9),
            ),
          ),
      ],
    );
  }

  Widget _monthCard(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    ForecastMonth m,
    int index,
    String Function(double) fmt,
  ) {
    final isOpen = _expanded.contains(index);
    final monthName = DateFormat.MMMM().format(m.month);
    final year = m.month.year;
    final negative = m.closing < 0;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              AppHaptics.tap(context, HapticStrength.selection);
              setState(() {
                if (isOpen) {
                  _expanded.remove(index);
                } else {
                  _expanded.add(index);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$monthName $year',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l10n.outlook_closing,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        fmt(m.closing),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: negative ? kDangerColor : cs.onSurface,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        isOpen
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 22,
                        color: cs.onSurface.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _mini(
                          cs,
                          l10n.outlook_income,
                          fmt(m.income),
                          kSuccessColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _mini(
                          cs,
                          l10n.outlook_bills,
                          fmt(m.commitments),
                          cs.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _mini(
                          cs,
                          l10n.outlook_variable,
                          fmt(m.variableEstimate),
                          cs.onSurface.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isOpen) ...[
            Divider(height: 1, color: hairlineBorderColor(cs)),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _line(cs, l10n.outlook_opening, fmt(m.opening)),
                  if (m.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        l10n.outlook_nothingScheduled,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  for (final item in m.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 42,
                            child: Text(
                              DateFormat.MMMd().format(item.date),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                          Text(
                            '${item.isIncome ? '+' : '−'}${fmt(item.amount)}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: item.isIncome ? kSuccessColor : cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (m.variableEstimate > 0) ...[
                    const SizedBox(height: 6),
                    _line(
                      cs,
                      l10n.outlook_variableEstimate,
                      '${fmt(m.variableLow)} – ${fmt(m.variableHigh)}',
                      muted: true,
                    ),
                  ],
                  const SizedBox(height: 6),
                  _line(cs, l10n.outlook_netChange, fmt(m.net), bold: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _mini(ColorScheme cs, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: cs.onSurface.withValues(alpha: 0.55),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    );
  }

  Widget _line(
    ColorScheme cs,
    String label,
    String value, {
    bool bold = false,
    bool muted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: cs.onSurface.withValues(alpha: muted ? 0.55 : 0.7),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: cs.onSurface.withValues(alpha: muted ? 0.6 : 1),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editReserve(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    ColorScheme cs,
  ) async {
    final controller = TextEditingController(
      text: app.settings.minCashReserve == 0
          ? ''
          : app.settings.minCashReserve.toStringAsFixed(2),
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.outlook_reserveTitle,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.outlook_reserveBody,
              style: TextStyle(
                fontSize: 12.5,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.outlook_reserve,
                suffixText: app.settings.currency,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final v = double.tryParse(controller.text.trim()) ?? 0;
                  app.updateSetting('minCashReserve', v < 0 ? 0 : v);
                  AppHaptics.tap(ctx, HapticStrength.light);
                  Navigator.pop(ctx);
                },
                child: Text(l10n.outlook_save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
