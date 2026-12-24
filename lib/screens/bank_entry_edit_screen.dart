// lib/screens/bank_entry_edit_screen.dart
//
// The bank reader's one form: what the message will write, before it writes it
// and after.
//
// The reading is a starting point, not a verdict. Here he can change the
// amount, the account the money left, the category, the date, whether it is a
// transfer at all, and - when it is - the account it went to. A pending
// message keeps these changes until he accepts it; an accepted one is rewritten
// from them, and the entry it wrote goes to the trash first so it can be
// brought back.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/bank_message_parser.dart';
import '../utils/numerals.dart';

class BankEntryEditScreen extends StatefulWidget {
  const BankEntryEditScreen({super.key, required this.message});

  final BankMessage message;

  @override
  State<BankEntryEditScreen> createState() => _BankEntryEditScreenState();
}

class _BankEntryEditScreenState extends State<BankEntryEditScreen> {
  late final TextEditingController _amount;
  late final TextEditingController _fee;
  late final TextEditingController _description;
  DateTime _date = DateTime.now();
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  bool _isTransfer = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final m = widget.message;
    final draft = m.draft;
    final parse = m.parse;

    final amount = draft?.amount ?? parse?.amount ?? 0;
    // The figures follow the app's numeral setting like every other figure:
    // an Arabic screen prefills ٥٢٠٠٫٠٠, and the field reads it back to 123
    // when it is saved.
    _amount = TextEditingController(
        text: amount == 0 ? '' : Numerals.amount(amount));
    final fee = draft?.feeAmount ?? parse?.feeAmount;
    _fee = TextEditingController(
        text: fee == null ? '' : Numerals.amount(fee));
    _description = TextEditingController(
        text: draft?.description ?? parse?.merchant ?? '');

    _date = draft?.date ?? parse?.date ?? m.receivedAt;
    _isTransfer = draft?.isTransfer ?? (parse?.kind == BankMessageKind.transfer);

    final from = _findAccount(app, draft?.accountId, parse?.last4);
    final to = _findAccount(app, draft?.toAccountId, parse?.toLast4);
    _accountId = from?.id ?? (app.accounts.isEmpty ? null : app.accounts.first.id);
    _toAccountId = to?.id;
    _categoryId = draft?.categoryId ?? app.settings.bankDefaultCategory;
  }

  Account? _findAccount(AppProvider app, String? id, String? last4) {
    if (id != null && id.isNotEmpty) {
      for (final a in app.accounts) {
        if (a.id == id) return a;
      }
    }
    if (last4 != null && last4.isNotEmpty) {
      for (final a in app.accounts) {
        if (a.cardNumberLast4 == last4) return a;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _amount.dispose();
    _fee.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final app = context.read<AppProvider>();
    final amount = double.tryParse(Numerals.toLatin(_amount.text).replaceAll(',', '.'));
    if (amount == null || amount <= 0) return;
    final fee = double.tryParse(Numerals.toLatin(_fee.text).replaceAll(',', '.'));
    setState(() => _saving = true);
    final draft = BankDraft(
      amount: amount,
      date: _date,
      // An empty field is not an instruction to write an empty description:
      // null leaves the reader's own reading in place.
      description:
          _description.text.trim().isEmpty ? null : _description.text.trim(),
      accountId: _accountId,
      categoryId: _isTransfer ? null : _categoryId,
      toAccountId: _isTransfer ? _toAccountId : null,
      isTransfer: _isTransfer,
      feeAmount: _isTransfer ? (fee ?? 0) : null,
    );
    final outcome = await app.saveBankEdit(widget.message, draft);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).toString());
    final accounts = app.accounts;
    final categories =
        app.categories.where((c) => c.type != 'transfer').toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bank_editTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          TextField(
            key: const Key('bank_edit_amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.bank_editAmount,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('bank_edit_description'),
            controller: _description,
            decoration: InputDecoration(
              labelText: l10n.bank_editDescription,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('bank_edit_account'),
            initialValue: _accountId,
            decoration: InputDecoration(
              labelText: l10n.bank_editAccount,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: [
              for (final a in accounts)
                DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() => _accountId = v),
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            key: const Key('bank_edit_transfer'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.bank_editTransfer,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.bank_editTransferSub),
            value: _isTransfer,
            onChanged: (v) => setState(() => _isTransfer = v),
          ),
          if (_isTransfer) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('bank_edit_to_account'),
              initialValue: _toAccountId,
              decoration: InputDecoration(
                labelText: l10n.bank_editToAccount,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: [
                for (final a in accounts)
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _toAccountId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('bank_edit_fee'),
              controller: _fee,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.bank_editFee,
                helperText: l10n.bank_editFeeSub,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ] else ...[
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              key: const Key('bank_edit_category'),
              initialValue: _categoryId,
              decoration: InputDecoration(
                labelText: l10n.bank_editCategory,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: [
                for (final c in categories)
                  DropdownMenuItem(
                      value: c.id,
                      child: Text(
                          (Localizations.localeOf(context).languageCode == 'ar' &&
                                  c.nameAr.isNotEmpty)
                              ? c.nameAr
                              : c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ],
          const SizedBox(height: 12),
          ListTile(
            key: const Key('bank_edit_date'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.event_outlined, color: cs.primary),
            title: Text(l10n.bank_editDate,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(fmt.format(_date)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('bank_edit_save'),
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check),
            label: Text(l10n.bank_editSave),
          ),
          const SizedBox(height: 10),
          Text(
            widget.message.isAccepted
                ? l10n.bank_editNoteAccepted
                : l10n.bank_editNotePending,
            style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: cs.onSurface.withValues(alpha: 0.55)),
          ),
        ],
      ),
    );
  }
}
