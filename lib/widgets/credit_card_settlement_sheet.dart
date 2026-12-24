// lib/widgets/credit_card_settlement_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'app_numeric_keypad.dart';
import 'entry_card.dart';
import 'entry_fee_sheet.dart';

enum _PaymentType {
  statement,
  fullBalance,
  minPayment,
  custom,
}

class CreditCardSettlementSheet extends StatefulWidget {
  final Account cardAccount;

  const CreditCardSettlementSheet({
    super.key,
    required this.cardAccount,
  });

  static Future<void> show(BuildContext context, Account cardAccount) {
    return showGlassSheet(
      context,
      builder: (_) => CreditCardSettlementSheet(cardAccount: cardAccount),
    );
  }

  @override
  State<CreditCardSettlementSheet> createState() =>
      _CreditCardSettlementSheetState();
}

class _CreditCardSettlementSheetState extends State<CreditCardSettlementSheet> {
  late String? _sourceAccountId;

  /// The bank's charge for paying the card from an account: money out, so it
  /// adds to what leaves the funding account.
  String _feeText = '';
  String _feeTarget = 'same';
  String? _feeOtherId;
  _PaymentType _selectedPaymentType = _PaymentType.statement;
  final _customAmountCtrl = TextEditingController();
  // The figure when the amount is not the user's to type: the statement, the
  // full balance or the minimum, written once when the choice changes.
  final _fixedCtrl = TextEditingController();
  bool _showKeypad = false;
  final _noteCtrl = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final statement = app.getCreditCardStatement(widget.cardAccount);

    // Pick default funding account
    final eligible = app.accounts
        .where((a) => !['credit', 'debit', 'gold'].contains(a.type))
        .toList();

    if (widget.cardAccount.linkedAccountId != null &&
        eligible.any((a) => a.id == widget.cardAccount.linkedAccountId)) {
      _sourceAccountId = widget.cardAccount.linkedAccountId;
    } else {
      // Pick first with positive balance, or first available
      final positiveAcc = eligible.where((a) => a.balance > 0).firstOrNull;
      _sourceAccountId = positiveAcc?.id ?? eligible.firstOrNull?.id;
    }

    // Default payment type
    if (statement.statementBalance > 0) {
      _selectedPaymentType = _PaymentType.statement;
    } else if (statement.totalOutstandingDebt > 0) {
      _selectedPaymentType = _PaymentType.fullBalance;
    } else {
      _selectedPaymentType = _PaymentType.custom;
    }
    // The hero's figure for a type the user does not type: written once here,
    // and rewritten whenever the choice changes.
    if (_selectedPaymentType != _PaymentType.custom) {
      // The figure only: the hero prints the currency as its badge, and
      // writing the code into the text as well read "5,000.00 EGP EGP".
      _fixedCtrl.text = _figureOnly(_resolvePaymentAmount(statement));
    }
  }

  /// The amount without its currency, for a hero that prints the currency as
  /// its badge.
  ///
  /// The strip is checked rather than assumed: if the formatter ever renders a
  /// symbol instead of the code, a plain replace would do nothing and the
  /// sheet would print the currency twice again with no test to catch it. A
  /// result that no longer parses falls back to the plain figure.
  String _figureOnly(double amount) {
    final currency = widget.cardAccount.currency;
    final text = formatAmount(amount, currency);
    final stripped = text.replaceAll(currency, '').trim();
    return parseAmountText(stripped) == null
        ? amount.toStringAsFixed(2)
        : stripped;
  }

  @override
  void dispose() {
    _customAmountCtrl.dispose();
    _fixedCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double _resolvePaymentAmount(CreditCardStatement statement) {
    switch (_selectedPaymentType) {
      case _PaymentType.statement:
        return statement.statementBalance > 0
            ? statement.statementBalance
            : statement.totalOutstandingDebt;
      case _PaymentType.fullBalance:
        return statement.totalOutstandingDebt;
      case _PaymentType.minPayment:
        return statement.minPaymentAmount > 0
            ? statement.minPaymentAmount
            : statement.totalOutstandingDebt;
      case _PaymentType.custom:
        return parseAmountText(_customAmountCtrl.text.trim()) ?? 0.0;
    }
  }

  Future<void> _submitPayment(
      AppProvider app, CreditCardStatement statement) async {
    final l10n = AppLocalizations.of(context)!;
    final amount = _resolvePaymentAmount(statement);

    if (amount <= 0) {
      showAppSnackbar(context, l10n.creditCard_invalidAmount);
      return;
    }

    if (_sourceAccountId == null) {
      showAppSnackbar(context, l10n.creditCard_selectFundingAccount);
      return;
    }

    final sourceAcc = app.accountById(_sourceAccountId!);
    if (sourceAcc == null) return;

    setState(() => _isProcessing = true);
    AppHaptics.tap(context, HapticStrength.medium);

    try {
      final note = _noteCtrl.text.trim().isNotEmpty
          ? _noteCtrl.text.trim()
          : l10n.creditCard_billPaymentDesc(widget.cardAccount.name);

      await app.settleCreditCard(
        cardAccount: widget.cardAccount,
        fromAccount: sourceAcc,
        amount: amount,
        note: note,
        feeAmount: parseAmountText(_feeText) ?? 0,
        feeAccountId: _feeTarget == 'other' ? _feeOtherId : sourceAcc.id,
      );

      if (mounted) {
        Navigator.pop(context);
        showAppSnackbar(
          context,
          l10n.creditCard_paymentSuccess(
            formatAmount(amount, widget.cardAccount.currency),
            widget.cardAccount.name,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final statement = app.getCreditCardStatement(widget.cardAccount);
    final currency = widget.cardAccount.currency;
    final currencyLabel = emberCurrencyLabel(currency, localeName);
    // On an Arabic card the currency is جنيه مصري, not the code: every figure
    // this sheet prints in the card's own currency says it that way.
    String money(double v) =>
        formatAmount(v, currency).replaceAll(currency, currencyLabel);

    final eligibleSources = app.accounts
        .where((a) => !['credit', 'debit', 'gold'].contains(a.type))
        .toList();
    final selectedSourceAcc = _sourceAccountId != null
        ? app.accountById(_sourceAccountId!)
        : null;

    final payAmount = _resolvePaymentAmount(statement);
    final cardColor = Color(widget.cardAccount.colorValue);
    final isCustom = _selectedPaymentType == _PaymentType.custom;

    // The options the statement offers, as the tiles used to list them.
    final options = <(String, _PaymentType)>[
      if (statement.statementBalance > 0)
        (
          '${l10n.creditCard_fullStatement} · '
              '${money(statement.statementBalance)}',
          _PaymentType.statement
        ),
      if (statement.totalOutstandingDebt > 0 &&
          (statement.statementBalance <= 0 ||
              statement.totalOutstandingDebt != statement.statementBalance))
        (
          '${l10n.creditCard_fullBalance} · '
              '${money(statement.totalOutstandingDebt)}',
          _PaymentType.fullBalance
        ),
      if (statement.minPaymentAmount > 0 &&
          statement.minPaymentAmount < statement.totalOutstandingDebt)
        (
          '${l10n.creditCard_minPayment} · '
              '${money(statement.minPaymentAmount)}',
          _PaymentType.minPayment
        ),
      (l10n.creditCard_customAmount, _PaymentType.custom),
    ];
    // The row breaks before the figure rather than after the separator: a
    // wrapped "Statement Balance ·" with the amount under it reads as a typo.
    final chosen = options
        .where((o) => o.$2 == _selectedPaymentType)
        .map((o) => o.$1.replaceFirst(' · ', '\n'))
        .firstOrNull;

    return EntryCard(
      title: l10n.creditCard_payBillTitle,
      hero: EntryAmountHero(
        controller: isCustom ? _customAmountCtrl : _fixedCtrl,
        currencyLabel: currencyLabel,
        eyebrow: '${widget.cardAccount.name} · •••• '
            '${widget.cardAccount.cardNumberLast4?.isNotEmpty == true ? widget.cardAccount.cardNumberLast4! : '0000'}',
        // One balance on the line under the figure: the statement balance is
        // the Payment Amount row's own value, and two on one line cut the
        // second one short.
        meta: '${l10n.creditCard_fullBalance}  '
            '${money(statement.totalOutstandingDebt)}',
        accent: cardColor,
        dotColor: cardColor,
        onTapAmount: () => setState(() => _showKeypad = true),
      ),
      rows: [
        EntryChoiceRow(
          rowKey: const Key('settlementAmountChoice'),
          icon: Icons.payments_outlined,
          label: l10n.creditCard_paymentAmount,
          value: chosen,
          placeholder: l10n.creditCard_paymentAmount,
          accent: cardColor,
          onTap: () async {
            final picked = await showEmberOptionSheet<_PaymentType>(
              context,
              title: l10n.creditCard_paymentAmount,
              selected: _selectedPaymentType,
              options: options,
            );
            if (picked == null) return;
            setState(() {
              _selectedPaymentType = picked;
              if (picked == _PaymentType.custom) {
                _showKeypad = true;
              } else {
                _showKeypad = false;
                _fixedCtrl.text = _figureOnly(_resolvePaymentAmount(statement));
              }
            });
          },
        ),
        if (eligibleSources.isEmpty)
          EntryChoiceRow(
            icon: Icons.error_outline_rounded,
            label: l10n.creditCard_payFromAccount,
            value: l10n.creditCard_noFundingAccounts,
            placeholder: l10n.creditCard_noFundingAccounts,
            accent: cardColor,
          )
        else
          EntryChoiceRow(
            rowKey: const Key('settlementSourceAccount'),
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.creditCard_payFromAccount,
            value: selectedSourceAcc?.name,
            placeholder: l10n.creditCard_payFromAccount,
            accent: cardColor,
            onTap: () async {
              final picked = await showEmberOptionSheet<String>(
                context,
                title: l10n.creditCard_payFromAccount,
                selected: _sourceAccountId,
                options: [
                  for (final a in eligibleSources)
                    ('${a.name} · ${formatAmount(a.balance, a.currency)}', a.id),
                ],
              );
              if (picked != null) setState(() => _sourceAccountId = picked);
            },
          ),
      ],
      extras: [
        if (selectedSourceAcc != null) ...[
          EntryFeeChip(
            key: const Key('settlementFee'),
            amountText: _feeText,
            currency: currencyLabel,
            accent: cardColor,
            onTap: () async {
              final res = await showEntryFeeSheet(
                context,
                amountText: _feeText,
                target: _feeTarget,
                otherId: _feeOtherId,
                currency: currencyLabel,
                currencyCode: selectedSourceAcc.currency,
                sameAccountName: selectedSourceAcc.name,
                accounts: app.spendableAccounts,
              );
              if (res == null) return;
              setState(() {
                _feeText = res.amountText;
                _feeTarget = res.target;
                _feeOtherId = res.otherId;
              });
            },
          ),
          const SizedBox(height: 12),
        ],
        if (selectedSourceAcc != null &&
            payAmount > 0 &&
            payAmount > selectedSourceAcc.balance)
          Row(children: [
            const Icon(Icons.info_outline, size: 14, color: Ember.danger),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.creditCard_insufficientFunds,
                style: const TextStyle(
                  fontSize: 11,
                  color: Ember.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ]),
      ],
      keypad: isCustom &&
              _showKeypad &&
              MediaQuery.of(context).viewInsets.bottom < 100
          ? AppNumericKeypad(
              compact: true,
              controller: _customAmountCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: _isProcessing
          ? l10n.creditCard_processing
          : payAmount > 0
              ? l10n.creditCard_payAmountBtn(money(payAmount))
              : l10n.creditCard_payBill,
      saveKey: const Key('creditSettlementPay'),
      saveColor: cardColor,
      saveLabelColor: Colors.white,
      onSave: _isProcessing || eligibleSources.isEmpty
          ? null
          : () => _submitPayment(app, statement),
    );
  }
}
