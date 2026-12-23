import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/changelog/record.dart';
import 'package:expensy/generated/changelog.g.dart';

void main() {
  test('the record is one entry per build, newest first, every build', () {
    expect(kChangelog.length, greaterThan(1));
    for (var i = 1; i < kChangelog.length; i++) {
      final a = kChangelog[i - 1].version.split('.').map(int.parse).toList();
      final b = kChangelog[i].version.split('.').map(int.parse).toList();
      expect(_cmp(a, b), greaterThan(0),
          reason: '${kChangelog[i].version} must sit below ${kChangelog[i - 1].version}');
    }
    expect(recordFor(kChangelog.first.version)!.version, kChangelog.first.version);
    expect(recordFor('0.0.0.0.0'), isNull);
  });

  test('a fresh install has no range, and a range ends where the person was', () {
    expect(entriesSince(null), isEmpty);
    expect(entriesSince(''), isEmpty);

    final older = kChangelog[2].version;
    final got = entriesSince(older);
    expect(got.length, 2);
    expect(got.last.version, kChangelog[1].version);
  });

  test('a card groups by its key even when the builds are not adjacent', () {
    final cards = workCards();
    final byKey = <String, List<String>>{};
    for (final e in kChangelog) {
      byKey.putIfAbsent(e.card, () => <String>[]).add(e.version);
    }
    final split = byKey.entries.firstWhere((e) => e.value.length > 1,
        orElse: () => const MapEntry('', <String>[]));
    if (split.key.isEmpty) return; // nothing repeats in this record
    final card = cards.firstWhere((c) => c.key == split.key);
    expect(card.version, split.value.first,
        reason: 'the card carries the newest build of its subject');
    final titles = card.lines.map((l) => l.title).toList();
    expect(titles.toSet().length, titles.length, reason: 'a line appears once on the card');
  });

  test('every card is stamped with a build the record has', () {
    for (final card in workCards()) {
      expect(recordFor(card.version), isNotNull);
      expect(card.lines, isNotEmpty);
    }
  });

  test('a build belongs to its card, at the card\'s newest number', () {
    for (final e in kChangelog.take(5)) {
      final card = cardFor(e.version);
      expect(card, isNotNull);
      expect(card!.key, e.card);
      expect(card.version, buildsOfCard(e.card).first.version);
    }
  });
}

int _cmp(List<int> a, List<int> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return a[i].compareTo(b[i]);
  }
  return 0;
}
