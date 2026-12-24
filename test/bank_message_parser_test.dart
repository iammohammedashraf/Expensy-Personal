// test/bank_message_parser_test.dart
//
// The shapes the reader is held to.
//
// Every fixture here is a message shape Egyptian banks send, written out in
// the form they send it: the amount with its currency, the card's last four
// digits, the merchant, the day. They are fixtures, not his messages - the
// real ones are in his phone, and the review screen is where the reading meets
// them. What this file pins down is that each shape reads the same way every
// time, and that a message the reader cannot read says so instead of guessing.
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/services/bank_message_parser.dart';

void main() {
  final received = DateTime(2026, 12, 24, 11, 30);

  BankParse read(String body) =>
      BankMessageParser.read(body, receivedAt: received);

  group('a charge on the card', () {
    test('English purchase with merchant, card and date', () {
      final p = read(
          'CIB: Purchase of EGP 250.00 on card ending 4821 at CARREFOUR on 22/12 14:32. Available limit EGP 58,750.00');
      expect(p.kind, BankMessageKind.charge);
      expect(p.amount, 250.00);
      expect(p.currency, 'EGP');
      expect(p.last4, '4821');
      expect(p.merchant, 'CARREFOUR');
      expect(p.date, DateTime(2026, 12, 22));
    });

    test('amount written before the currency', () {
      final p = read('Card 4821: 1,240.75 EGP spent at UBER on 23/12/2026');
      expect(p.kind, BankMessageKind.charge);
      expect(p.amount, 1240.75);
      expect(p.currency, 'EGP');
      expect(p.last4, '4821');
      expect(p.merchant, 'UBER');
      expect(p.date, DateTime(2026, 12, 23));
    });

    test('Arabic message with Arabic-Indic digits', () {
      final p = read(
          'البنك: خصم بمبلغ ٣٤٥٫٥٠ جنيه من بطاقة تنتهي بـ ٤٨٢١ لدى كارفور بتاريخ ٢٢/١٢');
      expect(p.kind, BankMessageKind.charge);
      expect(p.amount, 345.50);
      expect(p.currency, 'EGP');
      expect(p.last4, '4821');
      expect(p.merchant, 'كارفور');
      expect(p.date, DateTime(2026, 12, 22));
    });

    test('masked card number', () {
      final p = read('Purchase EGP 89.00 card no. ****4821 at NETFLIX on 20/12');
      expect(p.kind, BankMessageKind.charge);
      expect(p.amount, 89.00);
      expect(p.last4, '4821');
      expect(p.merchant, 'NETFLIX');
    });
  });

  group('money coming back', () {
    test('a payment received is a payment, not a charge', () {
      final p = read(
          'CIB: Payment received of EGP 1,000.00 on card ending 4821. Thank you.');
      expect(p.kind, BankMessageKind.payment);
      expect(p.amount, 1000.00);
      expect(p.last4, '4821');
      expect(p.merchant, isNull);
    });

    test('a refund is a payment', () {
      final p = read('Refund of EGP 120.00 credited to card ending 4821');
      expect(p.kind, BankMessageKind.payment);
      expect(p.amount, 120.00);
    });
  });

  group('the monthly statement', () {
    test('total due, minimum due and due date', () {
      final p = read(
          'CIB Credit Card statement for period ending 25/12/2026. Total due EGP 7,420.50. '
          'Minimum due EGP 371.03. Due date 10/01/2027.');
      expect(p.kind, BankMessageKind.statement);
      expect(p.amount, 7420.50);
      expect(p.currency, 'EGP');
      expect(p.date, DateTime(2026, 12, 25));
      expect(p.minimumDue, 371.03);
      expect(p.dueDate, DateTime(2027, 1, 10));
    });

    test('Arabic statement', () {
      final p = read(
          'كشف حساب بطاقة ٤٨٢١ عن فترة تنتهي في ٢٥/١٢/٢٠٢٦. المبلغ المستحق ٧٤٢٠٫٥٠ جنيه. الحد الأدنى ٣٧١٫٠٣ جنيه.');
      expect(p.kind, BankMessageKind.statement);
      expect(p.amount, 7420.50);
      expect(p.date, DateTime(2026, 12, 25));
      expect(p.minimumDue, 371.03);
    });
  });

  group('what the reader refuses to guess', () {
    test('an OTP is not a transaction', () {
      final p = read('Your CIB verification code is 483920. Do not share it.');
      expect(p.kind, BankMessageKind.unknown);
      expect(p.amount, isNull);
      expect(p.isWritable, isFalse);
    });

    test('a balance notice has an amount but no direction', () {
      final p = read('Your available balance is EGP 12,300.00');
      expect(p.kind, BankMessageKind.unknown);
      expect(p.amount, 12300.00);
      expect(p.isWritable, isFalse);
    });

    test('a charge with no amount is not writable', () {
      final p = read('A purchase was made on your card ending 4821');
      expect(p.isWritable, isFalse);
    });

    test('a merchant is never a number', () {
      final p = read('Purchase of EGP 50.00 at 12345 on card ending 4821');
      expect(p.merchant, isNull);
    });

    test('a date that is not a date is dropped, not invented', () {
      final p = read('Purchase of EGP 50.00 at SHOP on 45/19/2026');
      expect(p.date, isNull);
    });
  });

  group('sender matching', () {
    test('the same number in three forms is one sender', () {
      expect(BankMessageParser.senderMatches('+201001234567', '01001234567'),
          isTrue);
      expect(BankMessageParser.senderMatches('00201001234567', '+201001234567'),
          isTrue);
      expect(BankMessageParser.senderMatches('0100 123 4567', '01001234567'),
          isTrue);
    });

    test('a bank id matches the longer form the phone carries', () {
      expect(BankMessageParser.senderMatches('CIB', 'CIB'), isTrue);
      expect(BankMessageParser.senderMatches('CIB Egypt', 'CIB'), isTrue);
      expect(BankMessageParser.senderMatches('cib', 'CIB'), isTrue);
    });

    test('another sender does not match', () {
      expect(BankMessageParser.senderMatches('Vodafone', 'CIB'), isFalse);
      expect(BankMessageParser.senderMatches('01001234567', 'CIB'), isFalse);
    });
  });

  test('a year-less date from last December is dated last year', () {
    final p = BankMessageParser.read(
        'Purchase of EGP 10.00 on card ending 4821 on 28/12',
        receivedAt: DateTime(2027, 1, 3));
    expect(p.date, DateTime(2026, 12, 28));
  });
}
