import '../generated/changelog.g.dart';

/// The record, read the way the screens need it.
///
/// Layer one is the record itself: one entry per build, newest first, every
/// build, nothing merged. Layer two is the card: one per subject, and it groups
/// by the card written on the entry rather than by the number or by the
/// headline, so a build that fixed or refined a subject sits inside that
/// subject's card, next to the build that started it, even when other work
/// landed between them. A build keeps its own name: it is the section's name.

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
    byKey.putIfAbsent(e.card, () {
      order.add(e.card);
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
    if (card.key == entry.card) return card;
  }
  return null;
}

/// The builds of one work, newest first.
List<ChangelogEntry> buildsOfWork(String key) =>
    kChangelog.where((e) => e.work == key).toList();

/// The builds of one card, newest first: what the card grew through. A card is
/// named for the build that started it and holds every build that fixed or
/// refined that subject, so this is the list the card's sections come from.
List<ChangelogEntry> buildsOfCard(String key) =>
    kChangelog.where((e) => e.card == key).toList();

/// One version's own section on the card: its number, its name, its lines.
class CardSection {
  CardSection(this.entry, this.nameEn, this.nameAr);
  final ChangelogEntry entry;
  final String nameEn;
  final String nameAr;
  String get version => entry.version;
  String get work => entry.work;
  List<ChangelogLine> get lines => entry.lines;
  int get count => entry.lines.length;
}

/// How many sections one card draws before it says the rest is in Settings.
/// He skips a build or three, not fifty; a card with the whole history in it
/// would be unreadable, and the Changelog screen already holds every version.
const int kCardSectionCap = 12;

/// The card the What's new sheet draws.
///
/// One card covers everything that shipped since the build he was last on: the
/// running build's section first, then every version that shipped after it,
/// newest first, each with its own number and name. The card belongs to the
/// subject the running build is in, so it keeps its name while that work is
/// being fixed and changes when a new subject opens.
class WhatsNewCardData {
  const WhatsNewCardData(this.sections, this.skipped);
  final List<CardSection> sections;

  /// How many versions were skipped, before the display cap.
  final int skipped;
  bool get isEmpty => sections.isEmpty;
  CardSection? get current => sections.isEmpty ? null : sections.first;
  bool get capped => skipped > sections.length - 1;
}

/// [rangeFrom] is the version he was running before this launch.
///
///  * empty: a fresh install, so there is nothing to report against;
///  * null: no range known (reopened from Settings), so the running build alone;
///  * otherwise: every version from the running build back to, not including,
///    the one he was on. A range the record no longer holds falls back to the
///    running build alone rather than printing the whole history at him.
WhatsNewCardData cardSince(String runningVersion, String? rangeFrom) {
  if (rangeFrom == '') return const WhatsNewCardData(<CardSection>[], 0);
  final start = kChangelog.indexWhere((e) => e.version == runningVersion);
  if (start < 0) return const WhatsNewCardData(<CardSection>[], 0);
  var end = start + 1;
  if (rangeFrom != null) {
    final at = kChangelog.indexWhere((e) => e.version == rangeFrom);
    if (at > start) end = at;
  }
  final sections = <CardSection>[];
  for (var i = start; i < end && sections.length < kCardSectionCap; i++) {
    final e = kChangelog[i];
    final work = kChangelogWorks[e.work];
    sections.add(CardSection(e, work?.en ?? e.work, work?.ar ?? e.work));
  }
  final skipped = end - start - 1;
  return WhatsNewCardData(sections, skipped < 0 ? 0 : skipped);
}
