// lib/screens/add_transaction_screen.dart
import 'package:flutter/material.dart';
import '../widgets/bill_split_sheet.dart';
import '../widgets/entry_fee_sheet.dart';
import '../widgets/ember_date_sheet.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/category_picker_sheets.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import '../utils/numerals.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? existing;
  final String initialType;
  final String? initialAccountId;

  /// A template that asks for its amount opens this screen with everything but
  /// the amount already filled in, so the person types one number and saves.
  final String? initialTitle;
  final String? initialCategoryId;
  final String? initialNote;

  const AddTransactionScreen(
      {super.key,
      this.existing,
      this.initialType = 'expense',
      this.initialAccountId,
      this.initialTitle,
      this.initialCategoryId,
      this.initialNote});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _SplitDraft {
  String id;
  String categoryId;
  final TextEditingController amountCtrl;
  final TextEditingController noteCtrl;

  _SplitDraft({
    String? id,
    required this.categoryId,
    required this.amountCtrl,
    required this.noteCtrl,
  }) : id = id ?? '';

  double get amount {
    final eval = ExpressionEvaluator.evaluate(amountCtrl.text);
    return eval ?? parseAmountText(amountCtrl.text) ?? 0.0;
  }

  void dispose() {
    amountCtrl.dispose();
    noteCtrl.dispose();
  }
}

class _AccSplitDraft {
  String id;
  String accountId;
  final TextEditingController amountCtrl;

  _AccSplitDraft({
    String? id,
    required this.accountId,
    required this.amountCtrl,
  }) : id = id ?? '';

  double get amount {
    final eval = ExpressionEvaluator.evaluate(amountCtrl.text);
    return eval ?? parseAmountText(amountCtrl.text) ?? 0.0;
  }

  void dispose() {
    amountCtrl.dispose();
  }
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amtCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();

  /// The advance fees this payment already carries, handed back untouched.
  double _advanceFeeAmount = 0;
  String? _advanceFeeAccountId;
  String _feeSource = 'from'; // 'from' | 'to' | 'other'
  String? _feeOtherId;

  // Sub-type: 'default' | 'upcoming' | 'repetitive'. Repetitive expands the
  // repeat details below; Upcoming schedules a one-off payment instead of
  // logging now. Repetitive creates a RecurringPayment on save.
  String _subType = 'default';
  bool get _isRepetitive => _subType == 'repetitive';

  // Split the payment across several accounts.
  bool _isAccSplit = false;
  List<_AccSplitDraft> _accSplits = [];

  // Extra fee on a regular (non-transfer) transaction.
  String _txFeeTarget = 'same'; // 'same' | 'other'
  String? _txFeeOtherId;
  // The repeat sheet draws its own route, so a change made inside it has to
  // rebuild that route as well as this screen.
  VoidCallback? _repeatSheetRebuild;
  void _repeatSet(VoidCallback fn) {
    setState(fn);
    _repeatSheetRebuild?.call();
  }

  final _repFreqCtrl = TextEditingController(text: '1');
  String _repUnit = 'months';
  DateTime? _repEnd;

  int? get _repEstimate {
    if (!_isRepetitive || _repEnd == null) return null;
    final val = int.tryParse(_repFreqCtrl.text) ?? 1;
    if (val < 1) return null;
    return RecurringPayment(
      id: '',
      name: '',
      accountId: '',
      categoryId: '',
      amount: 0,
      freqVal: val,
      freqUnit: _repUnit,
      startDate: _date,
      nextDate: _date,
      endDate: _repEnd,
    ).totalPayments;
  }
  final _noteCtrl = TextEditingController();

  /// The instalment plan this entry is an allocation of, when it was picked
  /// from under a card in the account tree. It travels on the note as the
  /// plan's tag, which is how a plan finds the payments it already posted.
  String? _planId;

  bool _submitted = false;
  bool _dupeWarningDismissed = false;
  bool _keypadVisible = true;

  late String _type = widget.existing?.type ?? widget.initialType;
  String? _accountId;
  String? _fromId;
  String? _toId;
  String? _categoryId;
  bool get _isNeutral =>
      _type != 'transfer' &&
      (_categoryId == 'sys_deposit' || _categoryId == 'sys_withdraw');
  DateTime _date = DateTime.now();

  /// Currency the user entered the amount in. Empty = use account's currency.
  String _currency = '';

  // ── Split Transaction State ───────────────────────────────────────────────
  bool _isSplit = false;

  /// The bill's other people. On, the entry carries a line per person, and
  /// saving writes what became of each part along with the bill itself.
  bool _billSplit = false;
  List<BillShare> _billLines = [];
  List<_SplitDraft> _splits = [];
  TextEditingController? _activeAmountController;
  late final FocusNode _amtFocusNode;

  bool get isEdit => widget.existing != null;
  bool get _isTransferMode => !isEdit && _type == 'transfer';

  @override
  void initState() {
    super.initState();
    _amtFocusNode = FocusNode();
    final app = context.read<AppProvider>();
    final transactableAccounts = app.spendableAccounts;
    if (transactableAccounts.isNotEmpty) {
      _accountId = transactableAccounts.first.id;
      _currency = transactableAccounts.first.currency;
    }
    final requestedAccount = widget.initialAccountId == null
        ? null : app.accountById(widget.initialAccountId!);
    if (requestedAccount != null) {
      _accountId = requestedAccount.id;
      _currency = requestedAccount.currency;
    }
    final transferable = app.transferableAccounts;
    if (transferable.length >= 2) {
      _fromId = transferable[0].id;
      _toId = transferable[1].id;
    } else if (transferable.length == 1) {
      _fromId = transferable[0].id;
    }
    // Category starts empty: nothing preselected, nothing last-used.

    final e = widget.existing;
    if (e != null) {
      _amtCtrl.text = e.amount.toStringAsFixed(2);
      _descCtrl.text = e.description;
      _noteCtrl.text = e.note;
      final planTag = RegExp(r'\[instalment:([^\]]+)\]').firstMatch(e.note);
      _planId = planTag?.group(1);
      _type = e.type;
      _accountId = e.paidViaAccountId ?? e.accountId;
      _categoryId = e.categoryId;
      _date = e.date;
      // If existing has a currency use it; otherwise fall back to account currency
      final acc = app.accountById(_accountId!);
      _currency = e.currency.isNotEmpty
          ? e.currency
          : (acc?.currency ?? app.settings.currency);

      // The rule this entry came from, if it came from one: the sheet reads it
      // and writes it back, so a repeating entry is editable where it is seen.
      if (e.recurringId != null) {
        for (final r in app.recurring) {
          if (r.id != e.recurringId) continue;
          _subType = 'repetitive';
          _repFreqCtrl.text = '${r.freqVal}';
          _repUnit = r.freqUnit;
          _repEnd = r.endDate;
          break;
        }
      }

      final existingLines = app.billSharesFor(e.id);
      if (existingLines.isNotEmpty) {
        _billSplit = true;
        _billLines
          ..clear()
          ..addAll(existingLines);
      }

      _loadExistingSplits();
      _loadExistingAccountSplitsAndFee();
    } else {
      final t = widget.initialTitle;
      if (t != null && t.isNotEmpty) _descCtrl.text = t;
      final c = widget.initialCategoryId;
      if (c != null && c.isNotEmpty) _categoryId = c;
      final n = widget.initialNote;
      if (n != null && n.isNotEmpty) _noteCtrl.text = n;
    }
  }

  Future<void> _loadExistingAccountSplitsAndFee() async {
    final e = widget.existing;
    if (e == null) return;
    final app = context.read<AppProvider>();
    final accSplits = await app.getAccountSplitsForTransaction(e.id);
    if (accSplits.isNotEmpty && mounted) {
      setState(() {
        _isAccSplit = true;
        _accSplits = accSplits
            .map((sp) => _AccSplitDraft(
                  id: sp.id,
                  accountId: sp.accountId,
                  amountCtrl: TextEditingController(
                      text: ExpressionEvaluator.formatResult(sp.amount)),
                ))
            .toList();
      });
    }
    // The advance fees ride on this payment too. The screen has no line for
    // them, so they are carried untouched: an edit here must not drop a charge
    // it does not show.
    final advanceTx = app.transactions
        .where((t) =>
            t.feeGroupId == AppProvider.xadvanceGroupIdFor(e.id))
        .firstOrNull;
    if (advanceTx != null && mounted) {
      setState(() {
        _advanceFeeAmount = advanceTx.amount;
        _advanceFeeAccountId = advanceTx.accountId;
      });
    }
    final feeTx = app.transactions
        .where((t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(e.id))
        .firstOrNull;
    if (feeTx != null && mounted) {
      setState(() {
        _feeCtrl.text = ExpressionEvaluator.formatResult(feeTx.amount);
        final mainAcc = e.paidViaAccountId ?? e.accountId;
        if (feeTx.accountId != mainAcc) {
          _txFeeTarget = 'other';
          _txFeeOtherId = feeTx.accountId;
        }
      });
    }
  }

  Future<void> _loadExistingSplits() async {
    final e = widget.existing;
    if (e == null) return;
    final splits =
        await context.read<AppProvider>().getSplitsForTransaction(e.id);
    if (splits.isNotEmpty && mounted) {
      setState(() {
        _isSplit = true;
        _splits = splits
            .map((s) => _SplitDraft(
                  id: s.id,
                  categoryId: s.categoryId,
                  amountCtrl: TextEditingController(
                      text: ExpressionEvaluator.formatResult(s.amount)),
                  noteCtrl: TextEditingController(text: s.note),
                ))
            .toList();
        if (_splits.isNotEmpty) {
          _activeAmountController = _splits.first.amountCtrl;
        }
      });
    }
  }

  /// The note as it is stored: what he typed, plus the plan tag when this
  /// entry is an allocation of a plan. The tag is what the plan reads to know
  /// which payments it already has.
  String get _noteWithPlan {
    final base = _noteCtrl.text.trim();
    final plan = _planId;
    if (plan == null) return base;
    final tag = '[instalment:$plan]';
    if (base.contains(tag)) return base;
    return base.isEmpty ? tag : '$base $tag';
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _amtFocusNode.dispose();
    _descCtrl.dispose();
    _noteCtrl.dispose();
    _feeCtrl.dispose();
    _repFreqCtrl.dispose();
    for (final s in _splits) {
      s.dispose();
    }
    for (final s in _accSplits) {
      s.dispose();
    }
    super.dispose();
  }

  void _setType(String t) {
    setState(() {
      _type = t;
      _submitted = false;
      if (t != 'transfer') {
        _categoryId = null;
      }
      if (t != 'expense' && _isSplit) {
        _isSplit = false;
        _activeAmountController = _amtCtrl;
      }
      if (t == 'transfer') {
        _activeAmountController = _amtCtrl;
      }
    });
  }

  void _onAccountSelected(String? id) {
    if (id == null) return;
    final app = context.read<AppProvider>();
    final acc = app.accountById(id);
    setState(() {
      _accountId = id;
      // Reset currency to new account's currency
      _currency = acc?.currency ?? app.settings.currency;
    });
  }

  /// The amount the entry carries right now, which is what a split divides.
  double get _totalAmount {
    final eval = ExpressionEvaluator.evaluate(_amtCtrl.text);
    return eval ?? parseAmountText(_amtCtrl.text) ?? 0.0;
  }

  /// A split finished inside the category sheet: it arrives whole, so the form
  /// only has to hold it.
  void _applyCategorySplit(Map<String, double> split) {
    for (final sp in _splits) {
      sp.dispose();
    }
    // A line at zero is not a split, it is noise on a saved transaction.
    final drafts = split.entries
        .where((e) => e.value > 0)
        .map((e) => _SplitDraft(
              categoryId: e.key,
              amountCtrl:
                  TextEditingController(text: emberAmountText(e.value)),
              noteCtrl: TextEditingController(),
            ))
        .toList();
    setState(() {
      _splits = drafts;
      _isSplit = drafts.isNotEmpty;
      if (drafts.isNotEmpty) {
        _activeAmountController = drafts.first.amountCtrl;
      }
      _categoryId = drafts.isNotEmpty ? drafts.first.categoryId : _categoryId;
    });
  }

  /// The same, finished inside the account sheet.
  void _applyAccountSplit(Map<String, double> split) {
    for (final sp in _accSplits) {
      sp.dispose();
    }
    final drafts = split.entries
        .where((e) => e.value > 0)
        .map((e) => _AccSplitDraft(
              accountId: e.key,
              amountCtrl:
                  TextEditingController(text: emberAmountText(e.value)),
            ))
        .toList();
    setState(() {
      _accSplits = drafts;
      _isAccSplit = drafts.isNotEmpty;
      if (drafts.isNotEmpty) {
        _accountId = drafts.first.accountId;
        _activeAmountController = drafts.first.amountCtrl;
      }
    });
  }

  /// [entryAccountId] is the account the entry is being saved on, so a row's
  /// account is only named when it is not that one.
  Future<bool?> _showDuplicateWarningDialog(List<AppTransaction> dupes,
      {String? entryAccountId}) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: kWarningColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.warning_amber_rounded,
              color: kWarningColor, size: 24),
        ),
        title: Text(l10n.add_transaction_possibleDuplicate,
            textAlign: TextAlign.center),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.add_transaction_similarExists(dupes.length, Numerals.count(dupes.length))),
              const SizedBox(height: 8),
              // Each row has to be enough to recognise the payment, or the
              // only honest answer is "save anyway": the words first, then the
              // category, then the account when it is not the one being saved
              // on. The time separates two payments on the same day that are
              // otherwise the same size.
              ...dupes.take(3).map((d) {
                final paidWith = d.paidViaAccountId ?? d.accountId;
                final accountName = app.accountById(paidWith)?.name ?? '';
                final categoryName = app.categoryDisplayName(d.categoryId);
                final meta = [
                  if (categoryName.isNotEmpty) categoryName,
                  if (accountName.isNotEmpty && paidWith != entryAccountId)
                    accountName,
                ].join(' · ');
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.add_transaction_duplicateItem(
                          formatAmount(d.amount, app.txCurrency(d)),
                          AppDate('d MMM · h:mm a').format(d.date),
                          d.description.isNotEmpty ? ' — ${d.description}' : '',
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                      if (meta.isNotEmpty)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 14),
                          child: Text(
                            meta,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ]),
        // The two actions are stacked rather than side by side: side by side
        // they split the dialog's width in half, and the affirmative label is
        // the longer of the two in both languages, so it wrapped inside the
        // button that means "I am sure". Full width each, one line each.
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                style: FilledButton.styleFrom(
                  // The app's own warning colour, not the theme's lavender
                  // primary: this is the one filled button in the app that
                  // would otherwise be the only lavender thing on a dark
                  // screen, and it is the button he presses when he means it.
                  backgroundColor: kWarningColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  l10n.add_transaction_saveAnyway,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  l10n.add_transaction_goBack,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final amount = evalAmount ?? parseAmountText(_amtCtrl.text);
    final l10n = AppLocalizations.of(context)!;
    if (amount == null || amount <= 0) {
      showAppSnackbar(context, l10n.error_required);
      return;
    }
    final app = context.read<AppProvider>();

    if (_isTransferMode) {
      if (_fromId == null || _toId == null || _fromId == _toId) {
        showAppSnackbar(context, l10n.add_transaction_selectAccountOrCard);
        return;
      }
      final from = app.accountById(_fromId!);
      final to = app.accountById(_toId!);
      final fromCur = from?.currency ?? app.settings.currency;
      final toCur = to?.currency ?? app.settings.currency;
      final isCrossCurrency = from != null && to != null && fromCur != toCur;

      double? convertedToAmount;
      if (isCrossCurrency) {
        if (app.exchangeRates.isEmpty) {
          showAppSnackbar(context, l10n.transfer_exchangeRatesNotLoaded);
          return;
        }
        convertedToAmount = app.convertBetween(amount, fromCur, toCur);
        if (convertedToAmount == null) {
          showAppSnackbar(context, l10n.transfer_exchangeRatesNotLoaded);
          return;
        }
      }

      final feeEval = ExpressionEvaluator.evaluate(_feeCtrl.text);
      final feeAmount = feeEval ?? parseAmountText(_feeCtrl.text) ?? 0;
      final feeAccountId = _feeSource == 'to'
          ? _toId
          : _feeSource == 'other'
              ? (_feeOtherId ?? _fromId)
              : _fromId;
      try {
        await app.addTransfer(
          fromId: _fromId!,
          toId: _toId!,
          fromAmount: amount,
          toAmount: convertedToAmount,
          feeAmount: feeAmount,
          feeAccountId: feeAccountId,
          title: _descCtrl.text.trim(),
          note: _noteWithPlan,
          date: _date,
        );
        if (mounted) Navigator.pop(context);
      } on RatesUnavailableException catch (e) {
        if (mounted) showAppSnackbar(context, e.message);
      } on FeeCurrencyMismatchException catch (e) {
        // The fee account is in another currency: the row was not written, and
        // a save that closes over it and says nothing is the one shape this
        // round exists to remove.
        if (mounted) showAppSnackbar(context, e.message);
      }
      return;
    }

    if (_accountId == null) {
      showAppSnackbar(context, l10n.add_transaction_selectAccountOrCard);
      return;
    }

    if (_isSplit) {
      if (_splits.length < 2) {
        showAppSnackbar(context, l10n.split_atLeastTwoCategories);
        return;
      }
      for (final s in _splits) {
        if (s.categoryId.isEmpty || s.amount <= 0) {
          showAppSnackbar(
              context, l10n.split_categoryAndAmountRequired(Numerals.count(0)));
          return;
        }
      }
      final allocated = _splits.fold(0.0, (sum, s) => sum + s.amount);
      if ((amount - allocated).abs() > 0.01) {
        showAppSnackbar(context, l10n.split_transactions_mismatchError);
        return;
      }
      _categoryId = _splits.first.categoryId;
    } else {
      if (_categoryId == null) {
        setState(() => _submitted = true);
        showAppSnackbar(context, l10n.add_transaction_selectCategory);
        return;
      }
    }

    if (_isAccSplit) {
      if (_accSplits.length < 2) {
        showAppSnackbar(context, l10n.add_transaction_accountSplitNeedTwo);
        return;
      }
      final usedIds = _accSplits.map((sp) => sp.accountId).toSet();
      if (usedIds.length != _accSplits.length ||
          _accSplits.any((sp) => sp.accountId.isEmpty)) {
        showAppSnackbar(context, l10n.add_transaction_accountSplitUnique);
        return;
      }
      if (_accSplits.any((sp) => sp.amount <= 0)) {
        showAppSnackbar(context, l10n.error_required);
        return;
      }
      final allocated = _accSplits.fold(0.0, (sum, sp) => sum + sp.amount);
      if ((amount - allocated).abs() > 0.01) {
        showAppSnackbar(context, l10n.split_transactions_mismatchError);
        return;
      }
      _accountId = _accSplits.first.accountId;
    }

    // Determine effective currency: if same as account, store empty string
    final acc = app.accountById(_accountId!);
    final accCurrency = acc?.currency ?? app.settings.currency;
    final storeCurrency = _currency == accCurrency ? '' : _currency;

    final isTransferTx = isEdit && widget.existing!.isTransfer;
    final isInvestmentTx = isEdit && widget.existing!.isInvestment;
    final targetTx = AppTransaction(
      id: isEdit ? widget.existing!.id : app.newId(),
      type: _type,
      amount: amount,
      description: _descCtrl.text.trim(),
      accountId: _accountId!,
      paidViaAccountId: null,
      categoryId: isTransferTx
          ? 'sys_transfer'
          : (isInvestmentTx ? 'sys_investment' : _categoryId!),
      date: _date,
      note: _noteWithPlan,
      currency: storeCurrency,
      transferGroupId: isEdit ? widget.existing!.transferGroupId : null,
      certificateId: isEdit ? widget.existing!.certificateId : null,
      // An entry dated ahead of today is pending until it is paid: it draws
      // muted in the list and its Pay lives in the detail card.
      settled: !_date.isAfter(DateTime.now()) ||
          (isEdit && widget.existing!.settled),
    );

    if (_subType == 'upcoming' && !isEdit) {
      final cat = app.categoryById(targetTx.categoryId);
      final entry = RecurringPayment(
        id: app.newId(),
        name: targetTx.description.isNotEmpty
            ? targetTx.description
            : (cat != null ? app.categoryDisplayName(cat.id) : ''),
        accountId: targetTx.accountId,
        categoryId: targetTx.categoryId,
        amount: targetTx.amount,
        paymentType: targetTx.type,
        freqVal: 1,
        freqUnit: 'months',
        startDate: _date,
        nextDate: _date,
        endDate: _date,
        notes: targetTx.note,
      );
      await app.addRecurring(entry);
      if (mounted) Navigator.pop(context);
      return;
    }

    final dupes =
        app.findPossibleDuplicates(targetTx, excludeId: widget.existing?.id);
    if (dupes.isNotEmpty && !_dupeWarningDismissed) {
      final proceed = await _showDuplicateWarningDialog(dupes,
          entryAccountId: _accountId);
      if (proceed != true) return;
      _dupeWarningDismissed = true;
    }

    final List<TransactionSplit>? splitPayload;
    if (_isSplit) {
      splitPayload = _splits
          .map((s) => TransactionSplit(
                id: s.id.isNotEmpty ? s.id : app.newId(),
                transactionId: targetTx.id,
                categoryId: s.categoryId,
                amount: s.amount,
                note: s.noteCtrl.text.trim(),
              ))
          .toList();
    } else if (isEdit) {
      splitPayload = const <TransactionSplit>[];
    } else {
      splitPayload = null;
    }

    final List<AccountSplit>? accSplitPayload;
    if (_isAccSplit) {
      accSplitPayload = _accSplits
          .map((sp) => AccountSplit(
                id: sp.id.isNotEmpty ? sp.id : app.newId(),
                transactionId: targetTx.id,
                accountId: sp.accountId,
                amount: sp.amount,
              ))
          .toList();
    } else {
      accSplitPayload = null;
    }

    final txFeeEval = ExpressionEvaluator.evaluate(_feeCtrl.text);
    final txFeeAmount = txFeeEval ?? parseAmountText(_feeCtrl.text) ?? 0;
    final txFeeAccountId =
        _txFeeTarget == 'other' ? (_txFeeOtherId ?? _accountId) : _accountId;

    try {
      if (isEdit) {
        await app.updateTransaction(
          targetTx,
          widget.existing!,
          splits: splitPayload,
          accountSplits: accSplitPayload,
          feeAmount: txFeeAmount,
          feeAccountId: txFeeAccountId,
          advanceFeeAmount: _advanceFeeAmount,
          advanceFeeAccountId: _advanceFeeAccountId,
        );
        // The bill's lines follow the bill: what the form holds now is what
        // the bill ends up with, and anything dropped is reversed.
        await app.setBillSharesFor(
          targetTx,
          _billSplit
              ? _billLines
                  .where((l) => l.amount > 0 && l.name.trim().isNotEmpty)
                  .toList()
              : const <BillShare>[],
        );
      } else {
        await app.addTransaction(
          targetTx,
          splits: splitPayload,
          accountSplits: accSplitPayload,
          feeAmount: txFeeAmount,
          feeAccountId: txFeeAccountId,
          shares: _billSplit
              ? _billLines
                  .where((l) => l.amount > 0 && l.name.trim().isNotEmpty)
                  .toList()
              : null,
        );
        final linkedRule = widget.existing?.recurringId == null
            ? null
            : app.recurring
                .where((r) => r.id == widget.existing!.recurringId)
                .cast<RecurringPayment?>()
                .firstWhere((r) => true, orElse: () => null);
        if (linkedRule != null) {
          if (_isRepetitive) {
            linkedRule.freqVal = int.tryParse(_repFreqCtrl.text) ?? 1;
            linkedRule.freqUnit = _repUnit;
            linkedRule.endDate = _repEnd;
            linkedRule.amount = targetTx.amount;
            await app.updateRecurring(linkedRule);
          } else {
            await app.deleteRecurring(linkedRule.id);
          }
        } else if (_isRepetitive && !_isSplit) {
          final repVal = int.tryParse(_repFreqCtrl.text) ?? 1;
          if (repVal >= 1) {
            final cat = app.categoryById(targetTx.categoryId);
            final entry = RecurringPayment(
              id: app.newId(),
              name: targetTx.description.isNotEmpty
                  ? targetTx.description
                  : (cat?.name ?? ''),
              accountId: targetTx.accountId,
              categoryId: targetTx.categoryId,
              amount: targetTx.amount,
              paymentType: targetTx.type,
              freqVal: repVal,
              freqUnit: _repUnit,
              startDate: _date,
              nextDate: _date,
              endDate: _repEnd,
              paidPayments: 1,
              notes: targetTx.note,
            );
            entry.nextDate = entry.advanceDateFrom(_date);
            await app.addRecurring(entry);
            // paidPayments starts at 1; keep the history in step.
            await app.recordInitialRecurringHistory(entry, _date);
          }
        }
      }
      if (mounted) Navigator.pop(context);
    } on RatesUnavailableException catch (e) {
      if (mounted) showAppSnackbar(context, e.message);
    } on FeeCurrencyMismatchException catch (e) {
      if (mounted) showAppSnackbar(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final transferable = app.transferableAccounts;
    final fromAcc = app.accountById(_fromId ?? '');
    final toAcc = app.accountById(_toId ?? '');
    final fromCurrency = fromAcc?.currency ?? app.settings.currency;
    final toCurrency = toAcc?.currency ?? app.settings.currency;
    final isTransferCrossCurrency =
        fromAcc != null && toAcc != null && fromCurrency != toCurrency;

    final acc = app.accountById(_accountId ?? '');
    final accCurrency = acc?.currency ?? app.settings.currency;
    final displayCurrency = _isTransferMode
        ? fromCurrency
        : (_currency.isNotEmpty ? _currency : accCurrency);

    final showConversion = !_isTransferMode &&
        _currency.isNotEmpty &&
        _currency != accCurrency &&
        app.exchangeRates.isNotEmpty;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final inputAmount = evalAmount ?? parseAmountText(_amtCtrl.text);
    final convertedPreview = showConversion && inputAmount != null
        ? app.convertBetween(inputAmount, _currency, accCurrency)
        : null;
    final transferConverted = (_isTransferMode &&
            isTransferCrossCurrency &&
            inputAmount != null &&
            app.exchangeRates.isNotEmpty)
        ? app.convertBetween(inputAmount, fromCurrency, toCurrency)
        : null;

    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final isLocked = isEdit &&
        (widget.existing!.isTransfer || widget.existing!.isInvestment);

    final cat = app.categoryById(_categoryId ?? '');
    final localeName = Localizations.localeOf(context).languageCode;
    final Color accent = _isTransferMode
        ? Ember.transfer
        : (_type == 'income' ? Ember.income : Ember.accent);
    final Color catColor = cat != null ? Color(cat.colorValue) : accent;
    final String typeLabel = _isTransferMode
        ? l10n.transfer_transfer
        : (_type == 'income'
            ? l10n.add_transaction_income
            : l10n.add_transaction_expense);
    final String categoryLabel = _isSplit
        ? l10n.split_transactions_title
        : (cat != null
            ? app.localizedCategoryName(cat, l10n)
            : l10n.add_transaction_selectCategory);
    final String dateMeta = emberDateTime(_date, localeName, withWeekday: true);

    final amountError = _submitted &&
            ((evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0) <= 0)
        ? l10n.error_required
        : null;
    final amountHelper = (_amtCtrl.text.contains('+') ||
                _amtCtrl.text.contains('-') ||
                _amtCtrl.text.contains('×') ||
                _amtCtrl.text.contains('÷')) &&
            evalAmount != null
        ? '= ${formatAmount(evalAmount, displayCurrency)}'
        : null;

    void openKeypad(TextEditingController c) {
      FocusScope.of(context).unfocus();
      AppHaptics.tap(context, HapticStrength.light);
      setState(() {
        _activeAmountController = c;
        _keypadVisible = true;
      });
      _amtFocusNode.requestFocus();
    }

    Future<void> pickCategory() async {
      AppHaptics.tap(context, HapticStrength.light);
      // The keypad belongs to the amount field, not to the picker: it is
      // dismissed here so it cannot sit behind the sheet or come back with
      // the subcategories.
      FocusScope.of(context).unfocus();
      if (_keypadVisible) setState(() => _keypadVisible = false);
      final effCat = app.categoryById(_categoryId ?? '');
      final parentId =
          effCat != null && effCat.isSubcategory ? effCat.parentId : _categoryId;
      final picked = await showCategoryGridSheet(
        context,
        type: _type,
        selectedId: parentId,
        actionLabel: l10n.picker_splitCategories,
        splitTotal: _totalAmount,
        splitFormat: (v) => formatAmount(v, app.settings.currency),
        initialSplit: _isSplit
            ? {for (final sp in _splits) sp.categoryId: sp.amount}
            : null,
      );
      if (!mounted || picked == null) return;
      // The split is built inside the sheet and handed back finished, so
      // nothing closes and no other screen opens to finish it.
      if (picked.split != null) {
        _applyCategorySplit(picked.split!);
        return;
      }
      if (picked.id == null) return;
      // Picking one category out of a split means "no split": the sheet is the
      // only way out of one now, so it has to carry that way out.
      if (_isSplit) {
        for (final sp in _splits) {
          sp.dispose();
        }
        setState(() {
          _splits = [];
          _isSplit = false;
          _activeAmountController = _amtCtrl;
        });
      }
      setState(() => _categoryId = picked.id);
    }

    // The day and the hour in one sheet: the row finishes its own task, and
    // pressing OK on a calendar no longer opens a second dialog for the time.
    Future<void> pickDate() async {
      final picked = await showEmberDateTimeSheet(context, initial: _date);
      if (picked != null && mounted) {
        setState(() => _date = picked);
      }
    }

    Future<void> pickAccount({required bool isFrom}) async {
      final id = (await showEmberAccountSheet(
        context,
        accounts: transferable,
        selectedId: isFrom ? _fromId : _toId,
        title: isFrom ? l10n.transfer_from : l10n.transfer_to,
        splitFormat: (v) => formatAmount(v, app.settings.currency),
      ))?.id;
      if (id == null || !mounted) return;
      setState(() {
        if (isFrom) {
          _fromId = id;
          if (_toId == id) _toId = null;
        } else {
          _toId = id;
        }
      });
    }

    final rows = <Widget>[];
    if (_isTransferMode) {
      rows.add(EmberRow(
        icon: Icons.north_east_rounded,
        label: l10n.transfer_from,
        value: fromAcc?.name,
        accent: accent,
        onTap: () => pickAccount(isFrom: true),
      ));
      rows.add(EmberRow(
        icon: Icons.south_west_rounded,
        label: l10n.transfer_to,
        value: toAcc?.name,
        accent: accent,
        onTap: () => pickAccount(isFrom: false),
        trailing: IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: l10n.transfer_transfer,
          icon: Icon(Icons.swap_vert_rounded, size: 18, color: accent),
          onPressed: (_fromId != null && _toId != null)
              ? () {
                  AppHaptics.tap(context, HapticStrength.light);
                  setState(() {
                    final tmp = _fromId;
                    _fromId = _toId;
                    _toId = tmp;
                  });
                }
              : null,
        ),
      ));
      // No fee row here: the fee is the chip under the amount, and it asks
      // the same question on a transfer that it asks on a payment - which
      // account pays it.
    } else {
      rows.add(EmberRow(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n.add_transaction_account,
        value: _isAccSplit
            ? l10n.add_transaction_splitAccounts
            : (acc?.name ?? ''),
        accent: accent,
        onTap: _isAccSplit ? null : () async {
          final picked = await showEmberAccountSheet(
            context,
            // Every account but gold, so a card can hang under the account it
            // draws on. The picker keeps a bank whose debit card stands for it
            // from being picked twice.
            accounts:
                // Base accounts only: a card already shows the account it
                // draws on, and a card payment is made from the Cards screen
                // or as a transfer, not from here. Rows already recorded
                // against a card keep their account_id - this list decides
                // what can be picked, never what an existing row points at.
                app.accounts
                    .where((a) => !a.isGold && !a.isCard)
                    .toList(growable: false),
            selectedId: _accountId,
            title: l10n.add_transaction_account,
            actionLabel: l10n.picker_splitAccounts,
            splitTotal: _totalAmount,
            splitFormat: (v) => formatAmount(v, app.settings.currency),
            initialSplit: _isAccSplit
                ? {for (final sp in _accSplits) sp.accountId: sp.amount}
                : null,
            plans: app.recurring,
            planId: _planId,
            planSubtitle: (p) {
              final left = (p.remainingPayments ?? 0) as int;
              final money =
                  formatAmount(p.remainingAmount as double, app.settings.currency);
              return left > 0 ? '$money \u00b7 $left' : money;
            },
          );
          if (!mounted || picked == null) return;
          if (picked.split != null) {
            _applyAccountSplit(picked.split!);
            return;
          }
          if (picked.id == null) return;
          _planId = picked.planId;
          if (_isAccSplit) {
            for (final sp in _accSplits) {
              sp.dispose();
            }
            setState(() {
              _accSplits = [];
              _isAccSplit = false;
              _activeAmountController = _amtCtrl;
            });
          }
          _onAccountSelected(picked.id);
        },
      ));
      rows.add(EmberRow(
        icon: Icons.sell_outlined,
        label: l10n.add_transaction_category,
        value: categoryLabel,
        accent: catColor,
        selected: cat != null,
        onTap: isLocked || _isSplit || _isNeutral ? null : pickCategory,
      ));
    }
    // No Description row: what it held is already on the card above, and the
    // list names an entry by its category. The controller stays, so a saved
    // description is kept and written back when the entry is edited.
    rows.add(EmberRow(
      key: const Key('noteRow'),
      icon: Icons.sticky_note_2_outlined,
      label: l10n.entry_row_note,
      value: _noteCtrl.text.trim().isEmpty
          ? null
          : _noteCtrl.text.trim().replaceAll('\n', ' '),
      accent: accent,
      onTap: () async {
        final v = await showEmberTextSheet(
          context,
          title: l10n.add_transaction_noteOptional,
          initial: _noteCtrl.text,
          maxLines: 4,
        );
        if (v != null && mounted) setState(() => _noteCtrl.text = v);
      },
    ));

    final showSuggestTransfer = !isEdit &&
        _type != 'transfer' &&
        RegExp(r'\b(deposit|withdraw(al)?|atm)\b|ايداع|إيداع|سحب',
                caseSensitive: false)
            .hasMatch(_descCtrl.text);

      // ── The flags ──────────────────────────────────────────────
      // The bill and the fee are not rows any more: they are the two squares
      // below the list, each carrying its own state on its face.

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
      screenId: 'add',
        glowColor: _isTransferMode
            ? const Color(0x4D7B8CF7)
            : (_type == 'income' ? const Color(0x4035D6BE) : Ember.glow),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              EmberHeader(
                title: isEdit
                    ? l10n.add_transaction_editTransaction
                    : l10n.add_transaction_addTransaction,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    if (_keypadVisible) setState(() => _keypadVisible = false);
                  },
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Expense / Income / Transfer ────────────────────
                        EmberSegmented(
                          index: _isTransferMode
                              ? 2
                              : (_type == 'income' ? 1 : 0),
                          segments: [
                            EmberSegment(l10n.add_transaction_expense,
                                Ember.accent),
                            EmberSegment(
                                l10n.add_transaction_income, Ember.income),
                            if (!isEdit)
                              EmberSegment(
                                  l10n.transfer_transfer, Ember.transfer),
                          ],
                          onChanged: (i) => _setType(
                              const ['expense', 'income', 'transfer'][i]),
                        ),
                        const SizedBox(height: 14),

                        // ── The amount, and what it is ─────────────────────
                        EmberHero(
                          corner: IconButton(
                            key: const Key('repeatIcon'),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 30, minHeight: 30),
                            icon: Icon(Icons.repeat_rounded,
                                size: 18,
                                color: _isRepetitive
                                    ? accent
                                    : Ember.faint.withValues(alpha: 0.7)),
                            onPressed: _openRepeatSheet,
                          ),
                          dotColor: catColor,
                          eyebrow: cat != null || _isSplit
                              ? '$typeLabel · $categoryLabel'
                              : typeLabel,
                          accent: catColor,
                          meta: dateMeta,
                          onMetaTap: pickDate,
                          onEyebrowTap:
                              isLocked || _isSplit || _isNeutral || _isTransferMode
                                  ? null
                                  : pickCategory,
                          amount: GestureDetector(
                            key: const Key('entryAmountTap'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => openKeypad(_amtCtrl),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: EmberAmountDisplay(
                                  // The amount is the point of this screen.
                                  variant: EmberMoneyVariant.hero,
                                  text: _amtCtrl.text,
                                  currency: emberCurrencyLabel(
                                      displayCurrency, localeName),
                                  accent: accent,
                                  size: 48,
                                  errorText: amountError,
                                  helperText: amountHelper,
                                  onCurrencyTap: () async {
                                    final currentCurrency = _currency.isNotEmpty
                                        ? _currency
                                        : accCurrency;
                                    final picked = await showCurrencyPicker(
                                        context, current: currentCurrency);
                                    // Only a real change clears the fee. The
                                    // sheet pops the tapped code even when it
                                    // is the one already shown, and that tap is
                                    // how anyone dismisses it - clearing there
                                    // would delete a charge already on the row.
                                    if (picked != null &&
                                        mounted &&
                                        picked != currentCurrency) {
                                      setState(() {
                                        _currency = picked;
                                        // A fee is charged from an account in
                                        // the entry's currency, and the chip is
                                        // the only way into the fee sheet: a
                                        // fee kept across a currency change can
                                        // end up with no account to hold it,
                                        // drawn quiet and impossible to edit or
                                        // clear. It goes with the currency it
                                        // was typed in.
                                        _feeCtrl.clear();
                                        _txFeeTarget = 'same';
                                        _txFeeOtherId = null;
                                        _feeSource = 'from';
                                        _feeOtherId = null;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          underAmount: _feeChip(l10n, accent, app),
                        ),
                        const SizedBox(height: 14),

                        // ── The rows ───────────────────────────────────────
                        EmberGroup(children: rows),
                        if (!isLocked && !_isTransferMode) ...[
                          const SizedBox(height: 10),
                          _entrySquares(l10n, accent, app, openKeypad),
                        ],
                        // ── Review ────────────────────────────────────────
                        // One box under the form, and it only reads.
                        if (!isLocked) ...[
                          const SizedBox(height: 12),
                          _reviewBox(app, l10n, categoryLabel),
                        ],
                        if (_isTransferMode) ...[
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.lock_outline_rounded,
                                size: 14, color: Ember.faint),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.transfer_categoryLocked,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Ember.muted,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ]),
                        ],

                        if (showSuggestTransfer) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: EmberPill(
                              key: const Key('suggestTransfer'),
                              label:
                                  'Looks like a deposit/withdrawal: use Transfer',
                              icon: Icons.swap_horiz_rounded,
                              accent: accent,
                              onTap: () => _setType('transfer'),
                            ),
                          ),
                        ],

                        // Conversion preview
                        if (convertedPreview != null) ...[
                          const SizedBox(height: 10),
                          _emberNotice(
                            icon: Icons.swap_horiz_rounded,
                            text: l10n.add_transaction_conversionPreview(
                                formatAmount(convertedPreview, accCurrency),
                                acc?.name ?? l10n.add_transaction_accountFallback),
                            color: accent,
                          ),
                        ] else if (_isTransferMode && isTransferCrossCurrency) ...[
                          const SizedBox(height: 10),
                          _emberNotice(
                            icon: Icons.currency_exchange_rounded,
                            text: transferConverted != null
                                ? '${formatAmount(inputAmount!, fromCurrency)} → ${formatAmount(transferConverted, toCurrency)}'
                                : (app.exchangeRates.isEmpty
                                    ? l10n.transfer_exchangeRatesNotLoaded
                                    : l10n.transfer_enterAnAmountToSeeTh),
                            color: app.exchangeRates.isEmpty && transferConverted == null
                                ? Ember.danger
                                : accent,
                          ),
                        ],


                        // Split editors

                        // Repetition settings
                        if (_isRepetitive && !isEdit) ...[
                          const SizedBox(height: 12),
                          _emberRepeatEditor(l10n),
                        ] else if (_subType == 'upcoming') ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.add_transaction_upcomingHint,
                            style: const TextStyle(
                                fontSize: 12,
                                color: Ember.muted,
                                fontWeight: FontWeight.w600),
                          ),
                        ],

                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isKeyboardOpen && _keypadVisible)
                EmberTray(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    // The pad has no close button of its own any more: the one
                    // toggle on the trailing edge of the bottom row shows it and
                    // puts it away.
                    AppNumericKeypad(
                      ember: true,
                      controller: _activeAmountController ?? _amtCtrl,
                      onChanged: (_) => setState(() => _submitted = false),
                    ),
                  ]),
                ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(children: [
                    Expanded(
                      child: EmberSaveButton(
                        label: _isTransferMode
                            ? l10n.transfer_transfer
                            : (isEdit
                                ? l10n.add_transaction_saveChanges
                                : l10n.settings_save),
                        color: _isTransferMode
                            ? Ember.saveTransfer
                            : (_type == 'income'
                                ? Ember.saveIncome
                                : Ember.saveExpense),
                        labelColor: _isTransferMode
                            ? const Color(0xFFF6F5FF)
                            : Ember.text,
                        onPressed: () {
                          AppHaptics.tap(context, HapticStrength.light);
                          _submit();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // The toggle sits on the trailing edge of the row, so it is
                    // at the far right in English and mirrors to the far left in
                    // Arabic - the edge the thumb reaches, in both.
                    _keyboardToggle(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The fee's state, on one line under the amount: what the fee is when one
  /// is set, and a quiet way to add one when there is none. Tapping either
  /// opens the sheet that holds the amount and the account that pays it.
  Widget _feeChip(AppLocalizations l10n, Color accent, AppProvider app) {
    // The same chip every other window draws, gated the same way: an entry in
    // a currency no account holds gets a chip that says so rather than one
    // that opens a sheet ending in a refusal.
    final feeDefault = feeAccountDefault(
      accounts: app.spendableAccounts,
      currencyCode: _currency.isEmpty ? app.settings.currency : _currency,
      sameAccountCurrency: app.accountById(
              app.balanceAccountIdFor(_accountId ?? ''))
          ?.currency,
    );
    return EntryFeeChip(
      key: const Key('feeChip'),
      amountText: _feeCtrl.text,
      currency: _currency.isEmpty ? app.settings.currency : _currency,
      accent: accent,
      available: feeDefault.available,
      onUnavailable: () =>
          showAppSnackbar(context, l10n.entry_fee_noSameCurrencyAccount),
      onTap: _openFeeSheet,
    );
  }

  /// The fee sheet: the amount, the account that pays it, and whether that is
  /// the account the transaction already uses. The entry screen keeps only the
  /// line under the amount, and it reads back whatever the sheet holds.
  Future<void> _openFeeSheet() async {
    AppHaptics.tap(context, HapticStrength.light);
    FocusScope.of(context).unfocus();
    if (_keypadVisible) setState(() => _keypadVisible = false);
    final app = context.read<AppProvider>();
    final accounts = app.accounts
        .where((a) => !a.isGold && !a.isCard)
        .toList(growable: false);
    // A transfer keeps its fee in its own pair of fields: 'from' is the
    // account the money leaves, and 'other' is a third account that pays the
    // fee. The sheet asks the same question either way.
    final transfer = _isTransferMode;
    final currentTarget =
        transfer ? (_feeSource == 'other' ? 'other' : 'same') : _txFeeTarget;
    final currentOther = transfer ? _feeOtherId : _txFeeOtherId;
    final sameName = transfer
        ? (app.accountById(_fromId ?? '')?.name ?? '')
        : (app.accountById(_accountId ?? '')?.name ?? '');
    // A transfer's fee leaves the from account, so in that mode the currency
    // the list narrows to and the account the guard resolves are the from
    // side's, not the entry's.
    final feeSideAccountId = transfer ? _fromId : _accountId;
    final feeSideCurrency = transfer
        ? (app.accountById(app.balanceAccountIdFor(_fromId ?? ''))?.currency ??
            app.settings.currency)
        : (_currency.isEmpty ? app.settings.currency : _currency);
    final feeDefault = feeAccountDefault(
      accounts: accounts,
      currencyCode: feeSideCurrency,
      sameAccountCurrency: app
          .accountById(app.balanceAccountIdFor(feeSideAccountId ?? ''))
          ?.currency,
    );
    final out = await showEntryFeeSheet(
      context,
      amountText: _feeCtrl.text,
      target: currentTarget == 'same' && feeDefault.target == 'other'
          ? 'other'
          : currentTarget,
      otherId: currentOther ?? feeDefault.otherId,
      currency: app.settings.currency,
      currencyCode: feeSideCurrency,
      sameAccountName: sameName,
      accounts: accounts,
    );
    if (out == null || !mounted) return;
    setState(() {
      _feeCtrl.text = out.amountText;
      if (transfer) {
        _feeSource = out.target == 'other' ? 'other' : 'from';
        _feeOtherId = out.target == 'other'
            ? (out.otherId ?? _feeOtherId ?? _fromId)
            : null;
      } else {
        _txFeeTarget = out.target;
        _txFeeOtherId = out.target == 'other'
            ? (out.otherId ?? _txFeeOtherId ?? _accountId)
            : null;
      }
    });
  }

  /// One quiet control at the bottom left edge: it shows the number pad when
  /// it is down and puts it away when it is up. It sits beside the save button
  /// rather than above it, so it never moves and never competes with it.
  Widget _keyboardToggle() {
    final up = _keypadVisible;
    return GestureDetector(
      key: const Key('keyboardToggle'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        setState(() => _keypadVisible = !_keypadVisible);
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Ember.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Ember.line),
        ),
        child: Icon(
          up ? Icons.keyboard_hide_outlined : Icons.keyboard_outlined,
          size: 20,
          color: Ember.muted,
        ),
      ),
    );
  }

  Widget _emberNotice({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Ember.tint(color, 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Ember.tint(color, 0.30)),
      ),
      child: Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
                fontSize: 12.5, color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ]),
    );
  }

  /// The repeat settings, in a sheet of their own: the form keeps only the
  /// icon, and everything the repeat needs lives here.
  Future<void> _openRepeatSheet() async {
    await showGlassSheet<void>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          _repeatSheetRebuild = () => setSheet(() {});
          final l10n = AppLocalizations.of(ctx)!;
          return EmberFloatCard(
            header: Row(
                    children: [
                      const Icon(Icons.repeat_rounded,
                          size: 18, color: Ember.muted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.entry_pill_repeat,
                          key: const Key('repeatSheetTitle'),
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                      Switch(
                        key: const Key('repeatSheetSwitch'),
                        value: _isRepetitive,
                        activeThumbColor: Ember.accent,
                        onChanged: (v) => _repeatSet(() =>
                            _subType = v ? 'repetitive' : 'default'),
                      ),
                    ],
                  ),
            children: [
              if (_isRepetitive) _emberRepeatEditor(l10n),
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: EmberPill(
                  key: const Key('repeatSheetDone'),
                  label: l10n.picker_done,
                  icon: Icons.check_rounded,
                  accent: Ember.accent,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ),
            ],
          );
        },
      ),
    );
    _repeatSheetRebuild = null;
  }

  /// Extra fee and the bill split, as two squares side by side. Each carries
  /// its own state on its face, so the pair reads as one control and the form
  /// does not need a row for either.
  Widget _entrySquares(AppLocalizations l10n, Color accent, AppProvider app,
      void Function(TextEditingController) openKeypad) {
    final billOn = _billLines.isNotEmpty;
    return GestureDetector(
      key: const Key('billSquare'),
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final out = await showBillSplitSheet(
          context,
          initial: _billLines,
          total: _totalAmount,
          defaultAccountId: _accountId ?? '',
          currency: app.settings.currency,
        );
        if (out == null || !mounted) return;
        setState(() {
          _billLines = out;
          _billSplit = out.isNotEmpty;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Ember.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: billOn ? Ember.tint(Ember.transferSoft, 0.45) : Ember.line),
        ),
        child: Row(children: [
          Icon(Icons.people_alt_outlined,
              size: 17,
              color: billOn ? Ember.transferSoft : Ember.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.bill_pill,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: billOn ? Ember.text : Ember.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            billOn ? l10n.common_on : '—',
            style: TextStyle(
                color: billOn ? Ember.transferSoft : Ember.faint,
                fontSize: 12.5,
                fontWeight: billOn ? FontWeight.w800 : FontWeight.w600),
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded,
              size: 16, color: Ember.faint),
        ]),
      ),
    );
  }

  Widget _emberRepeatEditor(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(l10n.recurring_every,
              style: const TextStyle(color: Ember.muted, fontSize: 14)),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: TextField(
              controller: _repFreqCtrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                  color: Ember.text, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Ember.surfaceAlt,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => _repeatSet(() {}),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppDropdownFormField<String>(
              value: _repUnit,
              fillColor: Ember.surfaceAlt,
              textStyle: const TextStyle(
                  color: Ember.text, fontWeight: FontWeight.w600),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              items: [
                DropdownMenuItem(value: 'days', child: Text(l10n.recurring_days)),
                DropdownMenuItem(
                    value: 'weeks', child: Text(l10n.recurring_weeks)),
                DropdownMenuItem(
                    value: 'months', child: Text(l10n.recurring_months)),
                DropdownMenuItem(
                    value: 'years', child: Text(l10n.recurring_years)),
              ],
              onChanged: (v) {
                if (v != null) _repeatSet(() => _repUnit = v);
              },
            ),
          ),
        ]),
        const SizedBox(height: 6),
        EmberRow(
          icon: Icons.stop_circle_outlined,
          label: _repEnd != null
              ? l10n.recurring_lastDate(AppDate('d MMM yyyy').format(_repEnd!))
              : l10n.recurring_noLastPaymentOngoing,
          value: '',
          trailing: _repEnd != null
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18, color: Ember.muted),
                  onPressed: () => _repeatSet(() => _repEnd = null))
              : const SizedBox(width: 20),
          onTap: () async {
            final p = await showDatePicker(
                context: context,
                initialDate: _repEnd ?? _date.add(const Duration(days: 365)),
                firstDate: _date,
                lastDate: DateTime(2140));
            if (p != null) _repeatSet(() => _repEnd = p);
          },
        ),
        if (_repEstimate != null && _repEstimate! > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.add_transaction_repeatCount(_repEstimate!, Numerals.count(_repEstimate!)),
              style: const TextStyle(
                  fontSize: 12,
                  color: Ember.muted,
                  fontWeight: FontWeight.w600),
            ),
          ),
      ]),
    );
  }

  Widget _reviewBox(
      AppProvider app, AppLocalizations l10n, String categoryLabel) {
    final currency = app.settings.currency;
    final rows = <Widget>[];
    void line(String label, String value, {Color? color}) {
      rows.add(Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              child: Text(label,
                  style: const TextStyle(
                      color: Ember.faint,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: Text(value,
                  style: TextStyle(
                      color: color ?? Ember.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ));
    }

    final accountText = _isAccSplit
        ? _accSplits
            .where((s) => s.amount > 0)
            .map((s) =>
                '${app.accountById(s.accountId)?.name ?? ''} ${_bareAmount(s.amount)}')
            .join(' · ')
        : (app.accountById(_accountId ?? '')?.name ?? '—');
    line(l10n.add_transaction_account, accountText);

    final categoryText = _isSplit
        ? _splits
            .where((s) => s.amount > 0)
            .map((s) {
              final c = app.categoryById(s.categoryId);
              return '${c == null ? '' : AppProvider.localizeCategoryName(c, l10n)} ${_bareAmount(s.amount)}';
            })
            .join(' · ')
        : categoryLabel;
    line(l10n.add_transaction_category, categoryText);

    line(l10n.add_transaction_amount, formatAmount(_totalAmount, currency),
        color: Ember.text);
    line(l10n.add_transaction_date,
        emberDateTime(_date, Localizations.localeOf(context).languageCode));

    if (_billLines.isNotEmpty) {
      final own = _totalAmount -
          _billLines.fold<double>(0, (sum, l) => sum + l.amount);
      line(
          l10n.bill_pill,
          '${l10n.bill_peopleCount(Numerals.count(_billLines.length))} · '
              '${l10n.bill_yourShare}: ${formatAmount(own < 0 ? 0 : own, currency)}');
    }

    final flags = <String>[
      if (_subType == 'repetitive') l10n.entry_pill_repeat,
      if (_isNeutral)
        _type == 'income'
            ? l10n.add_transaction_deposit
            : l10n.add_transaction_withdraw,
    ];
    if (flags.isNotEmpty) line(l10n.entry_reviewFlags, flags.join(' · '));

    // The Summary: dark gold over black, one box holding every detail of the
    // entry. It reads and it does not edit.
    return Container(
      key: const Key('entryReviewBox'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1C1608), Color(0xFF0A0803)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC9A227).withValues(alpha: 0.34)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC9A227).withValues(alpha: 0.10),
            blurRadius: 22,
            spreadRadius: -8,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.entry_review,
              style: const TextStyle(
                  color: Color(0xFFD9B24C),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3)),
          ...rows,
        ],
      ),
    );
  }

  /// A figure without its currency: the line carries the symbol once, at the
  /// end, so several lines stay readable.
  String _bareAmount(double v) {
    final rounded = (v.abs() * 100).round() / 100;
    // Whole pounds read as 400, not 400.00: the line has to stay one line.
    if (rounded == rounded.roundToDouble()) {
      return Numerals.digits(rounded.round().toString());
    }
    return Numerals.digits(rounded.toStringAsFixed(2));
  }

  /// The category split as one line: what it is, what each line took, and the
  /// total. Read only - tapping the Category row opens the sheet that made it.
  /// A split reads as a caption, not a control: small, quiet, no box, no
  /// tick. Only an unbalanced split says anything in colour.
  /// The same line for a split across accounts.
  /// The strip above a split list: what is allocated, what is left, and the
  /// total it is splitting, in the entry flow's own colours.
}
