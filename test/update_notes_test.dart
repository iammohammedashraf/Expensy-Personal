// The release body is Markdown, written for the repository, and the update card
// is the other place it is read. His frame showed the card printing **Fixed**,
// **Changed** and backticks literally, so the card now draws the subset those
// bodies use. These tests hold that: no marker survives, a bold run is bold, and
// a heading is not three characters and a space.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/widgets/update_card.dart';

/// Everything the spans actually say, styles ignored.
String _text(List<InlineSpan> spans) =>
    spans.map((s) => (s as TextSpan).text ?? '').join();

void main() {
  const body = '''## Qirsh 1.2.3 "Name"

Personal Android build. Fork of [mina-android/Expensy](https://example.com/x).

**Fixed**

- **A figure leads.** The card said `0.00` where a plan varies.
''';

  test('no markdown marker survives into the drawn text', () {
    final text = _text(releaseNoteSpans(body));
    expect(text.contains('**'), isFalse);
    expect(text.contains('`'), isFalse);
    expect(text.contains('##'), isFalse);
    expect(text.contains(']('), isFalse);
    // The link reads as its own words.
    expect(text.contains('mina-android/Expensy'), isTrue);
    expect(text.contains('https://'), isFalse);
  });

  test('a heading and a bold run carry weight, the body does not', () {
    final spans = releaseNoteSpans(body).cast<TextSpan>();
    final heading = spans.firstWhere((s) => (s.text ?? '').contains('Qirsh 1.2.3'));
    expect(heading.style!.fontWeight, FontWeight.w800);
    final bold = spans.firstWhere((s) => (s.text ?? '').contains('A figure leads.'));
    expect(bold.style!.fontWeight, FontWeight.w800);
    final plain = spans.firstWhere((s) => (s.text ?? '').contains('Personal Android'));
    expect(plain.style!.fontWeight, isNot(FontWeight.w800));
  });

  test('a bullet is drawn as a bullet, not as a hyphen', () {
    final text = _text(releaseNoteSpans(body));
    expect(text.contains('\u2022 A figure leads.'), isTrue);
    expect(text.contains('- A figure leads.'), isFalse);
  });

  test('an unknown release body with no markers passes through unchanged', () {
    expect(_text(releaseNoteSpans('Plain line.\nSecond line.')), 'Plain line.\nSecond line.');
  });

  group('a body that carries both languages', () {
    const both = 'English line one.\n\n<!-- ar -->\n\nسطر عربي واحد.';

    test('an English screen gets the English half', () {
      final half = releaseBodyFor(both, isAr: false);
      expect(half, 'English line one.');
      expect(half.contains('<!--'), isFalse);
    });

    test('an Arabic screen gets the Arabic half', () {
      expect(releaseBodyFor(both, isAr: true), 'سطر عربي واحد.');
    });

    test('an Arabic screen with no Arabic half gets nothing at all', () {
      expect(releaseBodyFor('English only.', isAr: true), '');
    });

    test('an English screen with no marker gets the whole body', () {
      expect(releaseBodyFor('English only.', isAr: false), 'English only.');
    });
  });
}
