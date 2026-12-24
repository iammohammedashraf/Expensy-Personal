import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import 'entry_card.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/snackbar.dart';
import 'app_numeric_keypad.dart';

class PresetSheet extends StatefulWidget {
  final TransactionPreset? existing;
  final String? initialType;

  const PresetSheet({super.key, this.existing, this.initialType});

  static Future<void> show(
    BuildContext context, {
    TransactionPreset? existing,
    String? initialType,
  }) {
    return showGlassSheet(
      context,
      builder: (_) => PresetSheet(existing: existing, initialType: initialType),
    );
  }

  @override
  State<PresetSheet> createState() => _PresetSheetState();
}

class _PresetSheetState extends State<PresetSheet> {
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _toAmtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _type = 'expense';
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  int _colorValue = 0xFF2196F3;

  /// 'fixed' logs the saved amount on tap; 'ask' opens the entry screen for
  /// the amount each time.
  String _amountMode = 'fixed';
  bool _submitted = false;
  bool _showAmountKeypad = false;
  bool _showToAmountKeypad = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    if (isEdit) {
      final p = widget.existing!;
      _titleCtrl.text = p.title;
      _amountCtrl.text = p.amount.toString();
      if (p.toAmount != null) _toAmtCtrl.text = p.toAmount.toString();
      _noteCtrl.text = p.note;
      _type = p.type;
      _accountId = p.accountId;
      _toAccountId = p.toAccountId;
      _categoryId = p.categoryId;
      _colorValue = p.colorValue;
      _amountMode = p.amountMode;
    } else {
      _type = widget.initialType ?? 'expense';
      final accounts = _type == 'transfer'
          ? app.transferableAccounts
          : app.spendableAccounts;
      if (accounts.isNotEmpty) {
        _accountId = accounts.first.id;
      }
      if (_type == 'transfer') {
        _categoryId = 'sys_transfer';
        if (accounts.length > 1) {
          _toAccountId = accounts[1].id;
        }
      } else {
        final cats = app.userCategories.where((c) => c.type == _type).toList();
        if (cats.isNotEmpty) {
          _categoryId = cats.first.id;
          _colorValue = cats.first.colorValue;
        }
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _toAmtCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onTypeChanged(String newType) {
    if (_type == newType) return;
    final app = context.read<AppProvider>();
    if (newType == 'transfer') {
      final transferable = app.transferableAccounts;
      final nextFrom = transferable.any((a) => a.id == _accountId)
          ? _accountId
          : transferable.firstOrNull?.id;
      final fallbackTo =
          transferable.where((a) => a.id != nextFrom).firstOrNull?.id;
      final nextTo = (_toAccountId != null &&
              _toAccountId != nextFrom &&
              transferable.any((a) => a.id == _toAccountId))
          ? _toAccountId
          : fallbackTo;
      setState(() {
        _type = newType;
        _accountId = nextFrom;
        _toAccountId = nextTo;
        _categoryId = 'sys_transfer';
        _colorValue = Theme.of(context).colorScheme.primary.toARGB32();
      });
      return;
    }
    final transactable = app.spendableAccounts;
    final nextAcc = transactable.any((a) => a.id == _accountId)
        ? _accountId
        : transactable.firstOrNull?.id;
    final cats = app.userCategories.where((c) => c.type == newType).toList();
    setState(() {
      _type = newType;
      _accountId = nextAcc;
      _showToAmountKeypad = false;
      _categoryId = cats.isNotEmpty ? cats.first.id : null;
      if (cats.isNotEmpty) _colorValue = cats.first.colorValue;
    });
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final l10n = AppLocalizations.of(context)!;
    final title = _titleCtrl.text.trim();
    final amount = parseAmountText(_amountCtrl.text);

    final fixed = _amountMode == 'fixed';
    if (title.isEmpty) return;
    if (fixed && (amount == null || amount <= 0)) return;
    final savedAmount = fixed ? amount! : 0.0;
    if (_accountId == null) return;

    final app = context.read<AppProvider>();
    final acc = app.accountById(_accountId!);
    final currency = acc?.currency ?? app.settings.currency;

    String? toAccId;
    double? toAmt;
    String catId;
    if (_type == 'transfer') {
      if (_toAccountId == null || _toAccountId == _accountId) {
        showAppSnackbar(
          context,
          l10n.presets_selectDifferentAccounts,
        );
        return;
      }
      toAccId = _toAccountId;
      final toAcc = app.accountById(toAccId!);
      final isCrossCurrency =
          acc != null && toAcc != null && acc.currency != toAcc.currency;
      final parsedTo = parseAmountText(_toAmtCtrl.text.trim());
      if (isCrossCurrency && parsedTo != null && parsedTo > 0) {
        toAmt = parsedTo;
      }
      catId = 'sys_transfer';
    } else {
      if (_categoryId == null) return;
      catId = _categoryId!;
    }

    if (isEdit) {
      final updated = widget.existing!.copyWith(
        title: title,
        type: _type,
        amount: savedAmount,
        amountMode: _amountMode,
        accountId: _accountId!,
        toAccountId: toAccId,
        clearToAccountId: _type != 'transfer',
        toAmount: toAmt,
        clearToAmount: toAmt == null,
        categoryId: catId,
        currency: currency,
        note: _noteCtrl.text.trim(),
        colorValue: _colorValue,
      );
      await app.updatePreset(updated);
      if (mounted) {
        showAppSnackbar(context, l10n.presets_presetUpdated);
        Navigator.pop(context);
      }
    } else {
      final preset = TransactionPreset(
        id: app.newId(),
        title: title,
        type: _type,
        amount: savedAmount,
        amountMode: _amountMode,
        accountId: _accountId!,
        toAccountId: toAccId,
        toAmount: toAmt,
        categoryId: catId,
        currency: currency,
        note: _noteCtrl.text.trim(),
        colorValue: _colorValue,
      );
      await app.addPreset(preset);
      if (mounted) {
        showAppSnackbar(context, l10n.presets_presetAdded);
        Navigator.pop(context);
      }
    }
  }

  Future<void> _delete() async {
    if (!isEdit) return;
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    final preset = widget.existing!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.presets_deleteTitle),
        content: Text(l10n.presets_deleteBody(preset.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.common_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await app.deletePreset(preset.id);
    if (!mounted) return;
    showAppSnackbar(context, l10n.presets_presetDeleted,
        onUndo: () => app.addPreset(preset));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final app = context.watch<AppProvider>();
    final cats = app.userCategories.where((c) => c.type == _type).toList();
    final transferable = _type == 'transfer'
        ? app.transferableAccounts
        : app.spendableAccounts;

    final acc = _accountId == null ? null : app.accountById(_accountId!);
    final toAcc = _toAccountId == null ? null : app.accountById(_toAccountId!);
    final crossCurrency = _type == 'transfer' &&
        acc != null &&
        toAcc != null &&
        acc.currency != toAcc.currency;
    final cat = cats.where((c) => c.id == _categoryId).firstOrNull;
    final fixed = _amountMode == 'fixed';

    final typeColor = _type == 'expense'
        ? kDangerColor
        : (_type == 'income' ? kSuccessColor : Ember.accent);

    return EntryCard(
      title: isEdit ? l10n.presets_editQuickPreset : l10n.presets_newQuickPreset,
      titleAction: isEdit
          ? IconButton(
              key: const Key('presetDelete'),
              icon: const Icon(Icons.delete_outline, color: Ember.danger),
              onPressed: _delete,
            )
          : null,
      // Asking for the amount at entry time means the preset has no amount of
      // its own, so the card has no figure to show.
      hero: fixed
          ? EntryAmountHero(
              controller: _amountCtrl,
              currencyLabel: emberCurrencyLabel(
                  acc?.currency ?? app.settings.currency, localeName),
              eyebrow: l10n.presets_defaultAmount,
              accent: typeColor,
              dotColor: typeColor,
              onTapAmount: () => setState(() {
                _showAmountKeypad = true;
                _showToAmountKeypad = false;
              }),
              errorText:
                  _submitted && (parseAmountText(_amountCtrl.text) ?? 0) <= 0
                      ? l10n.error_required
                      : null,
            )
          : null,
      underHero: [
        EntryPills(
          label: null,
          accent: typeColor,
          options: [
            EntryPillOption(
              label: l10n.add_transaction_expense,
              selected: _type == 'expense',
              color: kDangerColor,
              onTap: () => _onTypeChanged('expense'),
            ),
            EntryPillOption(
              label: l10n.add_transaction_income,
              selected: _type == 'income',
              color: kSuccessColor,
              onTap: () => _onTypeChanged('income'),
            ),
            EntryPillOption(
              label: l10n.presets_transfer,
              selected: _type == 'transfer',
              color: Ember.accent,
              onTap: () => _onTypeChanged('transfer'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Fixed is the one-tap case; asking opens the entry screen with
        // everything but the amount already filled in.
        EntryPills(
          label: null,
          accent: typeColor,
          options: [
            EntryPillOption(
              label: l10n.presets_amountFixed,
              selected: fixed,
              color: typeColor,
              onTap: () => setState(() => _amountMode = 'fixed'),
            ),
            EntryPillOption(
              label: l10n.presets_amountAsk,
              selected: !fixed,
              color: typeColor,
              onTap: () => setState(() {
                _amountMode = 'ask';
                _showAmountKeypad = false;
              }),
            ),
          ],
        ),
      ],
      rows: [
        EntryTextRow(
          rowKey: const Key('presetName'),
          icon: Icons.bookmark_outline,
          label: l10n.presets_presetName,
          controller: _titleCtrl,
          hint: l10n.presets_presetName,
          accent: typeColor,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        // The controller was wired to every logged transaction and had no
        // field, so a note could never be set. The card gives it one.
        EntryTextRow(
          rowKey: const Key('presetNote'),
          icon: Icons.notes_rounded,
          label: l10n.presets_note,
          controller: _noteCtrl,
          hint: l10n.presets_note,
          maxLines: 3,
          accent: typeColor,
          onChanged: (_) => setState(() {}),
        ),
        EntryChoiceRow(
          icon: Icons.account_balance_wallet_outlined,
          label: _type == 'transfer'
              ? l10n.recurring_fromAccount
              : l10n.add_transaction_account,
          value: acc?.name,
          placeholder: l10n.add_transaction_account,
          accent: typeColor,
          onTap: () async {
            final picked = await showEmberOptionSheet<String>(
              context,
              title: _type == 'transfer'
                  ? l10n.recurring_fromAccount
                  : l10n.add_transaction_account,
              selected: _accountId,
              options: [for (final a in transferable) (a.name, a.id)],
            );
            if (picked != null) {
              setState(() {
                _accountId = picked;
                if (_toAccountId == picked) _toAccountId = null;
              });
            }
          },
        ),
        if (_type == 'transfer')
          EntryChoiceRow(
            icon: Icons.swap_horiz_rounded,
            label: l10n.recurring_toAccount,
            value: toAcc?.name,
            placeholder: l10n.recurring_toAccount,
            accent: typeColor,
            onTap: () async {
              final picked = await showEmberOptionSheet<String>(
                context,
                title: l10n.recurring_toAccount,
                selected: _toAccountId,
                options: [
                  for (final a in transferable)
                    if (a.id != _accountId) (a.name, a.id),
                ],
              );
              if (picked != null) setState(() => _toAccountId = picked);
            },
          ),
        // The target amount is a number, so it borrows the same keypad as the
        // default amount instead of opening a text sheet.
        if (crossCurrency)
          EntryChoiceRow(
            icon: Icons.currency_exchange_rounded,
            label: l10n.presets_targetAmountOptional(toAcc.currency),
            value:
                _toAmtCtrl.text.trim().isEmpty ? null : _toAmtCtrl.text.trim(),
            placeholder: l10n.presets_targetAmountOptional(toAcc.currency),
            accent: typeColor,
            onTap: () => setState(() {
              _showToAmountKeypad = true;
              _showAmountKeypad = false;
            }),
          ),
        if (_type != 'transfer')
          EntryChoiceRow(
            icon: Icons.category_outlined,
            label: l10n.recurring_category,
            value: cat?.name,
            placeholder: l10n.recurring_category,
            accent: typeColor,
            onTap: () async {
              final picked = await showEmberOptionSheet<String>(
                context,
                title: l10n.recurring_category,
                selected: _categoryId,
                options: [for (final c in cats) (c.name, c.id)],
              );
              if (picked != null) {
                final pickedCat = cats.where((c) => c.id == picked).firstOrNull;
                setState(() {
                  _categoryId = picked;
                  if (pickedCat != null) _colorValue = pickedCat.colorValue;
                });
              }
            },
          ),
      ],
      extras: [
        if (_type == 'transfer')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Ember.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Ember.accent.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.swap_horiz_rounded,
                    size: 18, color: Ember.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l10n.recurring_category}: ${l10n.presets_transfer}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Ember.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      keypad: fixed &&
              (_showAmountKeypad || _showToAmountKeypad) &&
              MediaQuery.of(context).viewInsets.bottom < 100
          ? AppNumericKeypad(
              compact: true,
              controller: _showToAmountKeypad ? _toAmtCtrl : _amountCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel:
          isEdit ? l10n.accounts_saveChanges : l10n.presets_createPreset,
      saveKey: const Key('presetSubmit'),
      saveColor: typeColor,
      saveLabelColor: Colors.white,
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _submit();
      },
    );
  }
}
