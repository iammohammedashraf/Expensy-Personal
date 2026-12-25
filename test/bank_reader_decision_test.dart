// test/bank_reader_decision_test.dart
//
// The stage-1 rule, as a test: nothing is written until he accepts, and a
// rejected message writes nothing at all.
//
// The account, the entry and the statement slot are read back from the app's
// own state after the decision, not from the row that recorded it, because the
// promise is about his accounts and not about the reader's bookkeeping.
import 'dart:convert';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/database/app_database.dart';
import 'package:expensy/models/models.dart';
import 'package:expensy/providers/app_provider.dart';
import 'package:expensy/services/bank_message_parser.dart';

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
  });

  Future<AppProvider> seeded() async {
    final app = AppProvider();
    await app.load();
    await app.addAccount(Account(
      id: 'card1',
      name: 'CIB Credit',
      type: 'credit',
      balance: -500,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      cardNumberLast4: '4821',
      statementDay: 25,
      dueDay: 10,
      creditLimit: 20000,
    ));
    await app.load();
    return app;
  }

  Future<BankMessage> store(AppProvider app, String body,
      {String id = 'sms:1', DateTime? at}) async {
    final received = at ?? DateTime(2026, 12, 24, 9);
    final parse = BankMessageParser.read(body, receivedAt: received);
    await db.customStatement(
      'INSERT INTO bank_messages '
      '(id, sender, body, received_at, stored_at, state, parse_json) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        'CIB',
        body,
        received.toIso8601String(),
        received.toIso8601String(),
        'pending',
        jsonEncode(parse.toJson()),
      ],
    );
    await app.loadBankMessages();
    return app.bankMessages.firstWhere((m) => m.id == id);
  }

  test('a rejected message writes nothing', () async {
    final app = await seeded();
    final before = app.accounts.first.balance;
    final m = await store(app,
        'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12');

    final outcome = await app.decideBankMessage(m, accept: false);

    expect(outcome, BankDecision.rejected);
    expect(app.transactions, isEmpty,
        reason: 'a rejected message must not create an entry');
    expect(app.accounts.first.balance, before,
        reason: 'a rejected message must not move a balance');
    final row = await db
        .customSelect('SELECT state FROM bank_messages WHERE id = ?',
            variables: [Variable.withString(m.id)])
        .getSingle();
    expect(row.data['state'], 'rejected');
  });

  test('an accepted charge writes one entry on the card it names', () async {
    final app = await seeded();
    final m = await store(app,
        'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12');

    final outcome = await app.decideBankMessage(m, accept: true);

    expect(outcome, BankDecision.entryWritten);
    expect(app.transactions.length, 1);
    final tx = app.transactions.first;
    expect(tx.type, 'expense');
    expect(tx.amount, 250.00);
    expect(tx.accountId, 'card1');
    expect(tx.description, 'CARREFOUR');
    expect(tx.date, DateTime(2026, 12, 22));
    expect(tx.note, contains('Purchase of EGP 250.00'),
        reason: 'the raw message stays with the entry it produced');
  });

  test('the same amount on the same day is linked, not doubled', () async {
    final app = await seeded();
    await app.addTransaction(AppTransaction(
      id: 'existing',
      type: 'expense',
      amount: 250.00,
      description: 'Carrefour',
      accountId: 'card1',
      categoryId: 'cw_general_misc',
      date: DateTime(2026, 12, 22),
    ));
    final m = await store(app,
        'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12');

    final outcome = await app.decideBankMessage(m, accept: true);

    expect(outcome, BankDecision.alreadyRecorded);
    expect(app.transactions.length, 1);
    expect(app.bankMessages.first.transactionId, 'existing');
  });

  test('an accepted payment adds no entry', () async {
    final app = await seeded();
    final m = await store(
        app, 'CIB: Payment received of EGP 1,000.00 on card ending 4821');

    final outcome = await app.decideBankMessage(m, accept: true);

    expect(outcome, BankDecision.acceptedNothing);
    expect(app.transactions, isEmpty);
  });

  test('a message naming a card the app does not hold stays pending',
      () async {
    final app = await seeded();
    final m = await store(app,
        'CIB: Purchase of EGP 90.00 on card ending 9999 at UBER on 22/12');

    final outcome = await app.decideBankMessage(m, accept: true);

    expect(outcome, BankDecision.needsAccount);
    expect(app.transactions, isEmpty);
    expect(app.bankMessages.first.isPending, isTrue);
  });

  test('an accepted statement message writes nothing at all', () async {
    // His statement comes by email («كشف الحساب بيوصلني ايميل»), so a statement
    // message can be recognised and accepted, and still write nothing: the
    // figure on the card is the one he types.
    final app = await seeded();
    final card = app.accounts.first;
    final before = app.getCreditCardStatement(card).statementBalance;

    final m = await store(app,
        'CIB Credit Card statement for card ending 4821, period ending 25/12/2026. '
        'Total due EGP 7,420.50. Minimum due EGP 371.03. Due date 10/01/2027.');

    final outcome = await app.decideBankMessage(m, accept: true);

    expect(outcome, BankDecision.statementMessage);
    expect(app.transactions, isEmpty);
    expect(app.accounts.first.statementAmount, isNull,
        reason: 'a message never fills the statement figure');
    expect(app.getCreditCardStatement(app.accounts.first).statementBalance,
        before);
  });

  test('the typed figure is stored, and the card reads it', () async {
    final app = await seeded();
    final card = app.accounts.first;
    final calculated = app.getCreditCardStatement(card);
    final closed = calculated.statementDate!;

    await app.setCardStatement(
      account: card,
      amount: 5000.00,
      closedOn: closed,
      source: StatementSource.typed,
    );

    final statement = app.getCreditCardStatement(app.accounts.first);
    expect(statement.statementBalance, 5000.00);
    expect(statement.statementSource, StatementSource.typed);
  });

  test('a statement figure from an older cycle is not used', () async {
    final app = await seeded();
    final card = app.accounts.first;
    final calculated = app.getCreditCardStatement(card);
    final old = DateTime(calculated.statementDate!.year - 1, 1, 1);

    await app.setCardStatement(
        account: card, amount: 999, closedOn: old, source: StatementSource.typed);
    await app.load();

    final statement = app.getCreditCardStatement(app.accounts.first);
    expect(statement.statementSource, StatementSource.calculated);
    expect(statement.statementBalance, isNot(999));
  });
}
