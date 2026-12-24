// lib/screens/gam3ya_detail_screen.dart
// Full detail view for one Gam3ya circle: where it stands, its turn, and every
// contribution period. Paying a period creates the expense transaction;
// removing a payment deletes it - the two stay in strict two-way sync.
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import '../widgets/payment_sheets.dart';
import '../widgets/gam3ya_sheets.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'gam3ya_screen.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';

class Gam3yaDetailScreen extends StatelessWidget {
  final String gam3yaId;
  const Gam3yaDetailScreen({super.key, required this.gam3yaId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final g = app.gam3yas.where((x) => x.id == gam3yaId).firstOrNull;
    if (g == null) {
      return Scaffold(
        backgroundColor: Ember.bg,
        body: EmberPage(
          glowColor: const Color(0x00000000),
          child: Center(
            child: Text(l10n.gam3ya_empty,
                style: const TextStyle(color: Ember.muted)),
          ),
        ),
      );
    }

    final today = DateTime.now();
    final currency = g.currency.isEmpty ? app.settings.currency : g.currency;
    String fmt(double v) => formatAmount(v, currency);
    final payments = app.gam3yaPaymentsFor(g.id);
    final byIndex = {for (final p in payments) p.monthIndex: p};
    // Skipped periods are not paid; count real payments only.
    final tracked = app.gam3yaTrackedPaid(g.id);
    final paid = g.paidMonths(today, tracked: tracked);
    final progress = g.durationMonths <= 0
        ? 0.0
        : (paid / g.durationMonths).clamp(0.0, 1.0);
    final derivedTurn = app.derivedGam3yaTurn(g);
    final turnKnown = g.hasTurn || derivedTurn != null;

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
        glowColor: const Color(0x00000000),
        child: Column(
          children: [
            EmberHeader(
              title: g.name.isEmpty ? l10n.gam3ya_title : g.name,
              onBack: () => Navigator.maybePop(context),
              // The certificate detail carries both actions in this corner, and
              // the two detail screens should not disagree about that.
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => openGam3yaSheet(context, g),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    color: Ember.muted,
                    tooltip: l10n.gam3ya_edit,
                  ),
                  IconButton(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(l10n.gam3ya_delete),
                          content: Text(l10n.gam3ya_deleteBody),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(l10n.gam3ya_cancel),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(l10n.gam3ya_delete),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await app.deleteGam3yaWithUndo(g.id);
                        if (context.mounted) Navigator.maybePop(context);
                      }
                    },
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: Ember.muted,
                    tooltip: l10n.gam3ya_delete,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: staggerChildren([
                  // A tap from the activity log names this circle by id, and the
                  // hero card says "I am here" once.
                  FlashOnTarget(
                    kind: 'gam3ya',
                    id: g.id,
                    radius: 20,
                    child: EmberCard(
                    hero: true,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.gam3ya_ofPaid(Numerals.count(paid),
                              Numerals.count(g.durationMonths)),
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Ember.surfaceAlt,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Ember.accent),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _stat(
                                  l10n.gam3ya_monthly, fmt(g.monthlyAmount)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _stat(l10n.gam3ya_payout,
                                  fmt(g.payoutAmount),
                                  accent: true),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Ember.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: turnKnown
                                    ? Ember.lineStrong
                                    : const Color(0x33FF9A82)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event_repeat_rounded,
                                  size: 16,
                                  color: turnKnown ? Ember.muted : Ember.faint),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.gam3ya_turnRow,
                                      style: const TextStyle(
                                        color: Ember.muted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (!g.hasTurn && derivedTurn != null)
                                      Text(
                                        l10n.gam3ya_turnDerived(
                                            AppDate('d MMM yyyy').format(
                                                g.dueDateForMonth(
                                                    derivedTurn - 1))),
                                        style: const TextStyle(
                                            color: Ember.faint,
                                            fontSize: 10.5),
                                      )
                                    else if (!turnKnown)
                                      Text(
                                        l10n.gam3ya_turnUnsetHint,
                                        style: const TextStyle(
                                            color: Ember.faint,
                                            fontSize: 10.5),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                g.hasTurn
                                    ? l10n.gam3ya_turnValue(
                                        Numerals.count(g.turnMonth),
                                        AppDate('d MMM yyyy')
                                            .format(g.payoutDate!),
                                      )
                                    : (derivedTurn == null
                                        ? l10n.gam3ya_turnNotSet
                                        : l10n.gam3ya_turnValue(
                                            Numerals.count(derivedTurn),
                                            AppDate('d MMM yyyy').format(
                                                g.dueDateForMonth(
                                                    derivedTurn - 1)),
                                          )),
                                style: TextStyle(
                                  color: turnKnown ? Ember.text : Ember.muted,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (g.memberCount > 0 || (g.adminFee ?? 0) > 0) ...[
                          const SizedBox(height: 10),
                          Text(
                            [
                              if (g.memberCount > 0)
                                '${l10n.gam3ya_members}: ${Numerals.count(g.memberCount)}',
                              if ((g.adminFee ?? 0) > 0)
                                '${l10n.gam3ya_adminFeeShort}: ${fmt(g.adminFee!)}',
                            ].join('  ·  '),
                            style: const TextStyle(
                                color: Ember.faint, fontSize: 11.5),
                          ),
                        ],
                      ],
                    ),
                    ),
                  ),
                  EmberSectionTitle(
                    l10n.gam3ya_periods,
                    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                  ),
                  EmberCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < g.durationMonths; i++)
                          _periodRow(context, l10n, app, g, i, byIndex[i], fmt,
                              last: i == g.durationMonths - 1),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, {bool accent = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              color: Ember.faint, fontSize: 11, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: accent ? Ember.income : Ember.text,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }

  Widget _periodRow(
    BuildContext context,
    AppLocalizations l10n,
    AppProvider app,
    Gam3ya g,
    int index,
    Gam3yaPaymentRecord? payment,
    String Function(double) fmt, {
    required bool last,
  }) {
    final due = g.dueDateForMonth(index);
    final baselinePaid = payment == null && index < g.monthsPaid;
    final isPaid = payment != null || baselinePaid;
    final skipped = payment != null && payment.isSkipped;

    Widget status;
    if (skipped) {
      status = Text(
        l10n.gam3ya_periodSkipped(AppDate('d MMM yyyy').format(payment.date)),
        style: const TextStyle(fontSize: 11.5, color: Ember.faint),
      );
    } else if (payment != null) {
      status = Text(
        l10n.gam3ya_periodPaidOn(AppDate('d MMM yyyy').format(payment.date)),
        style: const TextStyle(fontSize: 11.5, color: Ember.income),
      );
    } else if (baselinePaid) {
      status = Text(
        l10n.gam3ya_periodPaidBaseline,
        style: const TextStyle(fontSize: 11.5, color: Ember.income),
      );
    } else {
      status = Text(
        AppDate('d MMM yyyy').format(due),
        style: const TextStyle(fontSize: 11.5, color: Ember.muted),
      );
    }

    return InkWell(
      onTap: payment != null
          ? () => showGam3yaLogSheet(context,
              circle: g,
              mode: Gam3yaSheetMode.edit,
              index: index,
              record: payment)
          : null,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: Ember.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: isPaid
                    ? Ember.income.withValues(alpha: skipped ? 0.06 : 0.14)
                    : Ember.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPaid ? Icons.check_rounded : Icons.schedule_outlined,
                size: 14,
                color: isPaid
                    ? (skipped ? Ember.faint : Ember.income)
                    : Ember.faint,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${Numerals.count(index + 1)} · ${fmt(g.monthlyAmount)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Ember.text,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  status,
                ],
              ),
            ),
            if (payment != null)
              const Icon(Icons.edit_outlined, size: 16, color: Ember.faint)
            else if (!baselinePaid)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    key: Key('gam3yaSkip$index'),
                    style: TextButton.styleFrom(
                      foregroundColor: Ember.faint,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () async {
                      AppHaptics.tap(context, HapticStrength.light);
                      final confirmed = await showPaymentConfirmSheet(context,
                          skip: true,
                          initial: g.dueDateForMonth(index),
                          summary: paymentSummaryLine(
                              g.name,
                              g.monthlyAmount,
                              g.currency.isEmpty
                                  ? app.settings.currency
                                  : g.currency,
                              l10n.recurring_amountVaries));
                      if (confirmed?.at != null && context.mounted) {
                        await app.skipGam3yaMonth(g, index,
                            date: g.dueDateForMonth(index));
                      }
                    },
                    child: Text(l10n.gam3ya_skip),
                  ),
                  TextButton(
                    key: Key('gam3yaPay$index'),
                    style: TextButton.styleFrom(
                      foregroundColor: Ember.accent,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => _markPaid(context, l10n, app, g, index),
                    child: Text(l10n.gam3ya_markPaid),
                  ),
                ],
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
}
