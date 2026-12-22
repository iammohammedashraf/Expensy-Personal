// lib/widgets/transactions/bulk_edit_sheet.dart
//
// Bulk Edit: change any number of fields at once on every selected
// transaction. Each field is a card that shows what the selection holds now
// and turns on to replace it. A field a selected row cannot take is disabled
// with the reason, so nothing is dropped in silence. A transfer is editable
// for what it actually is: the day, its title and note, the amount it moved,
// and the fee it carried with the account that fee came out of.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/haptics.dart';
import '../../utils/transfer_pairs.dart';
import '../category_picker_sheets.dart';
import '../motion.dart';
import '../shared_widgets.dart';
import '../../utils/numerals.dart';

/// Opens the Bulk Edit sheet. Returns the number of updated transactions, or
/// null when dismissed without applying.
Future<int?> showBulkEditSheet(BuildContext context, List<String> ids) {
  return showModalBottomSheet<int>(
    sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BulkEditSheet(ids: ids),
  );
}

/// One card per field. The order here is the order on screen: the two fields
/// that change what a row says first, then what it is worth.
enum BulkEditField {
  dateTime,
  category,
  title,
  note,
  amount,
  account,
  feeAmount,
  feeAccount,
}

class BulkEditSheet extends StatefulWidget {
  final List<String> ids;
  const BulkEditSheet({super.key, required this.ids});

  @override
  State<BulkEditSheet> createState() => _BulkEditSheetState();
}

class _BulkEditSheetState extends State<BulkEditSheet> {
  /// Fields the user turned on. A field is applied only when it is in here.
  final Set<BulkEditField> _on = <BulkEditField>{};

  DateTime? _date;
  int? _hour;
  int? _minute;
  AppCategory? _category;
  Account? _account;
  Account? _feeAccount;

  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _feeCtrl = TextEditingController();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  final FocusNode _titleFocus = FocusNode();
  final FocusNode _noteFocus = FocusNode();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _feeCtrl.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    _titleFocus.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  // ── What each selected row can take ─────────────────────────────────────
  /// Mirrors the provider's own rules so the sheet can say up front which
  /// fields a change will reach. A fee row is never selectable on its own; a
  /// transfer is one payment shown as one row, so it takes what that row shows.
  bool _applies(AppProvider app, AppTransaction t, BulkEditField f) {
    if (t.feeGroupId != null) return false;
    if (t.isTransfer) {
      // The fee fields reach a transfer only when it actually carried a fee:
      // there is nothing to change on a fee that was never charged.
      final hasFee = _feeRowsOf(app, t).isNotEmpty;
      return f == BulkEditField.dateTime ||
          f == BulkEditField.title ||
          f == BulkEditField.note ||
          f == BulkEditField.amount ||
          (hasFee &&
              (f == BulkEditField.feeAmount || f == BulkEditField.feeAccount));
    }
    switch (f) {
      case BulkEditField.dateTime:
      case BulkEditField.title:
      case BulkEditField.note:
        return true;
      case BulkEditField.category:
        return !app.isTransactionSplit(t.id);
      case BulkEditField.amount:
      case BulkEditField.account:
        return !app.isAccountSplit(t.id);
      case BulkEditField.feeAmount:
      case BulkEditField.feeAccount:
        // A fee booked on a single payment is edited on that payment's own
        // detail screen, not in a bulk pass over several rows.
        return false;
    }
  }

  /// The fee rows a transfer carries, found by the group id they share.
  List<AppTransaction> _feeRowsOf(AppProvider app, AppTransaction transfer) {
    final g = transfer.transferGroupId;
    if (g == null || g.isEmpty) return const [];
    return app.transactions
        .where((x) => x.feeGroupId == g && isFeeRow(x))
        .toList();
  }

  /// The fee rows behind a field, for every selected transfer that has one.
  List<AppTransaction> _feeRowsFor(AppProvider app, BulkEditField f) {
    final out = <AppTransaction>[];
    for (final id in widget.ids) {
      final t = app.transactions.where((x) => x.id == id).firstOrNull;
      if (t == null || !_applies(app, t, f)) continue;
      out.addAll(_feeRowsOf(app, t));
    }
    return out;
  }

  List<AppTransaction> _rowsFor(AppProvider app, BulkEditField f) =>
      app.transactions
          .where((t) => widget.ids.contains(t.id) && _applies(app, t, f))
          .toList();

  /// How many of the selected rows at least one turned-on field reaches.
  int _touched(AppProvider app) {
    var n = 0;
    for (final id in widget.ids) {
      final t = app.transactions.where((x) => x.id == id).firstOrNull;
      if (t == null) continue;
      if (_on.any((f) => _applies(app, t, f))) n++;
    }
    return n;
  }

  bool _hasValue(BulkEditField f) => switch (f) {
        BulkEditField.dateTime => _date != null || _hour != null,
        BulkEditField.category => _category != null,
        BulkEditField.amount => (parseAmountText(_amountCtrl.text) ?? 0) > 0,
        BulkEditField.account => _account != null,
        BulkEditField.feeAmount => (parseAmountText(_feeCtrl.text) ?? 0) > 0,
        BulkEditField.feeAccount => _feeAccount != null,
        BulkEditField.title => _titleCtrl.text.trim().isNotEmpty,
        BulkEditField.note => true, // an empty note is a real change: it clears
      };

  void _toggle(BulkEditField f) {
    final turningOn = !_on.contains(f);
    setState(() {
      if (turningOn) {
        _on.add(f);
      } else {
        _on.remove(f);
      }
    });
    if (!turningOn) return;
    if (f == BulkEditField.title || f == BulkEditField.note) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        (f == BulkEditField.title ? _titleFocus : _noteFocus).requestFocus();
      });
    }
  }

  // ── What the selection holds now, per field ─────────────────────────────
  String _summary(
    AppProvider app,
    AppLocalizations l10n,
    BulkEditField f,
    List<AppTransaction> rows,
  ) {
    if (rows.isEmpty) return '';
    switch (f) {
      case BulkEditField.dateTime:
        final days = rows.map((t) => DateUtils.dateOnly(t.date)).toSet();
        final times = rows.map((t) => '${t.date.hour}:${t.date.minute}').toSet();
        final day = days.length == 1
            ? AppDate('d MMM yyyy').format(rows.first.date)
            : l10n.bulkEdit_mixed;
        final time = times.length == 1
            ? AppDate('h:mm a').format(rows.first.date)
            : l10n.bulkEdit_mixed;
        if (days.length != 1 && times.length != 1) return l10n.bulkEdit_mixed;
        if (times.length != 1) return day;
        return '$day · $time';
      case BulkEditField.category:
        final ids = rows.map((t) => t.categoryId).toSet();
        if (ids.length != 1) return l10n.bulkEdit_mixed;
        final name = app.categoryDisplayName(ids.first, l10n: l10n);
        return name.isEmpty ? l10n.bulkEdit_none : name;
      case BulkEditField.title:
        final titles = rows
            .map((t) => t.isTransfer ? transferUserTitle(t) : t.description)
            .toSet();
        if (titles.length != 1) return l10n.bulkEdit_mixed;
        return titles.first.isEmpty ? l10n.bulkEdit_none : titles.first;
      case BulkEditField.note:
        final notes = rows.map((t) => t.note).toSet();
        if (notes.length != 1) return l10n.bulkEdit_mixed;
        return notes.first.isEmpty ? l10n.bulkEdit_none : notes.first;
      case BulkEditField.amount:
        final amounts = rows.map((t) => t.amount).toSet();
        if (amounts.length != 1) return l10n.bulkEdit_mixed;
        return formatAmount(amounts.first, app.txCurrency(rows.first));
      case BulkEditField.account:
        final ids = rows.map((t) => t.paidViaAccountId ?? t.accountId).toSet();
        if (ids.length != 1) return l10n.bulkEdit_mixed;
        return app.accountById(ids.first)?.name ?? l10n.bulkEdit_none;
      case BulkEditField.feeAmount:
        final fees = _feeRowsFor(app, f);
        if (fees.isEmpty) return l10n.bulkEdit_none;
        final amounts = fees.map((x) => x.amount).toSet();
        if (amounts.length != 1) return l10n.bulkEdit_mixed;
        return formatAmount(amounts.first, app.txCurrency(fees.first));
      case BulkEditField.feeAccount:
        final fees = _feeRowsFor(app, f);
        if (fees.isEmpty) return l10n.bulkEdit_none;
        final ids = fees.map((x) => x.accountId).toSet();
        if (ids.length != 1) return l10n.bulkEdit_mixed;
        return app.accountById(ids.first)?.name ?? l10n.bulkEdit_none;
    }
  }

  /// Why a field reaches none of the selection, in the selection's own terms.
  String _reason(AppLocalizations l10n, BulkEditField f, AppProvider app) {
    final rows = app.transactions.where((t) => widget.ids.contains(t.id));
    final hasTransfer = rows.any((t) => t.isTransfer);
    switch (f) {
      case BulkEditField.category:
        return hasTransfer
            ? l10n.bulkEdit_reasonTransferCategory
            : l10n.bulkEdit_reasonSplitCategory;
      case BulkEditField.amount:
        return hasTransfer ? l10n.bulkEdit_none : l10n.bulkEdit_reasonSplitMoney;
      case BulkEditField.account:
        return hasTransfer
            ? l10n.bulkEdit_reasonTransferMoney
            : l10n.bulkEdit_reasonSplitMoney;
      case BulkEditField.feeAmount:
      case BulkEditField.feeAccount:
        return l10n.bulkEdit_reasonNoFee;
      case BulkEditField.dateTime:
      case BulkEditField.title:
      case BulkEditField.note:
        return l10n.bulkEdit_none;
    }
  }

  /// Dates and clock times read left to right even on an Arabic screen, so the
  /// day, the month and the year keep the order the picker showed them in.
  Widget _valueText(
    String text, {
    required TextStyle style,
    int maxLines = 1,
  }) {
    final label = Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (RegExp(r'[؀-ۿ]').hasMatch(text)) return label;
    return Directionality(textDirection: TextDirection.ltr, child: label);
  }

  // ── Apply ───────────────────────────────────────────────────────────────
  Future<void> _apply(AppProvider app) async {
    final on = _on;
    final count = await app.bulkEditTransactions(
      widget.ids,
      categoryId: on.contains(BulkEditField.category) ? _category!.id : null,
      amount: on.contains(BulkEditField.amount)
          ? parseAmountText(_amountCtrl.text)
          : null,
      accountId: on.contains(BulkEditField.account) ? _account!.id : null,
      feeAmount: on.contains(BulkEditField.feeAmount)
          ? parseAmountText(_feeCtrl.text)
          : null,
      feeAccountId:
          on.contains(BulkEditField.feeAccount) ? _feeAccount!.id : null,
      title: on.contains(BulkEditField.title) ? _titleCtrl.text.trim() : null,
      note: on.contains(BulkEditField.note) ? _noteCtrl.text.trim() : null,
      date: on.contains(BulkEditField.dateTime) ? _date : null,
      hour: on.contains(BulkEditField.dateTime) ? _hour : null,
      minute: on.contains(BulkEditField.dateTime) ? _minute : null,
    );
    if (mounted) Navigator.pop(context, count);
  }

  Future<void> _pickDate(List<AppTransaction> rows) async {
    final shared = rows.map((t) => DateUtils.dateOnly(t.date)).toSet();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? (shared.length == 1 ? shared.first : DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = DateUtils.dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour ?? 9, minute: _minute ?? 0),
    );
    if (picked != null) {
      setState(() {
        _hour = picked.hour;
        _minute = picked.minute;
      });
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final total = widget.ids.length;

    return SheetShell(
      showHandle: true,
      maxHeightFactor: 0.92,
      title: l10n.transactions_bulkEdit,
      subtitle: l10n.transactions_selectedCount(total, Numerals.count(total)),
      children: [
        Text(
          l10n.bulkEdit_pickFields,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.35,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 14),
        for (final f in BulkEditField.values) _card(context, app, l10n, f),
      ],
      pinnedBottom: _bottomBar(context, app, l10n),
    );
  }

  Widget _card(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
    BulkEditField f,
  ) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rows = _rowsFor(app, f);
    final enabled = rows.isNotEmpty;
    final on = _on.contains(f);
    final total = widget.ids.length;
    final accent = on ? cs.primary : cs.onSurface.withValues(alpha: 0.55);
    final muted = cs.onSurface.withValues(alpha: enabled ? 0.55 : 0.35);
    final summary =
        enabled ? _summary(app, l10n, f, rows) : _reason(l10n, f, app);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: !enabled
              ? cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.22 : 0.3)
              : on
                  ? cs.primary.withValues(alpha: isDark ? 0.14 : 0.07)
                  : cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.4 : 0.45),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: on ? cs.primary.withValues(alpha: 0.5) : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            InkWell(
              key: Key('bulkEdit_${f.name}'),
              borderRadius: BorderRadius.circular(18),
              onTap: enabled ? () => _toggle(f) : null,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: enabled ? 0.14 : 0.08),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(_icon(f), size: 18, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _label(l10n, f),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface.withValues(
                                        alpha: enabled ? 1 : 0.35),
                                  ),
                                ),
                              ),
                              if (enabled && rows.length < total) ...[
                                const SizedBox(width: 6),
                                Text(
                                  l10n.bulkEdit_nOfM(Numerals.count(rows.length), Numerals.count(total)),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface.withValues(alpha: 0.45),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          _valueText(
                            summary,
                            maxLines: 2,
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _toggleDot(cs, on: on, enabled: enabled),
                  ],
                ),
              ),
            ),
            if (on && enabled)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: _editor(context, app, l10n, f, rows),
              ),
          ],
        ),
      ),
    );
  }

  Widget _toggleDot(ColorScheme cs, {required bool on, required bool enabled}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? cs.primary : Colors.transparent,
        border: Border.all(
          color: on
              ? cs.primary
              : cs.onSurface.withValues(alpha: enabled ? 0.35 : 0.15),
          width: 1.6,
        ),
      ),
      child: on
          ? Icon(Icons.check_rounded, size: 16, color: cs.onPrimary)
          : null,
    );
  }

  Widget _editor(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
    BulkEditField f,
    List<AppTransaction> rows,
  ) {
    final cs = Theme.of(context).colorScheme;
    final hintStyle = TextStyle(
      fontSize: 11.5,
      color: cs.onSurface.withValues(alpha: 0.5),
    );
    switch (f) {
      case BulkEditField.dateTime:
        final timeLabel = _hour == null
            ? l10n.bulkEdit_keepTime
            : AppDate('h:mm a')
                .format(DateTime(2000, 1, 1, _hour!, _minute ?? 0));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _pill(
                    context,
                    key: const Key('bulkEdit_pickDate'),
                    icon: Icons.event_rounded,
                    label: _date == null
                        ? l10n.bulkEdit_keepDate
                        : AppDate('d MMM yyyy').format(_date!),
                    onTap: () => _pickDate(rows),
                    onClear: _date == null
                        ? null
                        : () => setState(() => _date = null),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _pill(
                    context,
                    key: const Key('bulkEdit_pickTime'),
                    icon: Icons.schedule_rounded,
                    label: timeLabel,
                    onTap: _pickTime,
                    onClear: _hour == null
                        ? null
                        : () => setState(() {
                              _hour = null;
                              _minute = null;
                            }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.bulkEdit_timeHint, style: hintStyle),
          ],
        );

      case BulkEditField.category:
        return InkWell(
          key: const Key('bulkEdit_pickCategory'),
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final type = rows.isNotEmpty && rows.first.type == 'income'
                ? 'income'
                : 'expense';
            final picked = await showCategoryGridSheet(
              context,
              type: type,
              selectedId: _category?.id,
              splitFormat: (v) => formatAmount(v, app.settings.currency),
            );
            final id = picked?.id;
            if (id != null) {
              setState(() => _category = app.categoryById(id));
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _category == null
                        ? cs.outlineVariant
                        : Color(_category!.colorValue),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _category == null
                        ? l10n.bulkEdit_tapToChoose
                        : app.categoryDisplayName(_category!.id, l10n: l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: _category == null
                          ? cs.onSurface.withValues(alpha: 0.5)
                          : cs.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 20, color: cs.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
        );

      case BulkEditField.title:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('bulkEdit_titleField'),
              controller: _titleCtrl,
              focusNode: _titleFocus,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.bulkEdit_title,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_titleCtrl.text.trim().isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l10n.bulkEdit_titleEmpty,
                style: TextStyle(fontSize: 11.5, color: cs.error),
              ),
            ],
          ],
        );

      case BulkEditField.note:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('bulkEdit_noteField'),
              controller: _noteCtrl,
              focusNode: _noteFocus,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.bulkEdit_note,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Text(l10n.bulkEdit_noteClears, style: hintStyle),
          ],
        );

      case BulkEditField.amount:
        final currencies = rows.map((t) => app.txCurrency(t)).toSet();
        return TextField(
          key: const Key('bulkEdit_amountField'),
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: const [NumeralAmountFormatter()],
          decoration: InputDecoration(
            isDense: true,
            hintText: rows.every((t) => t.isTransfer)
                ? l10n.bulkEdit_transferAmount
                : l10n.bulkEdit_amount,
            suffixText: currencies.length == 1 ? currencies.first : null,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (_) => setState(() {}),
        );

      case BulkEditField.account:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in app.spendableAccounts)
              ChoiceChip(
                label: Text(a.name),
                selected: _account?.id == a.id,
                onSelected: (_) => setState(() => _account = a),
              ),
          ],
        );

      case BulkEditField.feeAmount:
        final fees = _feeRowsFor(app, f);
        final currencies = fees.map((t) => app.txCurrency(t)).toSet();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('bulkEdit_feeField'),
              controller: _feeCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: const [NumeralAmountFormatter()],
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.bulkEdit_feeAmount,
                suffixText: currencies.length == 1 ? currencies.first : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 6),
            Text(l10n.bulkEdit_feeAmountHint, style: hintStyle),
          ],
        );

      case BulkEditField.feeAccount:
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in app.spendableAccounts)
              ChoiceChip(
                label: Text(a.name),
                selected: _feeAccount?.id == a.id,
                onSelected: (_) => setState(() => _feeAccount = a),
              ),
          ],
        );
    }
  }

  /// A tappable value slot: icon, value, and a clear button once it holds one.
  Widget _pill(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    final cs = Theme.of(context).colorScheme;
    final hasValue = onClear != null;
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 6, 10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue ? cs.primary.withValues(alpha: 0.5) : cs.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16,
                color: hasValue
                    ? cs.primary
                    : cs.onSurface.withValues(alpha: 0.45)),
            const SizedBox(width: 7),
            Expanded(
              child: _valueText(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: hasValue
                      ? cs.onSurface
                      : cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
            if (onClear != null)
              InkWell(
                onTap: onClear,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded,
                      size: 14, color: cs.onSurface.withValues(alpha: 0.5)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(
    BuildContext context,
    AppProvider app,
    AppLocalizations l10n,
  ) {
    final cs = Theme.of(context).colorScheme;
    final total = widget.ids.length;
    final touched = _touched(app);
    final ready = _on.isNotEmpty && _on.every(_hasValue) && touched > 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _on.isEmpty
                        ? l10n.bulkEdit_nothingSelected
                        : l10n.bulkEdit_changesCount(_on.length, Numerals.count(_on.length)),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _on.isEmpty
                          ? cs.onSurface.withValues(alpha: 0.45)
                          : cs.onSurface,
                    ),
                  ),
                  if (_on.isNotEmpty)
                    Text(
                      l10n.bulkEdit_appliesTo(Numerals.count(touched), Numerals.count(total)),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: touched == 0
                            ? cs.error
                            : cs.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              key: const Key('bulkEdit_apply'),
              onPressed: ready
                  ? () {
                      AppHaptics.tap(context, HapticStrength.medium);
                      _apply(app);
                    }
                  : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(118, 46),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(l10n.period_apply),
            ),
          ],
        ),
      ],
    );
  }

  String _label(AppLocalizations l10n, BulkEditField f) => switch (f) {
        BulkEditField.dateTime => l10n.bulkEdit_dateTime,
        BulkEditField.category => l10n.bulkEdit_category,
        BulkEditField.title => l10n.bulkEdit_title,
        BulkEditField.note => l10n.bulkEdit_note,
        BulkEditField.amount => l10n.bulkEdit_amount,
        BulkEditField.account => l10n.bulkEdit_account,
        BulkEditField.feeAmount => l10n.bulkEdit_feeAmount,
        BulkEditField.feeAccount => l10n.bulkEdit_feeAccount,
      };

  IconData _icon(BulkEditField f) => switch (f) {
        BulkEditField.dateTime => Icons.event_rounded,
        BulkEditField.category => Icons.category_rounded,
        BulkEditField.title => Icons.title_rounded,
        BulkEditField.note => Icons.sticky_note_2_outlined,
        BulkEditField.amount => Icons.payments_outlined,
        BulkEditField.account => Icons.account_balance_wallet_outlined,
        BulkEditField.feeAmount => Icons.percent_rounded,
        BulkEditField.feeAccount => Icons.account_balance_outlined,
      };
}
