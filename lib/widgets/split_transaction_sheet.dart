// lib/widgets/split_transaction_sheet.dart
//
// The breakdown of a payment that was split across categories: what the
// payment was, what it came out of, and each part with its share. Rebuilt in
// the Ember language with the ledger it opens from.
import 'package:flutter/material.dart';
import 'motion.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/add_transaction_screen.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import 'shared_widgets.dart';
import 'transactions/ember_ledger.dart';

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
    return showModalBottomSheet(
      sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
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
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        decoration: const BoxDecoration(
          color: Ember.surfaceSunken,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
                  // What the payment was, and the whole it was split from.
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Ember.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Ember.tint(accent, 0.28)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                transaction.description.isNotEmpty
                                    ? transaction.description
                                    : l10n.add_transaction_expense,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Ember.text,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              signedAmount(transaction.amount, displayCurrency,
                                  isIncome ? '+' : '-'),
                              style: TextStyle(
                                color: accent,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          [
                            acc?.name ?? '',
                            emberDateTime(transaction.date, localeName,
                                withWeekday: true),
                          ].where((s) => s.isNotEmpty).join(' · '),
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Each part, with its share of the payment.
                  EmberGroup(
                    children: [
                      for (final split in splits) _splitRow(context, split,
                          totalAmount, displayCurrency, accent, l10n),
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

  /// One part of the payment: the category, what it was for, the amount, and
  /// the share of the whole it takes.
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
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 11, 14, 11),
      child: Row(
        children: [
          CategoryDot(category: cat, size: 34, ember: true),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  app.categoryDisplayName(
                    split.categoryId,
                    l10n: l10n,
                    fallback: cat?.name ?? l10n.recurring_category,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Ember.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (split.note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    split.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Ember.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatAmount(split.amount, displayCurrency),
                style: const TextStyle(
                  color: Ember.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              EmberTag(
                label: Numerals.percent(pct, decimals: 0),
                color: Ember.transferSoft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
