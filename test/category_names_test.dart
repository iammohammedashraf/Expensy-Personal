import 'dart:io';

import 'package:drift/native.dart';
import 'package:expensy/database/app_database.dart';
import 'package:expensy/l10n/app_localizations.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    AppDatabase.setInstanceForTesting(db);
  });

  tearDown(() async {
    await db.close();
    AppDatabase.setInstanceForTesting(null);
  });

  AppCategory cat(String name, String nameAr) => AppCategory(
        id: 'c1',
        name: name,
        nameAr: nameAr,
        type: 'expense',
        colorValue: 0xFF000000,
      );

  test('the Arabic name survives a round trip and a backup without it', () {
    final withArabic = cat('Internet', 'إنترنت');
    final back = AppCategory.fromMap(withArabic.toMap());
    expect(back.name, 'Internet');
    expect(back.nameAr, 'إنترنت');

    // A backup written before the field existed has no name_ar key at all.
    final legacy = AppCategory.fromMap({
      'id': 'c1',
      'name': 'Internet',
      'type': 'expense',
      'color_value': 0xFF000000,
    });
    expect(legacy.name, 'Internet');
    expect(legacy.nameAr, '');
  });

  test('the app shows the interface language and falls back when it is empty',
      () {
    final both = cat('Internet', 'إنترنت');
    expect(AppProvider.categoryNameForLocale(both, 'en'), 'Internet');
    expect(AppProvider.categoryNameForLocale(both, 'ar'), 'إنترنت');

    // Arabic left empty: the English name is shown, never a blank.
    final englishOnly = cat('Internet', '');
    expect(AppProvider.categoryNameForLocale(englishOnly, 'ar'), 'Internet');

    // English empty (only possible through an odd import): the Arabic name is
    // shown rather than nothing.
    final arabicOnly = cat('', 'إنترنت');
    expect(AppProvider.categoryNameForLocale(arabicOnly, 'en'), 'إنترنت');
    expect(AppProvider.categoryNameForLocale(arabicOnly, 'ar'), 'إنترنت');
  });

  testWidgets('the display follows the app language end to end', (tester) async {
    final provider = AppProvider();
    addTearDown(provider.dispose);
    provider.categories = [cat('Internet', 'إنترنت')];

    Future<void> pump(Locale locale) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: Builder(
            builder: (ctx) => Text(
              provider.categoryDisplayName('c1',
                  l10n: AppLocalizations.of(ctx)!),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(const Locale('en'));
    expect(find.text('Internet'), findsOneWidget);
    await pump(const Locale('ar'));
    expect(find.text('إنترنت'), findsOneWidget);
  });

  test('a database from schema 41 gains the column and keeps every name',
      () async {
    final file = File(
        '${Directory.systemTemp.path}/expensy_nam_ar_${DateTime.now().microsecondsSinceEpoch}.sqlite');
    addTearDown(() {
      if (file.existsSync()) file.deleteSync();
    });

    var old = AppDatabase(NativeDatabase(file));
    await old.customInsert(
      "INSERT INTO categories (id, name, name_ar, type, color_value,"
      " icon_code_point, order_index) VALUES"
      " ('c1', 'Internet', 'إنترنت', 'expense', 0, 0, 0)",
    );
    await old.customStatement('ALTER TABLE categories DROP COLUMN name_ar');
    await old.customStatement('PRAGMA user_version = 41');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    final rows = await upgraded
        .customSelect(
            "SELECT id, name, name_ar FROM categories WHERE id = 'c1'")
        .get();
    expect(rows.single.data['name'], 'Internet');
    expect(rows.single.data['name_ar'], '',
        reason: 'the column arrives empty, so the English name is shown');
    await upgraded.close();
  });
}
