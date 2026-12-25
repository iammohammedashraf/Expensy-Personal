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
/// One card, not one per build. The sheet opens on the card the running build
/// belongs to, named for the build that started it, and every build of that
/// card sits inside it as its own section with its own number and name. The
/// versions below it are one row per older card, so the list begins at the
/// subject before this one rather than at the build before this one.
class WhatsNewCardData {
  const WhatsNewCardData(this.card, this.sections, this.earlier, this.skipped);
  final WorkCard? card;

  /// The card's own builds, newest first, each with its own number and name.
  final List<CardSection> sections;

  /// The older cards, newest first, one row each.
  final List<WorkCard> earlier;

  /// How many older cards there are, before the display cap.
  final int skipped;
  bool get isEmpty => sections.isEmpty;
  CardSection? get current => sections.isEmpty ? null : sections.first;
  bool get capped => skipped > earlier.length;
}

/// [rangeFrom] is the version he was running before this launch.
///
///  * empty: a fresh install, so there is nothing to report against;
///  * null: no range known (reopened from Settings), so the card alone;
///  * otherwise: the running build's card, then every older card back to, not
///    including, the one he was on. A range the record no longer holds falls
///    back to the card alone rather than printing the whole history at him.
WhatsNewCardData cardSince(String runningVersion, String? rangeFrom) {
  if (rangeFrom == '') return const WhatsNewCardData(null, <CardSection>[], <WorkCard>[], 0);
  final start = kChangelog.indexWhere((e) => e.version == runningVersion);
  if (start < 0) return const WhatsNewCardData(null, <CardSection>[], <WorkCard>[], 0);
  final running = kChangelog[start];
  final cardKey = running.card;

  // The card's own builds, newest first.
  final sections = <CardSection>[];
  for (final e in kChangelog) {
    if (e.card != cardKey) continue;
    final work = kChangelogWorks[e.work];
    sections.add(CardSection(e, work?.en ?? e.work, work?.ar ?? e.work));
    if (sections.length >= kCardSectionCap) break;
  }

  final cards = workCards();
  WorkCard cardOf(String key) => cards.firstWhere((c) => c.key == key);
  final card = cardOf(cardKey);

  // The older cards: one row each, newest first, from the card after this one
  // down to, not including, the card the person was on.
  final earlier = <WorkCard>[];
  var skipped = 0;
  if (rangeFrom != null) {
    final rangeIndex = kChangelog.indexWhere((e) => e.version == rangeFrom);
    if (rangeIndex >= 0) {
      final seenCards = <String>{cardKey};
      for (var i = start; i < kChangelog.length; i++) {
        final e = kChangelog[i];
        final isLast = i >= rangeIndex;
        // The card he was on is a row only when it holds a build he never had:
        // a card is a whole subject, and he may have seen only part of the one
        // he left. A card he saw whole is not a row below the card - it would
        // be a row for something he has already read.
        final unseen = !isLast || _hasBuildNewerThan(e.card, rangeFrom);
        if (unseen && seenCards.add(e.card)) {
          skipped++;
          if (earlier.length < kCardSectionCap) earlier.add(cardOf(e.card));
        }
        if (isLast) break;
      }
    }
  }
  return WhatsNewCardData(card, sections, earlier, skipped);
}

/// Whether [card] holds a build newer than [version]: a part of that card he
/// never had, so the card still says something the cards above it do not.
/// [kChangelog] is newest first, so everything before [version] is newer.
bool _hasBuildNewerThan(String card, String version) {
  final at = kChangelog.indexWhere((e) => e.version == version);
  if (at < 0) return false;
  for (var i = 0; i < at; i++) {
    if (kChangelog[i].card == card) return true;
  }
  return false;
}

