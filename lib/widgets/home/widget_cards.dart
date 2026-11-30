// lib/widgets/home/widget_cards.dart
// Glanceable mini-cards for Debts & Loans, Instalments, Gam3ya, Cards and
// Recurring: one or two numbers each, tap opens the feature. Small standalone
// widgets so follow-up tweaks stay one-file changes.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../screens/accounts_screen.dart';
import '../../screens/card_instalments_screen.dart';
import '../../screens/gam3ya_screen.dart';
import '../../screens/lended_screen.dart';
import '../../screens/loans_screen.dart';
import '../../screens/recurring_screen.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptics.dart';

double _monthlyOf(RecurringPayment r) {
  final v = r.freqVal < 1 ? 1 : r.freqVal;
  switch (r.freqUnit) {
    case 'days':
      return r.amount * 30 / v;
    case 'weeks':
      return r.amount * 52 / 12 / v;
    case 'years':
      return r.amount / 12 / v;
    default:
      return r.amount / v; // months
  }
}

class HomeWidgetCards extends StatelessWidget {
  const HomeWidgetCards({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final currency = app.settings.currency;
    final hideBalance = app.settings.hideBalance;
    String fmt(double v) => formatAmount(v, currency);

    final now = DateTime.now();

    // Debts & Loans numbers.
    final owedToYou = app.totalLentMoneyValue;
    final youOwe = app.totalBorrowedMoneyValue + app.totalOutstandingLoanDebt;

    // Instalments.
    final plans = app.recurring
        .where((r) =>
            r.recurringType == 'installment' &&
            r.paymentType == 'expense' &&
            !r.isInstallmentEnded)
        .toList();
    final instalMonthly = plans.fold<double>(0, (s, r) => s + _monthlyOf(r));

    // Gam3ya: active = payout not received and months still remaining.
    final activeCircles = app.gam3yas
        .where((g) =>
            !g.payoutReceived &&
            g.remainingMonths(now, tracked: app.gam3yaTrackedPaid(g.id)) > 0)
        .toList();
    final gam3yaRemaining = activeCircles.fold<double>(
        0,
        (s, g) =>
            s +
            g.monthlyAmount *
                g.remainingMonths(now, tracked: app.gam3yaTrackedPaid(g.id)));

    // Cards.
    final cards =
        app.accounts.where((a) => a.isCard || a.isPaylater).toList();
    final availableCredit = cards
        .where((a) => a.isCreditLike)
        .fold<double>(
            0, (s, a) => s + app.getCreditCardStatement(a).availableCredit);

    // Recurring (subscriptions, not instalments).
    final subs = app.recurring
        .where((r) => r.recurringType != 'installment')
        .toList();
    final subsMonthly = subs.fold<double>(0, (s, r) => s + _monthlyOf(r));

    void open(Widget screen) {
      AppHaptics.tap(context, HapticStrength.light);
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          // Debts & Loans: one obligation bucket covering both directions.
          _DebtsLoansCard(
            owedToYou: hideBalance ? null : fmt(owedToYou),
            youOwe: hideBalance ? null : fmt(youOwe),
            onTap: () => _showDebtsSheet(context, l10n,
                owedToYou: hideBalance ? null : fmt(owedToYou),
                youOwe: hideBalance ? null : fmt(youOwe)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniCard(
                  icon: Icons.credit_score_outlined,
                  title: l10n.card_instalments,
                  value: hideBalance ? '• • •' : fmt(instalMonthly),
                  subtitle:
                      '${l10n.home_perMonth} · ${l10n.home_activeCount(plans.length)}',
                  onTap: () => open(const CardInstalmentsScreen()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniCard(
                  icon: Icons.groups_2_outlined,
                  title: l10n.gam3ya_title,
                  value: hideBalance ? '• • •' : fmt(gam3yaRemaining),
                  subtitle: l10n.home_circlesCount(activeCircles.length),
                  onTap: () => open(const Gam3yaScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniCard(
                  icon: Icons.credit_card_outlined,
                  title: l10n.more_cards,
                  value: hideBalance ? '• • •' : fmt(availableCredit),
                  subtitle: l10n.home_cardsCount(cards.length),
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    app.accountsTabNotifier.value = 1;
                    if (!app.goToTab('accounts')) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AccountsScreen()),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniCard(
                  icon: Icons.repeat_rounded,
                  title: l10n.main_recurring,
                  value: hideBalance ? '• • •' : fmt(subsMonthly),
                  subtitle:
                      '${l10n.home_perMonth} · ${l10n.home_activeCount(subs.length)}',
                  onTap: () => open(const RecurringScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

  /// Debts & Loans is one bucket, so the tap picks which side to open.
  void _showDebtsSheet(
    BuildContext context,
    AppLocalizations l10n, {
    String? owedToYou,
    String? youOwe,
  }) {
    AppHaptics.tap(context, HapticStrength.light);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.handshake_outlined, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Text(
                      l10n.home_debtsLoans,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: Icon(Icons.south_west_rounded, color: kSuccessColor),
                title: Text(l10n.home_owedToYou),
                trailing: Text(
                  owedToYou ?? '• • •',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: kSuccessColor),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LendedScreen()));
                },
              ),
              ListTile(
                leading: Icon(Icons.north_east_rounded, color: kDangerColor),
                title: Text(l10n.home_youOwe),
                trailing: Text(
                  youOwe ?? '• • •',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: kDangerColor),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoansScreen()));
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

class _DebtsLoansCard extends StatelessWidget {
  final String? owedToYou;
  final String? youOwe;
  final VoidCallback onTap;

  const _DebtsLoansCard({
    required this.owedToYou,
    required this.youOwe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.handshake_outlined, size: 15, color: cs.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.home_debtsLoans,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      size: 18, color: cs.onSurface.withValues(alpha: 0.35)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _Direction(
                      label: l10n.home_owedToYou,
                      value: owedToYou ?? '• • •',
                      color: kSuccessColor,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: cs.outlineVariant.withValues(alpha: 0.4),
                  ),
                  Expanded(
                    child: _Direction(
                      label: l10n.home_youOwe,
                      value: youOwe ?? '• • •',
                      color: kDangerColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Direction extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Direction(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w900, color: color),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _MiniCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: cs.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
