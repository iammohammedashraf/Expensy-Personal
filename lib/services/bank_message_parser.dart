// lib/services/bank_message_parser.dart
//
// What the bank wrote, read back as fields.
//
// A bank message is a sentence written for a person, not for a machine: the
// same bank writes the amount first in one message and last in another, says
// "card ending 4821" in English and "بطاقة ...٤٨٢١" in Arabic, and shortens
// the year away. So the reader is a list of small, separate questions asked of
// the same text - what kind of message is this, how much, which way, which
// card, where, when - and it answers each one only when the text actually
// says so. A field it cannot find stays null rather than guessed: a wrong
// merchant is a wrong row he has to notice, and a guessed date is a wrong
// month he has to correct.
//
// Nothing here touches the database, the phone or the clock: it is a pure
// function of (text, sender, received at), which is what makes the fixtures in
// test/bank_message_parser_test.dart able to hold it to a shape.

import 'dart:convert';

/// What a message is, as far as the reader can tell.
enum BankMessageKind {
  /// Money left the card: a purchase, a debit, a withdrawal.
  charge,

  /// Money came back to the card: a payment, a refund, a reversal.
  payment,

  /// The monthly statement: what is due, by when.
  statement,

  /// Money moved from one of his accounts to another: a transfer, not a
  /// purchase. Whether both ends are accounts the app holds is the app's
  /// question, not the parser's - this only says the bank described a move
  /// between two accounts.
  transfer,

  /// Recognised as the bank's, but not as any of the above.
  unknown,
}

/// One message, read.
class BankParse {
  final BankMessageKind kind;

  /// The transaction amount (for a statement, the total due).
  final double? amount;

  /// The currency the message names, upper case ('EGP'), or '' when it names
  /// none and the account's own currency has to stand in.
  final String currency;

  /// The last four digits of the card or account the message is about. On a
  /// transfer this is the account the money left.
  final String? last4;

  /// On a transfer, the last four digits of the account the money went to.
  final String? toLast4;

  /// The fee the bank charged for the move, when the message names one. It is
  /// part of the same transaction, never a row of its own.
  final double? feeAmount;

  /// Where the money went, when the message says. Already trimmed of the
  /// punctuation that follows it in the sentence.
  final String? merchant;

  /// The day the transaction happened, when the message dates it.
  final DateTime? date;

  /// A statement's own figures: the minimum due and the day it must be paid.
  final double? minimumDue;
  final DateTime? dueDate;

  /// How many of the five things stage 1 needs - amount, direction, last4,
  /// date, and a kind - were read. The review screen draws this as a
  /// confidence dot so a half-read message is visible as half-read.
  final int fieldsRead;

  const BankParse({
    required this.kind,
    this.amount,
    this.currency = '',
    this.last4,
    this.toLast4,
    this.feeAmount,
    this.merchant,
    this.date,
    this.minimumDue,
    this.dueDate,
    this.fieldsRead = 0,
  });

  /// True when the reader would write an entry for this message if he accepts
  /// it: a charge with an amount and a card to put it on.
  bool get isWritable => amount != null &&
      (kind == BankMessageKind.charge || kind == BankMessageKind.transfer);

  /// A transfer the message placed between two accounts it named.
  bool get isTransfer => kind == BankMessageKind.transfer;

  bool get isStatement => kind == BankMessageKind.statement && amount != null;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'amount': amount,
        'currency': currency,
        'last4': last4,
        'toLast4': toLast4,
        'feeAmount': feeAmount,
        'merchant': merchant,
        'date': date?.toIso8601String(),
        'minimumDue': minimumDue,
        'dueDate': dueDate?.toIso8601String(),
        'fieldsRead': fieldsRead,
      };

  static BankParse fromJson(Map<String, dynamic> m) => BankParse(
        kind: BankMessageKind.values.firstWhere(
          (k) => k.name == m['kind'],
          orElse: () => BankMessageKind.unknown,
        ),
        amount: (m['amount'] as num?)?.toDouble(),
        currency: (m['currency'] as String?) ?? '',
        last4: m['last4'] as String?,
        toLast4: m['toLast4'] as String?,
        feeAmount: (m['feeAmount'] as num?)?.toDouble(),
        merchant: m['merchant'] as String?,
        date: _parseIso(m['date'] as String?),
        minimumDue: (m['minimumDue'] as num?)?.toDouble(),
        dueDate: _parseIso(m['dueDate'] as String?),
        fieldsRead: (m['fieldsRead'] as num?)?.toInt() ?? 0,
      );

  static BankParse? fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return BankParse.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static DateTime? _parseIso(String? s) =>
      (s == null || s.isEmpty) ? null : DateTime.tryParse(s);
}

/// The one reader. See the file header for what it will and will not claim.
class BankMessageParser {
  BankMessageParser._();

  /// Bumped whenever the answers change, so a stored parse can be told apart
  /// from one this version would produce.
  static const int version = 1;

  /// The currency codes Egyptian banks write, and the Arabic words for them.
  static const Map<String, String> _currencyWords = {
    'EGP': 'EGP',
    'LE': 'EGP',
    'L.E': 'EGP',
    'ج.م': 'EGP',
    'جنيه': 'EGP',
    'USD': 'USD',
    'US\$': 'USD',
    'دولار': 'USD',
    'EUR': 'EUR',
    'يورو': 'EUR',
    'GBP': 'GBP',
    'SAR': 'SAR',
    'ريال': 'SAR',
    'AED': 'AED',
    'درهم': 'AED',
  };

  /// Words that say money left the card. Lower case, matched on the
  /// normalised text.
  static const List<String> _chargeWords = [
    'purchase', 'debit', 'debited', 'charged', 'charge of', 'withdrawal',
    'cash advance', 'spent', 'transaction of', 'payment of',
    'شراء', 'خصم', 'مدين', 'سحب', 'مشتريات', 'دفع',
  ];

  /// Words that say money came back to the card.
  static const List<String> _paymentWords = [
    'payment received', 'received payment', 'credit', 'credited', 'refund',
    'reversal', 'reversed', 'settlement received',
    'سداد', 'إيداع', 'دائن', 'استرداد', 'دفعة',
  ];

  /// Words that say the money moved between two accounts rather than out to
  /// a shop.
  static const List<String> _transferWords = [
    'transfer', 'transferred', 'own account', 'between your accounts',
    'تحويل', 'حوالة', 'بين حساباتك', 'إلى حسابك', 'الى حسابك',
  ];

  /// Words that make a message a statement rather than a single transaction.
  static const List<String> _statementWords = [
    'statement', 'billing cycle', 'amount due', 'total due', 'minimum due',
    'due date', 'كشف حساب', 'كشف الحساب', 'بيان الحساب', 'المبلغ المستحق',
    'الحد الأدنى', 'تاريخ الاستحقاق',
  ];

  /// Reads one message. [receivedAt] is when the phone got it, which is the
  /// year a message without a year means and the fallback for a message with
  /// no date at all.
  static BankParse read(String body, {required DateTime receivedAt}) {
    final text = normalise(body);
    final lower = text.toLowerCase();

    final isStatement = _statementWords.any(lower.contains);
    final amount = _amount(text);
    final currency = _currency(text);
    final last4 = _last4(text);
    final direction = _direction(lower);

    if (isStatement && amount != null) {
      final date = _statementDate(text, receivedAt) ?? _date(text, receivedAt);
      final min = _labelledAmount(text, const [
        'minimum due', 'minimum amount due', 'min due', 'الحد الأدنى',
        'الحد الادنى',
      ]);
      final due = _labelledDate(text, const [
        'due date', 'payment due', 'pay by', 'تاريخ الاستحقاق',
        'تاريخ السداد', 'أخر موعد', 'اخر موعد',
      ], receivedAt);
      return BankParse(
        kind: BankMessageKind.statement,
        amount: amount,
        currency: currency,
        last4: last4,
        date: date,
        minimumDue: min,
        dueDate: due,
        fieldsRead: 3 +
            (last4 != null ? 1 : 0) +
            (date != null ? 1 : 0),
      );
    }

    // A move between two accounts is a transfer whatever the direction words
    // say: the bank calls both ends "from" and "to", and reading it as an
    // expense would charge him for moving his own money.
    final from = _fromLast4(text);
    final to = _toLast4(text);
    final transferWord = _transferWords.any(lower.contains);
    if (transferWord && amount != null && (from != null || to != null)) {
      final fee = _fee(text);
      return BankParse(
        kind: BankMessageKind.transfer,
        amount: amount,
        currency: currency,
        last4: from,
        toLast4: to,
        feeAmount: fee,
        date: _date(text, receivedAt),
        fieldsRead: 2 +
            (from != null ? 1 : 0) +
            (to != null ? 1 : 0) +
            (_date(text, receivedAt) != null ? 1 : 0),
      );
    }

    final kind = switch (direction) {
      _Direction.charge => BankMessageKind.charge,
      _Direction.payment => BankMessageKind.payment,
      _Direction.none => BankMessageKind.unknown,
    };

    if (kind == BankMessageKind.unknown || amount == null) {
      return BankParse(
        kind: BankMessageKind.unknown,
        amount: amount,
        currency: currency,
        last4: last4,
        fieldsRead: (amount != null ? 1 : 0) + (last4 != null ? 1 : 0),
      );
    }

    final date = _date(text, receivedAt);
    final merchant = kind == BankMessageKind.charge ? _merchant(text) : null;

    return BankParse(
      kind: kind,
      amount: amount,
      currency: currency,
      last4: last4,
      merchant: merchant,
      date: date,
      fieldsRead: 2 +
          (last4 != null ? 1 : 0) +
          (date != null ? 1 : 0) +
          (merchant != null ? 1 : 0),
    );
  }

  /// The text as the reader wants it: Arabic-Indic digits as 123, the Arabic
  /// thousands and decimal marks as , and ., and the runs of spaces a phone
  /// keyboard leaves behind collapsed.
  static String normalise(String body) {
    final sb = StringBuffer();
    for (final rune in body.runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        sb.writeCharCode(0x30 + (rune - 0x0660)); // ٠-٩
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        sb.writeCharCode(0x30 + (rune - 0x06F0)); // ۰-۹
      } else if (rune == 0x066C) {
        sb.write(',');
      } else if (rune == 0x066B) {
        sb.write('.');
      } else {
        sb.writeCharCode(rune);
      }
    }
    return sb.toString().replaceAll(RegExp(r'[ \t\u00A0]+'), ' ').trim();
  }

  /// The first amount the text states, with the currency beside it if it has
  /// one. A message that names several (a purchase and the remaining limit)
  /// is read as the first, which is the transaction in every bank message
  /// shape seen so far.
  static double? _amount(String text) {
    final pattern = RegExp(
      r'(?:(?:EGP|USD|EUR|GBP|SAR|AED|LE|L\.E|ج\.م|جنيه|دولار|يورو|ريال|درهم)\s*'
      r'([0-9][0-9,]*(?:\.[0-9]{1,2})?))'
      r'|(?:([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*'
      r'(?:EGP|USD|EUR|GBP|SAR|AED|LE|L\.E|ج\.م|جنيه|دولار|يورو|ريال|درهم))',
      caseSensitive: false,
    );
    final m = pattern.firstMatch(text);
    if (m == null) return null;
    return _toAmount(m.group(1) ?? m.group(2));
  }

  /// The currency the first amount was written in, as a code.
  static String _currency(String text) {
    final pattern = RegExp(
      r'(EGP|USD|EUR|GBP|SAR|AED|LE|L\.E|ج\.م|جنيه|دولار|يورو|ريال|درهم)',
      caseSensitive: false,
    );
    final m = pattern.firstMatch(text);
    if (m == null) return '';
    final word = m.group(1)!;
    return _currencyWords[word.toUpperCase()] ??
        _currencyWords[word] ??
        '';
  }

  static double? _toAmount(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.replaceAll(',', '');
    final v = double.tryParse(cleaned);
    if (v == null || v <= 0) return null;
    return v;
  }

  /// A number that follows one of [labels]: "minimum due EGP 371.03",
  /// "الحد الأدنى ٣٧١٫٠٣".
  static double? _labelledAmount(String text, List<String> labels) {
    for (final label in labels) {
      final i = text.toLowerCase().indexOf(label);
      if (i < 0) continue;
      final tail = text.substring(i + label.length);
      final m = RegExp(
        r'(?:EGP|USD|EUR|GBP|SAR|AED|LE|ج\.م|جنيه|دولار)?\s*'
        r'([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
        caseSensitive: false,
      ).firstMatch(tail);
      final v = _toAmount(m?.group(1));
      if (v != null) return v;
    }
    return null;
  }

  /// The last four digits the message names, however it names them:
  /// "card ending 4821", "card no. ****4821", "xxxx-4821", "بطاقة ٤٨٢١".
  static String? _last4(String text) {
    final patterns = [
      RegExp(r'(?:ending(?:\s+in)?|ends(?:\s+in)?)\s*:?\s*[*xX#]*\s*([0-9]{4})\b',
          caseSensitive: false),
      RegExp(r'\*{2,}\s*([0-9]{4})\b'),
      RegExp(r'[xX]{2,}[-\s]?([0-9]{4})\b'),
      RegExp(r'(?:card|بطاقة|كارت)\s*(?:no\.?|number|رقم)?\s*:?\s*[*xX#]*\s*([0-9]{4})\b',
          caseSensitive: false),
      RegExp(r'(?:تنتهي|ينتهي|بتنتهي)\s*(?:بـ|ب)?\s*([0-9]{4})\b'),
      RegExp(r'\b([0-9]{4})\s*(?:\)|$)', caseSensitive: false),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      final v = m?.group(1);
      if (v != null) return v;
    }
    return null;
  }

  /// Where the money went: "at CARREFOUR", "merchant: UBER", "لدى كارفور".
  static String? _merchant(String text) {
    final patterns = [
      RegExp(r'\bat\s+([A-Za-z0-9][A-Za-z0-9&.\- ]{1,38}?)(?=\s+on\b|\s+dated\b|[,.;]|$)',
          caseSensitive: false),
      RegExp(r'merchant\s*:?\s*([A-Za-z0-9][A-Za-z0-9&.\- ]{1,38}?)(?=[,.;]|$)',
          caseSensitive: false),
      RegExp(r'لدى\s+([^,.;]{2,40})'),
      RegExp(r'من\s+([^,.;]{2,40})'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      final raw = m?.group(1)?.trim();
      if (raw == null || raw.isEmpty) continue;
      // The sentence goes on after the merchant ("... at CARREFOUR on 22/12",
      // "... لدى كارفور بتاريخ ٢٢/١٢"). Cut the reading at the word that starts
      // the rest of the sentence, so the shop is the shop and not the sentence.
      var cleaned = raw.replaceAll(RegExp(r'\s+'), ' ');
      for (final stop in const [
        ' بتاريخ ',
        ' في ',
        ' على ',
        ' يوم ',
        ' on ',
        ' dated ',
        ' date ',
      ]) {
        final i = cleaned.toLowerCase().indexOf(stop);
        if (i > 0) cleaned = cleaned.substring(0, i);
      }
      cleaned = cleaned.replaceAll(RegExp(r'[\s.,;:]+$'), '');
      // A merchant is a name, not a figure: "at 250.00" is an amount the
      // sentence put after "at", and taking it would put a number where the
      // shop should be.
      if (cleaned.isEmpty || RegExp(r'^[0-9.,\s]+$').hasMatch(cleaned)) continue;
      return cleaned;
    }
    return null;
  }

  /// The day the transaction happened. Egyptian banks write dd/mm/yy, so that
  /// is the reading; a message with no year is dated in the year it arrived,
  /// and one whose month/day has already gone by more than a fortnight is
  /// dated in the year before (a December message about 28/12 read in January
  /// is last year's).
  static DateTime? _date(String text, DateTime receivedAt) {
    final m = RegExp(r'\b([0-9]{1,2})[/\-]([0-9]{1,2})(?:[/\-]([0-9]{2,4}))?\b')
        .firstMatch(text);
    if (m == null) return null;
    final day = int.tryParse(m.group(1)!);
    final month = int.tryParse(m.group(2)!);
    if (day == null || month == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    var year = m.group(3) == null ? receivedAt.year : int.parse(m.group(3)!);
    if (year < 100) year += 2000;
    var date = _safeDate(year, month, day);
    if (date == null) return null;
    if (m.group(3) == null && date.difference(receivedAt).inDays > 15) {
      date = _safeDate(year - 1, month, day) ?? date;
    }
    return date;
  }

  /// A statement's own date: the day the cycle closed, or the statement's day
  /// when it names one.
  static DateTime? _statementDate(String text, DateTime receivedAt) {
    final labelled = _labelledDate(text, const [
      'period ending', 'statement date', 'statement for', 'as of',
      'حتى', 'بتاريخ', 'عن فترة',
    ], receivedAt);
    if (labelled != null) return labelled;
    return _date(text, receivedAt);
  }

  static DateTime? _labelledDate(
      String text, List<String> labels, DateTime receivedAt) {
    for (final label in labels) {
      final i = text.toLowerCase().indexOf(label);
      if (i < 0) continue;
      final tail = text.substring(i + label.length);
      final m = RegExp(r'([0-9]{1,2})[/\-]([0-9]{1,2})(?:[/\-]([0-9]{2,4}))?')
          .firstMatch(tail);
      if (m == null) continue;
      final day = int.tryParse(m.group(1)!);
      final month = int.tryParse(m.group(2)!);
      if (day == null || month == null) continue;
      if (month < 1 || month > 12 || day < 1 || day > 31) continue;
      var year = m.group(3) == null ? receivedAt.year : int.parse(m.group(3)!);
      if (year < 100) year += 2000;
      final d = _safeDate(year, month, day);
      if (d != null) return d;
    }
    return null;
  }

  static DateTime? _safeDate(int year, int month, int day) {
    if (month < 1 || month > 12) return null;
    final last = DateTime(year, month + 1, 0).day;
    if (day > last) return null;
    return DateTime(year, month, day);
  }

  static _Direction _direction(String lower) {
    final charge = _chargeWords.any(lower.contains);
    final payment = _paymentWords.any(lower.contains);
    if (payment && !charge) return _Direction.payment;
    if (charge && !payment) return _Direction.charge;
    if (payment && charge) {
      // "payment received" outranks "payment of": the second is what a
      // purchase sentence calls itself. Whichever phrase starts first wins,
      // because the bank leads with what the message is about.
      final p = _firstIndexOf(lower, _paymentWords);
      final c = _firstIndexOf(lower, _chargeWords);
      if (p >= 0 && (c < 0 || p <= c)) return _Direction.payment;
      return _Direction.charge;
    }
    return _Direction.none;
  }

  static int _firstIndexOf(String text, List<String> words) {
    var best = -1;
    for (final w in words) {
      final i = text.indexOf(w);
      if (i >= 0 && (best < 0 || i < best)) best = i;
    }
    return best;
  }


  /// The account the money left, when the message says "from account ...1234".
  static String? _fromLast4(String text) {
    for (final p in const [
      r'from\s+(?:your\s+)?(?:account|card|a/c)?\s*(?:no\.?|number|ending|ends)?\s*[*x#]*\s*([0-9]{4})\b',
      r'من\s+(?:حساب|بطاقة|كارت)[^0-9]{0,14}([0-9]{4})\b',
    ]) {
      final m = RegExp(p, caseSensitive: false).firstMatch(text);
      final v = m?.group(1);
      if (v != null) return v;
    }
    return null;
  }

  /// The account the money went to, when the message says "to account ...5678".
  static String? _toLast4(String text) {
    for (final p in const [
      r'to\s+(?:your\s+)?(?:account|card|a/c)?\s*(?:no\.?|number|ending|ends)?\s*[*x#]*\s*([0-9]{4})\b',
      r'إلى\s+(?:حساب|بطاقة|كارت)[^0-9]{0,14}([0-9]{4})\b',
      r'الى\s+(?:حساب|بطاقة|كارت)[^0-9]{0,14}([0-9]{4})\b',
    ]) {
      final m = RegExp(p, caseSensitive: false).firstMatch(text);
      final v = m?.group(1);
      if (v != null) return v;
    }
    return null;
  }

  /// The fee a transfer message names, if it names one.
  static double? _fee(String text) {
    for (final p in const [
      r'(?:fees?|commission)\s*(?:of|:)?\s*(?:EGP|USD|EUR|GBP|SAR|AED|LE)?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
      r'(?:رسوم|عمولة)[^0-9]{0,12}([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    ]) {
      final m = RegExp(p, caseSensitive: false).firstMatch(text);
      final v = _toAmount(m?.group(1));
      if (v != null) return v;
    }
    return null;
  }

  /// Whether [address] is the sender [configured] names. A bank signs its
  /// messages with a short id ("CIB") that the phone may carry as "CIB",
  /// "CIB Egypt" or with a country code, and a number may arrive as
  /// "+201001234567", "00201001234567" or "01001234567": all three forms of
  /// the same number are the same sender.
  static bool senderMatches(String address, String configured) {
    final a = normaliseSender(address);
    final c = normaliseSender(configured);
    if (a.isEmpty || c.isEmpty) return false;
    if (a == c) return true;
    final aDigits = _digitsOnly(a);
    final cDigits = _digitsOnly(c);
    if (cDigits.length >= 6) {
      // A phone number: compare the last nine digits, which is what survives
      // every way of writing an Egyptian number.
      final at = aDigits.length > 9 ? aDigits.substring(aDigits.length - 9) : aDigits;
      final ct = cDigits.length > 9 ? cDigits.substring(cDigits.length - 9) : cDigits;
      return at == ct;
    }
    // A short alphanumeric id: the bank may append its country or product.
    if (c.length >= 3) {
      return a == c || a.startsWith(c) || c.startsWith(a);
    }
    return false;
  }

  /// The sender as it is compared: lower case, no spaces, no +, no brackets,
  /// no dashes.
  static String normaliseSender(String raw) => raw
      .toLowerCase()
      .replaceAll(RegExp(r'[\s()\-+]'), '')
      .trim();

  static String _digitsOnly(String s) =>
      s.replaceAll(RegExp(r'[^0-9]'), '');
}

enum _Direction { charge, payment, none }
