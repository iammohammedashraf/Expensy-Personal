// lib/screens/import_review_screen.dart
// The review step for an import from another app. Nothing is written until
// the Import button is pressed, and every line the matcher was not sure about
// is in front of the user before that can happen.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../import/import_draft.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../utils/snackbar.dart';

/// The screen's own words. English and Modern Standard Arabic, as the app's
/// copy rule asks; his chat stays colloquial.
class _Copy {
  final bool ar;
  const _Copy(this.ar);

  String get title => ar ? 'مراجعة الاستيراد' : 'Review import';
  String get banner => ar
      ? 'لا يُحفظ شيء قبل الضغط على زر الاستيراد. راجع كل سطر وعدّل ما تريد.'
      : 'Nothing is saved until you press Import. Check every line and change what you need.';
  String get accountsTitle => ar ? 'الحسابات' : 'Accounts';
  String get newAccount => ar ? 'حساب جديد' : 'New account';
  String get existingAccount => ar ? 'موجود' : 'Already here';
  String get all => ar ? 'الكل' : 'All';
  String get needsYou => ar ? 'يحتاج قرارك' : 'Needs your call';
  String get matched => ar ? 'مطابق' : 'Matched';
  String get chooseCategory => ar ? 'اختر تصنيفًا' : 'Choose a category';
  String get import => ar ? 'استيراد' : 'Import';
  String get leftToDecide => ar ? 'سطرًا بلا تصنيف' : 'lines without a category';
  String get nothingToImport =>
      ar ? 'لا يوجد ما يُستورد' : 'There is nothing to import';
  String get imported => ar ? 'تم الاستيراد' : 'Imported';
  String get transactions => ar ? 'معاملة' : 'transactions';
  String get rateNote => ar
      ? 'بعض السطور بعملة أخرى. ستُحوَّل بسعر الصرف الحالي، وهو ما يفعله التطبيق دائمًا؛ السعر التاريخي غير متاح.'
      : 'Some lines are in another currency. They will be converted at the current rate, which is what the app always does; a historical rate is not available.';
  String get transfer => ar ? 'تحويل' : 'Transfer';
  String get skip => ar ? 'استبعاد' : 'Leave out';
  String get restore => ar ? 'إرجاع' : 'Bring back';
}

class ImportReviewScreen extends StatefulWidget {
  final ImportDraft draft;
  const ImportReviewScreen({super.key, required this.draft});

  @override
  State<ImportReviewScreen> createState() => _ImportReviewScreenState();
}

enum _Filter { all, needsYou, matched }

class _ImportReviewScreenState extends State<ImportReviewScreen> {
  late ImportDraft _draft = widget.draft;
  _Filter _filter = _Filter.all;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final copy = _Copy(ar);
    final cs = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();

    final lines = switch (_filter) {
      _Filter.all => _draft.lines.where((l) => l.skipReason == null).toList(),
      _Filter.needsYou => _draft.needsYou,
      _Filter.matched => _draft.confident,
    };
    final foreign = _draft.foreignCurrencies;

    return Scaffold(
      appBar: AppBar(title: Text(copy.title)),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: cs.secondaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(copy.banner,
                style: TextStyle(fontSize: 12, color: cs.onSecondaryContainer)),
          ),
          if (foreign.isNotEmpty)
            Container(
              width: double.infinity,
              color: cs.tertiaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                '${copy.rateNote} ${foreign.entries.map((e) => '${e.key}: ${e.value}').join(' · ')}',
                style: TextStyle(fontSize: 12, color: cs.onTertiaryContainer),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              children: [
                _accountsSection(copy, app),
                const SizedBox(height: 16),
                Wrap(spacing: 8, children: [
                  for (final f in _Filter.values)
                    ChoiceChip(
                      label: Text(switch (f) {
                        _Filter.all => '${copy.all} (${_draft.included.length})',
                        _Filter.needsYou => '${copy.needsYou} (${_draft.needsYou.length})',
                        _Filter.matched => '${copy.matched} (${_draft.confident.length})',
                      }),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ]),
                const SizedBox(height: 8),
                for (final line in lines) _lineTile(copy, app, line),
              ],
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        color: cs.surface,
        child: SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (_draft.needsYou.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${_draft.needsYou.length} ${copy.leftToDecide}',
                  style: TextStyle(fontSize: 12, color: cs.error),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _draft.canImport && !_saving ? () => _import(copy) : null,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(
                        '${copy.import} ${_draft.included.length} ${copy.transactions}'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _accountsSection(_Copy copy, AppProvider app) {
    if (_draft.accounts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(copy.accountsTitle,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 6),
        for (var i = 0; i < _draft.accounts.length; i++)
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            value: _draft.accounts[i].include,
            title: Text(_draft.accounts[i].name),
            subtitle: Text(
                '${_draft.accounts[i].currency} · '
                '${_draft.accounts[i].exists ? copy.existingAccount : copy.newAccount}'),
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

  Widget _lineTile(_Copy copy, AppProvider app, DraftLine line) {
    final cs = Theme.of(context).colorScheme;
    final category = app.categories.where((c) => c.id == line.categoryId).firstOrNull;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final name = category == null
        ? null
        : (ar && category.nameAr.isNotEmpty ? category.nameAr : category.name);
    final needs = line.categoryId == null || line.needsReview;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: needs
              ? cs.error.withValues(alpha: 0.5)
              : cs.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                line.row.title.trim().isEmpty
                    ? (line.row.note.trim().isEmpty
                        ? line.row.categoryName
                        : line.row.note)
                    : line.row.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            Text(
              '${line.type == 'income' ? '+' : '-'}${line.row.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: line.type == 'income' ? Colors.green : cs.onSurface,
              ),
            ),
          ]),
          const SizedBox(height: 2),
          Text(
            '${_dateText(line.row.date)} · ${line.row.accountName}',
            style: TextStyle(fontSize: 11, color: cs.onSurface.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: InkWell(
                onTap: () => _pickCategory(copy, line),
                child: Text(
                  line.isTransfer
                      ? copy.transfer
                      : (name ??
                          (line.categoryId == 'sys_transfer'
                              ? copy.transfer
                              : copy.chooseCategory)),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: name == null ? cs.error : cs.primary,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => _toggleSkip(line),
              child: Text(line.skipReason != null ? copy.restore : copy.skip,
                  style: const TextStyle(fontSize: 11)),
            ),
          ]),
        ],
      ),
    );
  }

  String _dateText(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickCategory(_Copy copy, DraftLine line) async {
    final app = context.read<AppProvider>();
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final options = app.categories
        .where((c) => !c.isSystem && c.type == line.type)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(copy.chooseCategory,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            for (final c in options)
              ListTile(
                dense: true,
                title: Text(ar && c.nameAr.isNotEmpty ? c.nameAr : c.name),
                subtitle: c.isSubcategory ? const Text('', style: TextStyle(fontSize: 1)) : null,
                onTap: () => Navigator.pop(ctx, c.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    _replaceLine(line.copyWith(
      categoryId: picked,
      needsReview: false,
      clearSkip: true,
    ));
  }

  void _toggleSkip(DraftLine line) {
    _replaceLine(line.skipReason == null
        ? line.copyWith(skipReason: 'left-out', needsReview: false)
        : line.copyWith(clearSkip: true));
  }

  void _replaceLine(DraftLine updated) {
    final next = List<DraftLine>.from(_draft.lines);
    final index = next.indexWhere((l) => l.index == updated.index);
    if (index == -1) return;
    next[index] = updated;
    setState(() => _draft = _draft.copyWith(lines: next));
  }

  Future<void> _import(_Copy copy) async {
    setState(() => _saving = true);
    try {
      final app = context.read<AppProvider>();
      final result = await app.applyCashewDraft(_draft);
      if (!mounted) return;
      showAppSnackbar(
          context, '${copy.imported} ${result.transactions} ${copy.transactions}');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      showAppSnackbar(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
