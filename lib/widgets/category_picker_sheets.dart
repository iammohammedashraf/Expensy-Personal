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

/// Select Category: the same sheet design as the account picker - a title, a
/// search once the list is long, a row per category in its own colour, and a
/// parent's children folded behind it. Returns the picked id, or a split he
/// built inside the sheet.
Future<PickerPick?> showCategoryGridSheet(
  BuildContext context, {
  required String type,
  String? selectedId,
  String? actionLabel,
  double? splitTotal,
  Map<String, double>? initialSplit,
  String Function(double value)? splitFormat,
}) {
  return showGlassSheet<PickerPick>(
    context,
    builder: (sheetCtx) => _EmberCategoryPicker(
      type: type,
      selectedId: selectedId,
      actionLabel: actionLabel,
      splitTotal: splitTotal,
      initialSplit: initialSplit,
      splitFormat: splitFormat,
    ),
  );
}

class _EmberCategoryPicker extends StatefulWidget {
  final String type;
  final String? selectedId;
  final String? actionLabel;
  final double? splitTotal;
  final Map<String, double>? initialSplit;
  final String Function(double value)? splitFormat;
  const _EmberCategoryPicker({
    required this.type,
    this.selectedId,
    this.actionLabel,
    this.splitTotal,
    this.initialSplit,
    this.splitFormat,
  });

  @override
  State<_EmberCategoryPicker> createState() => _EmberCategoryPickerState();
}

class _EmberCategoryPickerState extends State<_EmberCategoryPicker> {
  String? _openParent;

  // The split, built here: one amount per marked category, and the sheet
  // stays open until he is done with it.
  bool _split = false;
  final Map<String, TextEditingController> _amounts = {};

  @override
  void initState() {
    super.initState();
    // Open the branch the current selection lives in, so the sheet arrives
    // showing where he already is.
    final app = context.read<AppProvider>();
    final sel = widget.selectedId == null
        ? null
        : app.categoryById(widget.selectedId!);
    _openParent = sel == null ? null : (sel.isSubcategory ? sel.parentId : sel.id);
    final start = widget.initialSplit;
    if (start != null && start.isNotEmpty) {
      _split = true;
      start.forEach((id, value) {
        _amounts[id] = TextEditingController(text: emberAmountText(value));
      });
    }
  }

  @override
  void dispose() {
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _total => widget.splitTotal ?? 0;
  double get _allocated =>
      _amounts.values.fold(0.0, (sum, c) => sum + emberParseAmount(c.text));
  double get _left => _total - _allocated;
  /// A line counts only while it carries something: set it back to zero and
  /// the row stops being marked, instead of staying marked at nothing.
  bool _marked(String id) {
    final c = _amounts[id];
    return c != null && emberParseAmount(c.text) > 0;
  }

  int get _markedCount => _amounts.keys.where(_marked).length;

  bool get _ready =>
      _markedCount >= 2 && _total > 0 && _left.abs() < 0.01;
  String _fmt(double v) => (widget.splitFormat ?? (x) => x.toStringAsFixed(2))(v);

  void _toggleSplitRow(String id) {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() {
      final existing = _amounts.remove(id);
      if (existing != null) {
        existing.dispose();
        return;
      }
      final left = _left;
      if (left > 0.005) {
        // What is still unallocated goes to the line he just marked.
        _amounts[id] = TextEditingController(text: emberAmountText(left));
        return;
      }
      // Nothing left to hand out: the new line takes half of the biggest one,
      // so marking two gives an even split instead of a line at zero.
      var biggestValue = 0.0;
      TextEditingController? biggestCtrl;
      for (final ctrl in _amounts.values) {
        final v = emberParseAmount(ctrl.text);
        if (v > biggestValue) {
          biggestValue = v;
          biggestCtrl = ctrl;
        }
      }
      final half = biggestValue / 2;
      biggestCtrl?.text = emberAmountText(half);
      _amounts[id] = TextEditingController(text: emberAmountText(half));
    });
  }

  void _leaveSplit() {
    setState(() {
      for (final c in _amounts.values) {
        c.dispose();
      }
      _amounts.clear();
      _split = false;
    });
  }

  void _finishSplit() {
    if (!_ready) return;
    final out = <String, double>{};
    _amounts.forEach((id, c) => out[id] = emberParseAmount(c.text));
    AppHaptics.tap(context, HapticStrength.light);
    Navigator.of(context).pop(PickerPick.split(out));
  }

  Widget _amountField(String id, TextEditingController ctrl) {
    return SizedBox(
      width: 108,
      child: TextField(
        key: Key('splitAmount_$id'),
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.end,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(
            color: Ember.text, fontSize: 14, fontWeight: FontWeight.w700),
        cursorColor: Ember.accent,
        decoration: const InputDecoration(
          isDense: true,
          filled: false,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: '0',
          hintStyle: TextStyle(color: Ember.faint, fontSize: 13),
          contentPadding: EdgeInsets.symmetric(vertical: 4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final all = app.userCategories.where((c) => c.type == widget.type).toList();
    final parents = all.where((c) => !c.isSubcategory).toList();
    // The bare name: the nesting already says whose child it is, so a
    // "Home > Rent" label would say it twice.
    String nameOf(AppCategory c) => AppProvider.localizeCategoryName(c, l10n);

    return EmberPickerFrame(
      title: l10n.add_transaction_selectCategory,
      titleOverride: _split ? l10n.picker_splitCategories : null,
      searchHint: l10n.picker_search,
      itemCount: all.length,
      // In split mode the pill is gone: the footer carries the way back and
      // the way to finish, so the sheet has one row of controls, not two.
      actionLabel: _split ? null : widget.actionLabel,
      actionIcon: Icons.call_split_rounded,
      onAction:
          widget.actionLabel == null ? null : () => setState(() => _split = true),
      footer: _split
          ? splitSheetFooter(
              context, l10n, _left, _fmt, _ready, _finishSplit, _leaveSplit)
          : null,
      body: (context, query) {
        final q = query.toLowerCase();
        final matches = (AppCategory c) => nameOf(c).toLowerCase().contains(q);
        final rows = <Widget>[];
        for (final parent in parents) {
          final kids = all.where((c) => c.parentId == parent.id).toList();
          final parentHit = q.isEmpty || matches(parent);
          final kidHits = kids.where(matches).toList();
          if (!parentHit && kidHits.isEmpty) continue;
          final open = q.isNotEmpty ? kidHits.isNotEmpty : _openParent == parent.id;
          final inSplit = _amounts.containsKey(parent.id);
          final selected = _split ? _marked(parent.id) : parent.id == widget.selectedId;
          rows.add(_CategoryRow(
            key: Key('categoryRow_${parent.id}'),
            category: parent,
            label: nameOf(parent),
            selected: selected,
            childCount: kids.length,
            open: open,
            trailing: inSplit ? _amountField(parent.id, _amounts[parent.id]!) : null,
            onExpand: kids.isEmpty
                ? null
                : () {
                    AppHaptics.tap(context, HapticStrength.selection);
                    setState(() => _openParent = open ? null : parent.id);
                  },
            onTap: () {
              if (_split) {
                _toggleSplitRow(parent.id);
                return;
              }
              AppHaptics.tap(context, HapticStrength.selection);
              if (kids.isEmpty) {
                Navigator.of(context).pop(PickerPick.id(parent.id));
              } else {
                setState(() => _openParent = open ? null : parent.id);
              }
            },
          ));
          if (open) {
            for (final kid in (q.isEmpty ? kids : kidHits)) {
              final kidInSplit = _amounts.containsKey(kid.id);
              final kidMarked = _marked(kid.id);
              rows.add(Padding(
                padding: const EdgeInsetsDirectional.only(start: 26),
                child: _CategoryRow(
                  key: Key('categoryRow_${kid.id}'),
                  category: kid,
                  label: nameOf(kid),
                  selected: _split
                      ? kidMarked
                      : kid.id == widget.selectedId,
                  trailing:
                      kidInSplit ? _amountField(kid.id, _amounts[kid.id]!) : null,
                  onTap: () {
                    if (_split) {
                      _toggleSplitRow(kid.id);
                      return;
                    }
                    AppHaptics.tap(context, HapticStrength.selection);
                    Navigator.of(context).pop(PickerPick.id(kid.id));
                  },
                ),
              ));
            }
          }
        }
        rows.add(Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _CategoryRow(
            addTile: true,
            label: l10n.categories_addCategory,
            selected: false,
            onTap: () {
              AppHaptics.tap(context, HapticStrength.light);
              showCategoryEditorSheet(context, initialType: widget.type);
            },
          ),
        ));
        return ListView.separated(
          shrinkWrap: true,
          itemCount: rows.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (_, i) => rows[i],
        );
      },
    );
  }
}

/// The category's own icon, from the same 1-based table the rest of the app
/// uses; the fallback is a plain tag rather than a guess.
IconData _iconOf(AppCategory? c) {
  final stored = c?.iconCodePoint ?? 0;
  if (stored > 0 && stored <= kCategoryIconOptions.length) {
    return kCategoryIconOptions[stored - 1].icon;
  }
  return Icons.sell_outlined;
}

class _CategoryRow extends StatelessWidget {
  final AppCategory? category;
  final String label;
  final bool selected;
  final bool open;
  final int childCount;
  final bool addTile;
  final VoidCallback onTap;
  final VoidCallback? onExpand;
  final Widget? trailing;

  const _CategoryRow({
    super.key,
    this.category,
    required this.label,
    required this.selected,
    required this.onTap,
    this.open = false,
    this.childCount = 0,
    this.addTile = false,
    this.onExpand,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        category == null ? Ember.accent : Color(category!.colorValue);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Ember.tint(Ember.accent, 0.12) : Ember.surface,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: selected ? Ember.accent : Ember.line),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                addTile ? Icons.add_rounded : _iconOf(category),
                size: 17,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Ember.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null) trailing!,
            if (childCount > 0)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onExpand,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: Icon(
                    open
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: Ember.muted,
                  ),
                ),
              ),
            if (selected && trailing == null)
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 6),
                child:
                    Icon(Icons.check_rounded, size: 20, color: Ember.accent),
              ),
          ],
        ),
      ),
    );
  }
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
