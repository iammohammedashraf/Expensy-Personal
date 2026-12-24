// lib/widgets/savings_goal_sheet.dart
// note: Bottom-sheet form for creating and editing savings goals with target amount, deadline, icon, and accent color.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/haptics.dart';
import 'entry_card.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import 'app_numeric_keypad.dart';
import '../utils/numerals.dart';

// ── class SavingsGoalSheet ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for SavingsGoalSheet.
class SavingsGoalSheet extends StatefulWidget {
  final SavingsGoal? existing;
  final String? initialName;
  final double? initialTargetAmount;
  final String? wishlistItemId;

  const SavingsGoalSheet({
    super.key,
    this.existing,
    this.initialName,
    this.initialTargetAmount,
    this.wishlistItemId,
  });

  @override
  State<SavingsGoalSheet> createState() => _SavingsGoalSheetState();
}

// ── class _SavingsGoalSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _SavingsGoalSheetState.
class _SavingsGoalSheetState extends State<SavingsGoalSheet> {
  late TextEditingController _nameCtrl, _amountCtrl, _dateCtrl, _monthlyCtrl;
  int? _colorValue;
  late List<int> _colors;
  bool _submitted = false;
  bool _showAmountKeypad = false;

  @override
  // Helper method `didChangeDependencies`: handles user action or computes derived UI state.
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_colorValue == null) {
      final primary = Theme.of(context).colorScheme.primary.toARGB32();
      _colors = [
        primary,
        kAssetsColorValue,
        kSuccessColorValue,
        kDangerColorValue,
        kWarningColorValue,
        0xFF00838F,
        0xFF6A1B9A,
        0xFF37474F,
      ];
      _colorValue = widget.existing?.colorValue ?? primary;
    }
  }

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? widget.initialName);
    _amountCtrl = TextEditingController(
        text: e != null
            ? e.targetAmount.toStringAsFixed(2).replaceAll('.00', '')
            : (widget.initialTargetAmount != null &&
                    widget.initialTargetAmount! > 0
                ? widget.initialTargetAmount!
                    .toStringAsFixed(2)
                    .replaceAll('.00', '')
                : ''));
    _dateCtrl = TextEditingController(
        text: e?.targetDate != null
            ? DateFormat('yyyy-MM-dd', 'en_US').format(e!.targetDate!)
            : '');
    _monthlyCtrl = TextEditingController(
        text: e?.monthlyTarget != null && e!.monthlyTarget! > 0
            ? e.monthlyTarget!.toStringAsFixed(2).replaceAll('.00', '')
            : '');
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _dateCtrl.dispose();
    _monthlyCtrl.dispose();
    super.dispose();
  }

  // Helper method `_save`: handles user action or computes derived UI state.
  Future<void> _save() async {
    setState(() => _submitted = true);
    final name = _nameCtrl.text.trim();
    final amount = parseAmountText(_amountCtrl.text.replaceAll(',', '')) ?? 0.0;
    if (name.isEmpty || amount <= 0) return;

    final app = context.read<AppProvider>();
    final isNew = widget.existing == null;
    final linkedWishlistItemId =
        widget.existing?.wishlistItemId ?? widget.wishlistItemId;

    final goal = SavingsGoal(
      id: widget.existing?.id ?? app.newId(),
      name: name,
      targetAmount: amount,
      currentAmount: widget.existing?.currentAmount ?? 0.0,
      currency: widget.existing?.currency ?? app.settings.currency,
      targetDate: _dateCtrl.text.trim().isEmpty
          ? null
          : DateTime.tryParse(_dateCtrl.text.trim()),
      monthlyTarget: (parseAmountText(_monthlyCtrl.text.replaceAll(',', '').trim()) ??
              0) >
          0
          ? parseAmountText(_monthlyCtrl.text)!
          : null,
      colorValue: _colorValue!,
      isCompleted: widget.existing?.isCompleted ?? false,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
      completedAt: widget.existing?.completedAt,
      wishlistItemId: linkedWishlistItemId,
    );

    if (isNew) {
      if (linkedWishlistItemId != null) {
        final w = app.wishlist
            .where((item) => item.id == linkedWishlistItemId)
            .firstOrNull;
        if (w != null) {
          await app.createGoalForWishlist(w, goal);
        } else {
          await app.addSavingsGoal(goal);
        }
      } else {
        await app.addSavingsGoal(goal);
      }
    } else {
      await app.updateSavingsGoal(goal);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = widget.existing == null;
    final app = context.watch<AppProvider>();
    final localeName = Localizations.localeOf(context).languageCode;
    final linkedId = widget.wishlistItemId ?? widget.existing?.wishlistItemId;
    final linkedName = widget.initialName ?? widget.existing?.name ?? '';
    final kbOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final showPad = _showAmountKeypad && !kbOpen;
    final amount =
        parseAmountText(_amountCtrl.text.replaceAll(',', '')) ?? 0.0;
    final amountBad = _submitted && amount <= 0;
    final target = DateTime.tryParse(_dateCtrl.text.trim());

    return EntryCard(
      title: isNew ? l10n.savings_newGoal : l10n.savings_editGoal,
      hero: EntryAmountHero(
        controller: _amountCtrl,
        currencyLabel: emberCurrencyLabel(
            widget.existing?.currency ?? app.settings.currency, localeName),
        eyebrow: l10n.savings_targetAmount,
        accent: Ember.income,
        dotColor: Ember.income,
        onTapAmount: () {
          FocusScope.of(context).unfocus();
          setState(() => _showAmountKeypad = true);
        },
        errorText: amountBad ? l10n.error_required : null,
      ),
      rows: [
        EntryTextRow(
          icon: Icons.stars_rounded,
          label: l10n.savings_goalName,
          controller: _nameCtrl,
          hint: l10n.savings_goalNameHint,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryChoiceRow(
          icon: Icons.date_range_outlined,
          label: l10n.savings_targetDateOptional,
          value: target == null
              ? null
              : AppDate('d MMM yyyy', localeName).format(target),
          placeholder: l10n.savings_selectDate,
          accent: Ember.income,
          onTap: () async {
            final initial = target ?? DateTime.now();
            final res = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 36500)),
            );
            if (res != null) {
              setState(() {
                _dateCtrl.text = DateFormat('yyyy-MM-dd', 'en_US').format(res);
              });
            }
          },
          trailing: target == null
              ? null
              : IconButton(
                  key: const Key('goalDateClear'),
                  icon: const Icon(Icons.clear, size: 18, color: Ember.muted),
                  onPressed: () => setState(() => _dateCtrl.clear()),
                ),
        ),
        EntryTextRow(
          icon: Icons.savings_outlined,
          label: l10n.savings_monthlyTargetOptional,
          controller: _monthlyCtrl,
          hint: l10n.savings_monthlyTargetHint,
          accent: Ember.income,
          onChanged: (_) => setState(() {}),
        ),
      ],
      extras: [
        if (linkedId != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Ember.tint(Ember.income, 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Ember.tint(Ember.income, 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, size: 16, color: Ember.income),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.savings_linkedWishlist(linkedName),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Ember.income,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        // The goal's own colour, as the same swatches the category form uses.
        Text(
          l10n.categories_color,
          style: const TextStyle(
              color: Ember.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _colors.map((c) {
            final color = Color(c);
            final sel = _colorValue == c;
            return GestureDetector(
              onTap: () {
                AppHaptics.tap(context, HapticStrength.selection);
                setState(() => _colorValue = c);
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: sel ? Border.all(color: Ember.text, width: 3) : null,
                ),
                child: sel
                    ? Icon(Icons.check,
                        size: 18,
                        color: color.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white)
                    : null,
              ),
            );
          }).toList(),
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
      saveLabel: l10n.savings_saveGoal,
      saveKey: const Key('goalSave'),
      saveColor: Ember.saveIncome,
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _save();
      },
    );
  }
}
