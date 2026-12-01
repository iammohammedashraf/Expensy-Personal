// lib/screens/gam3ya_detail_screen.dart
// Full detail view for one Gam3ya circle: summary, payout, and the list of
// contribution periods. Paying a period creates the expense transaction;
// removing a payment deletes it - the two stay in strict two-way sync.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../widgets/payment_sheets.dart';
import '../widgets/gam3ya_sheets.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';

class Gam3yaDetailScreen extends StatelessWidget {
  final String gam3yaId;
  const Gam3yaDetailScreen({super.key, required this.gam3yaId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final g = app.gam3yas.where((x) => x.id == gam3yaId).firstOrNull;
    if (g == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.gam3ya_title)),
        body: Center(child: Text(l10n.gam3ya_empty)),
      );
    }

    final today = DateTime.now();
    final currency = g.currency.isEmpty ? app.settings.currency : g.currency;
    String fmt(double v) => formatAmount(v, currency);
    final payments = app.gam3yaPaymentsFor(g.id);
    final byIndex = {for (final p in payments) p.monthIndex: p};
    final tracked = payments.length;
    final paid = g.paidMonths(today, tracked: tracked);
    final progress = g.durationMonths <= 0
        ? 0.0
        : (paid / g.durationMonths).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(g.name.isEmpty ? l10n.gam3ya_title : g.name),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: staggerChildren([
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: hairlineBorderColor(cs)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.gam3ya_ofPaid(paid, g.durationMonths),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: cs.onSurface.withValues(alpha: 0.08),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _stat(cs, l10n.gam3ya_monthly, fmt(g.monthlyAmount)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _stat(
                        cs,
                        l10n.gam3ya_payout,
                        fmt(g.payoutAmount),
                        accent: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.gam3ya_payoutLine(
                    fmt(g.payoutAmount),
                    DateFormat('d MMM yyyy').format(g.payoutDate),
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                if (g.memberCount > 0 || (g.adminFee ?? 0) > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (g.memberCount > 0)
                        '${l10n.gam3ya_members}: ${g.memberCount}',
                      if ((g.adminFee ?? 0) > 0)
                        '${l10n.gam3ya_adminFeeShort}: ${fmt(g.adminFee!)}',
                    ].join('  ·  '),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.gam3ya_periods,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < g.durationMonths; i++)
            _periodRow(context, l10n, cs, app, g, i, byIndex[i], fmt),
        ]),
      ),
    );
  }

  Widget _stat(ColorScheme cs, String label, String value,
      {bool accent = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: accent ? cs.primary : cs.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _periodRow(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    AppProvider app,
    Gam3ya g,
    int index,
    Gam3yaPaymentRecord? payment,
    String Function(double) fmt,
  ) {
    final due = g.dueDateForMonth(index);
    final baselinePaid = payment == null && index < g.monthsPaid;

    Widget status;
    if (payment != null && payment.isSkipped) {
      status = Text(
        l10n.gam3ya_periodSkipped(
            DateFormat('d MMM yyyy').format(payment.date)),
        style: const TextStyle(fontSize: 11.5, color: kWarningColor),
      );
    } else if (payment != null) {
      status = Text(
        l10n.gam3ya_periodPaidOn(DateFormat('d MMM yyyy').format(payment.date)),
        style: const TextStyle(fontSize: 11.5, color: kSuccessColor),
      );
    } else if (baselinePaid) {
      status = Text(
        l10n.gam3ya_periodPaidBaseline,
        style: const TextStyle(fontSize: 11.5, color: kSuccessColor),
      );
    } else {
      status = Text(
        DateFormat('d MMM yyyy').format(due),
        style: TextStyle(
          fontSize: 11.5,
          color: cs.onSurface.withValues(alpha: 0.55),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: hairlineBorderColor(cs)),
      ),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
          radius: 15,
          backgroundColor: (payment != null || baselinePaid)
              ? kSuccessColor.withValues(alpha: 0.12)
              : cs.onSurface.withValues(alpha: 0.06),
          child: Icon(
            payment != null || baselinePaid
                ? Icons.check
                : Icons.schedule_outlined,
            size: 15,
            color: payment != null || baselinePaid
                ? kSuccessColor
                : cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        title: Text(
          '${index + 1} · ${fmt(g.monthlyAmount)}',
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
        subtitle: status,
        onTap: payment != null
            ? () => showGam3yaLogSheet(context,
                circle: g,
                mode: Gam3yaSheetMode.edit,
                index: index,
                record: payment)
            : null,
        trailing: payment != null
            ? Icon(Icons.edit_outlined,
                size: 18, color: cs.onSurface.withValues(alpha: 0.5))
            : baselinePaid
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        key: Key('gam3yaSkip$index'),
                        onPressed: () async {
                          AppHaptics.tap(context, HapticStrength.light);
                          final ok = await showPaymentConfirmSheet(context,
                              skip: true,
                              initial: g.dueDateForMonth(index),
                              summary:
                                  '${g.name} · ${formatAmount(g.monthlyAmount, g.currency.isEmpty ? app.settings.currency : g.currency)}');
                          if (ok != null && context.mounted) {
                            await app.skipGam3yaMonth(g, index,
                                date: g.dueDateForMonth(index));
                          }
                        },
                        child: Text(l10n.gam3ya_skip),
                      ),
                      TextButton(
                        key: Key('gam3yaPay$index'),
                        onPressed: () => _markPaid(context, l10n, app, g, index),
                        child: Text(l10n.gam3ya_markPaid),
                      ),
                    ],
                  ),
      ),
    );
  }

  Future<void> _markPaid(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    Gam3ya g,
    int index,
  ) async {
    AppHaptics.tap(context, HapticStrength.light);
    await showGam3yaLogSheet(context,
        circle: g, mode: Gam3yaSheetMode.pay, index: index);
  }

  Future<String?> _pickAccount(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
  ) {
    return showModalBottomSheet<String>(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.gam3ya_chooseAccount,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            for (final a in app.accounts)
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(a.name),
                subtitle: Text(formatAmount(a.balance, a.currency)),
                onTap: () => Navigator.pop(ctx, a.id),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmUnpay(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    Gam3yaPaymentRecord payment,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.gam3ya_unpay),
        content: Text(l10n.gam3ya_unpayConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.gam3ya_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.gam3ya_unpay),
          ),
        ],
      ),
    );
    if (ok == true) {
      AppHaptics.tap(context, HapticStrength.light);
      await app.unmarkGam3yaMonthPaid(payment);
    }
  }
}
