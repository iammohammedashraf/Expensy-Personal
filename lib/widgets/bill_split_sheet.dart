// lib/widgets/bill_split_sheet.dart
// The bill's people in a sheet of their own. The form carries one row for it;
// naming the people, their parts, whether the part was paid into an account or
// is still owed, and the account it went into all happen here, and the sheet
// closes with the list finished.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'app_numeric_keypad.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';

Future<List<BillShare>?> showBillSplitSheet(
  BuildContext context, {
  required List<BillShare> initial,
  required double total,
  required String defaultAccountId,
  required String currency,
}) {
  return showGlassSheet<List<BillShare>>(
    context,
    builder: (_) => _BillSplitSheet(
      initial: initial,
      total: total,
      defaultAccountId: defaultAccountId,
      currency: currency,
    ),
  );
}

class _BillSplitSheet extends StatefulWidget {
  final List<BillShare> initial;
  final double total;
  final String defaultAccountId;
  final String currency;
  const _BillSplitSheet({
    required this.initial,
    required this.total,
    required this.defaultAccountId,
    required this.currency,
  });

  @override
  State<_BillSplitSheet> createState() => _BillSplitSheetState();
}

class _BillSplitSheetState extends State<_BillSplitSheet> {
  late List<BillShare> _lines;

  @override
  void initState() {
    super.initState();
    _lines = List<BillShare>.from(widget.initial);
    if (_lines.isEmpty) {
      _lines = [
        BillShare(
          id: '',
          transactionId: '',
          amount: 0,
          kind: kBillSharePaid,
          accountId: widget.defaultAccountId,
        ),
      ];
    }
  }

  double get _others => _lines.fold<double>(0, (sum, l) => sum + l.amount);
  double get _own => widget.total - _others;

  void _put(int i, BillShare next) => setState(() => _lines[i] = next);

  void _add() {
    AppHaptics.tap(context, HapticStrength.light);
    final left = widget.total - _others;
    setState(() {
      _lines.add(BillShare(
        id: '',
        transactionId: '',
        amount: left > 0 ? left : 0,
        kind: kBillSharePaid,
        accountId: widget.defaultAccountId,
      ));
    });
  }

  Widget _row(int i, AppProvider app, AppLocalizations l10n, String currency) {
    final line = _lines[i];
    final acc = line.accountId == null ? null : app.accountById(line.accountId!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final v = await showEmberTextSheet(context,
                    title: l10n.bill_name, initial: line.name);
                if (v != null && mounted) _put(i, line.copyWith(name: v.trim()));
              },
              child: Text(
                line.name.trim().isEmpty ? l10n.bill_name : line.name,
                style: TextStyle(
                    color: line.name.trim().isEmpty ? Ember.faint : Ember.text,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final v = await showEmberTextSheet(context,
                  title: l10n.bill_amount,
                  initial:
                      line.amount == 0 ? '' : line.amount.toStringAsFixed(2));
              final parsed = ExpressionEvaluator.evaluate(v ?? '') ??
                  parseAmountText(v ?? '');
              if (parsed != null && mounted) {
                _put(i, line.copyWith(amount: parsed));
              }
            },
            child: Text(formatAmount(line.amount, currency),
                style: TextStyle(
                    color: line.amount == 0 ? Ember.faint : Ember.accent,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            tooltip: l10n.bill_remove,
            icon: const Icon(Icons.close_rounded, size: 16, color: Ember.faint),
            onPressed: () => setState(() => _lines.removeAt(i)),
          ),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          EmberPill(
            label: l10n.bill_paid,
            selected: line.isPaid,
            compact: true,
            onTap: () => _put(
                i,
                line.copyWith(
                    kind: kBillSharePaid,
                    accountId: line.accountId ?? widget.defaultAccountId)),
          ),
          EmberPill(
            label: l10n.bill_owed,
            selected: line.isOwed,
            compact: true,
            onTap: () => _put(i, line.copyWith(kind: kBillShareOwed)),
          ),
          EmberPill(
            label: l10n.bill_loan,
            selected: line.isLoan,
            compact: true,
            onTap: () => _put(i, line.copyWith(kind: kBillShareLoan)),
          ),
          if (line.isPaid)
            EmberPill(
              key: const Key('billPaidInto'),
              label: acc?.name ?? l10n.bill_paidInto,
              icon: Icons.account_balance_wallet_outlined,
              compact: true,
              onTap: () async {
                final id = (await showEmberAccountSheet(context,
                    accounts: app.spendableAccounts,
                    selectedId: line.accountId,
                    title: l10n.bill_paidInto))?.id;
                if (id != null && mounted) {
                  _put(i, line.copyWith(accountId: id));
                }
              },
            ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final maxHeight = MediaQuery.of(context).size.height * 0.8;
    final own = _own;
    return EmberPage(
      ground: false,
      glow: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: glassDecoration(base: Ember.surfaceSunken),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Ember.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, bottom: 2),
              child: Text(
                l10n.bill_whoWasWith,
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, bottom: 10),
              child: Text(
                l10n.bill_hint,
                style: const TextStyle(
                    color: Ember.muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                key: const Key('billSheet'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _lines.length; i++)
                      _row(i, app, l10n, widget.currency),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: EmberPill(
                        key: const Key('billAddPerson'),
                        label: l10n.bill_addPerson,
                        icon: Icons.person_add_alt_1_rounded,
                        compact: true,
                        onTap: _add,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(height: 1, color: Ember.line),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.bill_yourShare,
                        style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                    Text(formatAmount(own < 0 ? 0 : own, widget.currency),
                        key: const Key('billOwnShare'),
                        style: TextStyle(
                            color: own < 0 ? Ember.danger : Ember.text,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              EmberPill(
                key: const Key('billDone'),
                label: l10n.picker_done,
                icon: Icons.check_rounded,
                selected: true,
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  final cleaned = _lines
                      .where((l) =>
                          l.amount > 0 || l.name.trim().isNotEmpty)
                      .toList();
                  Navigator.of(context).pop(cleaned);
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
