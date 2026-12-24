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

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import 'entry_card.dart';
import 'app_numeric_keypad.dart';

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
  // The amount is the point of this sheet, so its keypad is up at rest.
  bool _showKeypad = true;
  late String? _otherId = widget.otherId;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final currencyLabel = emberCurrencyLabel(widget.currency, localeName);
    final chosen = _target == 'other'
        ? widget.accounts.where((a) => a.id == _otherId).cast<Account?>().firstWhere(
              (a) => true,
              orElse: () => null,
            )
        : null;
    final sameLabel = widget.sameAccountName.isEmpty
        ? l10n.add_transaction_sameAccount
        : '${l10n.add_transaction_sameAccount} · ${widget.sameAccountName}';
    final otherLabel = chosen == null
        ? l10n.add_transaction_otherAccount
        : '${l10n.add_transaction_otherAccount} · ${chosen.name}';

    return EntryCard(
      title: l10n.entry_row_extraFee,
      titleAction: _ctrl.text.trim().isEmpty
          ? null
          : IconButton(
              key: const Key('feeSheetClear'),
              icon: const Icon(Icons.delete_outline, color: Ember.danger),
              onPressed: () => Navigator.of(context).pop(
                  const EntryFeeResult(amountText: '', target: 'same')),
            ),
      hero: EntryAmountHero(
        controller: _ctrl,
        currencyLabel: currencyLabel,
        eyebrow: l10n.add_transaction_amount,
        accent: Ember.accent,
        dotColor: Ember.accent,
        onTapAmount: () => setState(() => _showKeypad = true),
      ),
      rows: [
        EntryChoiceRow(
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.add_transaction_feePaidFrom,
          value: _target == 'same' ? sameLabel : otherLabel,
          placeholder: l10n.add_transaction_feePaidFrom,
          accent: Ember.accent,
          onTap: () async {
            final picked = await showEmberOptionSheet<String>(
              context,
              title: l10n.add_transaction_feePaidFrom,
              selected: _target == 'same' ? 'same' : (_otherId ?? 'other'),
              options: [
                (sameLabel, 'same'),
                if (widget.accounts.isEmpty)
                  (l10n.add_transaction_otherAccount, 'other'),
                for (final a in widget.accounts) (a.name, a.id),
              ],
            );
            if (picked == null) return;
            setState(() {
              if (picked == 'same') {
                _target = 'same';
              } else if (picked == 'other') {
                _target = 'other';
              } else {
                _target = 'other';
                _otherId = picked;
              }
            });
          },
        ),
        if (_target == 'other' && widget.accounts.isEmpty)
          EntryChoiceRow(
            icon: Icons.info_outline_rounded,
            label: l10n.add_transaction_feePaidFrom,
            value: l10n.add_transaction_selectAccountOrCard,
            placeholder: l10n.add_transaction_selectAccountOrCard,
            accent: Ember.accent,
          ),
      ],
      keypad: _showKeypad && MediaQuery.of(context).viewInsets.bottom < 100
          ? AppNumericKeypad(
              compact: true,
              controller: _ctrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: l10n.picker_done,
      saveKey: const Key('feeSheetDone'),
      saveColor: Ember.accent,
      saveLabelColor: Colors.white,
      onSave: () {
        final text = _ctrl.text.trim();
        Navigator.of(context).pop(EntryFeeResult(
          amountText: text,
          target: _target,
          otherId: _target == 'other' ? _otherId : null,
        ));
      },
    );
  }
}


/// The fee as one line under the amount, the same chip the entry screen draws:
/// what the fee is when one is set, a quiet offer when none is. The window
/// that owns the value opens [showEntryFeeSheet] from its own tap handler, so
/// the chip stays a read-back and cannot disagree with what will be saved.
class EntryFeeChip extends StatelessWidget {
  /// The fee as the form keeps it. Empty or zero draws the offer.
  final String amountText;
  final String currency;
  final Color accent;
  final VoidCallback? onTap;

  /// Says why the chip is not offered, when it is not: a payment in cash has
  /// no account to charge, so it has no fee either.
  final String? disabledHint;

  const EntryFeeChip({
    super.key,
    required this.amountText,
    required this.currency,
    required this.accent,
    this.onTap,
    this.disabledHint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = amountText.trim();
    final fee = parseAmountText(text) ?? 0;
    final on = text.isNotEmpty && fee > 0;
    final label = on
        ? '${l10n.entry_row_extraFee} · ${formatAmount(fee, currency)}'
        : '+ ${l10n.entry_row_extraFee}';
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: on ? Ember.tint(accent, 0.14) : Ember.tint(accent, 0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: on ? Ember.tint(accent, 0.45) : Ember.tint(accent, 0.28)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.request_quote_outlined,
                size: 13,
                color: on ? accent : Ember.tint(accent, 0.75)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: on ? accent : Ember.tint(accent, 0.85),
                fontSize: 12,
                fontWeight: on ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
