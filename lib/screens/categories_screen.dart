// lib/screens/categories_screen.dart
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/category_icon_picker.dart';
import '../utils/category_icon_catalog.dart';
import 'transactions_screen.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/snackbar.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../widgets/entry_card.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/fintech_components.dart';
import '../utils/haptics.dart';
import '../widgets/motion.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  /// Deletes [cat], asking where its rows should go when it has any. A parent
  /// category and a subcategory follow one rule: nothing is deleted while
  /// rows are still filed on it, they are moved first. Deleting a subcategory
  /// used to skip the question entirely and leave its entries naming a
  /// category that was gone, so their spending fell out of the budget above
  /// them and the row lost its colour.
  static Future<void> _deleteFlow(BuildContext context, AppCategory cat) async {
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    // A system category cannot be deleted: it would come straight back on the
    // next load, and a delete that does not delete is worse than a refusal.
    if (cat.isSystem) {
      showAppSnackbar(context, l10n.categories_systemCannotDelete);
      return;
    }
    final usage = await app.categoryUsage(cat.id);
    if (!context.mounted) return;
    if (usage == 0) {
      final undo = await app.deleteCategoryWithUndo(cat.id);
      if (context.mounted) {
        showAppSnackbar(
            context,
            l10n.common_itemDeleted(
                AppProvider.localizeCategoryName(cat, l10n)),
            onUndo: undo);
      }
      return;
    }
    // Rows are filed here: the delete is a move, and the move is the normal
    // step rather than a refusal.
    final options = app.categories
        .where((c) => c.id != cat.id && c.type == cat.type && !c.isSubcategory)
        .toList();
    if (options.isEmpty) return;
    String chosen = options.first.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text(l10n.common_itemDeleted(
            AppProvider.localizeCategoryName(cat, l10n))),
        content: StatefulBuilder(
          builder: (ctx2, setSt) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.categories_moveRowsTo(usage)),
              const SizedBox(height: 8),
              for (final o in options)
                RadioListTile<String>(
                  dense: true,
                  value: o.id,
                  groupValue: chosen,
                  title: Text(AppProvider.localizeCategoryName(o, l10n)),
                  onChanged: (v) => setSt(() => chosen = v ?? chosen),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dlgCtx, false),
              child: Text(l10n.common_cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(dlgCtx, true),
              child: Text(l10n.common_move)),
        ],
      ),
    );
    if (ok != true) return;
    await app.deleteCategoryInto(cat.id, chosen);
    if (context.mounted) {
      showAppSnackbar(
          context,
          l10n.common_itemDeleted(
              AppProvider.localizeCategoryName(cat, l10n)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final expenses = app.rootCategoriesForType('expense');
    final incomes = app.rootCategoriesForType('income');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categories_categories,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 140),
        children: [
          SectionHeader(title: l10n.categories_expenseCategories),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: expenses.length,
            onReorderStart: (_) =>
                AppHaptics.tap(context, HapticStrength.heavy),
            onReorderItem: (oldIndex, newIndex) {
              AppHaptics.tap(context, HapticStrength.light);
              app.reorderCategories(oldIndex, newIndex, 'expense');
            },
            itemBuilder: (context, i) => Container(
              key: ValueKey(expenses[i].id),
              // A tap from the activity log names this category by id, and its
              // row says "I am here" once.
              child: FlashOnTarget(
                kind: 'category',
                id: expenses[i].id,
                radius: 14,
                child: _CatTile(
                  cat: expenses[i],
                  subcategories: app.subcategoriesOf(expenses[i].id),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(title: l10n.categories_incomeCategories),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: incomes.length,
            onReorderStart: (_) =>
                AppHaptics.tap(context, HapticStrength.heavy),
            onReorderItem: (oldIndex, newIndex) {
              AppHaptics.tap(context, HapticStrength.light);
              app.reorderCategories(oldIndex, newIndex, 'income');
            },
            itemBuilder: (context, i) => Container(
              key: ValueKey(incomes[i].id),
              // A tap from the activity log names this category by id, and its
              // row says "I am here" once.
              child: FlashOnTarget(
                kind: 'category',
                id: incomes[i].id,
                radius: 14,
                child: _CatTile(
                  cat: incomes[i],
                  subcategories: app.subcategoriesOf(incomes[i].id),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FintechFab(
        tooltip: l10n.categories_addCategory,
        onPressed: () => CategoriesScreen.openSheet(context),
      ),
    );
  }

  /// Opens the add/edit form. Public so the harness can reach the same form
  /// the add button opens.
  static void openSheet(
    BuildContext context, {
    AppCategory? existing,
    String? initialParentId,
    String? initialType,
  }) {
    showGlassSheet(
      context,
      builder: (_) => CategorySheet(
        existing: existing,
        initialParentId: initialParentId,
        initialType: initialType,
      ),
    );
  }
}

// ── Category tile ─────────────────────────────────────────────────────────────
class _CatTile extends StatelessWidget {
  final AppCategory cat;
  final List<AppCategory> subcategories;
  const _CatTile({required this.cat, this.subcategories = const []});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: isDark ? 0.35 : 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
      ),
      child: Column(
        children: [
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        // The row sits in a decorated box with a colour of its own, and a
        // ListTile paints its ink on the nearest Material: without this the
        // splash and the background are painted under the box and never seen.
        child: Material(
        type: MaterialType.transparency,
        child: ListTile(
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        TransactionsScreen(initialCategoryId: cat.id))),
            leading: CategoryDot(category: cat, size: 36),
            title: Text(AppProvider.localizeCategoryName(cat, l10n),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              subcategories.isEmpty
                  ? (cat.type == 'expense'
                      ? l10n.categories_expenseLabel
                      : l10n.categories_incomeLabel)
                  : '${cat.type == 'expense' ? l10n.categories_expenseLabel : l10n.categories_incomeLabel} · ${subcategories.length} ${l10n.categories_subcategories.toLowerCase()}',
              style: TextStyle(
                  fontSize: 11, color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: l10n.categories_addSubcategory,
                icon: Icon(Icons.add_circle_outline_rounded,
                    size: 18, color: cs.primary),
                onPressed: () => CategoriesScreen.openSheet(
                  context,
                  initialParentId: cat.id,
                  initialType: cat.type,
                ),
              ),
              IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: () =>
                      CategoriesScreen.openSheet(context, existing: cat)),
              IconButton(
                  icon: Icon(Icons.delete_outline_rounded,
                      size: 18, color: cs.error),
                  onPressed: () =>
                      CategoriesScreen._deleteFlow(context, cat)),
            ]),
          ))),
          if (subcategories.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 10, 10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: Color(cat.colorValue).withValues(alpha: 0.45),
                      width: 2,
                    ),
                  ),
                ),
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: Column(
                  children: subcategories
                      .map((sub) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => TransactionsScreen(
                                                initialCategoryId: sub.id))),
                                    child: Row(children: [
                                CategoryDot(category: sub, size: 26),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    AppProvider.localizeCategoryName(sub, l10n),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                    ]),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  onPressed: () => CategoriesScreen.openSheet(
                                    context,
                                    existing: sub,
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(Icons.delete_outline_rounded,
                                      size: 16, color: cs.error),
                                  onPressed: () =>
                                      CategoriesScreen._deleteFlow(context, sub),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Color palette ────────────────────────────────────────────────────────────
const List<int> _kCatColors = [
  // Purples & violets
  0xFF6750A4, 0xFF4527A0, 0xFF6A1B9A, 0xFF880E4F, 0xFF7D5260,
  // Blues
  kAssetsColorValue, 0xFF0D47A1, 0xFF283593, 0xFF0077B6, 0xFF006064,
  // Teals & cyans
  0xFF00695C, kCertificateColorValue, 0xFF00838F, 0xFF006874, 0xFF004D40,
  // Greens
  kSuccessColorValue, 0xFF1B5E20, 0xFF33691E, 0xFF558B2F, 0xFF827717,
  // Reds & pinks
  kDangerColorValue, 0xFFB71C1C, 0xFFAD1457, 0xFF9C4257, 0xFF7B1FA2,
  // Oranges & ambers
  kWarningColorValue, 0xFFBF360C, 0xFFD84315, 0xFFF57F17, 0xFFF9A825,
  // Browns & warm neutrals
  0xFF4E342E, 0xFF5D4037, 0xFF6D4C41, 0xFF795548, 0xFF8D6E63,
  // Slates & grays
  0xFF37474F, 0xFF455A64, 0xFF546E7A, 0xFF263238, 0xFF9E9E9E,
];

/// Opens the category add/edit sheet from anywhere (e.g. the Select Category
/// grid in Add Transaction). Returns when the sheet is closed.
void showCategoryEditorSheet(
  BuildContext context, {
  AppCategory? existing,
  String? initialParentId,
  String? initialType,
}) {
  CategoriesScreen.openSheet(
    context,
    existing: existing,
    initialParentId: initialParentId,
    initialType: initialType,
  );
}

// ── Sheet ─────────────────────────────────────────────────────────────────────
class CategorySheet extends StatefulWidget {
  final AppCategory? existing;
  final String? initialParentId;
  final String? initialType;
  const CategorySheet({
    this.existing,
    this.initialParentId,
    this.initialType,
  });
  @override
  State<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<CategorySheet> {
  final _nameCtrl = TextEditingController();
  final _nameArCtrl = TextEditingController();
  String _type = 'expense';
  String? _parentId;
  int _color = 0xFF6750A4;
  // Stores a 1-based index into kCategoryIconOptions.
  // 0 = auto (name-based heuristic). Never store a raw IconData.codePoint here
  // because reconstructing IconData at runtime breaks release tree-shaking.
  int _iconIndex = 1;
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _nameArCtrl.text = e.nameAr;
      _type = e.type;
      _parentId = e.parentId;
      _color = e.colorValue;
      _iconIndex = e.iconCodePoint; // field repurposed as 1-based index
    } else {
      if (widget.initialType != null) _type = widget.initialType!;
      if (widget.initialParentId != null) {
        _parentId = widget.initialParentId;
        final parent = context
            .read<AppProvider>()
            .categoryById(widget.initialParentId!);
        if (parent != null) {
          _type = parent.type;
          _color = parent.colorValue;
        }
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nameArCtrl.dispose();
    super.dispose();
  }

  /// Returns the icon to display for the current selection.
  /// Uses only compile-time-constant IconData values — tree-shaking safe.
  IconData get _previewIcon {
    if (_iconIndex > 0 && _iconIndex <= kCategoryIconOptions.length) {
      return kCategoryIconOptions[_iconIndex - 1].icon;
    }
    return Icons.label_outline_rounded; // safe fallback constant
  }

  IconData get _shownIcon {
    if (_iconIndex > 0 && _iconIndex <= kCategoryIconOptions.length) {
      return kCategoryIconOptions[_iconIndex - 1].icon;
    }
    final auto = suggestCategoryIconIndex(_nameCtrl.text, type: _type);
    return auto > 0
        ? kCategoryIconOptions[auto - 1].icon
        : Icons.label_outline_rounded;
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_nameCtrl.text.trim().isEmpty) return;
    final app = context.read<AppProvider>();
    if (isEdit) {
      final before = widget.existing!;
      await app.updateCategory(before.copyWith(
        name: _nameCtrl.text.trim(),
        nameAr: _nameArCtrl.text.trim(),
        colorValue: _color,
        iconCodePoint: _iconIndex, // 1-based index stored as iconCodePoint
        parentId: _parentId,
        clearParentId: _parentId == null,
      ));
      // Sub-categories inherit the parent's colour. A sub-category that was
      // given its own colour keeps it (override); only those still sharing
      // the old parent colour follow the change.
      if (before.parentId == null && before.colorValue != _color) {
        for (final sub in app.categories.where((c) =>
            c.parentId == before.id && c.colorValue == before.colorValue)) {
          await app.updateCategory(sub.copyWith(colorValue: _color));
        }
      }
    } else {
      await app.addCategory(AppCategory(
        id: app.newId(),
        name: _nameCtrl.text.trim(),
        nameAr: _nameArCtrl.text.trim(),
        type: _type,
        colorValue: _color,
        iconCodePoint: _iconIndex,
        parentId: _parentId,
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final colour = Color(_color);
    final parents = app.userCategories
        .where((c) => c.parentId == null && c.type == _type)
        .toList();
    final parent = _parentId == null ? null : app.categoryById(_parentId!);

    return EntryCard(
      title: isEdit
          ? l10n.categories_editCategory
          : l10n.categories_addCategory,
      // The category as it will read in a list: its icon and its name in its
      // own colour, so the two fields under it are being chosen against
      // something rather than in the abstract.
      titleAction: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colour.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(_previewIcon, color: colour, size: 20),
          if (_nameCtrl.text.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text(_nameCtrl.text,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colour,
                    fontSize: 13)),
          ],
        ]),
      ),
      rows: [
        EntryTextRow(
          rowKey: const Key('categoryName'),
          icon: Icons.label_outline_rounded,
          label: l10n.categories_categoryName,
          controller: _nameCtrl,
          hint: l10n.categories_categoryName,
          accent: colour,
          showRequiredError: _submitted,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          rowKey: const Key('categoryNameAr'),
          icon: Icons.translate_rounded,
          label: l10n.categories_nameArabic,
          controller: _nameArCtrl,
          hint: l10n.categories_nameArabicHint,
          accent: colour,
          onChanged: (_) => setState(() {}),
        ),
        EntryChoiceRow(
          icon: Icons.account_tree_outlined,
          label: l10n.categories_parentCategory,
          value: parent == null
              ? null
              : app.localizedCategoryName(parent, l10n),
          placeholder: l10n.categories_noneRoot,
          accent: colour,
          onTap: () async {
            final picked = await showEmberOptionSheet<String>(
              context,
              title: l10n.categories_parentCategory,
              selected: _parentId ?? '',
              options: [
                (l10n.categories_noneRoot, ''),
                for (final p in parents)
                  (app.localizedCategoryName(p, l10n), p.id),
              ],
            );
            if (picked == null) return;
            setState(() => _parentId = picked.isEmpty ? null : picked);
          },
        ),
        EntryChoiceRow(
          icon: Icons.emoji_emotions_outlined,
          label: l10n.categories_icon,
          value: (_iconIndex <= 0 || _iconIndex > kCategoryIconOptions.length)
              ? l10n.categories_autoBasedOnName
              : kCategoryIconOptions[_iconIndex - 1].label,
          placeholder: l10n.categories_autoBasedOnName,
          accent: colour,
          trailing: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colour.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_shownIcon, color: colour, size: 20),
          ),
          onTap: () async {
            final r = await showCategoryIconPicker(
              context,
              selected: _iconIndex,
              color: colour,
              name: _nameCtrl.text,
              type: _type,
              parentName: parent == null
                  ? null
                  : app.localizedCategoryName(parent, l10n),
            );
            if (r != null) setState(() => _iconIndex = r);
          },
        ),
      ],
      extras: [
        if (!isEdit) ...[
          // A category is either money out or money in, and it cannot become
          // the other once it exists.
          EntryPills(
            label: null,
            accent: colour,
            options: [
              EntryPillOption(
                label: l10n.categories_expense,
                selected: _type == 'expense',
                color: Ember.danger,
                onTap: () => setState(() {
                  _type = 'expense';
                  _parentId = null;
                }),
              ),
              EntryPillOption(
                label: l10n.categories_income,
                selected: _type == 'income',
                color: Ember.income,
                onTap: () => setState(() {
                  _type = 'income';
                  _parentId = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        // Its colour, as the same swatches the goal form uses.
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
          children: _kCatColors.map((col) {
            final sel = _color == col;
            return GestureDetector(
              onTap: () => setState(() => _color = col),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Color(col),
                  shape: BoxShape.circle,
                  border: sel ? Border.all(color: Ember.text, width: 3) : null,
                ),
                child: sel
                    ? Icon(Icons.check,
                        size: 18,
                        color: Color(col).computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
      saveLabel: isEdit
          ? l10n.categories_saveChanges
          : l10n.categories_addCategory,
      saveKey: const Key('categorySave'),
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _submit();
      },
    );
  }
}
