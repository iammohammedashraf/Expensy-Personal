// test/bank_transfer_test.dart
//
// Stage 2: a message that moves money between two of his accounts is a
// transfer, and one that does not say where it went is not guessed at.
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
      id: 'acc_bank',
      name: 'CIB Current',
      type: 'bank',
      balance: 26400,
      currency: 'EGP',
      colorValue: 0xFF1E88E5,
      cardNumberLast4: '1234',
    ));
    await app.addAccount(Account(
      id: 'acc_card',
      name: 'CIB Credit',
      type: 'credit',
      balance: -7420.5,
      currency: 'EGP',
      colorValue: 0xFF8E24AA,
      cardNumberLast4: '4821',
      statementDay: 25,
      dueDay: 10,
      creditLimit: 60000,
    ));
    await app.load();
    return app;
  }

  Future<BankMessage> store(AppProvider app, String body,
      {String id = 'sms:t1'}) async {
    final received = DateTime(2026, 12, 24, 9);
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

  group('the reading', () {
    test('a move between two accounts reads as a transfer, with its fee', () {
      final p = BankMessageParser.read(
          'CIB: Transfer of EGP 5,000.00 from account ending 1234 to account ending 4821 on 23/12. Fees EGP 25.00',
          receivedAt: DateTime(2026, 12, 24));
      expect(p.kind, BankMessageKind.transfer);
      expect(p.amount, 5000.00);
      expect(p.last4, '1234');
      expect(p.toLast4, '4821');
      expect(p.feeAmount, 25.00);
      expect(p.date, DateTime(2026, 12, 23));
    });

    test('the Arabic form reads the same way', () {
      final p = BankMessageParser.read(
          'تحويل بمبلغ ٥٠٠٠٫٠٠ جنيه من حساب ١٢٣٤ إلى حساب ٤٨٢١ بتاريخ ٢٣/١٢، والرسوم ٢٥٫٠٠ جنيه',
          receivedAt: DateTime(2026, 12, 24));
      expect(p.kind, BankMessageKind.transfer);
      expect(p.amount, 5000.00);
      expect(p.last4, '1234');
      expect(p.toLast4, '4821');
      expect(p.feeAmount, 25.00);
    });

    test('a purchase with the word transfer in it stays a charge', () {
      final p = BankMessageParser.read(
          'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12',
          receivedAt: DateTime(2026, 12, 24));
      expect(p.kind, BankMessageKind.charge);
    });
  });

  group('what accepting writes', () {
    test('a transfer between two of his accounts is written as a transfer',
        () async {
      final app = await seeded();
      final m = await store(app,
          'CIB: Transfer of EGP 5,000.00 from account ending 1234 to account ending 4821 on 23/12. Fees EGP 25.00');

      final outcome = await app.decideBankMessage(m, accept: true);

      expect(outcome, BankDecision.transferWritten);
      final legs = app.transactions
          .where((t) => t.categoryId == 'sys_transfer')
          .toList();
      expect(legs.length, 2, reason: 'a transfer is two legs, one transaction');
      expect(legs.first.transferGroupId, legs.last.transferGroupId);
      final fee = app.transactions
          .where((t) => t.categoryId == 'sys_transfer_fee')
          .toList();
      expect(fee.length, 1, reason: 'the fee is one row inside the transfer');
      expect(fee.first.amount, 25.00);
      expect(fee.first.feeGroupId, legs.first.transferGroupId,
          reason: 'the fee belongs to the transfer, not to a transaction of '
              'its own');
      // Nothing was written as a plain expense.
      expect(app.transactions.where((t) => t.type == 'expense' && !t.isTransfer).length,
          1, reason: 'only the fee row is an expense, and it carries the group');
    });

    test('a transfer to an account the app does not hold is not guessed',
        () async {
      final app = await seeded();
      final m = await store(app,
          'CIB: Transfer of EGP 900.00 from account ending 1234 to account ending 9999 on 23/12');

      final outcome = await app.decideBankMessage(m, accept: true);

      expect(outcome, BankDecision.needsDestination);
      expect(app.transactions, isEmpty);
      expect(app.bankMessages.first.isPending, isTrue);
    });

    test('he picks the missing account, and then it is written', () async {
      final app = await seeded();
      final m = await store(app,
          'CIB: Transfer of EGP 900.00 from account ending 1234 to account ending 9999 on 23/12');

      // The edit is kept on the message; accepting is what writes it, and it
      // writes with his choice rather than the reader's.
      await app.saveBankEdit(
        m,
        const BankDraft(toAccountId: 'acc_card', isTransfer: true),
      );
      final edited = app.bankMessages.firstWhere((x) => x.id == m.id);
      expect(edited.draft?.toAccountId, 'acc_card');
      final outcome = await app.decideBankMessage(edited, accept: true);

      expect(outcome, BankDecision.transferWritten);
      final legs = app.transactions
          .where((t) => t.categoryId == 'sys_transfer')
          .toList();
      expect(legs.length, 2);
      expect(legs.map((t) => t.accountId).toSet(), {'acc_bank', 'acc_card'});
    });

    test('turning the transfer flag off writes an expense instead', () async {
      final app = await seeded();
      final m = await store(app,
          'CIB: Transfer of EGP 300.00 from account ending 1234 to account ending 4821 on 23/12');

      await app.saveBankEdit(
        m,
        const BankDraft(isTransfer: false, categoryId: 'cw_general_misc'),
      );
      final edited = app.bankMessages.firstWhere((x) => x.id == m.id);
      final outcome = await app.decideBankMessage(edited, accept: true);

      expect(outcome, BankDecision.entryWritten);
      expect(app.transactions.length, 1);
      expect(app.transactions.first.isTransfer, isFalse);
      expect(app.transactions.first.amount, 300.00);
    });

    test('an edit after the fact rewrites the entry', () async {
      final app = await seeded();
      final m = await store(app,
          'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12');
      await app.decideBankMessage(m, accept: true);
      expect(app.transactions.length, 1);

      final accepted = app.bankMessages.first;
      expect(accepted.isAccepted, isTrue);

      final outcome = await app.saveBankEdit(
        accepted,
        const BankDraft(amount: 260.00, description: 'Carrefour City Stars'),
      );

      expect(outcome, BankDecision.entryWritten);
      final live = app.transactions.where((t) => t.type == 'expense').toList();
      expect(live.length, 1, reason: 'the old entry was replaced, not added to');
      expect(live.first.amount, 260.00);
      expect(live.first.description, 'Carrefour City Stars');
    });
  });
}
