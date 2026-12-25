// lib/widgets/split_transaction_sheet.dart
//
// The breakdown of a payment that was split across categories: what the
// payment was, what it came out of, and each part with its share. Rebuilt in
// the Ember language with the ledger it opens from.
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/add_transaction_screen.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import 'transactions/ember_ledger.dart';
import 'transactions/transaction_row.dart';

class SplitTransactionSheet extends StatelessWidget {
  final AppTransaction transaction;
  final List<TransactionSplit> splits;
  final AppProvider app;

  const SplitTransactionSheet({
    super.key,
    required this.transaction,
    required this.splits,
    required this.app,
  });

  static Future<void> show(
    BuildContext context, {
    required AppTransaction transaction,
    required List<TransactionSplit> splits,
    required AppProvider app,
  }) {
    AppHaptics.tap(context, HapticStrength.light);
    return showGlassSheet(
      context,
      builder: (_) => SplitTransactionSheet(
        transaction: transaction,
        splits: splits,
        app: app,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final acc = app.accountById(transaction.accountId);
    final accCurrency = acc?.currency ?? app.settings.currency;
    final displayCurrency =
        transaction.currency.isNotEmpty ? transaction.currency : accCurrency;
    final totalAmount = transaction.amount > 0 ? transaction.amount : 1.0;
    final isIncome = transaction.type == 'income';
    final accent = isIncome ? Ember.income : Ember.accent;

    return EmberPage(
      ground: false,
      glow: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        decoration: glassDecoration(
          base: Ember.surfaceSunken,
          radius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Ember.lineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 18, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.split_transactions_breakdown,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Ember.tint(Ember.transferSoft, 0.14),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                          color: Ember.tint(Ember.transferSoft, 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.call_split_rounded,
                            size: 12, color: Ember.transferSoft),
                        const SizedBox(width: 4),
                        Text(
                          l10n.transactions_splitParts(
                              splits.length, Numerals.count(splits.length)),
                          style: const TextStyle(
                            color: Ember.transferSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
                children: [
                  EmberGroup(
                    children: [
                      // The payment, then its parts, then the sum: one group,
                      // one row shape, so the parent and its children read as
                      // the same kind of thing.
                      TransactionRow(
                        data: transactionRowData(
                          app,
                          transaction,
                          localeName: localeName,
                          feeTag: l10n.transactions_feeTag,
                          splitLabel: l10n.chip_split,
                          correctionLabel: l10n.correction_title,
                          transferLabel: l10n.transfer_transfer,
                          incomeLabel: l10n.transactions_income,
                          expenseLabel: l10n.add_transaction_expense,
                          correctionDepositLabel: l10n.correction_deposit,
                          correctionWithdrawalLabel:
                              l10n.correction_withdrawal,
                        ),
                        onTap: _openTransactionEditor(context),
                        onLongPress: () {},
                      ),
                      for (final split in splits) _splitRow(context, split,
                          totalAmount, displayCurrency, accent, l10n),
                      _totalRow(totalAmount, displayCurrency, l10n),
                    ],
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      ExpensySlideUpRoute(
                        builder: (_) =>
                            AddTransactionScreen(existing: transaction),
                      ),
                    );
                  },
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Ember.surfaceAlt,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Ember.lineStrong),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_outlined,
                            size: 17, color: Ember.text),
                        const SizedBox(width: 8),
                        Text(
                          l10n.add_transaction_editTransaction,
                          style: const TextStyle(
                            color: Ember.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One part of the payment, drawn in the ledger's row so a part and its
  /// parent read as the same kind of thing: icon, name, share chip, amount.
  Widget _splitRow(
    BuildContext context,
    TransactionSplit split,
    double totalAmount,
    String displayCurrency,
    Color accent,
    AppLocalizations l10n,
  ) {
    final cat = app.categoryById(split.categoryId);
    final pct = ((split.amount / totalAmount) * 100).clamp(0, 100);
    return TransactionRow(
      data: TransactionRowData(
        title: app.categoryDisplayName(
          split.categoryId,
          l10n: l10n,
          fallback: cat?.name ?? l10n.recurring_category,
        ),
        // A part carries the parent's date, not a time of its own.
        timeText: split.note,
        amountText: formatAmount(split.amount, displayCurrency),
        isIncome: false,
        isExpense: true,
        category: cat,
        chips: [
          EmberTag(
            label: Numerals.percent(pct, decimals: 0),
            color: Ember.transferSoft,
          ),
        ],
      ),
      onTap: _openTransactionEditor(context),
      onLongPress: () {},
    );
  }

  /// The parts added up, so the payment and its parts are one sum on screen.
  Widget _totalRow(
    double totalAmount,
    String displayCurrency,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 16, 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.split_total,
              style: const TextStyle(
                color: Ember.muted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          EmberMoney(
            formatAmount(totalAmount, displayCurrency),
            color: Ember.text,
            size: 14,
            weight: FontWeight.w800,
          ),
        ],
      ),
    );
  }

  VoidCallback _openTransactionEditor(BuildContext context) => () {
        Navigator.pop(context);
        Navigator.push(
          context,
          ExpensySlideUpRoute(
            builder: (_) => AddTransactionScreen(existing: transaction),
          ),
        );
      };
}
