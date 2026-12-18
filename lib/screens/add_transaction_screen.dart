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

  void _swapTransferAccounts() {
    if (_fromId == null || _toId == null) return;
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      final tmp = _fromId;
      _fromId = _toId;
      _toId = tmp;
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

    // Show converted amount preview when transaction currency != account currency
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
            isEdit
                ? l10n.add_transaction_editTransaction
                : l10n.add_transaction_addTransaction,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (_keypadVisible) setState(() => _keypadVisible = false);
              },
              child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // ── Type toggle ───────────────────────────────────────────────
              TypeToggleChips(
                selectedValue: _type,
                firstValue: 'expense',
                firstLabel: l10n.add_transaction_expense,
                firstLightTint: kDangerColor.withValues(alpha: 0.1),
                secondValue: 'income',
                secondLabel: l10n.add_transaction_income,
                secondLightTint: kSuccessColor.withValues(alpha: 0.1),
                thirdValue: isEdit ? null : 'transfer',
                thirdLabel: isEdit ? null : l10n.transfer_transfer,
                thirdColor: cs.primary,
                verticalPadding: 12,
                onChanged: _setType,
              ),
              if (_type != 'transfer' && !_isSplit) ...[
                const SizedBox(height: 10),
                _buildFlowChip(l10n, cs),
              ],
              const SizedBox(height: 16),

              // ── Amount: category block (regular) or amount row (transfer) ──
              if (_isTransferMode)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _amtCtrl,
                    focusNode: _amtFocusNode,
                    keyboardType: TextInputType.none,
                    readOnly: true,
                    showCursor: true,
                    enableInteractiveSelection: false,
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      AppHaptics.tap(context, HapticStrength.light);
                      setState(() {
                        _activeAmountController = _amtCtrl;
                        _keypadVisible = true;
                      });
                      _amtFocusNode.requestFocus();
                    },
                    decoration: InputDecoration(
                      labelText: l10n.add_transaction_amount,
                      prefixText: '$sym ',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: (_activeAmountController == _amtCtrl ||
                                  _activeAmountController == null)
                              ? cs.primary
                              : cs.outline.withValues(alpha: 0.4),
                          width: (_activeAmountController == _amtCtrl ||
                                  _activeAmountController == null)
                              ? 2
                              : 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: cs.primary, width: 2),
                      ),
                      errorText: _submitted &&
                              ((evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0) <= 0)
                          ? l10n.error_required
                          : null,
                      helperText: (_amtCtrl.text.contains('+') ||
                                  _amtCtrl.text.contains('-') ||
                                  _amtCtrl.text.contains('×') ||
                                  _amtCtrl.text.contains('÷')) &&
                              evalAmount != null
                          ? '= ${formatAmount(evalAmount, displayCurrency)}'
                          : ' ',
                    ),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _isTransferMode
                      ? Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest
                                .withValues(alpha: 0.35),
                            border: Border.all(
                                color: cs.outline.withValues(alpha: 0.3)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                    child: Text(
                                  displayCurrency,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: cs.onSurface
                                          .withValues(alpha: 0.75)),
                                )),
                                Icon(Icons.lock_outline_rounded,
                                    size: 16,
                                    color:
                                        cs.onSurface.withValues(alpha: 0.45)),
                              ]),
                        )
                      : InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            final picked = await showCurrencyPicker(context,
                                current: _currency.isNotEmpty
                                    ? _currency
                                    : accCurrency);
                            if (picked != null) {
                              setState(() => _currency = picked);
                            }
                          },
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: cs.outline.withValues(alpha: 0.4)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                      child: Text(
                                    displayCurrency,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15),
                                  )),
                                  const Icon(Icons.arrow_drop_down, size: 20),
                                ]),
                          ),
                        ),
                ),
              ])
              else ...[
                _buildCategoryAmountBlock(app, sym, displayCurrency, accCurrency),
                if (!_isSplit && _categoryId == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ActionChip(
                        key: const Key('pickCategoryHint'),
                        avatar: Icon(Icons.category_outlined,
                            size: 16,
                            color: _submitted ? kDangerColor : cs.primary),
                        label: Text(l10n.add_transaction_selectCategory,
                            style: TextStyle(
                                color:
                                    _submitted ? kDangerColor : cs.primary)),
                        onPressed: () async {
                          final picked = await showCategoryGridSheet(context,
                              type: _type, selectedId: null);
                          if (picked != null && mounted) {
                            setState(() => _categoryId = picked);
                          }
                        },
                      ),
                    ),
                  ),
                if (!_isSplit) _buildSubcategoryChips(app),
              ],
              // Conversion preview banner
              if (convertedPreview != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(children: [
                    Icon(Icons.swap_horiz_rounded, size: 16, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(
                      l10n.add_transaction_conversionPreview(
                          formatAmount(convertedPreview, accCurrency),
                          acc?.name ?? l10n.add_transaction_accountFallback),
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
              ] else if (_isTransferMode && isTransferCrossCurrency) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: transferConverted != null
                      ? Row(children: [
                          Icon(Icons.currency_exchange_rounded,
                              size: 16, color: cs.primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${formatAmount(inputAmount!, fromCurrency)} '
                              '→ ${formatAmount(transferConverted, toCurrency)}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onPrimaryContainer,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ])
                      : Text(
                          app.exchangeRates.isEmpty
                              ? l10n.transfer_exchangeRatesNotLoaded
                              : l10n.transfer_enterAnAmountToSeeTh,
                          style: TextStyle(
                            fontSize: 12,
                            color: app.exchangeRates.isEmpty
                                ? cs.error
                                : cs.onPrimaryContainer.withValues(alpha: 0.75),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
              const SizedBox(height: 12),
              // ── Split categories ─────────────────────────────────────────────
              if (_isTransferMode || (isEdit && widget.existing!.isTransfer))
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      CategoryDot(category: app.transferCategory, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.transfer_categoryLocked,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Icon(Icons.lock_outline_rounded,
                          size: 16,
                          color: cs.onSurface.withValues(alpha: 0.5)),
                    ],
                  ),
                )
              else if (_type == 'expense' &&
                  !(isEdit && widget.existing!.isInvestment)) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilterChip(
                    selected: _isSplit,
                    onSelected: (val) => _toggleSplit(val, cats),
                    avatar: Icon(Icons.call_split_rounded,
                        size: 14,
                        color: _isSplit ? cs.onPrimaryContainer : cs.primary),
                    label: Text(l10n.split_transactions_title,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _isSplit ? cs.onPrimaryContainer : cs.primary)),
                    backgroundColor: cs.surfaceContainerHigh.withValues(alpha: 0.5),
                    selectedColor: cs.primaryContainer,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                if (_isSplit) ...[
                  const SizedBox(height: 8),
                  _buildSplitEditor(context, app, cats, sym),
                ],
              ],
              const SizedBox(height: 16),
              // ── Date & time ───────────────────────────────────────────────
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(DateFormat('EEEE, d MMM yyyy').format(_date),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: TextButton.icon(
                  icon: const Icon(Icons.schedule_outlined, size: 18),
                  label: Text(DateFormat('h:mm a').format(_date)),
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(_date));
                    if (t != null) {
                      setState(() => _date = DateTime(
                          _date.year, _date.month, _date.day, t.hour, t.minute));
                    }
                  },
                ),
                onTap: () async {
                  final p = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100));
                  if (p != null) {
                    setState(() => _date = DateTime(
                        p.year, p.month, p.day, _date.hour, _date.minute));
                  }
                },
              ),
              // ── Sub-type ─────────────────────────────────────────────────
              if (!isEdit && !_isTransferMode && !_isSplit) ...[
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ChoiceChip(
                    label: Text(l10n.add_transaction_subDefault),
                    selected: _subType == 'default',
                    onSelected: (_) => setState(() => _subType = 'default'),
                  ),
                  ChoiceChip(
                    label: Text(l10n.add_transaction_subUpcoming),
                    selected: _subType == 'upcoming',
                    onSelected: (_) => setState(() => _subType = 'upcoming'),
                  ),
                  ChoiceChip(
                    label: Text(l10n.add_transaction_subRepetitive),
                    selected: _subType == 'repetitive',
                    onSelected: (_) => setState(() => _subType = 'repetitive'),
                  ),
                ]),
                if (_subType == 'upcoming')
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.add_transaction_upcomingHint,
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.primary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                if (_isRepetitive) ...[
                  Row(children: [
                    Text(l10n.recurring_every,
                        style: const TextStyle(fontSize: 15)),
                    const SizedBox(width: 8),
                    SizedBox(
                        width: 70,
                        child: TextField(
                          controller: _repFreqCtrl,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 12)),
                          onChanged: (_) => setState(() {}),
                        )),
                    const SizedBox(width: 10),
                    Expanded(
                        child: AppDropdownFormField<String>(
                      value: _repUnit,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      items: [
                        DropdownMenuItem(
                            value: 'days',
                            child: Text(l10n.recurring_days)),
                        DropdownMenuItem(
                            value: 'weeks',
                            child: Text(l10n.recurring_weeks)),
                        DropdownMenuItem(
                            value: 'months',
                            child: Text(l10n.recurring_months)),
                        DropdownMenuItem(
                            value: 'years',
                            child: Text(l10n.recurring_years)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _repUnit = v);
                      },
                    )),
                  ]),
                  const SizedBox(height: 4),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.stop_circle_outlined),
                    title: Text(
                        _repEnd != null
                            ? l10n.recurring_lastDate(
                                DateFormat('d MMM yyyy').format(_repEnd!))
                            : l10n.recurring_noLastPaymentOngoing,
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: _repEnd != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _repEnd = null))
                        : null,
                    onTap: () async {
                      final p = await showDatePicker(
                          context: context,
                          initialDate:
                              _repEnd ?? _date.add(const Duration(days: 365)),
                          firstDate: _date,
                          lastDate: DateTime(2140));
                      if (p != null) setState(() => _repEnd = p);
                    },
                  ),
                  if (_repEstimate != null && _repEstimate! > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.add_transaction_repeatCount(_repEstimate!),
                        style: TextStyle(
                            fontSize: 12,
                            color: cs.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
              ],
              // ── Account(s) ────────────────────────────────────────────────
              if (_isTransferMode) ...[
                Text(l10n.transfer_from,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(letterSpacing: 1)),
                const SizedBox(height: 8),
                AccountCardPicker(
                  accounts: transferable,
                  selectedId: _fromId,
                  onSelected: (id) => setState(() {
                    _fromId = id;
                    if (_toId == id) _toId = null;
                  }),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Text(l10n.transfer_to,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(letterSpacing: 1)),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.swap_vert_rounded,
                        size: 20, color: cs.primary),
                    onPressed: (_fromId != null && _toId != null)
                        ? _swapTransferAccounts
                        : null,
                    tooltip: l10n.transfer_transfer,
                  ),
                ]),
                const SizedBox(height: 4),
                AccountCardPicker(
                  accounts: transferable,
                  selectedId: _toId,
                  disabledId: _fromId,
                  onSelected: (id) => setState(() => _toId = id),
                ),
                if (fromAcc != null && toAcc != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(children: [
                      Expanded(
                          child: _TransferBalanceCol(
                              name: fromAcc.name,
                              balance: formatAmount(
                                  fromAcc.balance, fromAcc.currency),
                              label: l10n.transfer_fromAcc(fromAcc.currency))),
                      Icon(Icons.arrow_forward_rounded, color: cs.primary),
                      Expanded(
                          child: _TransferBalanceCol(
                              name: toAcc.name,
                              balance:
                                  formatAmount(toAcc.balance, toAcc.currency),
                              label: l10n.transfer_toAcc(toAcc.currency),
                              align: CrossAxisAlignment.end)),
                    ]),
                  ),
                ],
                // Transfer fee (optional)
                const SizedBox(height: 14),
                TextField(
                  controller: _feeCtrl,
                  readOnly: true,
                  showCursor: true,
                  enableInteractiveSelection: false,
                  onTap: () => setState(() {
                    _activeAmountController = _feeCtrl;
                    _keypadVisible = true;
                  }),
                  decoration: InputDecoration(
                    labelText: l10n.add_transaction_transferFeeOptional,
                    prefixIcon:
                        const Icon(Icons.request_quote_rounded, size: 20),
                    suffixText: (app
                                .accountById(_feeSource == 'to'
                                    ? (_toId ?? '')
                                    : _feeSource == 'other'
                                        ? (_feeOtherId ?? _fromId ?? '')
                                        : (_fromId ?? ''))
                                ?.currency ??
                            app.settings.currency)
                        .toUpperCase(),
                    filled: true,
                    fillColor:
                        cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Text(l10n.add_transaction_feeChargedTo,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(letterSpacing: 1)),
                ]),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  ChoiceChip(
                    label: Text(fromAcc?.name ?? l10n.transfer_from),
                    selected: _feeSource == 'from',
                    onSelected: (_) => setState(() => _feeSource = 'from'),
                  ),
                  ChoiceChip(
                    label: Text(toAcc?.name ?? l10n.transfer_to),
                    selected: _feeSource == 'to',
                    onSelected: (_) => setState(() => _feeSource = 'to'),
                  ),
                  ChoiceChip(
                    label: Text(l10n.add_transaction_feeOtherAccount),
                    selected: _feeSource == 'other',
                    onSelected: (_) => setState(() => _feeSource = 'other'),
                  ),
                ]),
                if (_feeSource == 'other') ...[
                  const SizedBox(height: 8),
                  AccountCardPicker(
                    accounts: transferable,
                    selectedId: _feeOtherId,
                    onSelected: (id) => setState(() => _feeOtherId = id),
                  ),
                ],
                const SizedBox(height: 16),
              ] else ...[
                Row(children: [
                  Text(l10n.add_transaction_account,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(letterSpacing: 1)),
                  const Spacer(),
                  if (!(isEdit &&
                      (widget.existing!.isTransfer ||
                          widget.existing!.isInvestment)))
                    FilterChip(
                      selected: _isAccSplit,
                      onSelected: _toggleAccSplit,
                      avatar: Icon(Icons.account_balance_wallet_outlined,
                          size: 14,
                          color:
                              _isAccSplit ? cs.onPrimaryContainer : cs.primary),
                      label: Text(l10n.add_transaction_splitAccounts,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _isAccSplit
                                  ? cs.onPrimaryContainer
                                  : cs.primary)),
                      backgroundColor:
                          cs.surfaceContainerHigh.withValues(alpha: 0.5),
                      selectedColor: cs.primaryContainer,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                    ),
                ]),
                const SizedBox(height: 8),
                if (!_isAccSplit)
                  AccountCardPicker(
                    accounts: app.spendableAccounts,
                    selectedId: _accountId,
                    onSelected: _onAccountSelected,
                  )
                else
                  _buildAccountSplitEditor(app, sym),
                const SizedBox(height: 16),
                // ── Extra fee (optional) ─────────────────────────────────
                if (!(isEdit &&
                    (widget.existing!.isTransfer ||
                        widget.existing!.isInvestment))) ...[
                  TextField(
                    controller: _feeCtrl,
                    readOnly: true,
                    showCursor: true,
                    enableInteractiveSelection: false,
                    onTap: () => setState(() {
                    _activeAmountController = _feeCtrl;
                    _keypadVisible = true;
                  }),
                    decoration: InputDecoration(
                      labelText: l10n.add_transaction_extraFeeOptional,
                      prefixIcon:
                          const Icon(Icons.request_quote_rounded, size: 20),
                      filled: true,
                      fillColor:
                          cs.surfaceContainerHighest.withValues(alpha: 0.35),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    ChoiceChip(
                      label: Text(l10n.add_transaction_sameAccount),
                      selected: _txFeeTarget == 'same',
                      onSelected: (_) => setState(() => _txFeeTarget = 'same'),
                    ),
                    ChoiceChip(
                      label: Text(l10n.add_transaction_feeOtherAccount),
                      selected: _txFeeTarget == 'other',
                      onSelected: (_) => setState(() => _txFeeTarget = 'other'),
                    ),
                  ]),
                  if (_txFeeTarget == 'other') ...[
                    const SizedBox(height: 8),
                    AccountCardPicker(
                      accounts: app.spendableAccounts,
                      selectedId: _txFeeOtherId,
                      onSelected: (id) => setState(() => _txFeeOtherId = id),
                    ),
                  ],
                  const SizedBox(height: 16),
                ],
              ],
              // ── Description ───────────────────────────────────────────────
              TextField(
                controller: _descCtrl,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                    labelText: l10n.add_transaction_descriptionOptional,
                    prefixIcon: const Icon(Icons.notes_outlined)),
              ),
              if (!isEdit &&
                  _type != 'transfer' &&
                  RegExp(r'\b(deposit|withdraw(al)?|atm)\b|ايداع|إيداع|سحب',
                          caseSensitive: false)
                      .hasMatch(_descCtrl.text))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ActionChip(
                    key: const Key('suggestTransfer'),
                    avatar: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: const Text(
                        'Looks like a deposit/withdrawal: use Transfer'),
                    onPressed: () => _setType('transfer'),
                  ),
                ),
              const SizedBox(height: 16),

              // ── Note ──────────────────────────────────────────────────────
              TextField(
                controller: _noteCtrl,
                // Enter is a new line here, not a submit: a note is often more
                // than one line, and Enter used to save the transaction.
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                minLines: 2,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    labelText: l10n.add_transaction_noteOptional,
                    prefixIcon: const Icon(Icons.sticky_note_2_outlined)),
              ),
              const SizedBox(height: 12),
            ]),
          ))),
          if (!isKeyboardOpen && _keypadVisible)
            SafeArea(
              top: false,
              bottom: false,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                  height: 30,
                  child: Center(
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      tooltip: l10n.add_transaction_hideKeypad,
                      icon: const Icon(Icons.keyboard_hide_outlined, size: 22),
                      onPressed: () =>
                          setState(() => _keypadVisible = false),
                    ),
                  ),
                ),
                AppNumericKeypad(
                  controller: _activeAmountController ?? _amtCtrl,
                  onChanged: (_) => setState(() => _submitted = false),
                ),
              ]),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                onPressed: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  _submit();
                },
                icon: Icon(_isTransferMode
                    ? Icons.swap_horiz_rounded
                    : (isEdit ? Icons.save_outlined : Icons.add)),
                label: Text(_isTransferMode
                    ? l10n.transfer_transfer
                    : (isEdit
                        ? l10n.add_transaction_saveChanges
                        : l10n.add_transaction_addTransaction)),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Category + amount in one block: takes the category's icon, name and
  // colour; tapping the category part opens Select Category.
  Widget _buildCategoryAmountBlock(
    AppProvider app,
    String sym,
    String displayCurrency,
    String accCurrency,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final cat = app.categoryById(_categoryId ?? '');
    final catColor = cat != null ? Color(cat.colorValue) : cs.primary;
    final isLocked = isEdit &&
        (widget.existing!.isTransfer || widget.existing!.isInvestment);
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);

    return Container(
      decoration: BoxDecoration(
        color: catColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: catColor.withValues(alpha: 0.35), width: 1.2),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          _SpringPress(
            onTap: isLocked || _isSplit || _isNeutral
                ? null
                : () async {
                      AppHaptics.tap(context, HapticStrength.light);
                      final effCat = app.categoryById(_categoryId ?? '');
                      final parentId =
                          effCat != null && effCat.isSubcategory
                              ? effCat.parentId
                              : _categoryId;
                      final picked = await showCategoryGridSheet(
                        context,
                        type: _type,
                        selectedId: parentId,
                      );
                      if (picked != null && mounted) {
                        setState(() => _categoryId = picked);
                      }
                    },
            child: _isSplit
                ? Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.call_split_rounded,
                        color: cs.primary, size: 30),
                  )
                : CategoryDot(category: cat, size: 76),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
        ExpressionAmountField(
          controller: _amtCtrl,
          focusNode: _amtFocusNode,
          onTap: () {
            FocusScope.of(context).unfocus();
            AppHaptics.tap(context, HapticStrength.light);
            setState(() {
              _activeAmountController = _amtCtrl;
              _keypadVisible = true;
            });
            _amtFocusNode.requestFocus();
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: catColor.withValues(alpha: 0.10),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(19),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(19),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(19),
                borderSide:
                    BorderSide(color: catColor.withValues(alpha: 0.6))),
            prefixText: '$sym ',
            hintText: '0',
            errorText: _submitted &&
                    ((evalAmount ??
                                parseAmountText(_amtCtrl.text) ??
                                0) <=
                            0)
                ? l10n.error_required
                : null,
            helperText: (_amtCtrl.text.contains('+') ||
                        _amtCtrl.text.contains('-') ||
                        _amtCtrl.text.contains('×') ||
                        _amtCtrl.text.contains('÷')) &&
                    evalAmount != null
                ? '= ${formatAmount(evalAmount, displayCurrency)}'
                : null,
          ),
        ),
              ],
            ),
          ),
        ]),
      ]),
    );
  }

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

class _TransferBalanceCol extends StatelessWidget {
  final String name, balance, label;
  final CrossAxisAlignment align;
  const _TransferBalanceCol({
    required this.name,
    required this.balance,
    required this.label,
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: align, children: [
      Text(label,
          style: TextStyle(
              fontSize: 10,
              color: cs.onPrimaryContainer.withValues(alpha: 0.6))),
      Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
      Text(balance,
          style: TextStyle(
              fontSize: 12, color: cs.primary, fontWeight: FontWeight.w600)),
    ]);
  }
}

/// Wraps a tappable child with a springy press-down / release animation.
class _SpringPress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _SpringPress({required this.child, this.onTap});

  @override
  State<_SpringPress> createState() => _SpringPressState();
}

class _SpringPressState extends State<_SpringPress> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 420),
        curve: _down ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}
