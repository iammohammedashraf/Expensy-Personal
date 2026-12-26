// The two count labels read the way Arabic counts, at every count that picks a
// different branch: none, one, two, a few, and eleven.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/l10n/app_localizations_ar.dart';

void main() {
  final ar = AppLocalizationsAr();

  test('the card count label counts the way Arabic counts', () {
    expect(ar.accounts_cardCountLabel(0, '0'), 'لا بطاقات');
    expect(ar.accounts_cardCountLabel(1, '1'), 'بطاقة واحدة');
    expect(ar.accounts_cardCountLabel(2, '2'), 'بطاقتان');
    expect(ar.accounts_cardCountLabel(3, '3'), '3 بطاقات');
    expect(ar.accounts_cardCountLabel(7, '7'), '7 بطاقات');
    expect(ar.accounts_cardCountLabel(11, '11'), '11 بطاقة');
  });

  test('the account count label counts the way Arabic counts', () {
    expect(ar.accounts_countLabel(0, '0'), 'لا حسابات');
    expect(ar.accounts_countLabel(1, '1'), 'حساب واحد');
    expect(ar.accounts_countLabel(2, '2'), 'حسابان');
    expect(ar.accounts_countLabel(3, '3'), '3 حسابات');
    expect(ar.accounts_countLabel(7, '7'), '7 حسابات');
    expect(ar.accounts_countLabel(11, '11'), '11 حساب');
  });
}
