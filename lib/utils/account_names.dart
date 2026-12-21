// lib/utils/account_names.dart
//
// One place that decides what an account is called on screen.
//
// A card that sits under a bank is not its own brand: it is that bank's card,
// and its stored name is often just the bank's name again, which is how two
// rows both read "NBE" one under the other. The name drawn for a card is
// therefore the account it draws on, then the card's kind, then the last four
// digits: `CIB Debit Card ***2812`.
//
// A sub-account that is not a card keeps its own label under its parent's
// name: `<parent> <its own label>`.
import '../models/models.dart';

/// The word for a card's kind, as it reads inside the card's own name.
String cardKindLabel(String type) {
  switch (type) {
    case 'debit':
      return 'Debit';
    case 'credit':
      return 'Credit';
    case 'prepaid':
      return 'Prepaid';
    case 'paylater':
      return 'Paylater';
    default:
      return 'Card';
  }
}

/// What [a] is called when it is drawn: its parent's name and its own kind for
/// a card that hangs under an account, `<parent> <label>` for any other child,
/// and its stored name for a top-level account.
String accountDisplayName(Account a, Iterable<Account> all) {
  final parentId = a.linkedAccountId;
  if (parentId == null || parentId.isEmpty) return a.name;
  Account? parent;
  for (final p in all) {
    if (p.id == parentId) {
      parent = p;
      break;
    }
  }
  if (parent == null || parent.id == a.id) return a.name;
  final parentName = parent.name.trim();
  if (parentName.isEmpty) return a.name;
  if (a.isCard) {
    final kind = cardKindLabel(a.type);
    final last4 = (a.cardNumberLast4 ?? '').trim();
    return last4.isEmpty
        ? '$parentName $kind Card'
        : '$parentName $kind Card ***$last4';
  }
  final own = a.name.trim();
  if (own.isEmpty || own.toLowerCase() == parentName.toLowerCase()) {
    return parentName;
  }
  return '$parentName $own';
}
