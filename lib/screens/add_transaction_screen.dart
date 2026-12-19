// lib/screens/add_transaction_screen.dart
import 'package:flutter/material.dart';
import '../widgets/expression_amount_field.dart';
import '../widgets/motion.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/category_picker_sheets.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? existing;
  final String initialType;
  final String? initialAccountId;
  const AddTransactionScreen(
      {super.key, this.existing, this.initialType = 'expense', this.initialAccountId});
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
      _type = e.type;
      _accountId = e.paidViaAccountId ?? e.accountId;
      _categoryId = e.categoryId;
      _date = e.date;
      // If existing has a currency use it; otherwise fall back to account currency
      final acc = app.accountById(_accountId!);
      _currency = e.currency.isNotEmpty
          ? e.currency
          : (acc?.currency ?? app.settings.currency);

      _loadExistingSplits();
      _loadExistingAccountSplitsAndFee();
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

  void _toggleSplit(bool val, List<AppCategory> cats) {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _isSplit = val;
      if (_isSplit) {
        if (_splits.isEmpty) {
          final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
          final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
          final half = total > 0 ? (total / 2) : 0.0;
          final cat1 = _categoryId ?? (cats.isNotEmpty ? cats.first.id : '');
          final cat2 = cats.length > 1
              ? cats[1].id
              : (cats.isNotEmpty ? cats.first.id : '');
          _splits = [
            _SplitDraft(
              categoryId: cat1,
              amountCtrl: TextEditingController(
                  text: half > 0 ? ExpressionEvaluator.formatResult(half) : ''),
              noteCtrl: TextEditingController(),
            ),
            _SplitDraft(
              categoryId: cat2,
              amountCtrl: TextEditingController(
                  text: half > 0
                      ? ExpressionEvaluator.formatResult(total - half)
                      : ''),
              noteCtrl: TextEditingController(),
            ),
          ];
        }
        _activeAmountController = _splits.first.amountCtrl;
      } else {
        _activeAmountController = _amtCtrl;
      }
    });
  }

  void _addSplit(List<AppCategory> cats) {
    AppHaptics.tap(context, HapticStrength.light);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (s, item) => s + item.amount);
    final remaining = total - allocated;

    final usedCatIds = _splits.map((s) => s.categoryId).toSet();
    final unusedCat = cats.where((c) => !usedCatIds.contains(c.id)).firstOrNull;
    final catId = unusedCat?.id ?? (cats.isNotEmpty ? cats.first.id : '');

    final newSplit = _SplitDraft(
      categoryId: catId,
      amountCtrl: TextEditingController(
        text: remaining > 0 ? ExpressionEvaluator.formatResult(remaining) : '',
      ),
      noteCtrl: TextEditingController(),
    );

    setState(() {
      _splits.add(newSplit);
      _activeAmountController = newSplit.amountCtrl;
    });
  }

  void _removeSplit(int index) {
    if (_splits.length <= 2) return;
    AppHaptics.tap(context, HapticStrength.light);
    final removed = _splits.removeAt(index);
    if (_activeAmountController == removed.amountCtrl) {
      _activeAmountController = _splits.first.amountCtrl;
    }
    removed.dispose();
    setState(() {});
  }

  void _fillRemaining() {
    AppHaptics.tap(context, HapticStrength.light);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (s, item) => s + item.amount);
    final remaining = total - allocated;
    if (remaining <= 0) return;

    setState(() {
      final target = _splits.firstWhere(
        (s) => s.amountCtrl == _activeAmountController,
        orElse: () => _splits.last,
      );
      final newAmt = target.amount + remaining;
      target.amountCtrl.text = ExpressionEvaluator.formatResult(newAmt);
    });
  }

  void _toggleAccSplit(bool val) {
    AppHaptics.tap(context, HapticStrength.light);
    final app = context.read<AppProvider>();
    setState(() {
      _isAccSplit = val;
      if (_isAccSplit) {
        if (_accSplits.isEmpty) {
          final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
          final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
          final half = total > 0 ? (total / 2) : 0.0;
          final accs = app.spendableAccounts;
          final first = _accountId ?? (accs.isNotEmpty ? accs.first.id : '');
          final second = accs.length > 1
              ? accs.firstWhere((a) => a.id != first,
                  orElse: () => accs.first)
              : null;
          _accSplits = [
            _AccSplitDraft(
              accountId: first,
              amountCtrl: TextEditingController(
                  text:
                      half > 0 ? ExpressionEvaluator.formatResult(half) : ''),
            ),
            if (second != null)
              _AccSplitDraft(
                accountId: second.id,
                amountCtrl: TextEditingController(
                    text: half > 0
                        ? ExpressionEvaluator.formatResult(total - half)
                        : ''),
              ),
          ];
        }
        if (_accSplits.isNotEmpty) {
          _activeAmountController = _accSplits.first.amountCtrl;
        }
      } else {
        _activeAmountController = _amtCtrl;
      }
    });
  }

  void _addAccSplit() {
    AppHaptics.tap(context, HapticStrength.light);
    final app = context.read<AppProvider>();
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _accSplits.fold(0.0, (s, item) => s + item.amount);
    final remaining = total - allocated;

    final usedIds = _accSplits.map((s) => s.accountId).toSet();
    final unused = app.spendableAccounts
        .where((a) => !usedIds.contains(a.id))
        .firstOrNull;

    final newSplit = _AccSplitDraft(
      accountId: unused?.id ??
          (app.spendableAccounts.isNotEmpty
              ? app.spendableAccounts.first.id
              : ''),
      amountCtrl: TextEditingController(
        text: remaining > 0 ? ExpressionEvaluator.formatResult(remaining) : '',
      ),
    );

    setState(() {
      _accSplits.add(newSplit);
      _activeAmountController = newSplit.amountCtrl;
    });
  }

  void _removeAccSplit(int index) {
    if (_accSplits.length <= 2) return;
    AppHaptics.tap(context, HapticStrength.light);
    final removed = _accSplits.removeAt(index);
    if (_activeAmountController == removed.amountCtrl) {
      _activeAmountController = _accSplits.first.amountCtrl;
    }
    removed.dispose();
    setState(() {});
  }

  Future<void> _pickCategoryForSplit(int index, List<AppCategory> cats) async {
    AppHaptics.tap(context, HapticStrength.light);
    String? tempSelected = _splits[index].categoryId;
    final picked = await showModalBottomSheet<String>(
 sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return StatefulBuilder(
          builder: (ctx, setSheetState) => SheetShell(
            showHandle: true,
            title: l10n.add_transaction_category,
            children: [
              CategoryChipPicker(
                categories: cats,
                selectedId: tempSelected,
                onSelected: (id) {
                  setSheetState(() => tempSelected = id);
                  final hasChildren = cats.any((c) => c.parentId == id);
                  if (!hasChildren ||
                      cats.any((c) => c.id == id && c.isSubcategory)) {
                    Navigator.pop(ctx, id);
                  }
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: tempSelected == null
                      ? null
                      : () => Navigator.pop(ctx, tempSelected),
                  child: Text(l10n.categories_saveChanges),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() => _splits[index].categoryId = picked);
    }
  }

  Future<bool?> _showDuplicateWarningDialog(List<AppTransaction> dupes) {
    final l10n = AppLocalizations.of(context)!;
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
              Text(l10n.add_transaction_similarExists(dupes.length)),
              const SizedBox(height: 8),
              ...dupes.take(3).map((d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        l10n.add_transaction_duplicateItem(
                          formatAmount(d.amount, context.read<AppProvider>().txCurrency(d)),
                          DateFormat('d MMM').format(d.date),
                          d.description.isNotEmpty ? ' — ${d.description}' : '',
                        ),
                        style: const TextStyle(fontSize: 13),
                      ),
                  )),
            ]),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.add_transaction_goBack),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.add_transaction_saveAnyway),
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
          note: _noteCtrl.text.trim(),
          date: _date,
        );
        if (mounted) Navigator.pop(context);
      } on RatesUnavailableException catch (e) {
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
          showAppSnackbar(context, l10n.split_categoryAndAmountRequired);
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
      note: _noteCtrl.text.trim(),
      currency: storeCurrency,
      transferGroupId: isEdit ? widget.existing!.transferGroupId : null,
      certificateId: isEdit ? widget.existing!.certificateId : null,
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
      final proceed = await _showDuplicateWarningDialog(dupes);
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
        );
      } else {
        await app.addTransaction(
          targetTx,
          splits: splitPayload,
          accountSplits: accSplitPayload,
          feeAmount: txFeeAmount,
          feeAccountId: txFeeAccountId,
        );
        if (_isRepetitive && !_isSplit) {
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final cats = app.userCategories.where((c) => c.type == _type).toList();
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
    final sym = currencyInfo(displayCurrency).symbol;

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
    final Color accent = _type == 'income' ? Ember.income : Ember.accent;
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
    final String dateMeta =
        '${DateFormat('EEE, d MMM yyyy').format(_date)} · ${DateFormat('h:mm a').format(_date)}';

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
      final effCat = app.categoryById(_categoryId ?? '');
      final parentId =
          effCat != null && effCat.isSubcategory ? effCat.parentId : _categoryId;
      final picked = await showCategoryGridSheet(
        context,
        type: _type,
        selectedId: parentId,
      );
      if (picked != null && mounted) setState(() => _categoryId = picked);
    }

    Future<void> pickDate() async {
      final p = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100));
      if (p != null) {
        setState(() => _date =
            DateTime(p.year, p.month, p.day, _date.hour, _date.minute));
      }
      if (!mounted) return;
      final t = await showTimePicker(
          context: context, initialTime: TimeOfDay.fromDateTime(_date));
      if (t != null) {
        setState(() =>
            _date = DateTime(_date.year, _date.month, _date.day, t.hour, t.minute));
      }
    }

    Future<void> pickAccount({required bool isFrom}) async {
      final id = await showEmberAccountSheet(
        context,
        accounts: transferable,
        selectedId: isFrom ? _fromId : _toId,
        title: isFrom ? l10n.transfer_from : l10n.transfer_to,
        subtitle: (a) => formatAmount(a.balance as double, a.currency as String),
      );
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
      rows.add(EmberRow(
        icon: Icons.request_quote_outlined,
        label: l10n.add_transaction_transferFeeOptional,
        value: _feeCtrl.text.isEmpty ? null : _feeCtrl.text,
        accent: accent,
        onTap: () => openKeypad(_feeCtrl),
      ));
    } else {
      rows.add(EmberRow(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n.add_transaction_account,
        value: _isAccSplit
            ? l10n.add_transaction_splitAccounts
            : (acc?.name ?? ''),
        accent: accent,
        onTap: _isAccSplit ? null : () async {
          final id = await showEmberAccountSheet(
            context,
            accounts: app.spendableAccounts,
            selectedId: _accountId,
            title: l10n.add_transaction_account,
            subtitle: (a) =>
                formatAmount(a.balance as double, a.currency as String),
          );
          if (id != null && mounted) _onAccountSelected(id);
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
      rows.add(EmberRow(
        icon: Icons.event_outlined,
        label: l10n.export_headerDate,
        value:
            '${DateFormat('d MMM').format(_date)} · ${DateFormat('h:mm a').format(_date)}',
        accent: accent,
        onTap: pickDate,
      ));
      rows.add(EmberRow(
        icon: Icons.request_quote_outlined,
        label: l10n.add_transaction_extraFeeOptional,
        value: _feeCtrl.text.isEmpty ? null : _feeCtrl.text,
        accent: accent,
        onTap: () => openKeypad(_feeCtrl),
      ));
    }
    rows.add(EmberRow(
      icon: Icons.notes_outlined,
      label: l10n.add_transaction_descriptionOptional,
      value: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      accent: accent,
      onTap: () async {
        final v = await showEmberTextSheet(
          context,
          title: l10n.add_transaction_descriptionOptional,
          initial: _descCtrl.text,
        );
        if (v != null && mounted) setState(() => _descCtrl.text = v);
      },
    ));
    rows.add(EmberRow(
      icon: Icons.sticky_note_2_outlined,
      label: l10n.add_transaction_noteOptional,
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

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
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
                                  l10n.transfer_transfer, Ember.accentSoft),
                          ],
                          onChanged: (i) => _setType(
                              const ['expense', 'income', 'transfer'][i]),
                        ),
                        const SizedBox(height: 14),

                        // ── The amount, and what it is ─────────────────────
                        EmberHero(
                          dotColor: catColor,
                          eyebrow: cat != null || _isSplit
                              ? '$typeLabel · $categoryLabel'
                              : typeLabel,
                          accent: catColor,
                          meta: dateMeta,
                          onEyebrowTap:
                              isLocked || _isSplit || _isNeutral || _isTransferMode
                                  ? null
                                  : pickCategory,
                          amount: ExpressionAmountField(
                            controller: _amtCtrl,
                            focusNode: _amtFocusNode,
                            height: 60,
                            textAlign: TextAlign.end,
                            textStyle: Ember.amountStyle(
                              size: expressionFontSize(_amtCtrl.text) * 1.9,
                            ),
                            onTap: () => openKeypad(_amtCtrl),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              filled: false,
                              fillColor: Colors.transparent,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              hintText: '0',
                              hintStyle: Ember.amountStyle(size: 44)
                                  .copyWith(color: Ember.faint),
                              suffixIcon: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                    start: 6, top: 18),
                                child: Text(
                                  displayCurrency,
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              suffixIconConstraints:
                                  const BoxConstraints(minWidth: 0),
                              errorText: amountError,
                              errorStyle: const TextStyle(
                                  color: Ember.danger, fontSize: 12),
                              helperText: amountHelper,
                              helperStyle: const TextStyle(
                                  color: Ember.muted, fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // ── The rows ───────────────────────────────────────
                        EmberGroup(children: rows),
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

                        // ── Split / Upcoming / Repeat ──────────────────────
                        if (!isEdit || _isSplit || _isAccSplit) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (!isLocked && _type != 'transfer')
                                EmberPill(
                                  label: l10n.split_transactions_title,
                                  icon: Icons.call_split_rounded,
                                  selected: _isSplit,
                                  accent: accent,
                                  onTap: () => _toggleSplit(!_isSplit, cats),
                                ),
                              if (!isLocked && _type != 'transfer')
                                EmberPill(
                                  label: l10n.add_transaction_splitAccounts,
                                  icon: Icons.account_balance_wallet_outlined,
                                  selected: _isAccSplit,
                                  accent: accent,
                                  onTap: () => _toggleAccSplit(!_isAccSplit),
                                ),
                              if (!isEdit && !_isTransferMode && !_isSplit) ...[
                                EmberPill(
                                  label: l10n.add_transaction_subUpcoming,
                                  icon: Icons.schedule_rounded,
                                  selected: _subType == 'upcoming',
                                  accent: accent,
                                  onTap: () => setState(() => _subType =
                                      _subType == 'upcoming'
                                          ? 'default'
                                          : 'upcoming'),
                                ),
                                EmberPill(
                                  label: l10n.add_transaction_subRepetitive,
                                  icon: Icons.repeat_rounded,
                                  selected: _subType == 'repetitive',
                                  accent: accent,
                                  onTap: () => setState(() => _subType =
                                      _subType == 'repetitive'
                                          ? 'default'
                                          : 'repetitive'),
                                ),
                              ],
                            ],
                          ),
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

                        if (!_isSplit && !_isTransferMode && !isLocked) ...[
                          const SizedBox(height: 8),
                          _buildFlowChip(l10n, cs),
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

                        // Subcategory chips
                        if (!_isSplit && !_isTransferMode) _buildSubcategoryChips(app),

                        // Split editors
                        if (_isSplit) ...[
                          const SizedBox(height: 12),
                          _buildSplitEditor(context, app, cats, sym),
                        ],
                        if (_isAccSplit && !_isTransferMode) ...[
                          const SizedBox(height: 12),
                          _buildAccountSplitEditor(app, sym),
                        ],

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

                        // Fee destination (kept from the old form)
                        if (_feeCtrl.text.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            EmberPill(
                              label: l10n.add_transaction_sameAccount,
                              selected: _txFeeTarget == 'same',
                              accent: accent,
                              onTap: () =>
                                  setState(() => _txFeeTarget = 'same'),
                            ),
                            EmberPill(
                              label: l10n.add_transaction_feeOtherAccount,
                              selected: _txFeeTarget == 'other',
                              accent: accent,
                              onTap: () =>
                                  setState(() => _txFeeTarget = 'other'),
                            ),
                          ]),
                          if (_txFeeTarget == 'other') ...[
                            const SizedBox(height: 8),
                            _emberFeeAccountRow(app, accent),
                          ],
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
                    SizedBox(
                      height: 26,
                      child: Center(
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          tooltip: l10n.add_transaction_hideKeypad,
                          icon: const Icon(Icons.keyboard_hide_outlined,
                              size: 20, color: Ember.muted),
                          onPressed: () =>
                              setState(() => _keypadVisible = false),
                        ),
                      ),
                    ),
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
                  child: EmberSaveButton(
                    label: _isTransferMode
                        ? l10n.transfer_transfer
                        : (isEdit
                            ? l10n.add_transaction_saveChanges
                            : l10n.settings_save),
                    gradient: _type == 'income'
                        ? Ember.incomeGradient
                        : Ember.saveGradient,
                    onPressed: () {
                      AppHaptics.tap(context, HapticStrength.light);
                      _submit();
                    },
                  ),
                ),
              ),
            ],
          ),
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

  Widget _emberRepeatEditor(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppDropdownFormField<String>(
              value: _repUnit,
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
                if (v != null) setState(() => _repUnit = v);
              },
            ),
          ),
        ]),
        const SizedBox(height: 6),
        EmberRow(
          icon: Icons.stop_circle_outlined,
          label: _repEnd != null
              ? l10n.recurring_lastDate(DateFormat('d MMM yyyy').format(_repEnd!))
              : l10n.recurring_noLastPaymentOngoing,
          value: '',
          trailing: _repEnd != null
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18, color: Ember.muted),
                  onPressed: () => setState(() => _repEnd = null))
              : const SizedBox(width: 20),
          onTap: () async {
            final p = await showDatePicker(
                context: context,
                initialDate: _repEnd ?? _date.add(const Duration(days: 365)),
                firstDate: _date,
                lastDate: DateTime(2140));
            if (p != null) setState(() => _repEnd = p);
          },
        ),
        if (_repEstimate != null && _repEstimate! > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.add_transaction_repeatCount(_repEstimate!),
              style: const TextStyle(
                  fontSize: 12,
                  color: Ember.muted,
                  fontWeight: FontWeight.w600),
            ),
          ),
      ]),
    );
  }

  Widget _emberFeeAccountRow(AppProvider app, Color accent) {
    final acc = app.accountById(_txFeeOtherId ?? '');
    return EmberGroup(children: [
      EmberRow(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n_feeAccountLabel,
        value: acc?.name,
        accent: accent,
        onTap: () async {
          final id = await showEmberAccountSheet(
            context,
            accounts: app.spendableAccounts,
            selectedId: _txFeeOtherId,
            title: l10n_feeAccountLabel,
            subtitle: (a) =>
                formatAmount(a.balance as double, a.currency as String),
          );
          if (id != null && mounted) setState(() => _txFeeOtherId = id);
        },
      ),
    ]);
  }

  String get l10n_feeAccountLabel =>
      AppLocalizations.of(context)!.add_transaction_feeOtherAccount;

  // Deposit / Withdraw: money crossing into or out of the user's accounts
  // that is neither income nor spending. Stored as an income / expense row
  // with a neutral system category, so balances move but totals do not.
  Widget _buildFlowChip(AppLocalizations l10n, ColorScheme cs) {
    final isIncome = _type == 'income';
    final id = isIncome ? 'sys_deposit' : 'sys_withdraw';
    final selected = _categoryId == id;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilterChip(
        key: Key('flowChip_$id'),
        avatar: Icon(
            isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
            size: 16),
        label: Text(isIncome
            ? l10n.add_transaction_deposit
            : l10n.add_transaction_withdraw),
        selected: selected,
        onSelected: (v) {
          AppHaptics.tap(context, HapticStrength.light);
          setState(() {
            if (v) {
              _categoryId = id;
            } else {
              _categoryId = null;
            }
          });
        },
      ),
    );
  }

  // Quick sub-category chips for the picked category, ending with a '+'
  // chip that opens Select Subcategory (None, sub-categories, add).
  Widget _buildSubcategoryChips(AppProvider app) {
    final l10n = AppLocalizations.of(context)!;
    final selCat = app.categoryById(_categoryId ?? '');
    if (selCat == null || selCat.isSystem) return const SizedBox.shrink();
    final parent = selCat.isSubcategory
        ? (app.categoryById(selCat.parentId!) ?? selCat)
        : selCat;
    final subs = app.subcategoriesOf(parent.id);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < subs.length; i++)
          ChoiceChip(
            avatar: SubcategoryDot(
                color: subcategoryDotColor(subs[i], parent, i)),
            label: Text(app.categoryDisplayName(subs[i].id)),
            selected: _categoryId == subs[i].id,
            onSelected: (_) => setState(() => _categoryId = subs[i].id),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded, size: 16),
          label: subs.isEmpty
              ? Text(l10n.add_transaction_selectSubcategory)
              : const SizedBox.shrink(),
          onPressed: () async {
            AppHaptics.tap(context, HapticStrength.light);
            final picked = await showSubcategoryGridSheet(
              context,
              parent: parent,
              selectedId: _categoryId,
            );
            if (picked != null && mounted) {
              setState(() => _categoryId = picked);
            }
          },
        ),
      ]),
    );
  }

  // Split the payment across several accounts: rows of account + amount,
  // a Balanced check against the total, and Add account.
  Widget _buildAccountSplitEditor(AppProvider app, String sym) {
    final l10n = AppLocalizations.of(context)!;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _accSplits.fold(0.0, (sum, sp) => sum + sp.amount);
    final remaining = total - allocated;
    final isBalanced = remaining.abs() < 0.005;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isBalanced
              ? kSuccessColor.withValues(alpha: 0.12)
              : kWarningColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isBalanced
                ? kSuccessColor.withValues(alpha: 0.4)
                : kWarningColor.withValues(alpha: 0.4),
          ),
        ),
        child: Row(children: [
          Icon(
            isBalanced
                ? Icons.check_circle_outline_rounded
                : Icons.scale_outlined,
            size: 18,
            color: isBalanced ? kSuccessColor : kWarningColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isBalanced
                  ? l10n.add_transaction_balanced
                  : '${l10n.split_transactions_remaining}: ${formatAmount(remaining.abs(), app.settings.currency)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isBalanced ? kSuccessColor : kWarningColor,
              ),
            ),
          ),
          Text(
            formatAmount(total, app.settings.currency),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ]),
      ),
      const SizedBox(height: 10),
      for (var i = 0; i < _accSplits.length; i++)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Expanded(
                flex: 3,
                child: AppDropdownFormField<String>(
                  value: _accSplits[i].accountId.isEmpty
                      ? null
                      : _accSplits[i].accountId,
                  items: [
                    for (final a in app.spendableAccounts)
                      DropdownMenuItem(
                        value: a.id,
                        child: Text(a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _accSplits[i].accountId = v);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _accSplits[i].amountCtrl,
                  readOnly: true,
                  showCursor: true,
                  // A read-only field still offers the copy/share toolbar,
                  // which lands on top of the row and hides it.
                  enableInteractiveSelection: false,
                  textAlign: TextAlign.end,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    FocusScope.of(context).unfocus();
                    setState(() {
                      _activeAmountController = _accSplits[i].amountCtrl;
                      // The app's own keypad is the only way to type here;
                      // selecting the row has to bring it back.
                      _keypadVisible = true;
                    });
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    prefixText: '$sym ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.remove_circle_outline_rounded,
                    size: 20),
                onPressed: _accSplits.length > 2
                    ? () => _removeAccSplit(i)
                    : null,
              ),
            ]),
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: _addAccSplit,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(l10n.add_transaction_splitAccountsAdd),
        ),
      ),
    ]);
  }

  Widget _buildSplitEditor(
    BuildContext context,
    AppProvider app,
    List<AppCategory> cats,
    String sym,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (sum, s) => sum + s.amount);
    final remaining = total - allocated;
    final isBalanced = remaining.abs() < 0.005;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Validation Header Banner ─────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isBalanced
                ? kSuccessColor.withValues(alpha: 0.12)
                : (remaining < 0
                    ? cs.errorContainer.withValues(alpha: 0.5)
                    : kWarningColor.withValues(alpha: 0.12)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isBalanced
                  ? kSuccessColor.withValues(alpha: 0.4)
                  : (remaining < 0
                      ? cs.error.withValues(alpha: 0.4)
                      : kWarningColor.withValues(alpha: 0.4)),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${l10n.split_transactions_allocated}: $sym${allocated.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isBalanced
                            ? Icons.check_circle_rounded
                            : Icons.info_outline_rounded,
                        size: 15,
                        color: isBalanced
                            ? kSuccessColor
                            : (remaining < 0
                                ? cs.error
                                : kWarningColor),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isBalanced
                            ? l10n.add_transaction_balanced
                            : '${l10n.split_transactions_remaining}: $sym${remaining.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isBalanced
                              ? kSuccessColor
                              : (remaining < 0
                                  ? cs.error
                                  : kWarningColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (!isBalanced && remaining > 0) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _fillRemaining,
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_fix_high, size: 13, color: cs.primary),
                          const SizedBox(width: 4),
                          Text(
                            l10n.split_transactions_fillRemaining,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Split Rows ────────────────────────────────────────────────────────
        ...List.generate(_splits.length, (i) {
          final split = _splits[i];
          final cat = app.categoryById(split.categoryId);
          final isActive = _activeAmountController == split.amountCtrl;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isActive
                    ? cs.primary
                    : cs.outline.withValues(alpha: 0.2),
                width: isActive ? 2 : 1,
              ),
            ),
            color: isActive
                ? cs.primaryContainer.withValues(alpha: 0.15)
                : cs.surface,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Category picker button
                      Expanded(
                        flex: 3,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _pickCategoryForSplit(i, cats),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                CategoryDot(category: cat, size: 22),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    app.categoryDisplayName(
                                      split.categoryId,
                                      fallback: cat?.name ?? l10n.recurring_category,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Amount display / input box
                      Expanded(
                        flex: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            AppHaptics.tap(context, HapticStrength.light);
                            _amtFocusNode.unfocus();
                            setState(
                                () => _activeAmountController = split.amountCtrl);
                          },
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? cs.primaryContainer.withValues(alpha: 0.3)
                                  : cs.surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isActive
                                    ? cs.primary
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  '$sym ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    split.amountCtrl.text.isEmpty
                                        ? '0.00'
                                        : split.amountCtrl.text,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: split.amountCtrl.text.isEmpty
                                          ? cs.onSurface.withValues(alpha: 0.4)
                                          : cs.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Delete split button
                      IconButton(
                        icon: Icon(
                          Icons.remove_circle_outline,
                          size: 20,
                          color: _splits.length > 2
                              ? cs.error
                              : cs.outline.withValues(alpha: 0.3),
                        ),
                        onPressed:
                            _splits.length > 2 ? () => _removeSplit(i) : null,
                        tooltip: l10n.split_transactions_removeSplit,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Optional note field
                  TextField(
                    controller: split.noteCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.add_transaction_noteOptional,
                      hintStyle: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.4)),
                      prefixIcon:
                          const Icon(Icons.sticky_note_2_outlined, size: 16),
                      isDense: true,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                            color: cs.outline.withValues(alpha: 0.2)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                            color: cs.outline.withValues(alpha: 0.2)),
                      ),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        }),

        // ── Add Split Button ──────────────────────────────────────────────────
        OutlinedButton.icon(
          onPressed: () => _addSplit(cats),
          icon: const Icon(Icons.add, size: 16),
          label: Text(l10n.split_transactions_addSplit),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(40),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}
