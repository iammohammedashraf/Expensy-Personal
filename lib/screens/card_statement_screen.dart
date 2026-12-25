// lib/screens/card_statement_screen.dart
//
// Where the statement figure is typed, because it never arrives as a message.
//
// His statement comes to his email («كشف الحساب بيوصلني ايميل»), which this app
// cannot read, so the reader can never fill this in. The slot still earns its
// place: the bank's figure is right even when the app has missed an entry, and
// it is the number he is actually asked to pay. He types it here with the
// statement it belongs to, and the card page shows it while that statement is
// the open one - then goes back to its own arithmetic once the cycle moves on,
// because a statement amount that outlives its statement is a wrong number.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../utils/numerals.dart';

class CardStatementScreen extends StatefulWidget {
  const CardStatementScreen({super.key, required this.account});

  final Account account;

  @override
  State<CardStatementScreen> createState() => _CardStatementScreenState();
}

class _CardStatementScreenState extends State<CardStatementScreen> {
  late final TextEditingController _amount;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final account = app.accountById(widget.account.id) ?? widget.account;
    final calculated = app.getCreditCardStatement(account);
    final stored = account.statementAmount;
    _amount = TextEditingController(
        text: stored == null ? '' : Numerals.amount(stored));
    final storedOn = account.statementAmountDate == null
        ? null
        : DateTime.tryParse(account.statementAmountDate!);
    _date = storedOn ??
        calculated.statementDate ??
        DateTime(DateTime.now().year, DateTime.now().month, 1);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final app = context.read<AppProvider>();
    final raw = Numerals.toLatin(_amount.text).replaceAll(',', '.').trim();
    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) return;
    final account = app.accountById(widget.account.id) ?? widget.account;
    await app.setCardStatement(
      account: account,
      amount: amount,
      closedOn: DateTime(_date.year, _date.month, _date.day),
      source: StatementSource.typed,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _clear() async {
    final app = context.read<AppProvider>();
    final account = app.accountById(widget.account.id) ?? widget.account;
    await app.setCardStatement(
      account: account,
      amount: null,
      closedOn: null,
      source: StatementSource.calculated,
    );
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final account = app.accountById(widget.account.id) ?? widget.account;
    final calculated = app.getCreditCardStatement(account);
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).toString());
    final hasStored = account.statementAmount != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bank_statementEntryTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Text(l10n.bank_statementEntryIntro,
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: cs.onSurface.withValues(alpha: 0.7))),
          const SizedBox(height: 16),
          TextField(
            key: const Key('card_statement_amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.bank_statementEntryAmount,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            child: ListTile(
              key: const Key('card_statement_date'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.event_outlined, color: cs.primary),
              title: Text(l10n.bank_statementEntryDate,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(fmt.format(_date)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.bank_statementEntryCalculated(
                '${Numerals.amount(calculated.statementBalance)} '
                '${Numerals.currency(account.currency)}'),
            style: TextStyle(
                fontSize: 11.5,
                color: cs.onSurface.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            key: const Key('card_statement_save'),
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(l10n.bank_statementEntrySave),
          ),
          if (hasStored) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const Key('card_statement_clear'),
              onPressed: _clear,
              child: Text(l10n.bank_statementEntryClear),
            ),
          ],
        ],
      ),
    );
  }
}
