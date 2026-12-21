// lib/screens/add_transaction_screen.dart
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../widgets/ember_date_sheet.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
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

  /// The bill's other people. On, the entry carries a line per person, and
  /// saving writes what became of each part along with the bill itself.
  bool _billSplit = false;
  final List<BillShare> _billLines = [];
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

      final existingLines = app.billSharesFor(e.id);
      if (existingLines.isNotEmpty) {
        _billSplit = true;
        _billLines
          ..clear()
          ..addAll(existingLines);
      }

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

  void _toggleBill(bool val) {
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _billSplit = val;
      if (val && _billLines.isEmpty) {
        // One empty line, so the section opens as something to fill rather
        // than an empty box with a plus under it.
        _billLines.add(BillShare(
            id: '',
            transactionId: '',
            amount: 0,
            kind: kBillSharePaid,
            accountId: _accountId));
      }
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
              Text(l10n.add_transaction_similarExists(dupes.length, Numerals.count(dupes.length))),
              const SizedBox(height: 8),
              ...dupes.take(3).map((d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        l10n.add_transaction_duplicateItem(
                          formatAmount(d.amount, context.read<AppProvider>().txCurrency(d)),
                          AppDate('d MMM').format(d.date),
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
          final picked = await showEmberAccountSheet(
            context,
            accounts: app.spendableAccounts,
            selectedId: _accountId,
            title: l10n.add_transaction_account,
            actionLabel: l10n.picker_splitAccounts,
            splitTotal: _totalAmount,
            splitFormat: (v) => formatAmount(v, app.settings.currency),
            initialSplit: _isAccSplit
                ? {for (final sp in _accSplits) sp.accountId: sp.amount}
                : null,
          );
          if (!mounted || picked == null) return;
          if (picked.split != null) {
            _applyAccountSplit(picked.split!);
            return;
          }
          if (picked.id == null) return;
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
      rows.add(EmberRow(
        icon: Icons.request_quote_outlined,
        label: l10n.entry_row_extraFee,
        value: _feeCtrl.text.isEmpty ? null : _feeCtrl.text,
        accent: accent,
        onTap: () => openKeypad(_feeCtrl),
      ));
    }
    rows.add(EmberRow(
      icon: Icons.notes_outlined,
      label: l10n.entry_row_description,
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
                                  text: _amtCtrl.text,
                                  currency: emberCurrencyLabel(
                                      displayCurrency, localeName),
                                  accent: accent,
                                  size: 48,
                                  errorText: amountError,
                                  helperText: amountHelper,
                                  onCurrencyTap: () async {
                                    final picked = await showCurrencyPicker(
                                        context,
                                        current: _currency.isNotEmpty
                                            ? _currency
                                            : accCurrency);
                                    if (picked != null && mounted) {
                                      setState(() => _currency = picked);
                                    }
                                  },
                                ),
                              ),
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
                        // The split controls belong to the entry, not to the
                        // act of creating one: an entry that already exists can
                        // be split, unsplit or given a bill's people too.
                        ...[
                          const SizedBox(height: 12),
                          _emberPillRows([
                            if (!isLocked && _type != 'transfer')
                              EmberPill(
                                label: l10n.entry_pill_split,
                                selected: _isSplit,
                                accent: accent,
                                compact: true,
                                onTap: () => _toggleSplit(!_isSplit, cats),
                              ),
                            if (!isLocked && _type != 'transfer')
                              EmberPill(
                                label: l10n.entry_pill_splitAccounts,
                                selected: _isAccSplit,
                                accent: accent,
                                compact: true,
                                onTap: () => _toggleAccSplit(!_isAccSplit),
                              ),
                            if (!isLocked &&
                                _type == 'expense' &&
                                !_isSplit &&
                                !_isAccSplit)
                              EmberPill(
                                key: const Key('billSplitPill'),
                                label: l10n.bill_pill,
                                selected: _billSplit,
                                accent: accent,
                                compact: true,
                                onTap: () => _toggleBill(!_billSplit),
                              ),
                            if (!isEdit && !_isTransferMode && !_isSplit) ...[
                              EmberPill(
                                label: l10n.entry_pill_upcoming,
                                selected: _subType == 'upcoming',
                                accent: accent,
                                compact: true,
                                onTap: () => setState(() => _subType =
                                    _subType == 'upcoming'
                                        ? 'default'
                                        : 'upcoming'),
                              ),
                              EmberPill(
                                label: l10n.entry_pill_repeat,
                                selected: _subType == 'repetitive',
                                accent: accent,
                                compact: true,
                                onTap: () => setState(() => _subType =
                                    _subType == 'repetitive'
                                        ? 'default'
                                        : 'repetitive'),
                              ),
                            ],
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


                        // Split editors
                        if (_isSplit) ...[
                          const SizedBox(height: 12),
                          _buildSplitEditor(context, app, cats, sym),
                        ],
                        if (_isAccSplit && !_isTransferMode) ...[
                          const SizedBox(height: 12),
                          _buildAccountSplitEditor(app, sym),
                        ],
                        if (_billSplit && !_isSplit) ...[
                          const SizedBox(height: 12),
                          _buildBillEditor(app, l10n, accent, sym),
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
                    color: _isTransferMode
                        ? Ember.saveTransfer
                        : (_type == 'income'
                            ? Ember.saveIncome
                            : Ember.saveExpense),
                    labelColor: _isTransferMode
                        ? const Color(0xFFF6F5FF)
                        : Ember.saveText,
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
              ? l10n.recurring_lastDate(AppDate('d MMM yyyy').format(_repEnd!))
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

  Widget _emberFeeAccountRow(AppProvider app, Color accent) {
    final acc = app.accountById(_txFeeOtherId ?? '');
    return EmberGroup(children: [
      EmberRow(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n_feeAccountLabel,
        value: acc?.name,
        accent: accent,
        onTap: () async {
          final id = (await showEmberAccountSheet(
            context,
            accounts: app.spendableAccounts,
            selectedId: _txFeeOtherId,
            title: l10n_feeAccountLabel,
          ))?.id;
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



  // Split the payment across several accounts: rows of account + amount,
  // a Balanced check against the total, and Add account.
  /// Two pills a line, so four of them read as two balanced rows rather than
  /// three ragged ones. One pill or two stay on a single line.
  Widget _emberPillRows(List<Widget> pills) {
    if (pills.length <= 2) {
      return Row(children: [
        for (var i = 0; i < pills.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          pills[i],
        ],
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < pills.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
            child: Row(children: [
              pills[i],
              if (i + 1 < pills.length) ...[
                const SizedBox(width: 6),
                pills[i + 1],
              ],
            ]),
          ),
      ],
    );
  }

  /// Who else was in the bill. Each line is one person's part and what became
  /// of it: already in his hand in an account, still owed to him, or paid for
  /// him and owed by him. The bill stays one expense for its full amount.
  Widget _buildBillEditor(
      AppProvider app, AppLocalizations l10n, Color accent, String sym) {
    final total = ExpressionEvaluator.evaluate(_amtCtrl.text) ??
        parseAmountText(_amtCtrl.text) ??
        0.0;
    final others = _billLines.fold<double>(0, (sum, l) => sum + l.amount);
    final own = total - others;
    final currency = app.settings.currency;

    return Container(
      key: const Key('billEditor'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Ember.line),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.bill_whoWasWith,
            style: const TextStyle(
                color: Ember.text, fontSize: 13.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(l10n.bill_hint,
            style: const TextStyle(
                color: Ember.muted, fontSize: 11.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        for (var i = 0; i < _billLines.length; i++)
          _billLineRow(i, app, l10n, accent, sym, currency),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: EmberPill(
            key: const Key('billAddPerson'),
            label: l10n.bill_addPerson,
            icon: Icons.person_add_alt_1_rounded,
            accent: accent,
            compact: true,
            onTap: () => setState(() => _billLines.add(BillShare(
                id: '',
                transactionId: '',
                amount: 0,
                kind: kBillSharePaid,
                accountId: _accountId))),
          ),
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: Ember.line),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Text(l10n.bill_yourShare,
                style: const TextStyle(
                    color: Ember.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
          Text(formatAmount(own < 0 ? 0 : own, currency),
              key: const Key('billOwnShare'),
              style: TextStyle(
                  color: own < 0 ? Ember.danger : Ember.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w800)),
        ]),
      ]),
    );
  }

  Widget _billLineRow(int i, AppProvider app, AppLocalizations l10n,
      Color accent, String sym, String currency) {
    final line = _billLines[i];
    final acc = line.accountId == null ? null : app.accountById(line.accountId!);
    void put(BillShare next) => setState(() => _billLines[i] = next);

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
                if (v != null && mounted) put(line.copyWith(name: v.trim()));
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
                  initial: line.amount == 0 ? '' : line.amount.toStringAsFixed(2));
              final parsed =
                  ExpressionEvaluator.evaluate(v ?? '') ?? parseAmountText(v ?? '');
              if (parsed != null && mounted) put(line.copyWith(amount: parsed));
            },
            child: Text(formatAmount(line.amount, currency),
                style: TextStyle(
                    color: line.amount == 0 ? Ember.faint : accent,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800)),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            tooltip: l10n.bill_remove,
            icon: const Icon(Icons.close_rounded, size: 16, color: Ember.faint),
            onPressed: () => setState(() => _billLines.removeAt(i)),
          ),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          EmberPill(
            label: l10n.bill_paid,
            selected: line.isPaid,
            accent: accent,
            compact: true,
            onTap: () => put(line.copyWith(
                kind: kBillSharePaid, accountId: line.accountId ?? _accountId)),
          ),
          EmberPill(
            label: l10n.bill_owed,
            selected: line.isOwed,
            accent: accent,
            compact: true,
            onTap: () => put(line.copyWith(kind: kBillShareOwed)),
          ),
          EmberPill(
            label: l10n.bill_loan,
            selected: line.isLoan,
            accent: accent,
            compact: true,
            onTap: () => put(line.copyWith(kind: kBillShareLoan)),
          ),
          if (line.isPaid)
            EmberPill(
              key: const Key('billPaidInto'),
              label: acc?.name ?? l10n.bill_paidInto,
              icon: Icons.account_balance_wallet_outlined,
              accent: accent,
              compact: true,
              onTap: () async {
                final id = (await showEmberAccountSheet(context,
                    accounts: app.spendableAccounts,
                    selectedId: line.accountId,
                    title: l10n.bill_paidInto))?.id;
                if (id != null && mounted) put(line.copyWith(accountId: id));
              },
            ),
        ]),
      ]),
    );
  }

  Widget _buildAccountSplitEditor(AppProvider app, String sym) {
    final l10n = AppLocalizations.of(context)!;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _accSplits.fold(0.0, (sum, sp) => sum + sp.amount);
    final remaining = total - allocated;
    final isBalanced = remaining.abs() < 0.005;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _emberBalanceStrip(
        balanced: isBalanced,
        leading: isBalanced
            ? l10n.add_transaction_balanced
            : '${l10n.split_transactions_remaining}: ${formatAmount(remaining.abs(), app.settings.currency)}',
        trailing: formatAmount(total, app.settings.currency),
      ),
      const SizedBox(height: 10),
      for (var i = 0; i < _accSplits.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
            decoration: BoxDecoration(
              color: Ember.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _activeAmountController == _accSplits[i].amountCtrl
                    ? Ember.accent
                    : Ember.line,
                width: _activeAmountController == _accSplits[i].amountCtrl
                    ? 1.4
                    : 1,
              ),
            ),
            child: Row(children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () async {
                    final id = (await showEmberAccountSheet(
                      context,
                      accounts: app.spendableAccounts,
                      selectedId: _accSplits[i].accountId,
                      title: l10n.add_transaction_account,
                    ))?.id;
                    if (id != null && mounted) {
                      setState(() => _accSplits[i].accountId = id);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Expanded(
                        child: Text(
                          app.accountById(_accSplits[i].accountId)?.name ??
                              l10n.add_transaction_account,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.expand_more_rounded,
                          size: 18, color: Ember.faint),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.light);
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _activeAmountController = _accSplits[i].amountCtrl;
                    _keypadVisible = true;
                  });
                },
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: AlignmentDirectional.centerEnd,
                  decoration: BoxDecoration(
                    color: Ember.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _accSplits[i].amountCtrl.text.isEmpty
                        ? '${sym}0.00'
                        : '${sym}${_accSplits[i].amountCtrl.text}',
                    style: TextStyle(
                      color: _activeAmountController == _accSplits[i].amountCtrl
                          ? Ember.accent
                          : Ember.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.remove_circle_outline_rounded,
                    size: 19,
                    color: _accSplits.length > 2
                        ? Ember.danger
                        : Ember.faint),
                onPressed:
                    _accSplits.length > 2 ? () => _removeAccSplit(i) : null,
              ),
            ]),
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: EmberPill(
          label: l10n.add_transaction_splitAccountsAdd,
          icon: Icons.add_rounded,
          onTap: _addAccSplit,
        ),
      ),
    ]);
  }

  /// The strip above a split list: what is allocated, what is left, and the
  /// total it is splitting, in the entry flow's own colours.
  Widget _emberBalanceStrip({
    required bool balanced,
    required String leading,
    required String trailing,
  }) {
    final color = balanced ? Ember.income : Ember.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Ember.tint(color, 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Ember.tint(color, 0.30)),
      ),
      child: Row(children: [
        Icon(
          balanced ? Icons.check_circle_outline_rounded : Icons.scale_outlined,
          size: 17,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            leading,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w700, color: color),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: Ember.muted),
        ),
      ]),
    );
  }

  Widget _buildSplitEditor(
    BuildContext context,
    AppProvider app,
    List<AppCategory> cats,
    String sym,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final evalAmount = ExpressionEvaluator.evaluate(_amtCtrl.text);
    final total = evalAmount ?? parseAmountText(_amtCtrl.text) ?? 0.0;
    final allocated = _splits.fold(0.0, (sum, s) => sum + s.amount);
    final remaining = total - allocated;
    final isBalanced = remaining.abs() < 0.005;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _emberBalanceStrip(
          balanced: isBalanced,
          // The total on the right already says what is allocated, so the
          // balanced line says it once: "Balanced", and the figure beside it.
          leading: isBalanced
              ? l10n.add_transaction_balanced
              : '${l10n.split_transactions_remaining}: $sym${remaining.toStringAsFixed(2)}',
          trailing: '$sym${allocated.toStringAsFixed(2)}',
        ),
        if (!isBalanced && remaining > 0) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: EmberPill(
              label: l10n.split_transactions_fillRemaining,
              icon: Icons.auto_fix_high_rounded,
              onTap: _fillRemaining,
            ),
          ),
        ],
        const SizedBox(height: 10),
        ...List.generate(_splits.length, (i) {
          final split = _splits[i];
          final cat = app.categoryById(split.categoryId);
          final isActive = _activeAmountController == split.amountCtrl;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
              decoration: BoxDecoration(
                color: Ember.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive ? Ember.accent : Ember.line,
                  width: isActive ? 1.4 : 1,
                ),
              ),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _pickCategoryForSplit(i, cats),
                      child: Row(children: [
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
                                color: Ember.text,
                                fontSize: 14,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Icon(Icons.expand_more_rounded,
                            size: 18, color: Ember.faint),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      AppHaptics.tap(context, HapticStrength.light);
                      _amtFocusNode.unfocus();
                      setState(() => _activeAmountController = split.amountCtrl);
                    },
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: AlignmentDirectional.centerEnd,
                      decoration: BoxDecoration(
                        color: isActive
                            ? Ember.tint(Ember.accent, 0.16)
                            : Ember.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isActive ? Ember.accent : Colors.transparent,
                          width: 1.4,
                        ),
                      ),
                      child: Text(
                        split.amountCtrl.text.isEmpty
                            ? '${sym}0.00'
                            : '${sym}${split.amountCtrl.text}',
                        style: TextStyle(
                          color: isActive ? Ember.accent : Ember.text,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.remove_circle_outline_rounded,
                        size: 19,
                        color: _splits.length > 2 ? Ember.danger : Ember.faint),
                    onPressed:
                        _splits.length > 2 ? () => _removeSplit(i) : null,
                    tooltip: l10n.split_transactions_removeSplit,
                  ),
                ]),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: Ember.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: TextField(
                    controller: split.noteCtrl,
                    style: const TextStyle(color: Ember.text, fontSize: 12.5),
                    cursorColor: Ember.accent,
                    decoration: InputDecoration(
                      filled: false,
                      fillColor: Colors.transparent,
                      hintText: l10n.add_transaction_noteOptional,
                      hintStyle:
                          const TextStyle(fontSize: 12, color: Ember.faint),
                      prefixIcon: const Icon(Icons.sticky_note_2_outlined,
                          size: 15, color: Ember.muted),
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ]),
            ),
          );
        }),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: EmberPill(
            label: l10n.split_transactions_addSplit,
            icon: Icons.add_rounded,
            onTap: () => _addSplit(cats),
          ),
        ),
      ],
    );
  }
}
