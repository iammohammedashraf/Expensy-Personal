// lib/widgets/card_instalments_section.dart
// note: Instalment purchases on a credit card are ordinary recurring instalment
// plans whose account is the card, so they already reach the forecast. This
// section surfaces them where the card lives and adds a one-step way to create
// one without leaving the card.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class CardInstalmentsSection extends StatelessWidget {
  final Account card;
  const CardInstalmentsSection({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final currency =
        card.currency.isEmpty ? app.settings.currency : card.currency;
    String fmt(double v) => formatAmount(v, currency);

    final plans = app.recurring
        .where((r) =>
            r.accountId == card.id &&
            r.recurringType == 'installment' &&
            r.paymentType == 'expense' &&
            !r.isInstallmentEnded)
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.card_instalments,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => InstalmentPurchaseSheet(card: card),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: Text(l10n.card_instalmentNew),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          if (plans.isEmpty)
            Text(
              l10n.card_instalmentsNone,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            )
          else
            for (final plan in plans)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.card_instalmentLeft(
                              plan.remainingPayments ?? 0,
                              plan.totalPayments ?? 0,
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.card_instalmentMonthly(fmt(plan.amount)),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('d MMM').format(plan.nextDate),
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class InstalmentPurchaseSheet extends StatefulWidget {
  final Account card;
  const InstalmentPurchaseSheet({super.key, required this.card});

  @override
  State<InstalmentPurchaseSheet> createState() =>
      _InstalmentPurchaseSheetState();
}

class _InstalmentPurchaseSheetState extends State<InstalmentPurchaseSheet> {
  final _nameCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  final _monthsCtrl = TextEditingController(text: '6');
  DateTime _first = DateTime.now();
  String? _categoryId;
  bool _submitted = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _totalCtrl.dispose();
    _monthsCtrl.dispose();
    super.dispose();
  }

  double get _total =>
      double.tryParse(_totalCtrl.text.replaceAll(',', '').trim()) ?? 0;
  int get _months => int.tryParse(_monthsCtrl.text.trim()) ?? 0;
  double get _monthly => _months <= 0 ? 0 : _total / _months;

  Future<void> _save() async {
    setState(() => _submitted = true);
    final app = context.read<AppProvider>();
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || _total <= 0 || _months <= 0) return;
    final expenses = app.categories.where((c) => c.type == 'expense').toList();
    if (expenses.isEmpty) return;
    final categoryId = _categoryId ?? expenses.first.id;
    final last = DateTime(_first.year, _first.month + _months - 1, _first.day);
    final plan = RecurringPayment(
      id: app.newId(),
      name: name,
      accountId: widget.card.id,
      categoryId: categoryId,
      amount: _monthly,
      paymentType: 'expense',
      recurringType: 'installment',
      freqVal: 1,
      freqUnit: 'months',
      startDate: _first,
      nextDate: _first,
      endDate: last,
      notes: '',
    );
    await app.addRecurring(plan);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final currency =
        widget.card.currency.isEmpty ? app.settings.currency : widget.card.currency;
    final cats = app.categories.where((c) => c.type == 'expense').toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.card_instalmentNew,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.card_instalmentDesc,
                border: const OutlineInputBorder(),
                errorText: _submitted && _nameCtrl.text.trim().isEmpty
                    ? l10n.common_required
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _totalCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.card_instalmentTotal,
                      suffixText: currency,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _monthsCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.card_instalmentMonths,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(
                l10n.card_instalmentFirst(
                  DateFormat('d MMM yyyy').format(_first),
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _first,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2140),
                );
                if (picked != null) setState(() => _first = picked);
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.card_instalmentCategory,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final c in cats)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 12),
            if (_monthly > 0)
              Text(
                l10n.card_instalmentPerMonth(formatAmount(_monthly, currency)),
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 4),
            Text(
              l10n.card_instalmentHint,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(l10n.card_instalmentSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
