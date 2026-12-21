// lib/widgets/category_picker_sheets.dart
// Select Category / Select Subcategory bottom sheets: a 4-across grid of
// icon tiles. Picking a tile closes the sheet with that category's id; the
// trailing '+' tile adds a new (sub)category in place.
import 'package:flutter/material.dart';
import 'motion.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../screens/categories_screen.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../utils/haptics.dart';
import 'shared_widgets.dart';

class _GridTile extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _GridTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? cs.primary : Colors.transparent,
            width: 2,
          ),
          color: selected
              ? cs.primaryContainer.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          icon,
          const SizedBox(height: 6),
          // Flexible, so a long label takes the room that is left instead of
          // pushing the tile past its cell.
          Flexible(
            // Scale down rather than break: a long single word in a narrow
            // cell was splitting mid-word.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? cs.primary : cs.onSurface,
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Select Category: a grid of the parent categories, two to a row, with two
/// ways through the sheet at the top - Multiple, which gives each choice an
/// amount, and Pick 1, which picks a single category. A parent opens a screen
/// of its own for its subcategories.
Future<PickerPick?> showCategoryGridSheet(
  BuildContext context, {
  required String type,
  String? selectedId,
  String? actionLabel,
  double? splitTotal,
  Map<String, double>? initialSplit,
  String Function(double value)? splitFormat,
  String? splitCurrency,
}) {
  return showGlassSheet<PickerPick>(
    context,
    builder: (sheetCtx) => _EmberCategoryPicker(
      type: type,
      selectedId: selectedId,
      splitTotal: splitTotal,
      initialSplit: initialSplit,
      splitFormat: splitFormat,
      splitCurrency: splitCurrency,
    ),
  );
}

class _EmberCategoryPicker extends StatefulWidget {
  final String type;
  final String? selectedId;
  final double? splitTotal;
  final Map<String, double>? initialSplit;
  final String Function(double value)? splitFormat;
  final String? splitCurrency;
  const _EmberCategoryPicker({
    required this.type,
    this.selectedId,
    this.splitTotal,
    this.initialSplit,
    this.splitFormat,
    this.splitCurrency,
  });

  @override
  State<_EmberCategoryPicker> createState() => _EmberCategoryPickerState();
}

class _EmberCategoryPickerState extends State<_EmberCategoryPicker> {
  late bool _multiple;
  final Map<String, double> _picked = {};

  /// The parent whose subcategories are showing, or null for the grid. One
  /// sheet swaps its own content: the grid leaves, the parent's children take
  /// its place, and the back arrow brings the grid back. Pushing a second
  /// sheet on top of this one tore both of them down.
  AppCategory? _open;
  List<AppCategory> _openKids = const [];

  @override
  void initState() {
    super.initState();
    _multiple = widget.initialSplit != null && widget.initialSplit!.isNotEmpty;
    if (widget.initialSplit != null) {
      _picked.addAll(widget.initialSplit!);
    }
  }

  double get _total => widget.splitTotal ?? 0;
  double get _allocated => _picked.values.fold(0.0, (sum, v) => sum + v);
  double get _left => _total - _allocated;
  bool get _ready =>
      _picked.length >= 2 && _total > 0 && _left.abs() < 0.01;
  String _fmt(double v) =>
      (widget.splitFormat ?? (x) => x.toStringAsFixed(2))(v);

  Future<void> _choose(String id, String name) async {
    if (!_multiple) {
      Navigator.of(context).pop(PickerPick.id(id));
      return;
    }
    // The amount popup is where a choice gets its money.
    final amount = await showEmberAmountSheet(
      context,
      title: name,
      initial: _left > 0.005 ? _left : null,
      currency: widget.splitCurrency,
    );
    if (amount == null || amount <= 0 || !mounted) return;
    setState(() => _picked[id] = amount);
  }

  void _finish() {
    if (!_ready) return;
    AppHaptics.tap(context, HapticStrength.light);
    Navigator.of(context).pop(PickerPick.split(Map.of(_picked)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final all = app.userCategories.where((c) => c.type == widget.type).toList();
    final parents = all.where((c) => !c.isSubcategory).toList();
    String nameOf(AppCategory c) => AppProvider.localizeCategoryName(c, l10n);

    final open = _open;
    final openName = open == null ? '' : nameOf(open);

    return EmberPickerFrame(
      title: open == null
          ? l10n.add_transaction_selectCategory
          : '$openName · ${l10n.picker_subcategories}',
      searchHint: l10n.picker_search,
      itemCount: open == null ? all.length : _openKids.length,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (open != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 2, bottom: 6),
              child: GestureDetector(
                key: const Key('categoryBackToGrid'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.selection);
                  setState(() {
                    _open = null;
                    _openKids = const [];
                  });
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_back_rounded,
                        size: 16, color: Ember.accent),
                    const SizedBox(width: 6),
                    Text(
                      l10n.add_transaction_selectCategory,
                      style: const TextStyle(
                          color: Ember.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          pickerModeRow(
            context,
            l10n,
            multiple: _multiple,
            onMultiple: () => setState(() => _multiple = true),
            onSingle: () => setState(() => _multiple = false),
            canFinish: _ready,
            onDone: _finish,
          ),
          if (_multiple)
            pickerLeftLine(l10n, _fmt(_left < 0 ? -_left : _left),
                over: _left < -0.01)
          else if (_picked.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
              child: Text(
                l10n.picker_voidWarning,
                key: const Key('pickerVoidWarning'),
                style: const TextStyle(
                    color: Ember.accentSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: (context, query) {
        final q = query.toLowerCase();
        if (open != null) {
          final kids = _openKids
              .where((k) => nameOf(k).toLowerCase().contains(q))
              .toList();
          return ListView.separated(
            key: const Key('subcategoryList'),
            shrinkWrap: true,
            itemCount: kids.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, i) {
              final k = kids[i];
              final color = Color(k.colorValue);
              final own = _picked[k.id];
              return GestureDetector(
                key: Key('subcategoryRow_${k.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.selection);
                  _choose(k.id, nameOf(k));
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: own != null
                        ? Ember.tint(Ember.accent, 0.12)
                        : Ember.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: own != null ? Ember.accent : Ember.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(_iconOf(k), size: 15, color: color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          nameOf(k),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Ember.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (own != null)
                        Text(
                          _fmt(own),
                          style: const TextStyle(
                              color: Ember.accent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        }
        final shown = parents
            .where((p) => nameOf(p).toLowerCase().contains(q))
            .toList();
        return GridView.builder(
          key: const Key('categoryGrid'),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.5,
          ),
          itemCount: shown.length,
          itemBuilder: (_, i) {
            final p = shown[i];
            final kids = all.where((c) => c.parentId == p.id).toList();
            // A parent reads the total of what was chosen under it, so the
            // figure on the grid always matches the line above it.
            final own = _picked[p.id] ?? 0;
            final under = _picked.entries
                .where((e) => kids.any((k) => k.id == e.key))
                .fold<double>(0, (sum, e) => sum + e.value);
            final amount = (own + under) > 0 ? own + under : null;
            final color = Color(p.colorValue);
            return GestureDetector(
              key: Key('categoryTile_${p.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                AppHaptics.tap(context, HapticStrength.selection);
                if (kids.isEmpty) {
                  _choose(p.id, nameOf(p));
                } else {
                  setState(() {
                    _open = p;
                    _openKids = kids;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: amount != null
                      ? Ember.tint(Ember.accent, 0.12)
                      : Ember.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: amount != null ? Ember.accent : Ember.line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(_iconOf(p), size: 16, color: color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            nameOf(p),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Ember.text,
                                fontSize: 12.5,
                                height: 1.15,
                                fontWeight: FontWeight.w700),
                          ),
                          if (amount != null)
                            Text(
                              _fmt(amount),
                              style: const TextStyle(
                                  color: Ember.accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

IconData _iconOf(AppCategory? c) {
  final stored = c?.iconCodePoint ?? 0;
  if (stored > 0 && stored <= kCategoryIconOptions.length) {
    return kCategoryIconOptions[stored - 1].icon;
  }
  return Icons.sell_outlined;
}

/// Select Subcategory: 'None' (no subcategory), the children of [parent],
/// and a '+' tile to add one. Returns the picked child id, [parent]'s id for
/// None, or null when dismissed.
Future<String?> showSubcategoryGridSheet(
  BuildContext context, {
  required AppCategory parent,
  String? selectedId,
}) {
  return showModalBottomSheet<String>(
 sheetAnimationStyle: kSheetMotion,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetCtx) {
      final l10n = AppLocalizations.of(sheetCtx)!;
      final cs = Theme.of(sheetCtx).colorScheme;
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final app = ctx.watch<AppProvider>();
          final subs = app.subcategoriesOf(parent.id);
          return SheetShell(
            showHandle: true,
            title: l10n.add_transaction_selectSubcategory,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 0.82,
                ),
                itemCount: subs.length + 2,
                itemBuilder: (ctx, i) {
                  if (i == 0) {
                    return _GridTile(
                      icon: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(Icons.block_rounded,
                            color: cs.onSurface.withValues(alpha: 0.55),
                            size: 22),
                      ),
                      label: l10n.common_none,
                      selected: selectedId == null || selectedId == parent.id,
                      onTap: () {
                        AppHaptics.tap(ctx, HapticStrength.selection);
                        Navigator.pop(sheetCtx, parent.id);
                      },
                    );
                  }
                  if (i == subs.length + 1) {
                    return _GridTile(
                      icon: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(Icons.add_rounded,
                            color: cs.primary, size: 24),
                      ),
                      label: l10n.categories_addCategory,
                      selected: false,
                      onTap: () {
                        AppHaptics.tap(ctx, HapticStrength.light);
                        showCategoryEditorSheet(ctx,
                            initialParentId: parent.id);
                      },
                    );
                  }
                  final sub = subs[i - 1];
                  return _GridTile(
                    icon: CategoryDot(category: sub, size: 44),
                    label: app.categoryDisplayName(sub.id),
                    selected: sub.id == selectedId,
                    onTap: () {
                      AppHaptics.tap(ctx, HapticStrength.selection);
                      Navigator.pop(sheetCtx, sub.id);
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      );
    },
  );
}
