// lib/widgets/entry_fee_sheet.dart
//
// The extra fee, in a sheet of its own.
//
// The fee used to be typed straight into a tile on the entry screen: tapping
// it focused an invisible field and lifted the number pad over the form, which
// left nowhere to say which account pays it. The fee has three parts - how
// much, which account pays it, and whether that account is the one the
// transaction already uses - so it gets a sheet that holds all three, and the
// entry screen keeps only a quiet line under the amount that reads back what
// the sheet holds.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';

/// What the sheet hands back: the fee as typed, and which account pays it.
class EntryFeeResult {
  /// The fee as the form keeps it. Empty means no fee.
  final String amountText;

  /// 'same' - the account the transaction uses; 'other' - [otherId].
  final String target;
  final String? otherId;

  const EntryFeeResult({
    required this.amountText,
    required this.target,
    this.otherId,
  });

  double get amount => parseAmountText(amountText) ?? 0;
}

Future<EntryFeeResult?> showEntryFeeSheet(
  BuildContext context, {
  required String amountText,
  required String target,
  required String? otherId,
  required String currency,
  required String sameAccountName,
  required List<Account> accounts,
}) {
  return showGlassSheet<EntryFeeResult>(
    context,
    builder: (ctx) => _EntryFeeSheet(
      amountText: amountText,
      target: target,
      otherId: otherId,
      currency: currency,
      sameAccountName: sameAccountName,
      accounts: accounts,
    ),
  );
}

class _EntryFeeSheet extends StatefulWidget {
  final String amountText;
  final String target;
  final String? otherId;
  final String currency;
  final String sameAccountName;
  final List<Account> accounts;

  const _EntryFeeSheet({
    required this.amountText,
    required this.target,
    required this.otherId,
    required this.currency,
    required this.sameAccountName,
    required this.accounts,
  });

  @override
  State<_EntryFeeSheet> createState() => _EntryFeeSheetState();
}

class _EntryFeeSheetState extends State<_EntryFeeSheet> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.amountText);
  late String _target = widget.target;
  late String? _otherId = widget.otherId;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencyLabel = emberCurrencyLabel(widget.currency, 'en');
    final chosen = _target == 'other'
        ? widget.accounts
            .where((a) => a.id == _otherId)
            .cast<Account?>()
            .firstWhere((a) => true, orElse: () => null)
        : null;

    Widget choice(String value, String label, Key key) {
      final on = _target == value;
      return GestureDetector(
        key: key,
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _target = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: on ? Ember.tint(Ember.accent, 0.16) : Ember.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: on ? Ember.tint(Ember.accent, 0.55) : Ember.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: on ? Ember.accent : Ember.muted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return EmberFloatCard(
      header: Row(children: [
        const Icon(Icons.request_quote_outlined, size: 18, color: Ember.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.entry_row_extraFee,
            key: const Key('feeSheetTitle'),
            style: const TextStyle(
                color: Ember.text, fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          key: const Key('feeSheetClose'),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close_rounded, size: 18, color: Ember.faint),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ]),
      children: [
        // The amount, and nothing else in this box: the number is the point.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Ember.surfaceAlt,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Ember.line),
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                key: const Key('feeSheetAmount'),
                controller: _ctrl,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,٫]')),
                ],
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800),
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: '0',
                  hintStyle: TextStyle(color: Ember.faint),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Text(
              currencyLabel,
              style: const TextStyle(
                  color: Ember.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w700),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.add_transaction_feePaidFrom,
          style: const TextStyle(
              color: Ember.muted, fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          choice(
            'same',
            widget.sameAccountName.isEmpty
                ? l10n.add_transaction_sameAccount
                : '${l10n.add_transaction_sameAccount} · ${widget.sameAccountName}',
            const Key('feeSameAccount'),
          ),
          choice(
            'other',
            chosen == null
                ? l10n.add_transaction_otherAccount
                : '${l10n.add_transaction_otherAccount} · ${chosen.name}',
            const Key('feeOtherAccount'),
          ),
        ]),
        if (_target == 'other') ...[
          const SizedBox(height: 10),
          if (widget.accounts.isEmpty)
            Text(
              l10n.add_transaction_selectAccountOrCard,
              style: const TextStyle(color: Ember.faint, fontSize: 12.5),
            )
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final a in widget.accounts)
                GestureDetector(
                  key: Key('feeAccount_${a.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() {
                    _target = 'other';
                    _otherId = a.id;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: a.id == _otherId
                          ? Ember.tint(Ember.accent, 0.16)
                          : Ember.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: a.id == _otherId
                              ? Ember.tint(Ember.accent, 0.55)
                              : Ember.line),
                    ),
                    child: Text(
                      a.name,
                      style: TextStyle(
                        color: a.id == _otherId ? Ember.accent : Ember.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ]),
          if (chosen != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                chosen.name,
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700),
              ),
            ),
        ],
        const SizedBox(height: 16),
        Row(children: [
          if (_ctrl.text.trim().isNotEmpty)
            TextButton(
              key: const Key('feeSheetClear'),
              onPressed: () => Navigator.of(context).pop(
                  const EntryFeeResult(amountText: '', target: 'same')),
              child: Text(
                l10n.shared_widgets_delete_,
                style: const TextStyle(color: Ember.danger),
              ),
            ),
          const Spacer(),
          EmberPill(
            key: const Key('feeSheetDone'),
            label: l10n.picker_done,
            icon: Icons.check_rounded,
            accent: Ember.accent,
            onTap: () {
              final text = _ctrl.text.trim();
              Navigator.of(context).pop(EntryFeeResult(
                amountText: text,
                target: _target,
                otherId: _target == 'other' ? _otherId : null,
              ));
            },
          ),
        ]),
      ],
    );
  }
}
