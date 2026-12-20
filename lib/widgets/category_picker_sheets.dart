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

/// Select Category: grid of the user's top-level categories for [type].
/// Returns the picked category id, or null when dismissed.
Future<String?> showCategoryGridSheet(
  BuildContext context, {
  required String type,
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
          final cats = app.userCategories
              .where((c) => c.type == type && !c.isSubcategory)
              .toList();
          return SheetShell(
            showHandle: true,
            title: l10n.add_transaction_selectCategory,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                // A fixed height rather than a ratio: a ratio gives the cell
                // whatever height the width implies, and a two-line Arabic
                // label needs more than that. This fits the icon, the gap and
                // two lines at phone width in either language.
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  mainAxisExtent: 104,
                ),
                itemCount: cats.length + 1,
                itemBuilder: (ctx, i) {
                  if (i == cats.length) {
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
                        showCategoryEditorSheet(ctx, initialType: type);
                      },
                    );
                  }
                  final cat = cats[i];
                  return _GridTile(
                    icon: CategoryDot(category: cat, size: 44),
                    label: app.categoryDisplayName(cat.id),
                    selected: cat.id == selectedId,
                    onTap: () {
                      AppHaptics.tap(ctx, HapticStrength.selection);
                      Navigator.pop(sheetCtx, cat.id);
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
