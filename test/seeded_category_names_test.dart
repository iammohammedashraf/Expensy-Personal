// The seeded categories have an Arabic name, and a rename keeps the name he
// typed. The Arabic lives with the seed; nothing is written to the rows.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/database/cashew_categories.dart';
import 'package:expensy/l10n/app_localizations_ar.dart';
import 'package:expensy/l10n/app_localizations_en.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';

AppCategory _row(CashewCat c, {String? name}) => AppCategory(
      id: c.id,
      name: name ?? c.name,
      type: c.type,
      colorValue: c.color,
    );

void main() {
  final ar = AppLocalizationsAr();
  final en = AppLocalizationsEn();

  test('every seeded category reads Arabic on an Arabic screen', () {
    final seeded = [...kCashewCategories, ...kSystemCategories];
    expect(seeded, isNotEmpty);
    final stillEnglish = <String>[];
    for (final c in seeded) {
      final shown = AppProvider.localizeCategoryName(_row(c), ar);
      if (shown == c.name) stillEnglish.add('${c.id} (${c.name})');
      expect(c.nameAr.trim(), isNotEmpty, reason: '${c.id} has no Arabic name');
    }
    expect(stillEnglish, isEmpty,
        reason: 'these seeds still read English in Arabic: $stillEnglish');
  });

  test('the same seeds read their English name on an English screen', () {
    for (final c in [...kCashewCategories, ...kSystemCategories]) {
      expect(AppProvider.localizeCategoryName(_row(c), en), c.name);
    }
  });

  test('a renamed category keeps the name he typed', () {
    final bills = kCashewCategories.firstWhere((c) => c.id == 'cw_bills');
    expect(
      AppProvider.localizeCategoryName(_row(bills, name: 'فواتير البيت'), ar),
      'فواتير البيت',
    );
    expect(
      AppProvider.localizeCategoryName(_row(bills, name: 'House bills'), en),
      'House bills',
    );
  });
}
