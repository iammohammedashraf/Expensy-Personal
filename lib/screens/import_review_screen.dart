// lib/screens/import_review_screen.dart
// The review step for an import from another app. Nothing is written until
// the Import button is pressed, and every line the matcher was not sure about
// is in front of the user before that can happen.
//
// Lines can be selected singly or by the filter they are under, and a whole
// selection can be changed at once: category, account, direction, date and
// time, amount, description, note and currency - the same surface a single
// line gets, because a bulk edit is only useful if it can do what the row can.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../import/import_draft.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../utils/numerals.dart';
import '../utils/record_time.dart';
import '../utils/snackbar.dart';
import '../widgets/motion.dart';

class ImportReviewScreen extends StatefulWidget {
  final ImportDraft draft;
  const ImportReviewScreen({super.key, required this.draft});

  @override
  State<ImportReviewScreen> createState() => _ImportReviewScreenState();
}

enum _Filter { all, needsYou, matched, skipped }

class _ImportReviewScreenState extends State<ImportReviewScreen> {
  late ImportDraft _draft = widget.draft;
  _Filter _filter = _Filter.all;
  final Set<int> _selected = <int>{};
  bool _saving = false;

  List<DraftLine> get _visible => switch (_filter) {
        _Filter.all => _draft.lines.where((l) => l.skipReason == null).toList(),
        _Filter.needsYou => _draft.needsAttention,
        _Filter.matched => _draft.confident,
        _Filter.skipped => _draft.skipped,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();
    final foreign = _draft.foreignCurrencies;
    final visible = _visible;
    final selectedVisible = visible.where((l) => _selected.contains(l.index)).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cashew_reviewTitle),
        actions: [
          TextButton(
            onPressed: visible.isEmpty
                ? null
                : () => setState(() {
                      final all = selectedVisible == visible.length;
                      if (all) {
                        _selected.removeAll(visible.map((l) => l.index));
                      } else {
                        _selected.addAll(visible.map((l) => l.index));
                      }
                    }),
            child: Text(
                selectedVisible == visible.length && visible.isNotEmpty
                    ? l10n.cashew_clear
                    : l10n.cashew_selectAll,
                style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Ember.surfaceAlt,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(l10n.cashew_reviewBanner,
                style: const TextStyle(fontSize: 12, color: Ember.muted)),
          ),
          if (_draft.export.notPaidCount > 0)
            Container(
              width: double.infinity,
              color: Ember.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(l10n.cashew_notPaid(_draft.export.notPaidCount, Numerals.count(_draft.export.notPaidCount)),
                  style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.75))),
            ),
          if (foreign.isNotEmpty)
            Container(
              width: double.infinity,
              color: Ember.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                '${l10n.cashew_rateNote} ${foreign.entries.map((e) => '${e.key}: ${e.value}').join(' · ')}',
                style: const TextStyle(fontSize: 12, color: Ember.accentSoft),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
              children: [
                _accountsSection(l10n),
                const SizedBox(height: 16),
                _categoriesSection(l10n, app),
                const SizedBox(height: 16),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final f in _Filter.values)
                    ChoiceChip(
                      selectedColor: Ember.surfaceAlt,
                      backgroundColor: Ember.surface,
                      side: const BorderSide(color: Ember.line),
                      labelStyle: const TextStyle(
                          fontSize: 12, color: Ember.text, fontWeight: FontWeight.w600),
                      checkmarkColor: Ember.accent,
                      label: Text(switch (f) {
                        _Filter.all =>
                          '${l10n.cashew_all} (${Numerals.count(_draft.included.length)})',
                        _Filter.needsYou =>
                          '${l10n.cashew_needsYou} (${Numerals.count(_draft.needsAttention.length)})',
                        _Filter.matched =>
                          '${l10n.cashew_matched} (${Numerals.count(_draft.confident.length)})',
                        _Filter.skipped =>
                          '${l10n.cashew_skipped} (${Numerals.count(_draft.skipped.length)})',
                      }),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ]),
                const SizedBox(height: 8),
                for (final line in visible) _lineTile(l10n, app, line),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: _bottomBar(l10n, cs),
    );
  }

  Widget _bottomBar(AppLocalizations l10n, ColorScheme cs) {
    if (_selected.isNotEmpty) {
      final lines = _draft.lines.where((l) => _selected.contains(l.index)).toList();
      return Container(
        color: Ember.surface,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${Numerals.count(lines.length)} ${l10n.cashew_selected}',
                style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.7))),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Ember.surfaceAlt,
                    foregroundColor: Ember.text,
                    side: const BorderSide(color: Ember.lineStrong),
                  ),
                  onPressed: () => _bulkEdit(l10n),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.cashew_edit),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _bulkConfirm(l10n),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(l10n.cashew_confirm),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _bulkSkip(l10n, true),
                  icon: const Icon(Icons.visibility_off_outlined, size: 18),
                  label: Text(l10n.cashew_skip),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _bulkSkip(l10n, false),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(l10n.cashew_restore),
                ),
              ),
            ]),
            TextButton(
              onPressed: () => setState(_selected.clear),
              child: Text(l10n.cashew_clear),
            ),
          ]),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      color: Ember.surface,
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_draft.needsYou.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l10n.cashew_leftToDecide(_draft.needsYou.length, Numerals.count(_draft.needsYou.length)),
                style: const TextStyle(fontSize: 12, color: Ember.danger),
              ),
            ),
          if (_draft.unsure.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l10n.cashew_suggestions(_draft.unsure.length, Numerals.count(_draft.unsure.length)),
                style: const TextStyle(fontSize: 12, color: Ember.muted),
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Ember.surfaceAlt,
                foregroundColor: Ember.text,
                disabledBackgroundColor: Ember.surface,
                disabledForegroundColor: Ember.faint,
                side: BorderSide(
                    color: _draft.canImport ? Ember.lineStrong : Ember.line),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: _draft.canImport && !_saving ? () => _import(l10n) : null,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.cashew_importButton(_draft.included.length, Numerals.count(_draft.included.length))),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _accountsSection(AppLocalizations l10n) {
    if (_draft.accounts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.cashew_accountsTitle,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 6),
        for (var i = 0; i < _draft.accounts.length; i++)
          CheckboxListTile(
            dense: true,
            activeColor: Ember.accent,
            checkColor: Ember.bg,
            contentPadding: EdgeInsets.zero,
            value: _draft.accounts[i].include,
            title: Text(_draft.accounts[i].name),
            subtitle: Text(
                '${Numerals.currency(_draft.accounts[i].currency)} · '
                '${_draft.accounts[i].exists ? l10n.cashew_existingAccount : l10n.cashew_newAccount}'),
            onChanged: (v) {
              final next = List<DraftAccount>.from(_draft.accounts);
              next[i] = next[i].copyWith(include: v ?? true);
              setState(() => _draft = _draft.copyWith(accounts: next));
            },
            secondary: Icon(Icons.account_balance_wallet_outlined,
                size: 18, color: cs.onSurface.withValues(alpha: 0.6)),
          ),
      ],
    );
  }

  /// What the import does with the categories the file names: which were
  /// mapped onto ours, and which are kept exactly as the file has them. A kept
  /// name is never translated - it is his data in the file's own language -
  /// and tapping one lets him map it onto a category of his instead.
  Widget _categoriesSection(AppLocalizations l10n, AppProvider app) {
    if (_draft.categories.isEmpty) return const SizedBox.shrink();
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final mapped = _draft.mappedCategories;
    final kept = _draft.keptCategories;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.cashew_categoriesTitle,
          style: const TextStyle(
              fontWeight: FontWeight.w800, fontSize: 13, color: Ember.text)),
      const SizedBox(height: 6),
      for (final c in mapped)
        _categoryRow(
          l10n: l10n,
          title: c.label,
          subtitle: l10n.cashew_mappedLabel +
              ' ' +
              (() {
                final target =
                    app.categories.where((x) => x.id == c.mappedId).firstOrNull;
                if (target == null) return c.mappedId ?? '';
                return ar && target.nameAr.isNotEmpty
                    ? target.nameAr
                    : target.name;
              })(),
          count: c.lineCount,
          kept: false,
          onTap: null,
        ),
      for (final c in kept)
        _categoryRow(
          l10n: l10n,
          title: c.label,
          subtitle: l10n.cashew_keptAsImported,
          count: c.lineCount,
          kept: true,
          // A parent the file named but never used on a line has nothing to
          // move: tapping it would open a picker that changes nothing.
          onTap: c.lineCount == 0 ? null : () => _mapKeptCategory(l10n, app, c),
        ),
    ]);
  }

  Widget _categoryRow({
    required AppLocalizations l10n,
    required String title,
    required String subtitle,
    required int count,
    required bool kept,
    required VoidCallback? onTap,
  }) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsetsDirectional.only(end: 8, top: 5),
            decoration: BoxDecoration(
              color: kept ? Ember.transferSoft : Ember.income,
              shape: BoxShape.circle,
            ),
          ),
          // The name the file used is the identifying part of the row and the
          // one thing that can be long, so it takes the whole width and the
          // decision we control sits under it. Side by side, a real Cashew
          // name ("Food & Drinks > Grocery & Supermarkets") was cut to
          // "Grocer...", which hid exactly what he is being asked to review.
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Ember.text)),
              const SizedBox(height: 2),
              // A parent the file named but only used through its children
              // carries no lines of its own: it says «no lines» rather than
              // dropping the number, which would read as a row that lost it.
              Text(
                  '$subtitle · ${l10n.cashew_categoryLines(count, Numerals.count(count))}',
                  maxLines: 2,
                  style: TextStyle(
                      fontSize: 11,
                      color: kept ? Ember.transferSoft : Ember.muted)),
            ]),
          ),
          if (onTap != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4),
              child: Icon(rtl ? Icons.chevron_left : Icons.chevron_right,
                  size: 18, color: Ember.faint),
            ),
        ]),
      ),
    );
  }

  /// Picks one of his own categories, for a name the file used.
  Future<String?> _pickCategoryFor(AppLocalizations l10n, String type) {
    final app = context.read<AppProvider>();
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String shown(AppCategory c) =>
        ar && c.nameAr.isNotEmpty ? c.nameAr : c.name;
    final options = app.categories
        .where((c) => !c.isSystem && c.type == type)
        .toList()
      // Sorted by the name he is reading, not by the English one behind it:
      // on an Arabic screen an English sort is no order at all.
      ..sort((a, b) => shown(a).compareTo(shown(b)));
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      // Tall enough to browse, short enough that the row he tapped stays in
      // sight behind it.
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7),
      builder: (ctx) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(l10n.cashew_chooseCategory,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            for (final c in options)
              PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                dense: true,
                title: Text(shown(c)),
                onTap: () => Navigator.pop(ctx, c.id),
              )),
          ],
        ),
      ),
    );
  }

  /// Maps a category the file named onto one of his own: every line that was
  /// going to be filed under the imported name follows.
  Future<void> _mapKeptCategory(
      AppLocalizations l10n, AppProvider app, DraftCategory category) async {
    final picked = await _pickCategoryFor(l10n, category.type);
    if (picked == null) return;
    final next = List<DraftLine>.from(_draft.lines);
    for (var i = 0; i < next.length; i++) {
      if (next[i].categoryId != category.pendingId) continue;
      next[i] = next[i].copyWith(categoryId: picked, needsReview: false);
    }
    final categories = List<DraftCategory>.from(_draft.categories);
    final index = categories.indexWhere((c) => c.pendingId == category.pendingId);
    if (index != -1) {
      categories[index] = DraftCategory(
        foreignName: category.foreignName,
        foreignSubName: category.foreignSubName,
        type: category.type,
        decision: CategoryDecision.mapped,
        mappedId: picked,
        lineCount: category.lineCount,
        pendingId: category.pendingId,
        parentMappedId: category.parentMappedId,
      );
    }
    setState(() => _draft = _draft.copyWith(lines: next, categories: categories));
  }

  Widget _lineTile(AppLocalizations l10n, AppProvider app, DraftLine line) {
    final cs = Theme.of(context).colorScheme;
    final category =
        app.categories.where((c) => c.id == line.categoryId).firstOrNull;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final importedName = _draft.importedCategoryName(line.categoryId);
    final name = importedName ??
        (category == null
            ? null
            : (ar && category.nameAr.isNotEmpty ? category.nameAr : category.name));
    final needs =
        !line.isBalanceEdit && (line.categoryId == null || line.needsReview);
    final picked = _selected.contains(line.index);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: picked ? Ember.surfaceAlt : Ember.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: picked
              ? Ember.accent.withValues(alpha: 0.55)
              : (needs ? Ember.danger.withValues(alpha: 0.55) : Ember.line),
        ),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Checkbox(
          activeColor: Ember.accent,
          checkColor: Ember.bg,
          side: const BorderSide(color: Ember.faint),
          value: picked,
          onChanged: (v) => setState(() {
            if (v == true) {
              _selected.add(line.index);
            } else {
              _selected.remove(line.index);
            }
          }),
        ),
        Expanded(
          child: InkWell(
            onTap: () => _editOne(l10n, line),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(
                    line.displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                EmberMoney(
                  signedAmount(line.amount, line.currency,
                      line.type == 'income' ? '+' : '-'),
                  size: 13.5,
                  color: line.type == 'income' ? Ember.income : Ember.accent,
                  weight: FontWeight.w800,
                ),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                // The shape every ledger row writes: the day and the month,
                // the time after a middle dot, and one run around it so bidi
                // keeps the day in front of the month on an Arabic page.
                Text(
                  '\u2066${hasRecordedTime(line.date) ? emberDateTimeShort(line.date, Localizations.localeOf(context).languageCode) : emberDateOnlyShort(line.date, Localizations.localeOf(context).languageCode)}\u2069',
                  style: const TextStyle(fontSize: 11, color: Ember.muted),
                ),
                Text(' · ${line.accountName}',
                    style: const TextStyle(fontSize: 11, color: Ember.muted)),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: Text(
                    line.isTransfer
                        ? l10n.cashew_transfer
                        : (name ??
                            (line.categoryId == 'sys_transfer'
                                ? l10n.cashew_transfer
                                : l10n.cashew_chooseCategory)),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: name == null ? cs.error : cs.primary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _toggleSkip(line),
                  child: Text(line.skipReason != null ? l10n.cashew_restore : l10n.cashew_skip,
                      style: const TextStyle(fontSize: 11)),
                ),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }

  // ── editing ────────────────────────────────────────────────────────────

  Future<void> _editOne(AppLocalizations l10n, DraftLine line) async {
    final edit = await _openEditSheet(l10n, [line]);
    if (edit == null) return;
    _applyEdit(edit, {line.index});
  }

  Future<void> _bulkEdit(AppLocalizations l10n) async {
    final lines = _draft.lines.where((l) => _selected.contains(l.index)).toList();
    if (lines.isEmpty) return;
    final edit = await _openEditSheet(l10n, lines);
    if (edit == null) return;
    _applyEdit(edit, lines.map((l) => l.index).toSet());
  }

  Future<BulkEdit?> _openEditSheet(AppLocalizations l10n, List<DraftLine> lines) {
    final app = context.read<AppProvider>();
    return showModalBottomSheet<BulkEdit>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BulkEditSheet(
        l10n: l10n,
        lines: lines,
        categories: app.categories.where((c) => !c.isSystem).toList(),
        accounts: _draft.accounts.map((a) => a.name).toList(),
      ),
    );
  }

  void _applyEdit(BulkEdit edit, Set<int> indices) {
    final app = context.read<AppProvider>();
    final next = List<DraftLine>.from(_draft.lines);
    for (var i = 0; i < next.length; i++) {
      if (!indices.contains(next[i].index)) continue;
      next[i] = applyBulkEdit(next[i], edit, categories: app.categories);
    }
    setState(() {
      _draft = _draft.copyWith(lines: next);
      _selected.clear();
    });
  }

  /// Keeps the suggested category and marks it as seen, for a whole selection.
  /// This is the one-tap answer to a long list of guesses.
  void _bulkConfirm(AppLocalizations l10n) {
    final next = List<DraftLine>.from(_draft.lines);
    for (var i = 0; i < next.length; i++) {
      if (!_selected.contains(next[i].index)) continue;
      if (next[i].categoryId == null) continue;
      next[i] = next[i].copyWith(needsReview: false, clearSkip: true);
    }
    setState(() {
      _draft = _draft.copyWith(lines: next);
      _selected.clear();
    });
  }

  void _bulkSkip(AppLocalizations l10n, bool skip) {
    final next = List<DraftLine>.from(_draft.lines);
    for (var i = 0; i < next.length; i++) {
      if (!_selected.contains(next[i].index)) continue;
      next[i] = skip
          ? next[i].copyWith(skipReason: 'left-out', needsReview: false)
          : next[i].copyWith(clearSkip: true);
    }
    setState(() {
      _draft = _draft.copyWith(lines: next);
      _selected.clear();
    });
  }

  void _toggleSkip(DraftLine line) {
    final next = List<DraftLine>.from(_draft.lines);
    final index = next.indexWhere((l) => l.index == line.index);
    if (index == -1) return;
    next[index] = line.skipReason == null
        ? line.copyWith(skipReason: 'left-out', needsReview: false)
        : line.copyWith(clearSkip: true);
    setState(() => _draft = _draft.copyWith(lines: next));
  }

  Future<void> _import(AppLocalizations l10n) async {
    setState(() => _saving = true);
    try {
      final app = context.read<AppProvider>();
      final result = await app.applyCashewDraft(_draft);
      if (!mounted) return;
      showAppSnackbar(
          context,
          l10n.cashew_importedCount(
              result.transactions, Numerals.count(result.transactions)));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      showAppSnackbar(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

/// One sheet for both a single line and a whole selection. Each field has its
/// own switch, so an edit touches exactly what the user turned on.
class _BulkEditSheet extends StatefulWidget {
  final AppLocalizations l10n;
  final List<DraftLine> lines;
  final List<AppCategory> categories;
  final List<String> accounts;

  const _BulkEditSheet({
    required this.l10n,
    required this.lines,
    required this.categories,
    required this.accounts,
  });

  @override
  State<_BulkEditSheet> createState() => _BulkEditSheetState();
}

class _BulkEditSheetState extends State<_BulkEditSheet> {
  bool _useCategory = false;
  bool _useAccount = false;
  bool _useType = false;
  bool _useDate = false;
  bool _useTime = false;
  bool _useAmount = false;
  bool _useTitle = false;
  bool _useNote = false;
  bool _useCurrency = false;

  String? _categoryId;
  String? _accountName;
  String? _type;
  DateTime? _date;
  TimeOfDay? _time;

  late final TextEditingController _amountCtrl =
      TextEditingController(text: _common(_lines.map((l) => l.amount.toString())));
  late final TextEditingController _titleCtrl =
      TextEditingController(text: _common(_lines.map((l) => l.title)));
  late final TextEditingController _noteCtrl =
      TextEditingController(text: _common(_lines.map((l) => l.note)));
  late final TextEditingController _currencyCtrl =
      TextEditingController(text: _common(_lines.map((l) => l.currency)));

  List<DraftLine> get _lines => widget.lines;

  /// The value every line shares, so a bulk sheet opens on the truth instead
  /// of on an empty field that would erase what is there.
  String _common(Iterable<String> values) {
    final list = values.toList();
    if (list.isEmpty) return '';
    final first = list.first;
    return list.every((v) => v == first) ? first : '';
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    _currencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(children: [
                Expanded(
                  child: Text(
                    '${l10n.cashew_bulkTitle} · ${Numerals.count(_lines.length)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ]),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  _field(
                    label: l10n.cashew_fieldCategory,
                    value: _useCategory
                        ? _categoryName(ar)
                        : l10n.cashew_keep,
                    enabled: _useCategory,
                    onToggle: (v) => setState(() => _useCategory = v),
                    onPick: _pickCategory,
                  ),
                  _field(
                    label: l10n.cashew_fieldAccount,
                    value: _useAccount ? (_accountName ?? l10n.cashew_keep) : l10n.cashew_keep,
                    enabled: _useAccount,
                    onToggle: (v) => setState(() => _useAccount = v),
                    onPick: _pickAccount,
                  ),
                  _field(
                    label: l10n.cashew_fieldDirection,
                    value: !_useType
                        ? l10n.cashew_keep
                        : (_type == 'income' ? l10n.cashew_income : l10n.cashew_expense),
                    enabled: _useType,
                    onToggle: (v) => setState(() => _useType = v),
                    onPick: _pickType,
                  ),
                  _field(
                    label: l10n.cashew_fieldDate,
                    value: _useDate && _date != null
                        ? '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}'
                        : l10n.cashew_keep,
                    enabled: _useDate,
                    onToggle: (v) => setState(() => _useDate = v),
                    onPick: _pickDate,
                  ),
                  _field(
                    label: l10n.cashew_fieldTime,
                    value: _useTime && _time != null
                        ? _time!.format(context)
                        : l10n.cashew_keep,
                    enabled: _useTime,
                    onToggle: (v) => setState(() => _useTime = v),
                    onPick: _pickTime,
                  ),
                  _textField(l10n.cashew_fieldAmount, _amountCtrl,
                      keyboard: const TextInputType.numberWithOptions(decimal: true),
                      onToggle: (v) => setState(() => _useAmount = v),
                      value: _useAmount),
                  _textField(l10n.cashew_fieldDescription, _titleCtrl,
                      onToggle: (v) => setState(() => _useTitle = v),
                      value: _useTitle),
                  _textField(l10n.cashew_fieldNote, _noteCtrl,
                      onToggle: (v) => setState(() => _useNote = v),
                      value: _useNote),
                  _textField(l10n.cashew_fieldCurrency, _currencyCtrl,
                      onToggle: (v) => setState(() => _useCurrency = v),
                      value: _useCurrency),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Ember.surfaceAlt,
                    foregroundColor: Ember.text,
                    side: const BorderSide(color: Ember.lineStrong),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: _apply,
                  child: Text(l10n.cashew_apply),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  String _categoryName(bool ar) {
    final c = widget.categories.where((c) => c.id == _categoryId).firstOrNull;
    if (c == null) return widget.l10n.cashew_chooseCategory;
    return ar && c.nameAr.isNotEmpty ? c.nameAr : c.name;
  }

  Widget _field({
    required String label,
    required String value,
    required bool enabled,
    required ValueChanged<bool> onToggle,
    required VoidCallback onPick,
  }) =>
      Row(children: [
        Checkbox(value: enabled, onChanged: (v) => onToggle(v ?? false)),
        Expanded(
          child: InkWell(
            onTap: () {
              onToggle(true);
              onPick();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text('$label: $value',
                  style: TextStyle(
                      fontSize: 13,
                      color: enabled
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5))),
            ),
          ),
        ),
      ]);

  Widget _textField(
    String label,
    TextEditingController controller, {
    required bool value,
    required ValueChanged<bool> onToggle,
    TextInputType? keyboard,
  }) =>
      Column(children: [
        Row(children: [
          Checkbox(
              value: value,
              activeColor: Ember.accent,
              checkColor: Ember.bg,
              side: const BorderSide(color: Ember.faint),
              onChanged: (v) => onToggle(v ?? false)),
          Expanded(
            child: InkWell(
              onTap: () => onToggle(!value),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                    '$label: ${value ? (controller.text.isEmpty ? '—' : controller.text) : widget.l10n.cashew_keep}',
                    style: TextStyle(
                        fontSize: 13, color: value ? Ember.text : Ember.muted)),
              ),
            ),
          ),
        ]),
        if (value)
          Padding(
            padding: const EdgeInsets.only(left: 48, right: 8, bottom: 8),
            child: TextField(
              controller: controller,
              keyboardType: keyboard,
              style: const TextStyle(fontSize: 13, color: Ember.text),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Ember.surfaceAlt,
                hintText: label,
                hintStyle: const TextStyle(fontSize: 13, color: Ember.faint),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
      ]);

  Future<void> _pickCategory() async {
    final type = _type ?? (_lines.first.type);
    final options =
        widget.categories.where((c) => c.type == type).toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            for (final c in options)
              PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                dense: true,
                title: Text(ar && c.nameAr.isNotEmpty ? c.nameAr : c.name),
                onTap: () => Navigator.pop(ctx, c.id),
              )),
          ],
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      _categoryId = picked;
      _useCategory = true;
    });
  }

  Future<void> _pickAccount() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          children: [
            for (final a in widget.accounts)
              PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                dense: true,
                title: Text(a),
                onTap: () => Navigator.pop(ctx, a),
              )),
          ],
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      _accountName = picked;
      _useAccount = true;
    });
  }

  Future<void> _pickType() async {
    final l10n = widget.l10n;
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            title: Text(l10n.cashew_expense),
            onTap: () => Navigator.pop(ctx, 'expense'),
          )),
          PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
            title: Text(l10n.cashew_income),
            onTap: () => Navigator.pop(ctx, 'income'),
          )),
        ]),
      ),
    );
    if (picked == null) return;
    setState(() {
      _type = picked;
      _useType = true;
      // A category picked for the other direction no longer applies.
      final c = widget.categories.where((c) => c.id == _categoryId).firstOrNull;
      if (c != null && c.type != picked) _categoryId = null;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? _lines.first.date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _time?.hour ?? (_date?.hour ?? _lines.first.date.hour),
        _time?.minute ?? (_date?.minute ?? _lines.first.date.minute),
      );
      _useDate = true;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.fromDateTime(_lines.first.date),
    );
    if (picked == null) return;
    setState(() {
      _time = picked;
      _useTime = true;
    });
  }

  void _apply() {
    final base = _date ?? _lines.first.date;
    final date = (_useDate || _useTime)
        ? DateTime(
            base.year,
            base.month,
            base.day,
            _time?.hour ?? base.hour,
            _time?.minute ?? base.minute,
          )
        : null;

    final edit = BulkEdit(
      categoryId: _useCategory ? _categoryId : null,
      accountName: _useAccount ? _accountName : null,
      type: _useType ? _type : null,
      date: date,
      amount: _useAmount ? double.tryParse(_amountCtrl.text.trim()) : null,
      title: _useTitle ? _titleCtrl.text.trim() : null,
      note: _useNote ? _noteCtrl.text.trim() : null,
      currency: _useCurrency ? _currencyCtrl.text.trim() : null,
    );
    if (edit.isEmpty) {
      Navigator.pop(context);
      return;
    }
    Navigator.pop(context, edit);
  }
}
