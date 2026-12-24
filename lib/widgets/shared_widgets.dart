// lib/widgets/shared_widgets.dart
import 'package:flutter/material.dart';
import '../utils/category_icon_catalog.dart'
    show kExtraCategoryIcons, suggestCategoryIconIndex;
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';
import '../screens/certificate_detail_screen.dart';
import '../screens/certificates_screen.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'motion.dart';

// ── Empty state ───────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? subMessage;

  /// What to do about the emptiness, when there is something to do. An empty
  /// state that only explains itself leaves the next step to guesswork.
  final Widget? action;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.message,
      this.subMessage,
      this.action});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final still = MediaQuery.of(context).disableAnimations;
    return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0.6, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutBack,
        builder: (_, t, child) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: t, child: child),
        ),
        child: Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cs.primary.withValues(alpha: 0.07),
          ),
          child: Icon(icon, size: 52, color: cs.onSurface.withValues(alpha: 0.28)),
        ),
      ),
      const SizedBox(height: 16),
      // One empty state everywhere: centred, wrapped, and never wider than the
      // screen it is drawn on.
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withValues(alpha: 0.5))),
            if (subMessage != null) ...[
              const SizedBox(height: 6),
              Text(subMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.35))),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    ]));
  }
}

// ── Section header ────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 0, 6),
        child: Text(title.toUpperCase(),
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.5))),
      );
}

// ── Category dot ──────────────────────────────────────────────────────────────
class CategoryDot extends StatelessWidget {
  final AppCategory? category;
  final double size;

  /// Draws the Ember edge: a deeper tint and a hairline of the category's own
  /// colour, so a column of wells reads as one set of tiles on the near-black
  /// ground rather than as flat dots.
  final bool ember;
  const CategoryDot(
      {super.key, required this.category, this.size = 44, this.ember = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = category != null ? Color(category!.colorValue) : cs.primary;
    // iconCodePoint actually stores a 1-based index into kCategoryIconOptions.
    // 0 means "auto" (use name heuristic). This avoids non-constant IconData()
    // calls that break Flutter's icon tree-shaking in release builds.
    final IconData icon;
    final storedIndex = category?.iconCodePoint ?? 0;
    if (storedIndex > 0 && storedIndex <= kCategoryIconOptions.length) {
      icon = kCategoryIconOptions[storedIndex - 1].icon; // const IconData ✓
    } else {
      final app = Provider.of<AppProvider?>(context);
      final parentName = category?.parentId == null
          ? null
          : app?.categories
              .where((c) => c.id == category!.parentId)
              .firstOrNull
              ?.name;
      final auto = suggestCategoryIconIndex(category?.name ?? '',
          parentName: parentName, type: category?.type ?? 'expense');
      icon = auto > 0
          ? kCategoryIconOptions[auto - 1].icon
          : _catIcon(category?.name ?? '');
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: ember ? 0.16 : 0.15),
        borderRadius: BorderRadius.circular(ember ? size * 0.3 : size / 4),
        border: ember
            ? Border.all(color: color.withValues(alpha: 0.3))
            : null,
      ),
      child: Icon(icon, color: color, size: size * 0.48),
    );
  }

  IconData _catIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('transfer')) return Icons.swap_horiz_rounded;
    if (n.contains('grocer')) return Icons.local_grocery_store_outlined;
    if (n.contains('coffee') || n.contains('tea') || n.contains('cafe')) {
      return Icons.local_cafe_outlined;
    }
    if (n.contains('delivery') || n.contains('snack') || n.contains('fast')) {
      return Icons.fastfood_outlined;
    }
    if (n.contains('food') || n.contains('dining') || n.contains('restaur')) {
      return Icons.restaurant_outlined;
    }
    if (n.contains('fuel') || n.contains('petrol') || n.contains('gas')) {
      return Icons.local_gas_station_outlined;
    }
    if (n.contains('parking')) return Icons.local_parking_outlined;
    if (n.contains('maint') || n.contains('repair'))
      return Icons.build_outlined;
    if (n.contains('taxi') || n.contains('ride'))
      return Icons.local_taxi_outlined;
    if (n.contains('public') || n.contains('bus') || n.contains('train')) {
      return Icons.directions_bus_outlined;
    }
    if (n.contains('transport') || n.contains('car') || n.contains('vehicle')) {
      return Icons.directions_car_outlined;
    }
    if (n.contains('cloth')) return Icons.checkroom_outlined;
    if (n.contains('electron') || n.contains('tech'))
      return Icons.devices_outlined;
    if (n.contains('home') ||
        n.contains('rent') ||
        n.contains('furnit') ||
        n.contains('housing')) {
      return Icons.home_outlined;
    }
    if (n.contains('shop')) return Icons.shopping_bag_outlined;
    if (n.contains('internet') || n.contains('wifi'))
      return Icons.wifi_outlined;
    if (n.contains('elec')) return Icons.electrical_services_outlined;
    if (n.contains('water')) return Icons.water_drop_outlined;
    if (n.contains('phone') || n.contains('mobile'))
      return Icons.phone_android_outlined;
    if (n.contains('bill') || n.contains('util') || n.contains('emi')) {
      return Icons.receipt_outlined;
    }
    if (n.contains('health') ||
        n.contains('med') ||
        n.contains('doctor') ||
        n.contains('docter')) {
      return Icons.favorite_outline;
    }
    if (n.contains('game')) return Icons.sports_esports_outlined;
    if (n.contains('sport')) return Icons.sports_soccer_outlined;
    if (n.contains('entertain') ||
        n.contains('movie') ||
        n.contains('leisure')) {
      return Icons.movie_outlined;
    }
    if (n.contains('baby') || n.contains('child'))
      return Icons.child_care_outlined;
    if (n.contains('salon') ||
        n.contains('cosmetic') ||
        n.contains('personal')) {
      return Icons.spa_outlined;
    }
    if (n.contains('subscrip')) return Icons.subscriptions_outlined;
    if (n.contains('edu')) return Icons.school_outlined;
    if (n.contains('salary') || n.contains('wage')) return Icons.work_outline;
    if (n.contains('freelance')) return Icons.laptop_outlined;
    if (n.contains('invest')) return Icons.trending_up_outlined;
    if (n.contains('gift')) return Icons.card_giftcard_outlined;
    if (n.contains('business')) return Icons.business_outlined;
    return Icons.label_outline_rounded;
  }
}

// ── Account type icon ─────────────────────────────────────────────────────────
class AccountTypeIcon extends StatelessWidget {
  final String type;
  final double size;
  final Color? color;
  const AccountTypeIcon(
      {super.key, required this.type, this.size = 22, this.color});

  @override
  Widget build(BuildContext context) => Icon(_icon(),
      size: size, color: color ?? Theme.of(context).colorScheme.primary);

  IconData _icon() {
    switch (type) {
      case 'cash':
        return Icons.payments_outlined;
      case 'savings':
        return Icons.savings_outlined;
      case 'credit':
        return Icons.credit_card_outlined;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'gold':
        return Icons.diamond_outlined;
      default:
        return Icons.account_balance_outlined;
    }
  }
}

// ── Linear progress ───────────────────────────────────────────────────────────
class LinearProgressCard extends StatelessWidget {
  final double value;
  final Color color;
  const LinearProgressCard(
      {super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        // Fills in on first show and glides when the value changes.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(
            value: v,
            minHeight: 6,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
        ),
      );
}

// ── Delete confirm ────────────────────────────────────────────────────────────
Future<bool> showDeleteConfirm(BuildContext context, String name,
    {Widget? detail}) async {
  AppHaptics.tap(context, HapticStrength.medium);
  final l10n = AppLocalizations.of(context)!;
  final cs = Theme.of(context).colorScheme;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: cs.error.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.delete_outline_rounded, color: cs.error, size: 26),
      ),
      title: Text(l10n.shared_widgets_delete, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.shared_widgets_deleteConfirm(name),
            textAlign: TextAlign.center,
          ),
          // What is being deleted, drawn rather than spelled: a pair of
          // accounts joined by an arrow inside a sentence is one bidi puzzle,
          // and this tab already knows which way the arrow points.
          if (detail != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(child: detail),
            ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  side: BorderSide(
                      color: cs.outlineVariant.withValues(alpha: 0.6)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.shared_widgets_cancel),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.error,
                  foregroundColor: cs.onError,
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.shared_widgets_delete_),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return ok == true;
}

// ── Account picker (vertical grouped list) ───────────────────────────────────
/// Child accounts hang under a parent: a paylater account with a saved linked
/// account (Fawry+ linked to Fawry), else one of the same brand by name:
/// "Fawry+" is the credit card of "Fawry", so it is not a separate peer card.
Map<String, List<Account>> accountChildrenByParent(List<Account> accounts) {
  final out = <String, List<Account>>{};
  for (final a in accounts) {
    // A saved link wins: a paylater account linked to an account in the edit
    // form hangs under it (stored in linkedAccountId, no extra schema).
    final linkId = a.linkedAccountId;
    if (a.isPaylater && linkId != null && linkId.isNotEmpty) {
      final saved = accounts.where((p) => p.id == linkId && p.id != a.id);
      if (saved.isNotEmpty) {
        out.putIfAbsent(saved.first.id, () => []).add(a);
        continue;
      }
    }
    final n = a.name.trim();
    if (!n.endsWith('+') || n.length < 2) continue;
    final base = n.substring(0, n.length - 1).trim().toLowerCase();
    final parent = accounts
        .where((p) => p.id != a.id && p.name.trim().toLowerCase() == base);
    if (parent.isEmpty) continue;
    out.putIfAbsent(parent.first.id, () => []).add(a);
  }
  return out;
}

class AccountCardPicker extends StatelessWidget {
  final List<Account> accounts;
  final String? selectedId;
  final String? disabledId;
  final bool allowNone;
  final bool inlineNone;
  final bool excludePaylater;
  final void Function(String?) onSelected;

  const AccountCardPicker({
    super.key,
    required this.accounts,
    required this.selectedId,
    this.disabledId,
    this.allowNone = false,
    this.inlineNone = false,
    this.excludePaylater = false,
    required this.onSelected,
  });

  /// Which of the four groups an account falls into, as a stable key. What the
  /// header says is a translation; the key is only how a group is sorted and
  /// looked up, so it stays out of the screen's language.
  static String _group(Account a) {
    switch (a.type) {
      case 'wallet':
        return 'ewallets';
      case 'savings':
        return 'savings';
      case 'credit':
      case 'paylater':
        return 'cardsPaylater';
      default:
        return 'cashBank';
    }
  }

  static const _groupOrder = [
    'cashBank',
    'ewallets',
    'savings',
    'cardsPaylater'
  ];

  /// The header over a group, in the screen's language. These used to be the
  /// English words themselves, which is why an Arabic sheet had CASH & BANK
  /// written across it.
  ///
  /// A picker given its own label can be drawn outside a localization scope,
  /// which is how a few tests draw it, so the English word is the fallback
  /// rather than a null check.
  static String _groupLabel(String key, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'ewallets':
        return l10n?.payment_groupEwallets ?? 'E-wallets';
      case 'savings':
        return l10n?.payment_groupSavings ?? 'Savings';
      case 'cardsPaylater':
        return l10n?.payment_groupCardsPaylater ?? 'Cards & Paylater';
      default:
        return l10n?.payment_groupCashBank ?? 'Cash & Bank';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Arabic joins its letters: the spacing that makes the Latin capitals read
    // as a label pulls an Arabic word apart, so it is for the capitals only.
    final isArabic =
        Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    final usable = excludePaylater
        ? accounts.where((a) => !a.isPaylater).toList()
        : accounts;
    final children = accountChildrenByParent(usable);
    final childIds = {for (final l in children.values) ...l.map((a) => a.id)};
    final top = usable.where((a) => !childIds.contains(a.id)).toList();
    final groups = <String, List<Account>>{};
    for (final a in top) {
      groups.putIfAbsent(_group(a), () => []).add(a);
    }
    final order = _groupOrder.where(groups.containsKey).toList();
    final showHeaders = order.length > 1;

    Widget chip(Account? a, {required bool child, Key? key}) {
      final disabled = a != null && disabledId != null && a.id == disabledId;
      final sel = a == null ? selectedId == null : (!disabled && selectedId == a.id);
      final col = a == null
          ? cs.onSurface.withValues(alpha: 0.6)
          : Color(a.colorValue);
      final label = a == null
          ? (AppLocalizations.of(context)?.shared_widgets_none ?? 'None')
          : a.name;
      return Opacity(
        opacity: disabled ? 0.35 : 1,
        child: Material(
          key: key ??
              Key(a == null
                  ? 'acc_none'
                  : (child ? 'childAcc_${a.id}' : 'acc_${a.id}')),
          color: sel ? col.withValues(alpha: 0.18) : Colors.transparent,
          shape: StadiumBorder(
              side: BorderSide(
                  color: sel ? col : cs.outlineVariant.withValues(alpha: 0.5),
                  width: sel ? 1.6 : 1)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: disabled ? null : () => onSelected(a?.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (child)
                  Icon(Icons.subdirectory_arrow_right_rounded,
                      size: 14, color: cs.onSurface.withValues(alpha: 0.5)),
                Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
                const SizedBox(width: 7),
                Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w500)),
                if (sel) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.check_rounded, size: 15, color: col),
                ],
              ]),
            ),
          ),
        ),
      );
    }

    final blocks = <Widget>[];
    final noneInGroup = allowNone && inlineNone && order.length == 1;
    if (allowNone && !noneInGroup) {
      blocks.add(Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Wrap(children: [chip(null, child: false)]),
      ));
    }
    for (final g in order) {
      if (showHeaders) {
        final header = _groupLabel(g, context);
        blocks.add(Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 4),
          child: Text(isArabic ? header : header.toUpperCase(),
              style: TextStyle(
                  fontSize: 10,
                  letterSpacing: isArabic ? 0 : 0.8,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface.withValues(alpha: 0.45))),
        ));
      }
      blocks.add(Wrap(spacing: 8, runSpacing: 8, children: [
        if (noneInGroup) chip(null, child: false),
        for (final a in groups[g]!) ...[
          chip(a, child: false),
          for (final k in children[a.id] ?? const <Account>[])
            chip(k, child: true),
        ]
      ]));
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: blocks);
  }
}


// ── Category chip picker ──────────────────────────────────────────────────────
class CategoryChipPicker extends StatelessWidget {
  final List<AppCategory> categories;
  final String? selectedId;
  final void Function(String) onSelected;
  final bool showSubcategories;

  const CategoryChipPicker({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.showSubcategories = true,
  });

  Widget _buildChip(
    AppCategory cat,
    bool sel,
    AppLocalizations l10n, {
    String? labelOverride,
  }) {
    final color = Color(cat.colorValue);
    final label = labelOverride ?? AppProvider.localizeCategoryName(cat, l10n);
    return PressLift(
        borderRadius: BorderRadius.circular(20),
        shadowBlur: 8,
        child: GestureDetector(
      onTap: () => onSelected(cat.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: sel ? color : color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: sel ? color : color.withValues(alpha: 0.4),
              width: sel ? 2 : 1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                  color: sel ? Colors.white : color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: sel ? Colors.white : color)),
        ]),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = categories.where((c) => !c.isSystem).toList();
    final roots = visible.where((c) => !c.isSubcategory).toList();
    final selectedCat = visible.where((c) => c.id == selectedId).firstOrNull;
    final activeRootId = selectedCat == null
        ? null
        : (selectedCat.isSubcategory ? selectedCat.parentId : selectedCat.id);
    final activeRoot = roots.where((c) => c.id == activeRootId).firstOrNull;
    // One chip per name under a parent: a repeated sub-category name is a
    // duplicate row, so only one is listed (the selected one wins).
    final subs = <AppCategory>[];
    if (showSubcategories && activeRoot != null) {
      for (final c in visible.where((c) => c.parentId == activeRoot.id)) {
        final key = c.name.trim().toLowerCase();
        final at = subs.indexWhere((x) => x.name.trim().toLowerCase() == key);
        if (at < 0) {
          subs.add(c);
        } else if (c.id == selectedId) {
          subs[at] = c;
        }
      }
    }

    // If a category list only contains flat/orphan items, fall back to rendering visible.
    final topList = roots.isNotEmpty ? roots : visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: topList
              .map((cat) => _buildChip(cat, cat.id == activeRootId, l10n))
              .toList(),
        ),
        if (subs.isNotEmpty && activeRoot != null) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Color(activeRoot.colorValue).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border(
                left: BorderSide(
                  color: Color(activeRoot.colorValue).withValues(alpha: 0.55),
                  width: 3,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChip(
                    activeRoot,
                    selectedId == activeRoot.id,
                    l10n,
                    labelOverride:
                        '${l10n.transactions_all} ${AppProvider.localizeCategoryName(activeRoot, l10n)}',
                  ),
                  for (final sub in subs) ...[
                    const SizedBox(width: 6),
                    _buildChip(sub, selectedId == sub.id, l10n),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Category icon catalogue ───────────────────────────────────────────────────
//
// IMPORTANT: iconCodePoint in AppCategory stores a 1-BASED INDEX into this
// list (0 = auto / name-based heuristic). Never call IconData(variable, ...)
// at runtime — that breaks Flutter's release-mode icon tree-shaking.
// Always resolve via kCategoryIconOptions[index - 1].icon.

class CategoryIconOption {
  final IconData icon;
  final String label;
  final String group;
  final String keywords;
  const CategoryIconOption(this.icon, this.label,
      [this.group = '', this.keywords = '']);
}

const List<CategoryIconOption> kCategoryIconOptions = [
  // ── Finance ──────────────────────────────────────────────────────────
  CategoryIconOption(Icons.account_balance_outlined, 'Bank'),
  CategoryIconOption(Icons.payments_outlined, 'Cash'),
  CategoryIconOption(Icons.credit_card_outlined, 'Card'),
  CategoryIconOption(Icons.savings_outlined, 'Savings'),
  CategoryIconOption(Icons.trending_up_outlined, 'Investment'),
  CategoryIconOption(Icons.currency_exchange_rounded, 'Exchange'),
  CategoryIconOption(Icons.wallet_outlined, 'Wallet'),
  CategoryIconOption(Icons.monetization_on_outlined, 'Money'),
  CategoryIconOption(Icons.receipt_outlined, 'Receipt'),
  CategoryIconOption(Icons.receipt_long_outlined, 'Bill'),
  CategoryIconOption(Icons.attach_money_rounded, 'Dollar'),
  CategoryIconOption(Icons.card_giftcard_outlined, 'Gift'),
  // ── Food & Home ──────────────────────────────────────────────────────
  CategoryIconOption(Icons.restaurant_outlined, 'Food'),
  CategoryIconOption(Icons.local_cafe_outlined, 'Coffee'),
  CategoryIconOption(Icons.fastfood_outlined, 'Fast Food'),
  CategoryIconOption(Icons.local_grocery_store_outlined, 'Grocery'),
  CategoryIconOption(Icons.home_outlined, 'Home'),
  CategoryIconOption(Icons.house_outlined, 'House'),
  CategoryIconOption(Icons.electrical_services_outlined, 'Electricity'),
  CategoryIconOption(Icons.water_drop_outlined, 'Water'),
  CategoryIconOption(Icons.wifi_outlined, 'Internet'),
  CategoryIconOption(Icons.local_gas_station_outlined, 'Gas'),
  // ── Transport ─────────────────────────────────────────────────────────
  CategoryIconOption(Icons.directions_car_outlined, 'Car'),
  CategoryIconOption(Icons.directions_bus_outlined, 'Bus'),
  CategoryIconOption(Icons.flight_outlined, 'Flight'),
  CategoryIconOption(Icons.local_taxi_outlined, 'Taxi'),
  CategoryIconOption(Icons.pedal_bike_outlined, 'Bike'),
  CategoryIconOption(Icons.train_outlined, 'Train'),
  // ── Shopping ──────────────────────────────────────────────────────────
  CategoryIconOption(Icons.shopping_bag_outlined, 'Shopping'),
  CategoryIconOption(Icons.shopping_cart_outlined, 'Cart'),
  CategoryIconOption(Icons.checkroom_outlined, 'Clothes'),
  CategoryIconOption(Icons.devices_outlined, 'Electronics'),
  // ── Health ────────────────────────────────────────────────────────────
  CategoryIconOption(Icons.favorite_outline, 'Health'),
  CategoryIconOption(Icons.medical_services_outlined, 'Medical'),
  CategoryIconOption(Icons.local_hospital_outlined, 'Hospital'),
  CategoryIconOption(Icons.fitness_center_outlined, 'Gym'),
  CategoryIconOption(Icons.spa_outlined, 'Spa'),
  // ── Entertainment & Education ─────────────────────────────────────────
  CategoryIconOption(Icons.movie_outlined, 'Movie'),
  CategoryIconOption(Icons.sports_esports_outlined, 'Gaming'),
  CategoryIconOption(Icons.music_note_outlined, 'Music'),
  CategoryIconOption(Icons.book_outlined, 'Book'),
  CategoryIconOption(Icons.school_outlined, 'School'),
  CategoryIconOption(Icons.sports_soccer_outlined, 'Sports'),
  CategoryIconOption(Icons.travel_explore_outlined, 'Travel'),
  // ── Work & Business ───────────────────────────────────────────────────
  CategoryIconOption(Icons.work_outline, 'Work'),
  CategoryIconOption(Icons.business_outlined, 'Business'),
  CategoryIconOption(Icons.laptop_outlined, 'Laptop'),
  CategoryIconOption(Icons.people_outline, 'People'),
  CategoryIconOption(Icons.handshake_outlined, 'Handshake'),
  // ── Misc ──────────────────────────────────────────────────────────────
  CategoryIconOption(Icons.label_outline_rounded, 'Label'),
  CategoryIconOption(Icons.star_outline_rounded, 'Star'),
  CategoryIconOption(Icons.emoji_events_outlined, 'Trophy'),
  CategoryIconOption(Icons.category_outlined, 'Category'),
  CategoryIconOption(Icons.pets_outlined, 'Pets'),
  CategoryIconOption(Icons.child_care_outlined, 'Child'),
  CategoryIconOption(Icons.phone_outlined, 'Phone'),
  CategoryIconOption(Icons.subscriptions_outlined, 'Subscription'),
  ...kExtraCategoryIcons,
];

// ── Searchable currency dialog ────────────────────────────────────────────────
Future<String?> showCurrencyPicker(BuildContext context,
    {String? current}) async {
  final ctrl = TextEditingController();
  final l10n = AppLocalizations.of(context)!;
  String query = '';
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(l10n.shared_widgets_selectCurrency),
        contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: ctrl,
              autofocus: false,
              decoration: InputDecoration(
                  hintText: l10n.shared_widgets_searchByCode,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true),
              onChanged: (v) => setS(() => query = v.toLowerCase()),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 340,
              child: ListView(
                children: kCurrencies
                    .where((c) =>
                        query.isEmpty ||
                        c.code.toLowerCase().contains(query) ||
                        c.name.toLowerCase().contains(query) ||
                        (c.nameAr ?? '').contains(query))
                    .map((cur) => PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                          dense: true,
                          leading: Text(cur.symbol,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          title: Text(
                              '${cur.code} — ${cur.displayName(arabic: Numerals.arabicIndic)}'),
                          selected: current == cur.code,
                          selectedColor: Theme.of(ctx).colorScheme.primary,
                          onTap: () => Navigator.pop(ctx, cur.code),
                        )))
                    .toList(),
              ),
            ),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.shared_widgets_cancel)),
        ],
      ),
    ),
  );
  ctrl.dispose();
  return result;
}

// ── Expandable FAB ────────────────────────────────────────────────────────────

class ExpandableFabItem {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const ExpandableFabItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class ExpandableFab extends StatefulWidget {
  final String label;
  final VoidCallback? onIncome;
  final VoidCallback? onExpense;
  final VoidCallback? onTransfer;
  final List<ExpandableFabItem>? items;
  final Color? color;
  final CrossAxisAlignment alignment;

  const ExpandableFab({
    super.key,
    required this.label,
    this.onIncome,
    this.onExpense,
    this.onTransfer,
    this.items,
    this.color,
    this.alignment = CrossAxisAlignment.end,
  });

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      value: _open ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 180),
      vsync: this,
    );
  }

  Animation<double> _animationForIndex(int index, int count) {
    if (count <= 1) return _controller;
    final start = (index / (count + 1)).clamp(0.0, 0.5);
    final end = ((index + 2) / (count + 1)).clamp(0.5, 1.0);
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: Curves.fastOutSlowIn),
      reverseCurve: Interval(start, end, curve: Curves.easeOutQuad),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTabChange() {
    if (_open && mounted) {
      _toggle(haptic: false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = context.read<AppProvider>();
    app.tabIndexNotifier.removeListener(_onTabChange);
    app.tabIndexNotifier.addListener(_onTabChange);
  }

  void _toggle({bool haptic = true}) {
    if (haptic) AppHaptics.tap(context, HapticStrength.light);
    if (!mounted) return;
    setState(() {
      _open = !_open;
      if (_open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final primaryColor = widget.color ?? cs.primary;

    final List<ExpandableFabItem> actions = widget.items ??
        [
          if (widget.onTransfer != null)
            ExpandableFabItem(
              label: l10n.transfer_transfer,
              icon: Icons.swap_horiz_rounded,
              color: cs.primary,
              onTap: widget.onTransfer!,
            ),
          ExpandableFabItem(
            label: l10n.add_transaction_expense,
            icon: Icons.arrow_upward_rounded,
            color: kDangerColor,
            onTap: widget.onExpense ?? () {},
          ),
          ExpandableFabItem(
            label: l10n.add_transaction_income,
            icon: Icons.arrow_downward_rounded,
            color: kSuccessColor,
            onTap: widget.onIncome ?? () {},
          ),
        ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.alignment,
      children: [
        ...actions.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          final anim = _animationForIndex(idx, actions.length);
          return _buildAction(
            color: item.color,
            icon: item.icon,
            label: item.label,
            onTap: () {
              _toggle();
              item.onTap();
            },
            animation: anim,
            isDark: isDark,
          );
        }),
        Material(
          color: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _toggle,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  // A light sweep, not a reading direction: physical in both languages.
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primaryColor,
                    Color.lerp(
                        primaryColor, Colors.black, isDark ? 0.25 : 0.15)!,
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.25 : 0.4),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: isDark ? 0.45 : 0.35),
                    blurRadius: 18,
                    spreadRadius: 0,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _open ? 0.125 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 22),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAction({
    required Color color,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Animation<double> animation,
    required bool isDark,
  }) {
    final textDir = Directionality.of(context);
    final Alignment animAlignment = (widget.alignment == CrossAxisAlignment.end
            ? AlignmentDirectional.bottomEnd
            : (widget.alignment == CrossAxisAlignment.start
                ? AlignmentDirectional.bottomStart
                : AlignmentDirectional.bottomCenter))
        .resolve(textDir);

    return Align(
      alignment: widget.alignment == CrossAxisAlignment.end
          ? AlignmentDirectional.centerEnd
          : (widget.alignment == CrossAxisAlignment.start
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.center),
      child: SizeTransition(
        sizeFactor: animation,
        axis: Axis.vertical,
        alignment: animAlignment,
        child: FadeTransition(
          opacity: animation,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      // A light sweep, not a reading direction: physical in both languages.
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color,
                        Color.lerp(color, Colors.black, isDark ? 0.2 : 0.1)!,
                      ],
                    ),
                    border: Border.all(
                      color:
                          Colors.white.withValues(alpha: isDark ? 0.25 : 0.35),
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: isDark ? 0.4 : 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(icon, color: Colors.white, size: 19),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern fintech-styled dropdown form field with 16px rounded corners,
/// subtle outline border, theme-adaptive container fill, and rounded chevron.
class AppDropdownFormField<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? labelText;
  final String? hintText;
  final Widget? prefixIcon;
  final FormFieldValidator<T>? validator;
  final bool isExpanded;
  final EdgeInsetsGeometry? contentPadding;

  /// The fill under the field. Left null it takes the theme's container tone;
  /// a card whose other controls are the app's own dark surface passes that
  /// surface instead, so the picker does not read as the disabled one.
  final Color? fillColor;

  /// The colour the chosen value is written in. Left null it takes the theme's
  /// default, which is dark ink for the light container tone; a card that
  /// passes its own dark [fillColor] passes a light [textStyle] with it.
  final TextStyle? textStyle;

  const AppDropdownFormField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.validator,
    this.isExpanded = true,
    this.contentPadding,
    this.fillColor,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      isExpanded: isExpanded,
      style: textStyle == null
          ? null
          : (Theme.of(context).textTheme.titleMedium ?? const TextStyle())
              .merge(textStyle),
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: cs.onSurfaceVariant,
        size: 22,
      ),
      borderRadius: BorderRadius.circular(16),
      dropdownColor: popupSurfaceColor(cs),
      elevation: 6,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon,
        filled: true,
        fillColor: fillColor ??
            cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.45),
        contentPadding: contentPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: cs.primary,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}

/// Standalone fintech-styled rounded dropdown menu with 16px corner radius.
class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool isExpanded;
  final EdgeInsetsGeometry? padding;

  const AppDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isExpanded = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:
            cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.45),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isExpanded: isExpanded,
          isDense: true,
          borderRadius: BorderRadius.circular(16),
          dropdownColor: popupSurfaceColor(cs),
          elevation: 6,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: cs.onSurfaceVariant,
            size: 18,
          ),
        ),
      ),
    );
  }
}

// ── Reusable Modal Sheet Shell (D5.1) ─────────────────────────────────────────
/// Standardized bottom-sheet wrapper with keyboard-inset padding, optional drag
/// handle, and optional title header.
class SheetShell extends StatefulWidget {
  final String? title;
  final String? subtitle;
  final bool showHandle;
  final double maxHeightFactor;
  final List<Widget> children;

  /// Stays visible above the scrolling content: the figure a form is about,
  /// so the answer does not scroll away while the fields under it are filled
  /// in. The drag handle moves out of the scroll with it, or the sheet would
  /// open with the handle below the thing it pins.
  final Widget? pinnedTop;

  /// Stays visible below the scrolling content (e.g. an Apply button).
  final Widget? pinnedBottom;

  /// Long forms can hint at more content before the first scroll.
  final bool fadeAtRest;

  /// Whether the pinned strip is separated from the body by a hairline. A
  /// sheet that divides its body from its action wants it; the entry card,
  /// which is one continuous card, does not.
  final bool pinnedDivider;

  const SheetShell({
    super.key,
    this.pinnedTop,
    this.pinnedBottom,
    this.fadeAtRest = false,
    this.pinnedDivider = true,
    this.title,
    this.subtitle,
    this.showHandle = false,
    this.maxHeightFactor = 0.88,
    required this.children,
  });

  @override
  State<SheetShell> createState() => _SheetShellState();
}

class _SheetShellState extends State<SheetShell> {
  bool _showFade = false;

  void _updateFade(ScrollMetrics metrics) {
    final show =
        metrics.extentAfter > 4 && (widget.fadeAtRest || metrics.pixels > 4);
    if (show != _showFade) setState(() => _showFade = show);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = widget.title;
    final subtitle = widget.subtitle;
    final showHandle = widget.showHandle;
    final maxHeightFactor = widget.maxHeightFactor;
    final children = widget.children;
    final pinnedTop = widget.pinnedTop;
    final pinnedBottom = widget.pinnedBottom;
    // With something pinned above the scroll the handle has to sit above it
    // too, or the sheet opens handle-under-the-figure.
    final handleOutside = showHandle && pinnedTop != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    // The phone's own gesture bar, which is not part of viewInsets: a pinned
    // action drawn at 16 from the window edge sat on the bar.
    final systemInset = MediaQuery.viewPaddingOf(context).bottom;
    // The pane first: every sheet that draws through this shell sits on the
    // frosted surface, so a shell sheet and a hand-built one are the same
    // object on the same backdrop.
    return GlassPane(
      base: Ember.surface,
      child: Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: bottomInset + 16 + systemInset,
        start: 20,
        end: 20,
        top: showHandle ? 12 : 20,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (handleOutside) ...[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (pinnedTop != null) ...[
              pinnedTop,
              // Enough air that the first row does not butt against the line
              // under the pinned figure.
              const SizedBox(height: 18),
            ],
            Flexible(
                child: Stack(children: [
              NotificationListener<ScrollMetricsNotification>(
                onNotification: (n) {
                  if (n.depth == 0) _updateFade(n.metrics);
                  return false;
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.depth == 0) _updateFade(n.metrics);
                    return false;
                  },
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHandle && !handleOutside) ...[
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: cs.outlineVariant,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (title != null)
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.55),
                            ),
                          ),
                        if (title != null || subtitle != null)
                          const SizedBox(height: 12),
                        ...children,
                      ],
                    ),
                  ),
                ),
              ),
              // Fade only while there is more body below the viewport.
              if (pinnedBottom != null && _showFade)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: widget.fadeAtRest ? 56 : 40,
                  child: IgnorePointer(
                    key: const Key('sheetBottomFade'),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          // Ramp all the way to the bar: reaching full opacity
                          // half way leaves a wall the content disappears behind
                          // instead of a fade.
                          colors: [
                            cs.surface.withValues(alpha: 0),
                            cs.surface.withValues(alpha: 0.75),
                            cs.surface,
                          ],
                          stops: const [0.0, 0.7, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
            ])),
            if (pinnedBottom != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                        color: !widget.pinnedDivider || _showFade
                            ? const Color(0x00000000)
                            : cs.outlineVariant.withValues(alpha: 0.35)),
                  ),
                ),
                child: pinnedBottom,
              ),
          ],
        ),
      ),
      ),
    );
  }
}

// ── Reusable Status Badge Pill (D5.2) ─────────────────────────────────────────
/// Compact colored pill badge used for status indicators (e.g. Settled, Active,
/// Overdue) that adapts cleanly in both light and dark/AMOLED themes.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reusable Binary or Ternary Type Toggle Chips (D5.3) ───────────────────────
/// Animated two- or three-option toggle row (e.g. Expense/Income/Transfer or
/// Lent/Borrowed) with dark/AMOLED-safe unselected tinting.
class TypeToggleChips extends StatelessWidget {
  final String selectedValue;
  final String firstValue;
  final String firstLabel;
  final Color firstColor;
  final Color? firstLightTint;
  final String secondValue;
  final String secondLabel;
  final Color secondColor;
  final Color? secondLightTint;
  final String? thirdValue;
  final String? thirdLabel;
  final Color? thirdColor;
  final Color? thirdLightTint;
  final ValueChanged<String> onChanged;
  final double verticalPadding;

  const TypeToggleChips({
    super.key,
    required this.selectedValue,
    required this.firstValue,
    required this.firstLabel,
    this.firstColor = kDangerColor,
    this.firstLightTint,
    required this.secondValue,
    required this.secondLabel,
    this.secondColor = kSuccessColor,
    this.secondLightTint,
    this.thirdValue,
    this.thirdLabel,
    this.thirdColor,
    this.thirdLightTint,
    required this.onChanged,
    this.verticalPadding = 10,
  });

  Widget _buildOption({
    required BuildContext context,
    required bool isDark,
    required String value,
    required String label,
    required Color color,
    Color? lightTint,
  }) {
    final sel = selectedValue == value;
    final unselectedBg = isDark
        ? color.withValues(alpha: 0.15)
        : (lightTint ?? color.withValues(alpha: 0.12));

    return Expanded(
      child: PressLift(
        borderRadius: BorderRadius.circular(12),
        shadowBlur: 8,
        child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding:
              EdgeInsets.symmetric(vertical: verticalPadding, horizontal: 6),
          decoration: BoxDecoration(
            color: sel ? color : unselectedBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: sel ? Colors.white : color,
              ),
            ),
          ),
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        _buildOption(
          context: context,
          isDark: isDark,
          value: firstValue,
          label: firstLabel,
          color: firstColor,
          lightTint: firstLightTint,
        ),
        const SizedBox(width: 8),
        _buildOption(
          context: context,
          isDark: isDark,
          value: secondValue,
          label: secondLabel,
          color: secondColor,
          lightTint: secondLightTint,
        ),
        if (thirdValue != null && thirdLabel != null) ...[
          const SizedBox(width: 8),
          _buildOption(
            context: context,
            isDark: isDark,
            value: thirdValue!,
            label: thirdLabel!,
            color: thirdColor ?? cs.primary,
            lightTint: thirdLightTint,
          ),
        ],
      ],
    );
  }
}

// ── Shared Detail Stat Cell ───────────────────────────────────────────────────
class DetailStatCell extends StatelessWidget {
  final String label;
  final String value;
  const DetailStatCell(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ── Shared Certificate Transaction Dialog ────────────────────────────────────
// A transfer has no dialog of its own: it opens the same detail card as any
// other entry (widgets/transactions/transaction_detail_sheet.dart), so reading
// a transfer is never the same screen as deleting it.
Future<void> showCertificateTransactionDialog(
  BuildContext context,
  AppTransaction t,
) async {
  final l10n = AppLocalizations.of(context)!;
  final app = context.read<AppProvider>();
  final cert = t.certificateId != null
      ? app.certificates.where((c) => c.id == t.certificateId).firstOrNull
      : null;

  await showGlassDialog(
    context,
    builder: (ctx) => EmberTheme(
      child: Dialog(
        backgroundColor: Ember.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Ember.lineStrong),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const EmberIconWell(
                      icon: Icons.savings_outlined, color: Ember.income),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.transactions_certTitle,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.transactions_certBody,
                style: const TextStyle(
                  color: Ember.muted,
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Ember.surfaceAlt,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: Ember.lineStrong),
                        ),
                        child: Text(
                          l10n.common_close,
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: EmberSaveButton(
                      label: cert != null
                          ? l10n.transactions_viewCertificate
                          : l10n.transactions_openCertificates,
                      color: Ember.saveIncome,
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          ExpensyRoute(
                            builder: (_) => cert != null
                                ? CertificateDetailScreen(certificate: cert)
                                : const CertificatesScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<String?> showBackupPasswordDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final ctrl = TextEditingController();
  bool obscure = true;
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(l10n.backup_encryptedTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.backup_encryptedPrompt,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: obscure,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.backup_password,
                suffixIcon: IconButton(
                  icon: Icon(
                    obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setDialogState(() => obscure = !obscure),
                ),
              ),
              onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text(l10n.shared_widgets_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(l10n.backup_decryptContinue),
          ),
        ],
      ),
    ),
  );
  ctrl.dispose();
  return result;
}

/// Colour for a subcategory dot. Uses the subcategory's own colour; when it
/// just repeats the parent's, a shade of the parent is derived from its
/// position so siblings stay distinguishable without any setup.
Color subcategoryDotColor(AppCategory sub, AppCategory parent, int index) {
  if (sub.colorValue != parent.colorValue) return Color(sub.colorValue);
  final hsl = HSLColor.fromColor(Color(parent.colorValue));
  final shift = ((index % 5) - 2) * 0.09;
  return hsl
      .withLightness((hsl.lightness + shift).clamp(0.25, 0.75))
      .withHue((hsl.hue + (index % 5) * 6) % 360)
      .toColor();
}

/// Small filled dot used beside subcategory names.
class SubcategoryDot extends StatelessWidget {
  final Color color;
  final double size;
  const SubcategoryDot({super.key, required this.color, this.size = 10});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Small rounded tag tinted with [color]: used for the account and main
/// category tags on transaction rows.
class TintedPill extends StatelessWidget {
  final String label;
  final Color color;
  const TintedPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(maxWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.2 : 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      // A label that does not fit shrinks to fit instead of ending in an
      // ellipsis: on a money screen a cut string reads as missing
      // information, and the date a payment is due is information.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: dark ? Color.lerp(color, Colors.white, 0.35) : color,
          ),
        ),
      ),
    );
  }
}

/// The chip a payment carries when the app wrote it for a recurring plan.
///
/// The plan is on the record (`AppTransaction.recurringId`), so the row can
/// say so without the stored description carrying "(recurring)" after the
/// plan's own name. Ember coral, the colour the app gives to what repeats.
class RecurringTab extends StatelessWidget {
  const RecurringTab({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const ember = Color(0xFFFF6F5E);
    final fg = dark ? Color.lerp(ember, Colors.white, 0.35)! : ember;
    return Container(
      constraints: const BoxConstraints(maxWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: ember.withValues(alpha: dark ? 0.2 : 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.repeat_rounded, size: 10, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              AppLocalizations.of(context)!.main_recurring,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One account a payment was drawn from, with the colour that names it.
class BlendedAccount {
  final String name;
  final Color color;
  const BlendedAccount(this.name, this.color);
}

/// One small faded tab naming every account a payment was split across, with
/// their colours blended into the tab itself. The per-account amounts live in
/// the detail sheet, so a row that touched two accounts still reads at a glance
/// instead of turning into a row of numbers.
class AccountBlendPill extends StatelessWidget {
  final List<BlendedAccount> accounts;

  /// True for a transfer: the two names are its two ends, so they are joined
  /// by an arrow that follows the reading direction (right to left in Arabic)
  /// instead of the plus a split uses.
  final bool arrow;
  const AccountBlendPill({super.key, required this.accounts, this.arrow = false});

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final tint = dark ? 0.26 : 0.16;
    final colors = [for (final a in accounts) a.color.withValues(alpha: tint)];
    final ink = cs.onSurface.withValues(alpha: dark ? 0.75 : 0.65);
    final glyphInk = cs.onSurface.withValues(alpha: dark ? 0.6 : 0.5);
    final style = TextStyle(
        fontSize: 10.5, fontWeight: FontWeight.w600, color: ink);
    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        // The blend follows the names: the first account's colour sits under
        // the first name, which in Arabic is the one on the right.
        gradient: LinearGradient(
          begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
          end: rtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: colors.length == 1 ? [colors.first, colors.first] : colors,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: accounts.last.color.withValues(alpha: dark ? 0.35 : 0.22)),
      ),
      // The run is built as widgets in logical order - from, arrow, to - and
      // the ambient direction places them. Joining the names into one string
      // around an arrow character left them in left-to-right order in Arabic
      // while only the arrow mirrored, so the arrow pointed back at the account
      // the money came from.
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(arrow ? Icons.swap_horiz_rounded : Icons.call_split_rounded,
            size: 10, color: glyphInk),
        const SizedBox(width: 4),
        for (var i = 0; i < accounts.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              // A plain glyph with the direction chosen here, not a Material
              // arrow: those carry matchTextDirection and already mirror
              // themselves under RTL, so swapping them by hand as well mirrored
              // twice and the Arabic arrow pointed back at the account the
              // money came from.
              child: Text(arrow ? (rtl ? '\u2190' : '\u2192') : '+',
                  style: style),
            ),
          Flexible(
            child: Text(accounts[i].name,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
          ),
        ],
      ]),
    );
  }
}

/// One tab for a split of any kind - a bill's people or a category split -
/// carrying a gradient of the parts' colours and the single word for it. No
/// amounts and no names: those belong on the entry's own page, not the row.
class SplitBlendPill extends StatelessWidget {
  final List<Color> colors;
  final String label;
  const SplitBlendPill({super.key, required this.colors, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = dark ? 0.26 : 0.16;
    final parts = colors.isEmpty ? [Ember.muted] : colors;
    final blended = [for (final c in parts) c.withValues(alpha: tint)];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: blended.length == 1
              ? [blended.first, blended.first]
              : blended,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: parts.last.withValues(alpha: dark ? 0.35 : 0.22)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.call_split_rounded,
            size: 10,
            color: cs.onSurface.withValues(alpha: dark ? 0.6 : 0.5)),
        const SizedBox(width: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withValues(alpha: dark ? 0.75 : 0.65),
          ),
        ),
      ]),
    );
  }
}

/// A small coloured tab saying a fee is folded into this row. The amount stays
/// here; the detail sheet breaks it down.
class FeeTab extends StatelessWidget {
  final String label;

  /// The row variant: one line of the same size and colour, with the padding
  /// pulled in so it fits under the amount in a list row. Both rows use it, so
  /// a transfer's chip and a payment's chip are the same chip.
  final bool dense;

  const FeeTab({super.key, required this.label, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: dense ? 5 : 6, vertical: dense ? 0 : 1),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: dense ? 10 : 10.5,
              fontWeight: FontWeight.w700,
              color: cs.onErrorContainer)),
    );
  }
}

/// Account picker for a repayment/payment dialog plus a bare-icon "no
/// transaction" toggle with a "?" that explains it. When [noTransaction] is on
/// the picker is hidden: only the debt/loan/plan is updated, no account moves.
class PaymentAccountSelector extends StatelessWidget {
  final List<Account> accounts;
  final String? selectedId;
  final bool noTransaction;
  final bool excludePaylater;
  final void Function(String?) onAccount;
  final void Function(bool) onNoTransaction;
  /// Null means the app's own word for it, in the screen's language.
  final String? label;

  const PaymentAccountSelector({
    super.key,
    required this.accounts,
    required this.selectedId,
    required this.noTransaction,
    required this.onAccount,
    required this.onNoTransaction,
    this.excludePaylater = false,
    this.label,
  });

  static Future<void> showHelp(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.payment_noTransactionTitle),
          content: Text(l10n.payment_noTransactionBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.common_ok)),
          ],
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(
            child: Text(
                noTransaction
                    ? AppLocalizations.of(context)!.payment_noTransactionTitle
                    : (label ?? AppLocalizations.of(context)!.add_transaction_account),
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          IconButton(
            key: const Key('noTxToggle'),
            tooltip: 'No transaction',
            visualDensity: VisualDensity.compact,
            isSelected: noTransaction,
            icon: const Icon(Icons.block),
            selectedIcon: Icon(Icons.block, color: cs.primary),
            style: IconButton.styleFrom(
              backgroundColor: noTransaction
                  ? cs.primary.withValues(alpha: 0.18)
                  : null,
            ),
            onPressed: () => onNoTransaction(!noTransaction),
          ),
          IconButton(
            key: const Key('noTxHelp'),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.help_outline, size: 20),
            onPressed: () => showHelp(context),
          ),
        ]),
        if (!noTransaction)
          AccountCardPicker(
            accounts: accounts,
            selectedId: selectedId,
            excludePaylater: excludePaylater,
            onSelected: onAccount,
          ),
      ],
    );
  }
}
