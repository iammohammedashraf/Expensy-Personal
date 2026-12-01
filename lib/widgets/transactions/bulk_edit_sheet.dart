// lib/widgets/transactions/bulk_edit_sheet.dart
// Bulk Edit sheet: change any ONE of Date / Category / Amount / Account /
// Title / Note for every selected transaction, showing how many of the
// selection the change actually applies to (transfers, fee rows and split
// transactions can be ineligible for some fields).
import 'package:flutter/material.dart';
import '../motion.dart';
import '../../theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../utils/haptics.dart';
import '../category_picker_sheets.dart';
import '../shared_widgets.dart';

/// Opens the Bulk Edit sheet. Returns the number of updated transactions, or
/// null when dismissed without applying.
Future<int?> showBulkEditSheet(BuildContext context, List<String> ids) {
  return showModalBottomSheet<int>(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BulkEditSheet(ids: ids),
  );
}

enum _BulkField { date, category, amount, account, title, note }

class _BulkEditSheet extends StatefulWidget {
  final List<String> ids;
  const _BulkEditSheet({required this.ids});

  @override
  State<_BulkEditSheet> createState() => _BulkEditSheetState();
}

class _BulkEditSheetState extends State<_BulkEditSheet> {
  _BulkField _field = _BulkField.category;
  DateTime? _date;
  AppCategory? _category;
  final TextEditingController _amountCtrl = TextEditingController();
  Account? _account;
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  /// Mirror of the provider's skip rules so the sheet can say up front how
  /// many of the selected transactions a field change will touch.
  bool _eligible(AppProvider app, AppTransaction t, _BulkField f) {
    if (t.isTransfer) return false;
    if (t.feeGroupId != null) return false;
    switch (f) {
      case _BulkField.amount:
      case _BulkField.account:
        return !app.isAccountSplit(t.id);
      case _BulkField.category:
        return !app.isTransactionSplit(t.id);
      case _BulkField.date:
      case _BulkField.title:
      case _BulkField.note:
        return true;
    }
  }

  List<AppTransaction> _eligibleTxs(AppProvider app) => app.transactions
      .where((t) => widget.ids.contains(t.id) && _eligible(app, t, _field))
      .toList();

  bool get _hasValue {
    switch (_field) {
      case _BulkField.date:
        return _date != null;
      case _BulkField.category:
        return _category != null;
      case _BulkField.amount:
        return (parseAmountText(_amountCtrl.text) ?? 0) > 0;
      case _BulkField.account:
        return _account != null;
      case _BulkField.title:
        return _titleCtrl.text.trim().isNotEmpty;
      case _BulkField.note:
        return true; // an empty note is a valid change (clears the note)
    }
  }

  Future<void> _apply(AppProvider app, int eligibleCount) async {
    final count = await app.bulkEditTransactions(
      widget.ids,
      categoryId: _field == _BulkField.category ? _category!.id : null,
      amount: _field == _BulkField.amount
          ? parseAmountText(_amountCtrl.text)
          : null,
      accountId: _field == _BulkField.account ? _account!.id : null,
      title: _field == _BulkField.title ? _titleCtrl.text.trim() : null,
      note: _field == _BulkField.note ? _noteCtrl.text.trim() : null,
      date: _field == _BulkField.date ? _date : null,
    );
    if (mounted) Navigator.pop(context, count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    final eligible = _eligibleTxs(app);
    final total = widget.ids.length;

    String fieldLabel(_BulkField f) => switch (f) {
          _BulkField.date => l10n.bulkEdit_date,
          _BulkField.category => l10n.bulkEdit_category,
          _BulkField.amount => l10n.bulkEdit_amount,
          _BulkField.account => l10n.bulkEdit_account,
          _BulkField.title => l10n.bulkEdit_title,
          _BulkField.note => l10n.bulkEdit_note,
        };

    Widget valueTile(String value, VoidCallback onTap) => ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(value,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          trailing: Icon(Icons.chevron_right_rounded,
              color: cs.onSurface.withValues(alpha: 0.4)),
          onTap: onTap,
        );

    return SheetShell(
      showHandle: true,
      title: l10n.transactions_bulkEdit,
      children: [
        Text(
          l10n.bulkEdit_chooseField,
          style: TextStyle(
              fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6)),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in _BulkField.values)
            ChoiceChip(
              label: Text(fieldLabel(f)),
              selected: _field == f,
              onSelected: (_) => setState(() => _field = f),
            ),
        ]),
        const SizedBox(height: 14),

        if (_field == _BulkField.date)
          valueTile(
            _date == null
                ? l10n.bulkEdit_tapToChoose
                : DateFormat('d MMM yyyy').format(_date!),
            () async {
              final p = await showDatePicker(
                context: context,
                initialDate: _date ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (p != null) setState(() => _date = p);
            },
          ),

        if (_field == _BulkField.category)
          valueTile(
            _category == null
                ? l10n.bulkEdit_tapToChoose
                : app.categoryDisplayName(_category!.id, l10n: l10n),
            () async {
              final firstType =
                  eligible.isNotEmpty ? eligible.first.type : 'expense';
              final picked = await showCategoryGridSheet(
                context,
                type: firstType == 'income' ? 'income' : 'expense',
                selectedId: _category?.id,
              );
              if (picked != null) {
                setState(() => _category = app.categoryById(picked));
              }
            },
          ),

        if (_field == _BulkField.amount)
          TextField(
            controller: _amountCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [ThousandsFormatter()],
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.bulkEdit_amount,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (_) => setState(() {}),
          ),

        if (_field == _BulkField.account)
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final a in app.spendableAccounts)
              ChoiceChip(
                label: Text(a.name),
                selected: _account?.id == a.id,
                onSelected: (_) => setState(() => _account = a),
              ),
          ]),

        if (_field == _BulkField.title)
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.bulkEdit_title,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (_) => setState(() {}),
          ),

        if (_field == _BulkField.note)
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.bulkEdit_note,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (_) => setState(() {}),
          ),

        const SizedBox(height: 12),
        Text(
          eligible.isEmpty
              ? l10n.bulkEdit_noEligible
              : l10n.bulkEdit_appliesTo(eligible.length, total),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: eligible.isEmpty ? cs.error : cs.primary,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: (_hasValue && eligible.isNotEmpty)
                ? () {
                    AppHaptics.tap(context, HapticStrength.medium);
                    _apply(app, eligible.length);
                  }
                : null,
            child: Text(l10n.period_apply),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
