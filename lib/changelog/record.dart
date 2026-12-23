import '../generated/changelog.g.dart';

/// The record, read the way the screens need it.
///
/// Layer one is the record itself: one entry per build, newest first, every
/// build, nothing merged. Layer two is the card: one per piece of work, and it
/// groups by the work key written in the record rather than by the number or by
/// the headline, so two builds of the same work sit together even when other
/// work landed between them.

/// The builds newer than the one the person was on. A null or empty range is a
/// fresh install: there is nothing to compare against, so it is not a range.
List<ChangelogEntry> entriesSince(String? rangeFrom) {
  if (rangeFrom == null || rangeFrom.isEmpty) return const <ChangelogEntry>[];
  final out = <ChangelogEntry>[];
  for (final e in kChangelog) {
    if (e.version == rangeFrom) break;
    out.add(e);
  }
  return out;
}

/// One entry, by its full number.
ChangelogEntry? recordFor(String version) {
  for (final e in kChangelog) {
    if (e.version == version) return e;
  }
  return null;
}

class WorkCard {
  WorkCard(this.key, this.nameEn, this.nameAr, this.version, this.lines);
  final String key;
  final String nameEn;
  final String nameAr;

  /// The newest build in this piece of work: the number the card carries.
  final String version;

  /// Every line the work ever carried, newest first, each title once.
  final List<ChangelogLine> lines;
}

/// One card per piece of work, newest work first.
///
/// The order is the order the work's newest build appears in the record, so the
/// screen reads the way the work happened. A work whose builds are not adjacent
/// still gets one card: the key decides, not the position.
List<WorkCard> workCards() {
  final order = <String>[];
  final byKey = <String, List<ChangelogEntry>>{};
  for (final e in kChangelog) {
    byKey.putIfAbsent(e.work, () {
      order.add(e.work);
      return <ChangelogEntry>[];
    }).add(e);
  }
  final cards = <WorkCard>[];
  for (final key in order) {
    final builds = byKey[key]!; // newest first
    final work = kChangelogWorks[key];
    final seen = <String>{};
    final lines = <ChangelogLine>[];
    for (final b in builds) {
      for (final l in b.lines) {
        if (seen.add(l.title)) lines.add(l);
      }
    }
    cards.add(WorkCard(key, work?.en ?? key, work?.ar ?? key, builds.first.version, lines));
  }
  return cards;
}

/// The card a given build belongs to: the work it names, at that work's newest
/// number, because the card shows where the work stands now.
WorkCard? cardFor(String version) {
  final entry = recordFor(version);
  if (entry == null) return null;
  for (final card in workCards()) {
    if (card.key == entry.work) return card;
  }
  return null;
}

/// The builds of one work, newest first: what the card grew through.
List<ChangelogEntry> buildsOfWork(String key) =>
    kChangelog.where((e) => e.work == key).toList();
