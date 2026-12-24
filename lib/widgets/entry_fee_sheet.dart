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
  required String currencyCode,
  required String sameAccountName,
  required List<Account> accounts,
  /// True when the number being collected is a percentage of what is financed
  /// rather than an amount. The row that opens the sheet owns the choice.
  bool percent = false,
  /// The line at the top. Defaults to the extra fee, which is what most
  /// windows collect.
  String? title,
  /// False when the value is not charged from an account - the plan's interest
  /// is financed, so there is no account to pick.
  bool showAccount = true,
}) {
  return showGlassSheet<EntryFeeResult>(
    context,
    builder: (ctx) => _EntryFeeSheet(
      amountText: amountText,
      target: target,
      otherId: otherId,
      currency: currency,
      currencyCode: currencyCode,
      sameAccountName: sameAccountName,
      accounts: accounts,
      percent: percent,
      title: title,
      showAccount: showAccount,
    ),
  );
}

/// Where a fee starts, and whether it can start at all.
///
/// The entry's own account is the default only while it is in the entry's
/// currency; otherwise the first account that is takes its place, so the sheet
/// opens on a charge that can be saved. When no account is in that currency,
/// [available] is false and the chip says why instead of opening a sheet that
/// ends in a refusal.
class FeeAccountDefault {
  final bool available;
  final String target;
  final String? otherId;
  const FeeAccountDefault._(this.available, this.target, this.otherId);
}

FeeAccountDefault feeAccountDefault({
  required List<Account> accounts,
  required String currencyCode,
  required String? sameAccountCurrency,
}) {
  final sameOk = currencyCode.isEmpty ||
      sameAccountCurrency == null ||
      sameAccountCurrency.isEmpty ||
      sameAccountCurrency == currencyCode;
  if (sameOk) return const FeeAccountDefault._(true, 'same', null);
  final eligible = accounts.where((a) => a.currency == currencyCode).toList();
  if (eligible.isEmpty) {
    return const FeeAccountDefault._(false, 'same', null);
  }
  return FeeAccountDefault._(true, 'other', eligible.first.id);
}

class _EntryFeeSheet extends StatefulWidget {
  final String amountText;
  final String target;
  final String? otherId;
  final String currency;

  /// The entry's currency as a code. Only accounts in it are offered: the fee
  /// row takes its currency from its account, so any other choice would write
  /// a charge in a different currency from the row it sits under.
  final String currencyCode;
  final String sameAccountName;
  final List<Account> accounts;
  final bool percent;
  final String? title;
  final bool showAccount;

  const _EntryFeeSheet({
    required this.amountText,
    required this.target,
    required this.otherId,
    required this.currency,
    required this.currencyCode,
    required this.sameAccountName,
    required this.accounts,
    this.percent = false,
    this.title,
    this.showAccount = true,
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
    // A percentage has no currency: the badge says so, and the sheet collects
    // the number alone.
    final currencyLabel =
        widget.percent ? '%' : emberCurrencyLabel(widget.currency, localeName);
    final eligible = widget.currencyCode.isEmpty
        ? widget.accounts
        : widget.accounts
            .where((a) => a.currency == widget.currencyCode)
            .toList();
    // An account picked before the list narrowed is no longer a choice.
    final otherId =
        eligible.any((a) => a.id == _otherId) ? _otherId : null;
    Account? chosen;
    if (_target == 'other' && otherId != null) {
      for (final a in eligible) {
        if (a.id == otherId) {
          chosen = a;
          break;
        }
      }
    }
    final sameLabel = widget.sameAccountName.isEmpty
        ? l10n.add_transaction_sameAccount
        : '${l10n.add_transaction_sameAccount} · ${widget.sameAccountName}';
    final otherLabel = chosen == null
        ? l10n.add_transaction_otherAccount
        : '${l10n.add_transaction_otherAccount} · ${chosen.name}';

    return EntryCard(
      title: widget.title ?? l10n.entry_row_extraFee,
      titleAction: _ctrl.text.trim().isEmpty
          ? null
          : IconButton(
              key: const Key('feeSheetClear'),
              icon: const Icon(Icons.delete_outline, color: Ember.danger),
              onPressed: () => Navigator.of(context).pop(
                  const EntryFeeResult(amountText: '', target: 'same')),
            ),
      hero: EntryAmountHero(
        key: const Key('feeSheetHero'),
        controller: _ctrl,
        currencyLabel: currencyLabel,
        eyebrow: l10n.add_transaction_amount,
        accent: Ember.accent,
        dotColor: Ember.accent,
        onTapAmount: () => setState(() => _showKeypad = true),
      ),
      rows: [
        if (!widget.percent && widget.showAccount)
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
              selected: _target == 'same' ? 'same' : (otherId ?? 'other'),
              options: [
                (sameLabel, 'same'),
                if (eligible.isEmpty)
                  (l10n.add_transaction_otherAccount, 'other'),
                for (final a in eligible) (a.name, a.id),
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
        if (!widget.percent && widget.showAccount && _target == 'other' && eligible.isEmpty)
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
              key: const Key('feeSheetKeypad'),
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
        // A pick the narrowed list no longer holds answers as the entry's own
        // account: the target follows the value, or the sheet hands back an
        // account it did not offer.
        final stale = _target == 'other' && otherId == null;
        Navigator.of(context).pop(EntryFeeResult(
          amountText: text,
          target: stale ? 'same' : _target,
          otherId: stale ? null : (_target == 'other' ? otherId : null),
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

  /// False when the entry's currency has no account to charge: the chip draws
  /// quiet and tapping it says why, rather than opening a sheet that can only
  /// end in a refusal.
  final bool available;
  final VoidCallback? onUnavailable;

  /// What the chip is, on a screen that carries more than one charge.
  final String? label;

  const EntryFeeChip({
    super.key,
    required this.amountText,
    required this.currency,
    required this.accent,
    this.onTap,
    this.available = true,
    this.onUnavailable,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = amountText.trim();
    final fee = parseAmountText(text) ?? 0;
    final on = text.isNotEmpty && fee > 0;
    // The unit is named here rather than left to each caller: a caller that
    // hands over the code ("EGP") would print it on an Arabic screen that says
    // «جنيه مصري» everywhere else, and one of them did.
    final unit = emberCurrencyLabel(
        currency, Localizations.localeOf(context).languageCode);
    final name = label ?? l10n.entry_row_extraFee;
    final chipLabel = on
        ? '$name · ${formatAmount(fee, unit)}'
        : '+ $name';
    final tint = available ? accent : Ember.tint(accent, 0.45);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: available ? onTap : onUnavailable,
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
                color: on ? tint : Ember.tint(accent, 0.75)),
            const SizedBox(width: 5),
            Text(
              chipLabel,
              key: const Key('feeChipLabel'),
              style: TextStyle(
                color: on ? tint : Ember.tint(accent, 0.85),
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
