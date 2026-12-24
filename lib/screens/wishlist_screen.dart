// note: Wishlist screen for tracking planned purchases, affordability indicators, priority filtering, and purchase conversion.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/wishlist_screen.dart
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../widgets/entry_card.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../widgets/savings_goal_sheet.dart';
import 'savings_goal_detail_screen.dart';
import '../utils/numerals.dart';

// ── class WishlistScreen ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for WishlistScreen.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    // Helper method `fmt`: handles user action or computes derived UI state.
    String fmt(double v) => formatAmount(v, app.settings.currency);

    // Render Scaffold layout container.
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wishlist_wishlist,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: app.wishlist.isEmpty
          ? EmptyState(
              icon: Icons.star_outline_rounded,
              message: l10n.wishlist_noItems,
              subMessage: l10n.wishlist_noItemsSub)
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 110),
              itemCount: app.wishlist.length,
              itemBuilder: (_, i) => FadeSlideIn(
                  index: i,
                  // A tap from the activity log names this item by id, and its
                  // row says "I am here" once.
                  child: FlashOnTarget(
                      kind: 'wishlist',
                      id: app.wishlist[i].id,
                      radius: 18,
                      child: _WishCard(item: app.wishlist[i], fmt: fmt))),
            ),
      floatingActionButton: FintechFab(
        tooltip: l10n.wishlist_addItem,
        color: const Color(0xFF7D5260),
        onPressed: () => openSheet(context),
      ),
    );
  }

  /// Opens the add/edit sheet. Public so the harness can reach the same form
  /// the add button opens.
  ///
  /// It opens on the glass surface like every other entry form: this was the
  /// last form still coming up as a plain Material sheet, with the page sharp
  /// behind it instead of blurred.
  static void openSheet(BuildContext ctx, {WishlistItem? existing}) async {
    final result = await showGlassSheet<(String, VoidCallback)>(
      ctx,
      builder: (_) => _WishSheet(existing: existing),
    );
    if (result != null && ctx.mounted) {
      final l10n = AppLocalizations.of(ctx)!;
      showAppSnackbar(
        ctx,
        l10n.common_itemDeleted(result.$1),
        onUndo: result.$2,
      );
    }
  }
}

// ── class _WishCard ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _WishCard.
class _WishCard extends StatelessWidget {
  final WishlistItem item;
  final String Function(double) fmt;
  const _WishCard({required this.item, required this.fmt});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final pColor = _priorityColor(item.priority);

    final goal = app.goalForWishlist(item);
    final hasGoal = goal != null;
    final isAchieved = hasGoal &&
        ((goal.currentAmount >= goal.targetAmount && goal.targetAmount > 0) ||
            goal.isCompleted);
    final progress = hasGoal && goal.targetAmount > 0
        ? (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0)
        : 0.0;
    final percent = (progress * 100).toInt();

    final showCelebrationBorder = isAchieved && !item.isPurchased;

    // Render Container layout container.
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: showCelebrationBorder
            ? kSuccessColor.withValues(alpha: isDark ? 0.12 : 0.08)
            : cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showCelebrationBorder
              ? kSuccessColor
              : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05)),
          width: showCelebrationBorder ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    if (item.isPurchased) {
                      app.updateWishlist(item.copyWith(isPurchased: false));
                    } else {
                      _showPurchaseDialog(context, item, fmt);
                    }
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: item.isPurchased
                          ? kSuccessColor.withValues(alpha: 0.15)
                          : (showCelebrationBorder
                              ? kSuccessColor.withValues(alpha: 0.15)
                              : cs.surfaceContainerHigh),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.isPurchased
                          ? Icons.check_circle_rounded
                          : (showCelebrationBorder
                              ? Icons.celebration_rounded
                              : Icons.circle_outlined),
                      color: item.isPurchased || showCelebrationBorder
                          ? kSuccessColor
                          : cs.onSurface.withValues(alpha: 0.35),
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          decoration: item.isPurchased
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: pColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              (item.priority == 'high'
                                      ? l10n.wishlist_priorityHigh
                                      : item.priority == 'low'
                                          ? l10n.wishlist_priorityLow
                                          : l10n.wishlist_priorityMedium)
                                  .toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: pColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          EmberMoney(
                
                            fmt(item.targetPrice),
                size: 12,
                weight: FontWeight.w700,
              ),
                        ],
                      ),
                      if (item.notes.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.notes,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: cs.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                      onPressed: () =>
                          WishlistScreen.openSheet(context, existing: item),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 18, color: cs.error),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 32, minHeight: 32),
                      onPressed: () async {
                        AppHaptics.tap(context, HapticStrength.medium);
                        if (!await showDeleteConfirm(context, item.name)) return;
                        if (!context.mounted) return;
                        final undo = await context
                            .read<AppProvider>()
                            .deleteWishlistWithUndo(item.id);
                        if (context.mounted) {
                          showAppSnackbar(
                              context, l10n.common_itemDeleted(item.name),
                              onUndo: undo);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            if (!item.isPurchased) ...[
              if (showCelebrationBorder) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: kSuccessColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.celebration_rounded,
                          size: 16, color: kSuccessColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.wishlist_goalAchieved,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: kSuccessColor,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: kSuccessColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () =>
                            _showPurchaseDialog(context, item, fmt),
                        icon:
                            const Icon(Icons.shopping_bag_outlined, size: 13),
                        label: Text(l10n.wishlist_buyNow,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],
              if (hasGoal) ...[
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    Navigator.push(
                      context,
                      ExpensyRoute(
                        builder: (_) => SavingsGoalDetailScreen(goal: goal),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.savings_outlined,
                                    size: 14, color: kSuccessColor),
                                const SizedBox(width: 5),
                                Text(
                                  l10n.wishlist_funded(
                                    Numerals.percent(percent),
                                    formatAmount(goal.currentAmount, goal.currency),
                                    formatAmount(goal.targetAmount, goal.currency),
                                  ),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        cs.onSurface.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                            Icon(Icons.chevron_right_rounded,
                                size: 16,
                                color: cs.onSurface.withValues(alpha: 0.4)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            color: isAchieved
                                ? kSuccessColor
                                : Color(goal.colorValue),
                            backgroundColor: (isAchieved
                                    ? kSuccessColor
                                    : Color(goal.colorValue))
                                .withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kSuccessColor,
                        side: const BorderSide(
                            color: kSuccessColor, width: 1.2),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        AppHaptics.tap(context, HapticStrength.light);
                        showGlassSheet(
      context,
                          builder: (_) => SavingsGoalSheet(
                            initialName: item.name,
                            initialTargetAmount: item.targetPrice,
                            wishlistItemId: item.id,
                          ),
                        );
                      },
                      icon: const Icon(Icons.savings_outlined, size: 14),
                      label: Text(
                        l10n.wishlist_fundThisItem,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  // Helper method `_priorityColor`: handles user action or computes derived UI state.
  Color _priorityColor(String p) {
    switch (p) {
      case 'high':
        return kDangerColor;
      case 'medium':
        return kWarningColor;
      default:
        return kSuccessColor;
    }
  }
}

// Helper method `_showPurchaseDialog`: handles user action or computes derived UI state.
void _showPurchaseDialog(
  BuildContext context,
  WishlistItem item,
  // Helper method `Function`: handles user action or computes derived UI state.
  String Function(double) fmt,
) {
  final app = context.read<AppProvider>();
  final l10n = AppLocalizations.of(context)!;
  final cs = Theme.of(context).colorScheme;

  final spendingAccounts = app.spendableAccounts;
  String? selectedAccountId = spendingAccounts.isNotEmpty
      ? (spendingAccounts
              .where((a) => a.type == 'bank' || a.type == 'cash')
              .firstOrNull
              ?.id ??
          spendingAccounts.first.id)
      : null;

  final expenseCategories =
      app.userCategories.where((c) => c.type == 'expense').toList();
  String? selectedCategoryId = expenseCategories.isNotEmpty
      ? (expenseCategories
              .where((c) => c.name.toLowerCase().contains('shop'))
              .firstOrNull
              ?.id ??
          expenseCategories.first.id)
      : null;

  final amountCtrl = TextEditingController(
      text: item.targetPrice > 0
          ? item.targetPrice.toStringAsFixed(2).replaceAll('.00', '')
          : '');
  bool showPurchaseKeypad = false;

  showDialog(
    context: context,
    builder: (dialogCtx) {
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          // Render AlertDialog layout container.
          return AlertDialog(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kSuccessColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shopping_bag_outlined,
                      color: kSuccessColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.wishlist_purchaseTitle,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.wishlist_purchasePrompt,
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (spendingAccounts.isNotEmpty) ...[
                    AppDropdownFormField<String>(
                      value: selectedAccountId,
                      labelText: l10n.recurring_account,
                      prefixIcon:
                          const Icon(Icons.account_balance_wallet_outlined),
                      items: spendingAccounts.map((a) {
                        return DropdownMenuItem(
                          value: a.id,
                          child: Text(
                            '${a.name} (${formatAmount(app.getPickerDisplayBalance(a), a.currency)})',
                            style: const TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedAccountId = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      readOnly: true,
                      showCursor: true,
                      onTap: () {
                        setDialogState(() => showPurchaseKeypad = true);
                      },
                      decoration: InputDecoration(
                        labelText: l10n.loans_amount,
                        prefixIcon: const Icon(Icons.attach_money_rounded),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        suffixIcon: showPurchaseKeypad
                            ? IconButton(
                                icon: const Icon(Icons.keyboard_hide_outlined),
                                onPressed: () => setDialogState(
                                    () => showPurchaseKeypad = false),
                              )
                            : null,
                      ),
                    ),
                    if (showPurchaseKeypad) ...[
                      const SizedBox(height: 8),
                      AppNumericKeypad(
                        compact: true,
                        controller: amountCtrl,
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (expenseCategories.isNotEmpty)
                      CategoryChipPicker(
                        categories: expenseCategories,
                        selectedId: selectedCategoryId,
                        onSelected: (val) {
                          setDialogState(() => selectedCategoryId = val);
                        },
                      ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(l10n.shared_widgets_cancel),
              ),
              TextButton(
                onPressed: () async {
                  AppHaptics.tap(context, HapticStrength.light);
                  Navigator.pop(dialogCtx);
                  await app.purchaseWishlistItem(item: item);
                  if (context.mounted) {
                    showAppSnackbar(
                        context, l10n.wishlist_itemPurchased(item.name));
                  }
                },
                child: Text(l10n.wishlist_markPurchasedOnly),
              ),
              if (spendingAccounts.isNotEmpty)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kSuccessColor,
                  ),
                  onPressed: () async {
                    AppHaptics.tap(context, HapticStrength.medium);
                    Navigator.pop(dialogCtx);
                    final amt =
                        ExpressionEvaluator.evaluate(amountCtrl.text) ??
                            item.targetPrice;
                    await app.purchaseWishlistItem(
                      item: item,
                      accountId: selectedAccountId,
                      categoryId: selectedCategoryId,
                      amount: amt,
                    );
                    if (context.mounted) {
                      showAppSnackbar(
                          context, l10n.wishlist_itemPurchased(item.name));
                    }
                  },
                  child: Text(l10n.wishlist_recordAndDeduct),
                ),
            ],
          );
        },
      );
    },
  );
}

// ── class _WishSheet ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _WishSheet.
class _WishSheet extends StatefulWidget {
  final WishlistItem? existing;
  const _WishSheet({this.existing});
  @override
  State<_WishSheet> createState() => _WishSheetState();
}

// ── class _WishSheetState ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _WishSheetState.
class _WishSheetState extends State<_WishSheet> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _priority = 'medium';
  bool _submitted = false;
  bool _showKeypad = false;

  bool get isEdit => widget.existing != null;

  @override
  // Initializes controllers and local state from widget parameters.
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _priceCtrl.text = e.targetPrice.toStringAsFixed(2);
      _notesCtrl.text = e.notes;
      _priority = e.priority;
    }
  }

  @override
  // Disposes controllers and listeners to prevent memory leaks.
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // Helper method `_submit`: handles user action or computes derived UI state.
  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameCtrl.text.trim().isEmpty) return;
    final priceText = _priceCtrl.text.trim();
    final price =
        priceText.isEmpty ? 0.0 : ExpressionEvaluator.evaluate(priceText);
    if (price == null || price < 0) return;
    final app = context.read<AppProvider>();
    if (isEdit) {
      await app.updateWishlist(widget.existing!.copyWith(
        name: _nameCtrl.text.trim(),
        targetPrice: price,
        priority: _priority,
        notes: _notesCtrl.text.trim(),
      ));
    } else {
      await app.addWishlist(WishlistItem(
        id: app.newId(),
        name: _nameCtrl.text.trim(),
        targetPrice: price,
        priority: _priority,
        notes: _notesCtrl.text.trim(),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final cur = app.settings.currency;
    final kbOpen = MediaQuery.viewInsetsOf(context).bottom > 100;
    final showPad = _showKeypad && !kbOpen;
    final typed = ExpressionEvaluator.evaluate(_priceCtrl.text) ?? 0;
    final priceBad = _submitted && typed <= 0;

    return EntryCard(
      title: isEdit ? l10n.wishlist_editItem : l10n.wishlist_addWishlistItem,
      titleAction: isEdit
          ? IconButton(
              key: const Key('wishDelete'),
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Ember.danger),
              onPressed: () async {
                AppHaptics.tap(context, HapticStrength.medium);
                final item = widget.existing!;
                if (!await showDeleteConfirm(context, item.name)) {
                  return;
                }
                if (!context.mounted) return;
                final navigator = Navigator.of(context);
                final undo =
                    await context.read<AppProvider>().deleteWishlistWithUndo(item.id);
                navigator.pop((item.name, undo));
              },
            )
          : null,
      hero: EntryAmountHero(
        controller: _priceCtrl,
        currencyLabel: emberCurrencyLabel(cur, localeName),
        eyebrow: l10n.wishlist_targetPrice,
        accent: Ember.accent,
        onTapAmount: () {
          FocusScope.of(context).unfocus();
          setState(() => _showKeypad = true);
        },
        errorText: priceBad ? l10n.error_required : null,
      ),
      rows: [
        EntryTextRow(
          icon: Icons.star_outline_rounded,
          label: l10n.wishlist_itemName,
          controller: _nameCtrl,
          hint: l10n.wishlist_itemName,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          icon: Icons.sticky_note_2_outlined,
          label: l10n.wishlist_notesOptional,
          controller: _notesCtrl,
          hint: l10n.wishlist_notesOptional,
          maxLines: 2,
          onChanged: (_) => setState(() {}),
        ),
      ],
      extras: [
        EntryPills(
          label: l10n.wishlist_priority,
          options: [
            for (final p in [
              ('low', l10n.wishlist_priorityLow, Ember.income),
              ('medium', l10n.wishlist_priorityMedium, Ember.warn),
              ('high', l10n.wishlist_priorityHigh, Ember.danger),
            ])
              EntryPillOption(
                label: p.$2,
                selected: _priority == p.$1,
                color: p.$3,
                onTap: () => setState(() => _priority = p.$1),
              ),
          ],
        ),
      ],
      keypad: showPad
          ? AppNumericKeypad(
              ember: true,
              compact: true,
              controller: _priceCtrl,
              onChanged: (_) => setState(() {}),
            )
          : null,
      saveLabel: isEdit ? l10n.wishlist_saveChanges : l10n.wishlist_addItem,
      saveKey: const Key('wishSave'),
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _submit();
      },
    );
  }
}
