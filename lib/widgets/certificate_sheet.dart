import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../utils/notification_permissions.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import 'app_numeric_keypad.dart';
import 'entry_card.dart';
import 'entry_fee_sheet.dart';
import 'fintech_components.dart';

class CertificateSheet extends StatefulWidget {
  final Certificate? existing;
  const CertificateSheet({super.key, this.existing});

  @override
  State<CertificateSheet> createState() => _CertificateSheetState();
}

class _CertificateSheetState extends State<CertificateSheet> {
  late String _name;
  late double _amount;
  late String _currency;
  late DateTime _startDate;
  late DateTime _endDate;
  late double _interestRate;
  late String _collectionType;
  late int _collectionDay;
  double? _customPayoutAmount;
  String? _accountId;
  late bool _reminderEnabled;
  late String _reminderTime;
  late bool _reminderEarlyEnabled;
  late String _notes;
  bool _showKeypad = true;

  /// The bank's charge on the deposit. Only a new certificate writes a
  /// transaction here, so only a new one offers it: an edit updates the row it
  /// already wrote, and a fee added there would have nowhere to go.
  String _extraFeeText = '';
  String _extraFeeTarget = 'same';
  String? _extraFeeOtherId;

  @override
  void initState() {
    super.initState();
    final app = context.read<AppProvider>();
    final ex = widget.existing;
    final bankAccounts = app.accounts.where((a) => a.type == 'bank').toList();

    _name = ex?.name ?? '';
    _amount = ex?.amount ?? 0.0;
    _currency = ex?.currency ?? app.settings.currency;
    _startDate = ex?.startDate ?? DateTime.now();
    _endDate = ex?.endDate ?? DateTime.now().add(const Duration(days: 365));
    _interestRate = ex?.interestRate ?? 15.0;
    _collectionType = ex?.collectionType ?? 'monthly';
    _collectionDay = ex?.collectionDay ?? _startDate.day;
    _customPayoutAmount = ex?.customPayoutAmount;
    _accountId = ex?.accountId ??
        (bankAccounts.isNotEmpty ? bankAccounts.first.id : null);
    _reminderEnabled = ex?.reminderEnabled ?? false;
    _reminderTime = ex?.reminderTime ?? '09:00';
    _reminderEarlyEnabled = ex?.reminderEarlyEnabled ?? false;
    _readExistingFee();
    _notes = ex?.notes ?? '';
    _initControllers();
  }

  double get _calculatedPeriodicYield {
    if (_customPayoutAmount != null && _customPayoutAmount! > 0) {
      return _customPayoutAmount!;
    }
    final annualReturn = _amount * (_interestRate / 100.0);
    switch (_collectionType) {
      case 'daily':
        return annualReturn / 365.0;
      case 'yearly':
        return annualReturn;
      case 'monthly':
      default:
        return annualReturn / 12.0;
    }
  }

  double get _calculatedTotalExpectedReturn {
    final days = _endDate.difference(_startDate).inDays;
    final years = days / 365.0;
    return _amount * (_interestRate / 100.0) * (years > 0 ? years : 1.0);
  }

  bool _submitted = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _payoutCtrl;
  late final TextEditingController _dayCtrl;
  late final TextEditingController _notesCtrl;

  void _initControllers() {
    _nameCtrl = TextEditingController(text: _name);
    _amountCtrl = TextEditingController(
        text: _amount > 0 ? _amount.toStringAsFixed(2) : '');
    _rateCtrl = TextEditingController(text: _interestRate.toString());
    _payoutCtrl = TextEditingController(
        text: _customPayoutAmount?.toStringAsFixed(2) ?? '');
    _dayCtrl = TextEditingController(text: _collectionDay.toString());
    _notesCtrl = TextEditingController(text: _notes);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _payoutCtrl.dispose();
    _dayCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  /// The rules the form's validators carried, kept one for one: a name, an
  /// amount above zero, a rate that is a number and not negative, and a
  /// collection day between 1 and 31. The card has no text boxes to hang a
  /// validator on, so they are checked here before anything is saved.
  bool _validate() {
    final amount = parseAmountText(_amountCtrl.text);
    final rate = parseAmountText(_rateCtrl.text);
    final day = int.tryParse(_dayCtrl.text.trim());
    setState(() => _submitted = true);
    return _nameCtrl.text.trim().isNotEmpty &&
        amount != null &&
        amount > 0 &&
        rate != null &&
        rate >= 0 &&
        day != null &&
        day >= 1 &&
        day <= 31;
  }

  /// What the form's onSaved callbacks did: the fields the rows hold go back
  /// into the state the save path reads.
  void _syncState() {
    _name = _nameCtrl.text.trim();
    _amount = parseAmountText(_amountCtrl.text) ?? 0;
    _interestRate = parseAmountText(_rateCtrl.text) ?? 0;
    _customPayoutAmount = parseAmountText(_payoutCtrl.text);
    _collectionDay = int.tryParse(_dayCtrl.text.trim()) ?? _collectionDay;
    _notes = _notesCtrl.text.trim();
  }


  /// The charge already on the deposit, for an edit. The edit rewrites the
  /// deposit, and the rewrite deletes the fee row unless the sheet hands it
  /// back - the same shape as the payout edit, one level down.
  void _readExistingFee() {
    final existing = widget.existing;
    if (existing == null) return;
    final app = context.read<AppProvider>();
    final principal = app.transactions.firstWhereOrNull((t) =>
        t.description.startsWith('Certificate Principal:') &&
        (t.certificateId == existing.id ||
            t.note.contains('[cert:${existing.id}]')));
    if (principal == null) return;
    final fee = app.transactions.firstWhereOrNull(
        (t) => t.feeGroupId == AppProvider.xfeeGroupIdFor(principal.id));
    if (fee == null) return;
    _extraFeeText = fee.amount.toStringAsFixed(2);
    if (app.balanceAccountIdFor(fee.accountId) !=
        app.balanceAccountIdFor(existing.accountId)) {
      _extraFeeTarget = 'other';
      _extraFeeOtherId = fee.accountId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final bankAccounts = app.accounts.where((a) => a.type == 'bank').toList();
    final kbOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final showPad = _showKeypad && !kbOpen;
    final amount = parseAmountText(_amountCtrl.text) ?? 0;
    final amountBad = _submitted && amount <= 0;
    final account = bankAccounts
        .where((a) => a.id == _accountId)
        .cast<Account?>()
        .firstWhere((a) => true, orElse: () => null);

    final feeDefault = feeAccountDefault(
      accounts: app.spendableAccounts,
      currencyCode: _currency,
      sameAccountCurrency: app
          .accountById(app.balanceAccountIdFor(_accountId ?? ''))
          ?.currency,
    );
    return EntryCard(
      title: widget.existing == null
          ? l10n.certificates_addCertificate
          : l10n.certificates_editCertificate,
      hero: EntryAmountHero(
        controller: _amountCtrl,
        currencyLabel: emberCurrencyLabel(_currency, localeName),
        eyebrow: l10n.certificates_amount,
        accent: Ember.income,
        dotColor: Ember.income,
        onTapAmount: () {
          FocusScope.of(context).unfocus();
          setState(() => _showKeypad = true);
        },
        onTapCurrency: () async {
          final picked =
              await showCurrencyPicker(context, current: _currency);
          if (picked != null && mounted) setState(() => _currency = picked);
        },
        errorText: amountBad ? l10n.error_required : null,
      ),
      rows: [
        EntryTextRow(
          icon: Icons.badge_outlined,
          label: l10n.certificates_name,
          controller: _nameCtrl,
          hint: l10n.certificates_name,
          accent: Ember.income,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          icon: Icons.percent_rounded,
          label: l10n.certificates_interestRate,
          controller: _rateCtrl,
          hint: '15',
          accent: Ember.income,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          icon: Icons.payments_outlined,
          label: l10n.certificates_payoutOverride,
          controller: _payoutCtrl,
          hint: l10n.certificates_payoutOverride,
          accent: Ember.income,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          icon: Icons.event_repeat_rounded,
          // The light round turned this into a message with the two bounds
          // as placeholders so the digits follow the setting; the label passes
          // the bounds it means rather than a literal with the digits baked in.
          label: l10n.certificates_dayRange(
              Numerals.count(1), Numerals.count(31)),
          controller: _dayCtrl,
          hint: '1',
          accent: Ember.income,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryChoiceRow(
          icon: Icons.calendar_today_rounded,
          label: l10n.certificates_startDate,
          value: AppDate('d MMM yyyy', localeName).format(_startDate),
          placeholder: l10n.savings_selectDate,
          accent: Ember.income,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _startDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2140),
            );
            if (picked != null) {
              setState(() {
                _startDate = picked;
                if (_endDate.isBefore(_startDate)) {
                  _endDate = _startDate.add(const Duration(days: 365));
                }
              });
            }
          },
        ),
        EntryChoiceRow(
          icon: Icons.event_available_rounded,
          label: l10n.certificates_endDate,
          value: AppDate('d MMM yyyy', localeName).format(_endDate),
          placeholder: l10n.savings_selectDate,
          accent: Ember.income,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _endDate,
              firstDate: _startDate,
              lastDate: DateTime(2140),
            );
            if (picked != null) setState(() => _endDate = picked);
          },
        ),
        EntryChoiceRow(
          icon: Icons.account_balance_outlined,
          label: l10n.certificates_linkedBankAccount,
          value: account?.name,
          placeholder: l10n.certificates_noBankAccounts,
          accent: Ember.income,
          onTap: bankAccounts.isEmpty
              ? null
              : () async {
                  final picked = await showEmberAccountSheet(
                    context,
                    accounts: bankAccounts,
                    selectedId: _accountId,
                    title: l10n.certificates_linkedBankAccount,
                    splitFormat: (v) => formatAmount(v, _currency),
                  );
                  if (picked?.id != null) {
                    final acc = bankAccounts.firstWhere((a) => a.id == picked!.id);
                    setState(() {
                      _accountId = acc.id;
                      _currency = acc.currency;
                    });
                  }
                },
        ),
        EntryTextRow(
          icon: Icons.notes_rounded,
          label: l10n.lended_person_notesOptional,
          controller: _notesCtrl,
          hint: l10n.lended_person_notesOptional,
          maxLines: 2,
          accent: Ember.income,
          onChanged: (_) => setState(() {}),
        ),
      ],
      extras: [
        ...[
          EntryFeeChip(
            key: const Key('certificateFee'),
            amountText: _extraFeeText,
            currency: emberCurrencyLabel(
                _currency, Localizations.localeOf(context).languageCode),
            accent: Ember.income,
            available: feeDefault.available,
            onUnavailable: () =>
                showAppSnackbar(context, l10n.entry_fee_noSameCurrencyAccount),
            onTap: () async {
              final res = await showEntryFeeSheet(
                context,
                amountText: _extraFeeText,
                target: _extraFeeTarget == 'same' && feeDefault.target == 'other'
                    ? 'other'
                    : _extraFeeTarget,
                otherId: _extraFeeOtherId ?? feeDefault.otherId,
                currency: emberCurrencyLabel(
                    _currency, Localizations.localeOf(context).languageCode),
                currencyCode: _currency,
                sameAccountName: app.accountById(_accountId ?? '')?.name ?? '',
                accounts: app.spendableAccounts,
              );
              if (res == null) return;
              setState(() {
                _extraFeeText = res.amountText;
                _extraFeeTarget = res.target;
                _extraFeeOtherId = res.otherId;
              });
            },
          ),
          const SizedBox(height: 12),
        ],
        EntryPills(
          label: l10n.certificates_collectionType,
          accent: Ember.income,
          options: [
            EntryPillOption(
              label: l10n.recurring_monthly,
              selected: _collectionType == 'monthly',
              color: Ember.income,
              onTap: () => setState(() => _collectionType = 'monthly'),
            ),
            EntryPillOption(
              label: l10n.freq_daily,
              selected: _collectionType == 'daily',
              color: Ember.income,
              onTap: () => setState(() => _collectionType = 'daily'),
            ),
            EntryPillOption(
              label: l10n.freq_yearly,
              selected: _collectionType == 'yearly',
              color: Ember.income,
              onTap: () => setState(() => _collectionType = 'yearly'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // What the certificate pays, read back before it is saved.
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Ember.tint(Ember.income, 0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Ember.tint(Ember.income, 0.3)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.certificates_periodicYield,
                    style: const TextStyle(
                        color: Ember.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  EmberMoney(
                    formatAmount(_calculatedPeriodicYield, _currency),
                    size: 14,
                    weight: FontWeight.w800,
                    color: Ember.income,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.certificates_expectedTotal,
                    style: const TextStyle(color: Ember.faint, fontSize: 11),
                  ),
                  EmberMoney(
                    formatAmount(_calculatedTotalExpectedReturn, _currency),
                    size: 12,
                    weight: FontWeight.w700,
                    color: Ember.muted,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FintechReminderToggle(
          value: _reminderEnabled,
          title: l10n.certificates_paymentReminder,
          activeColor: Ember.income,
          onChanged: (v) async {
            if (v) {
              final granted = await NotificationPermissions.ensure(context);
              if (!granted) return;
            }
            setState(() => _reminderEnabled = v);
          },
          expandedContent: _reminderBlock(l10n),
        ),
      ],
      keypad: showPad
          ? AppNumericKeypad(
              ember: true,
              compact: true,
              controller: _amountCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: widget.existing == null
          ? l10n.settings_save
          : l10n.accounts_saveChanges,
      saveKey: const Key('certificateSave'),
      saveColor: Ember.saveIncome,
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _save();
      },
    );
  }

  /// The reminder's own settings, shown under its switch: the time it fires and
  /// the early notice two days before.
  Widget _reminderBlock(AppLocalizations l10n) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final parts = _reminderTime.split(':');
            final initialTime = TimeOfDay(
              hour: int.tryParse(parts.first) ?? 9,
              minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
            );
            final picked = await showTimePicker(
              context: context,
              initialTime: initialTime,
            );
            if (picked != null) {
              setState(() {
                _reminderTime =
                    '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
              });
            }
          },
          child: EmberRow(
            icon: Icons.schedule_rounded,
            label: l10n.certificates_reminderTime,
            value: _reminderTime,
            accent: Ember.income,
          ),
        ),
        EmberRow(
          icon: Icons.notifications_active_outlined,
          label: l10n.certificates_reminder2DaysBefore,
          accent: Ember.income,
          trailing: Switch(
            value: _reminderEarlyEnabled,
            activeThumbColor: Ember.income,
            onChanged: (v) => setState(() => _reminderEarlyEnabled = v),
          ),
        ),
      ],
    );
  }


  /// Runs a write and turns a cross-currency fee refusal into the sentence the
  /// provider carries, so an edit over old data says why instead of throwing
  /// into the void. The picker no longer offers those accounts; this is what
  /// catches a row that already has one.
  Future<bool> _guardFeeCurrency(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } on FeeCurrencyMismatchException catch (e) {
      if (mounted) showAppSnackbar(context, e.message);
      return false;
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    if (!_validate()) return;
    _syncState();

    if (_accountId == null || _accountId!.isEmpty) {
      showAppSnackbar(context, l10n.certificates_selectLinkedBank);
      return;
    }

    if (widget.existing == null) {
      final cert = Certificate(
        id: app.newId(),
        name: _name,
        amount: _amount,
        currency: _currency,
        startDate: _startDate,
        endDate: _endDate,
        interestRate: _interestRate,
        collectionType: _collectionType,
        collectionDay: _collectionDay,
        customPayoutAmount: _customPayoutAmount,
        accountId: _accountId!,
        reminderEnabled: _reminderEnabled,
        reminderTime: _reminderTime,
        reminderEarlyEnabled: _reminderEarlyEnabled,
        notes: _notes,
        createdAt: DateTime.now(),
      );
      if (!await _guardFeeCurrency(() => app.addCertificate(cert,
              feeAmount: parseAmountText(_extraFeeText) ?? 0,
              feeAccountId:
                  _extraFeeTarget == 'other' ? _extraFeeOtherId : _accountId))) {
        return;
      }
    } else {
      final updated = widget.existing!.copyWith(
        name: _name,
        amount: _amount,
        currency: _currency,
        startDate: _startDate,
        endDate: _endDate,
        interestRate: _interestRate,
        collectionType: _collectionType,
        collectionDay: _collectionDay,
        customPayoutAmount: _customPayoutAmount,
        accountId: _accountId!,
        reminderEnabled: _reminderEnabled,
        reminderTime: _reminderTime,
        reminderEarlyEnabled: _reminderEarlyEnabled,
        notes: _notes,
      );
      if (!await _guardFeeCurrency(() => app.updateCertificate(updated,
              feeAmount: parseAmountText(_extraFeeText) ?? 0,
              feeAccountId:
                  _extraFeeTarget == 'other' ? _extraFeeOtherId : _accountId))) {
        return;
      }
    }

    if (mounted) Navigator.pop(context);
  }
}
