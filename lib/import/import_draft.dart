// lib/import/import_draft.dart
// Turns a Cashew export into a draft: the accounts it needs, one line per
// transaction with the category this app thinks it belongs to, and a flag on
// every line that is not a confident match.
//
// Nothing here writes to the database. The draft is what the review screen
// shows, and only the lines the user leaves in are filed (import_applier.dart).
//
// The matcher is local: it reads the user's own categories and the way he has
// filed his own entries before. No cloud model, no network, no paid call.
import '../models/models.dart';
import 'cashew_csv.dart';

/// How a category was chosen. Kept so the review screen can say why.
enum MatchSource {
  /// The Cashew category name is one of this app's category names.
  exactName,

  /// A known Cashew default name that maps onto one of this app's categories.
  alias,

  /// The same words were filed under this category before, in this app.
  learnedText,

  /// The words share terms with entries filed under this category before.
  learnedTokens,

  /// The words share terms with the category's own name.
  nameTokens,

  /// Nothing matched.
  none,
}

class CategoryMatch {
  final String? categoryId;
  final double score;
  final MatchSource source;
  const CategoryMatch(this.categoryId, this.score, this.source);

  static const CategoryMatch none = CategoryMatch(null, 0, MatchSource.none);

  /// A match the draft may pre-fill without asking: the name is the same, or
  /// the user has filed these exact words under this category before.
  bool get isConfident => categoryId != null && score >= 0.85;
}

/// The words the matcher reads, reduced to something stable: lower case,
/// Arabic letters unified, diacritics and punctuation gone, spaces collapsed.
String normalizeForMatch(String raw) {
  var s = raw.toLowerCase();
  const arabic = {
    'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ؤ': 'و',
    'ئ': 'ي', 'ـ': '',
  };
  arabic.forEach((from, to) => s = s.replaceAll(from, to));
  s = s.replaceAll(RegExp('[\u064B-\u0652\u0670]'), ''); // tashkeel
  s = s.replaceAll('&', ' and ');
  s = s.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ');
  return s.trim().replaceAll(RegExp(r'\s+'), ' ');
}

Set<String> _terms(String text) => normalizeForMatch(text)
    .split(' ')
    .where((t) => t.length > 2 && !_stopWords.contains(t))
    .toSet();

const _stopWords = <String>{
  'the', 'and', 'for', 'from', 'with', 'payment', 'paid', 'buy', 'bought',
  'في', 'من', 'على', 'عن', 'الى', 'إلى', 'مع', 'دفع', 'دفعة', 'شراء', 'قيمة',
};

/// Maps a Cashew default category name onto this app's seeded category ids
/// (lib/database/cashew_categories.dart). Used only when the names do not
/// already line up, which is what happens with a Cashew install whose
/// categories were left at their defaults.
const _cashewAliases = <String, String>{
  'food and drink': 'cw_food',
  'food and dining': 'cw_food',
  'groceries': 'cw_food_grocery',
  'restaurants': 'cw_food_restaurants',
  'transportation': 'cw_transport',
  'transport': 'cw_transport',
  'shopping': 'cw_shopping',
  'bills and utilities': 'cw_bills',
  'utilities': 'cw_bills_utilities',
  'healthcare': 'cw_health',
  'health': 'cw_health',
  'entertainment': 'cw_lifestyle',
  'personal care': 'cw_lifestyle_selfcare',
  'salary': 'cw_income_salary',
  'income': 'cw_income_salary',
  'other': 'cw_general_misc',
  'miscellaneous': 'cw_general_misc',
  'general': 'cw_general',
  'rent': 'cw_home_rent',
  'education': 'cw_education',
  'travel': 'cw_travel',
  'gifts': 'cw_general_zakat',
};

/// Chooses a category for one row, from the user's categories and history.
class CashewCategoryMatcher {
  final List<AppCategory> categories;
  final Map<String, String> _byName = {};
  final Map<String, Set<String>> _termsByCategory = {};
  final Map<String, String> _learnedExact = {};
  final Map<String, Map<String, int>> _learnedTerms = {};

  CashewCategoryMatcher({
    required this.categories,
    required List<AppTransaction> history,
  }) {
    for (final c in categories) {
      if (c.isSystem) continue;
      _byName.putIfAbsent(normalizeForMatch(c.name), () => c.id);
      if (c.nameAr.isNotEmpty) {
        _byName.putIfAbsent(normalizeForMatch(c.nameAr), () => c.id);
      }
      _termsByCategory[c.id] = _terms('${c.name} ${c.nameAr}');
    }
    _learn(history);
  }

  /// Reads the user's own ledger: which words he has filed under which
  /// category. This is the "learning from how he classified before" part.
  void _learn(List<AppTransaction> history) {
    final byCategory = <String, Set<String>>{};
    for (final t in history) {
      if (!_termsByCategory.containsKey(t.categoryId)) continue;
      final text = normalizeForMatch('${t.description} ${t.note}');
      if (text.isEmpty) continue;
      _learnedExact.putIfAbsent(text, () => t.categoryId);
      final counts = _learnedTerms.putIfAbsent(t.categoryId, () => {});
      for (final term in _terms(text)) {
        counts[term] = (counts[term] ?? 0) + 1;
        byCategory.putIfAbsent(t.categoryId, () => {}).add(term);
      }
    }
  }

  CategoryMatch match(CashewRow row, {required String type}) {
    final wanted = type == 'income' ? 'income' : 'expense';

    // 1. The name Cashew had. The subcategory is the more specific of the
    //    two, so it is tried first.
    for (final raw in [row.subCategoryName, row.categoryName]) {
      final key = normalizeForMatch(raw);
      if (key.isEmpty) continue;
      final id = _byName[key];
      if (id != null && _fitsType(id, wanted)) {
        return CategoryMatch(id, 1.0, MatchSource.exactName);
      }
      final alias = _cashewAliases[key];
      if (alias != null && _fitsType(alias, wanted)) {
        // A default Cashew name is a hint, not a decision: "Other" could be
        // anything, so an alias is always shown for review rather than filed.
        return CategoryMatch(alias, 0.8, MatchSource.alias);
      }
    }

    // 2. The same words, filed before. His own title and note first: the
    //    category name Cashew had is often the only thing that differs, and
    //    letting it into the key would hide an exact hit.
    final texts = <String>[
      normalizeForMatch('${row.title} ${row.note}'),
      normalizeForMatch(row.searchText),
    ].where((t) => t.isNotEmpty).toList();
    for (final text in texts) {
      final learned = _learnedExact[text];
      if (learned != null && _fitsType(learned, wanted)) {
        return CategoryMatch(learned, 0.9, MatchSource.learnedText);
      }
    }
    final text = texts.isEmpty ? '' : texts.first;
    if (text.isEmpty) return CategoryMatch.none;

    // 3. Term overlap with what he filed before, then with category names.
    final terms = _terms(text);
    if (terms.isEmpty) return CategoryMatch.none;

    CategoryMatch best = CategoryMatch.none;
    for (final entry in _learnedTerms.entries) {
      if (!_fitsType(entry.key, wanted)) continue;
      final shared = terms.where(entry.value.containsKey).length;
      if (shared == 0) continue;
      // Two shared words with a real history is a strong signal; one shared
      // word is a hint, never a filing decision.
      final score = (0.55 + 0.1 * shared).clamp(0.0, 0.84).toDouble();
      if (score > best.score) {
        best = CategoryMatch(entry.key, score, MatchSource.learnedTokens);
      }
    }
    if (best.categoryId != null) return best;

    for (final entry in _termsByCategory.entries) {
      if (!_fitsType(entry.key, wanted)) continue;
      final shared = terms.intersection(entry.value).length;
      if (shared == 0) continue;
      final score = (0.5 + 0.1 * shared).clamp(0.0, 0.8).toDouble();
      if (score > best.score) {
        best = CategoryMatch(entry.key, score, MatchSource.nameTokens);
      }
    }
    return best;
  }

  bool _fitsType(String categoryId, String wanted) {
    final c = categories.where((c) => c.id == categoryId).firstOrNull;
    if (c == null) return false;
    return c.type == wanted;
  }
}

/// One account the import would create, or one it would reuse.
class DraftAccount {
  final String name;
  final String currency;
  final bool exists;

  /// False when the user unticked it in the review screen: its lines are then
  /// left out of the import.
  final bool include;
  const DraftAccount({
    required this.name,
    required this.currency,
    required this.exists,
    this.include = true,
  });

  DraftAccount copyWith({bool? include}) => DraftAccount(
        name: name,
        currency: currency,
        exists: exists,
        include: include ?? this.include,
      );
}

/// One transaction the import would write.
///
/// The Cashew row is read-only; anything the user changes in the review screen
/// (by hand or in bulk) lands in an override here, so the row the file gave us
/// and the row that will be filed stay separate and the difference is visible.
class DraftLine {
  final int index;
  final CashewRow row;
  final String? categoryId;
  final double score;
  final MatchSource source;

  /// True when the line must be looked at before it can be filed: no category,
  /// or a category the matcher is not sure about.
  final bool needsReview;

  /// Set when the line is left out; the reason is shown to the user.
  final String? skipReason;

  /// The transfer group this line belongs to, when Cashew had it as a transfer.
  final String? transferPairId;

  final String? accountNameOverride;
  final String? titleOverride;
  final String? noteOverride;
  final double? amountOverride;
  final DateTime? dateOverride;
  final String? currencyOverride;
  final String? typeOverride;

  /// The fee this transfer carries, read off the difference between its two
  /// legs. Set on the outgoing leg only.
  final double transferFee;

  /// A manual balance correction from Cashew: money moved, nothing spent. It
  /// changes the account's balance and writes no transaction.
  final bool isBalanceEdit;

  const DraftLine({
    required this.index,
    required this.row,
    required this.categoryId,
    required this.score,
    required this.source,
    required this.needsReview,
    this.skipReason,
    this.transferPairId,
    this.accountNameOverride,
    this.titleOverride,
    this.noteOverride,
    this.amountOverride,
    this.dateOverride,
    this.currencyOverride,
    this.typeOverride,
    this.transferFee = 0,
    this.isBalanceEdit = false,
  });

  String get type => typeOverride ?? (row.isIncome ? 'income' : 'expense');
  String get accountName => accountNameOverride ?? row.accountName;
  String get title => titleOverride ?? row.title;
  String get note => noteOverride ?? row.note;
  double get amount => amountOverride ?? row.amount;
  DateTime get date => dateOverride ?? row.date;
  String get currency => currencyOverride ?? row.currency;

  bool get isTransfer => transferPairId != null;
  bool get isResolved => skipReason != null || categoryId != null;
  bool get isConfident => categoryId != null && !needsReview;

  /// The text a list row shows: what the user typed, else the note, else the
  /// category Cashew had.
  String get displayText {
    final t = title.trim();
    if (t.isNotEmpty) return t;
    final n = note.trim();
    if (n.isNotEmpty) return n;
    return row.categoryName;
  }

  DraftLine copyWith({
    String? categoryId,
    bool clearCategory = false,
    bool? needsReview,
    String? skipReason,
    bool clearSkip = false,
    String? accountNameOverride,
    String? titleOverride,
    String? noteOverride,
    double? amountOverride,
    DateTime? dateOverride,
    String? currencyOverride,
    String? typeOverride,
  }) =>
      DraftLine(
        index: index,
        row: row,
        categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
        score: categoryId != null && categoryId != this.categoryId ? 1.0 : score,
        source: categoryId != null && categoryId != this.categoryId
            ? MatchSource.exactName
            : source,
        needsReview: needsReview ?? this.needsReview,
        skipReason: clearSkip ? null : (skipReason ?? this.skipReason),
        transferPairId: transferPairId,
        accountNameOverride: accountNameOverride ?? this.accountNameOverride,
        titleOverride: titleOverride ?? this.titleOverride,
        noteOverride: noteOverride ?? this.noteOverride,
        amountOverride: amountOverride ?? this.amountOverride,
        dateOverride: dateOverride ?? this.dateOverride,
        currencyOverride: currencyOverride ?? this.currencyOverride,
        typeOverride: typeOverride ?? this.typeOverride,
        transferFee: transferFee,
        isBalanceEdit: isBalanceEdit,
      );
}

/// The whole proposal the user reviews.
class ImportDraft {
  final CashewExport export;
  final List<DraftAccount> accounts;
  final List<DraftLine> lines;

  /// The app's own currency, so the draft can say which rows are foreign.
  final String mainCurrency;

  const ImportDraft({
    required this.export,
    required this.accounts,
    required this.lines,
    required this.mainCurrency,
  });

  ImportDraft copyWith({
    List<DraftAccount>? accounts,
    List<DraftLine>? lines,
  }) =>
      ImportDraft(
        export: export,
        accounts: accounts ?? this.accounts,
        lines: lines ?? this.lines,
        mainCurrency: mainCurrency,
      );

  List<DraftLine> get included => lines
      .where((l) =>
          l.skipReason == null && (l.categoryId != null || l.isBalanceEdit))
      .toList();

  List<DraftLine> get needsYou => lines
      .where((l) =>
          l.skipReason == null && l.categoryId == null && !l.isBalanceEdit)
      .toList();

  /// Balance corrections, shown apart from the spending: they move money
  /// between what he already had, they are not income and not expense.
  List<DraftLine> get balanceEdits =>
      included.where((l) => l.isBalanceEdit).toList();

  List<DraftLine> get unsure => lines
      .where((l) => l.skipReason == null && l.categoryId != null && l.needsReview)
      .toList();

  List<DraftLine> get confident => lines.where((l) => l.isConfident).toList();

  /// Everything the user should look at: the lines with no category, and the
  /// lines the matcher only guessed at. A guess is never filed as if it were a
  /// match - it sits here until it is confirmed or changed.
  List<DraftLine> get needsAttention => [...needsYou, ...unsure];

  List<DraftLine> get skipped =>
      lines.where((l) => l.skipReason != null).toList();

  /// The currencies that are not the app's own, with how many rows each has.
  /// The rate for a historical entry is the user's call, not ours.
  Map<String, int> get foreignCurrencies {
    final out = <String, int>{};
    for (final l in included) {
      final c = l.currency;
      if (c.isEmpty || c == mainCurrency) continue;
      out[c] = (out[c] ?? 0) + 1;
    }
    return out;
  }

  bool get canImport => needsYou.isEmpty && included.isNotEmpty;

  double get includedTotal => included
      .where((l) => !l.isTransfer && !l.isBalanceEdit)
      .fold(0.0, (sum, l) => sum + (l.type == 'income' ? l.amount : -l.amount));
}

/// Builds the draft from a parsed export and the app's current state.
class CashewDraftBuilder {
  /// A category whose score reaches this is pre-filled without asking.
  static const confidentScore = 0.85;

  static ImportDraft build({
    required CashewExport export,
    required List<Account> accounts,
    required List<AppCategory> categories,
    required List<AppTransaction> history,
    required String mainCurrency,
  }) {
    final matcher =
        CashewCategoryMatcher(categories: categories, history: history);
    final knownAccounts = {
      for (final a in accounts) normalizeForMatch(a.name): a,
    };

    final draftAccounts = <DraftAccount>[];
    for (final name in export.accountNames) {
      final existing = knownAccounts[normalizeForMatch(name)];
      final currency = export.rows
          .where((r) => r.accountName == name && r.currency.isNotEmpty)
          .map((r) => r.currency)
          .firstOrNull ??
          mainCurrency;
      draftAccounts.add(DraftAccount(
        name: existing?.name ?? name,
        currency: existing?.currency ?? currency,
        exists: existing != null,
      ));
    }

    final lines = <DraftLine>[];
    for (var i = 0; i < export.rows.length; i++) {
      final row = export.rows[i];
      final type = row.isIncome ? 'income' : 'expense';
      final pairId = export.transferPairs[i];

      if (row.amount <= 0) {
        lines.add(DraftLine(
          index: i,
          row: row,
          typeOverride: type,
          categoryId: null,
          score: 0,
          source: MatchSource.none,
          needsReview: false,
          skipReason: 'no-amount',
        ));
        continue;
      }

      if (pairId != null) {
        // Both halves of a transfer are written as a pair; the review screen
        // shows them as one line. A category is not asked for: the app has
        // its own transfer category. The fee rides on the outgoing leg, and a
        // pair whose difference is too big to be a fee is flagged instead of
        // having a number invented for it.
        final fee = export.transferFees[pairId] ?? 0;
        final unconfirmed = export.unconfirmedFeePairs.contains(pairId);
        lines.add(DraftLine(
          index: i,
          row: row,
          typeOverride: type,
          categoryId: 'sys_transfer',
          score: 1.0,
          source: MatchSource.exactName,
          needsReview: unconfirmed,
          transferPairId: pairId,
          transferFee: !row.isIncome ? fee : 0,
        ));
        continue;
      }

      if (row.isBalanceCorrection) {
        // Cashew's own balance correction, on its own: money moved without
        // being spent. It becomes a balance edit, never an expense.
        lines.add(DraftLine(
          index: i,
          row: row,
          typeOverride: type,
          categoryId: null,
          score: 1.0,
          source: MatchSource.exactName,
          needsReview: false,
          isBalanceEdit: true,
        ));
        continue;
      }

      final match = matcher.match(row, type: type);
      final needsReview = !match.isConfident;
      lines.add(DraftLine(
        index: i,
        row: row,
        typeOverride: type,
        categoryId: match.categoryId,
        score: match.score,
        source: match.source,
        needsReview: needsReview,
      ));
    }

    return ImportDraft(
      export: export,
      accounts: draftAccounts,
      lines: lines,
      mainCurrency: mainCurrency,
    );
  }
}

/// A change the user made to a set of lines at once. Only the fields that are
/// set are applied; everything else on the line stays as it was, so a bulk edit
/// of the category cannot quietly move an account.
class BulkEdit {
  final String? categoryId;
  final String? accountName;
  final String? type;
  final DateTime? date;
  final double? amount;
  final String? title;
  final String? note;
  final String? currency;

  const BulkEdit({
    this.categoryId,
    this.accountName,
    this.type,
    this.date,
    this.amount,
    this.title,
    this.note,
    this.currency,
  });

  bool get isEmpty =>
      categoryId == null &&
      accountName == null &&
      type == null &&
      date == null &&
      amount == null &&
      title == null &&
      note == null &&
      currency == null;
}

/// Applies [edit] to [line].
///
/// Changing a line's direction can leave its category pointing the wrong way,
/// so a category that no longer fits the new direction is cleared and the line
/// goes back to "needs your call" rather than being filed under something that
/// does not belong there.
DraftLine applyBulkEdit(
  DraftLine line,
  BulkEdit edit, {
  required List<AppCategory> categories,
}) {
  var next = line;
  final type = edit.type ?? next.type;

  if (edit.type != null) {
    next = next.copyWith(typeOverride: edit.type);
  }
  if (edit.accountName != null) {
    next = next.copyWith(accountNameOverride: edit.accountName);
  }
  if (edit.date != null) next = next.copyWith(dateOverride: edit.date);
  if (edit.amount != null) next = next.copyWith(amountOverride: edit.amount);
  if (edit.title != null) next = next.copyWith(titleOverride: edit.title);
  if (edit.note != null) next = next.copyWith(noteOverride: edit.note);
  if (edit.currency != null) {
    next = next.copyWith(currencyOverride: edit.currency!.toUpperCase());
  }
  if (edit.categoryId != null) {
    final fits = categories
        .where((c) => c.id == edit.categoryId && c.type == type)
        .isNotEmpty;
    if (fits) {
      next = next.copyWith(
        categoryId: edit.categoryId,
        needsReview: false,
        clearSkip: true,
      );
    }
  }

  // Whatever the edit did, a category that does not match the line's direction
  // is not allowed to stay.
  final current = next.categoryId;
  if (current != null && !next.isTransfer) {
    final fits = categories
        .where((c) => c.id == current && c.type == next.type)
        .isNotEmpty;
    if (!fits) {
      next = next.copyWith(clearCategory: true, needsReview: true);
    }
  }
  return next;
}
