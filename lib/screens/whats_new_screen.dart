// note: "What's new" popup shown after an update, and from Settings > About.
//
// One card covers everything that shipped since the build he was last on: the
// running build's version on top, then every version that shipped after it,
// newest first, each its own section with its own number and name. The card
// belongs to the subject the running build is in, so it keeps its name while
// that work is being fixed and changes when a new subject opens. Every past
// version lives in Settings > Changelog (changelog_screen.dart). No network,
// no extra packages: the content is the record.
import 'package:flutter/material.dart';
import '../changelog/launch_record.dart';
import '../changelog/record.dart';
import '../generated/changelog.g.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_version.dart';
import '../utils/numerals.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import 'debts_loans_screen.dart';
import 'transactions_screen.dart';
import 'accounts_screen.dart';

/// What kind of change an entry is, so the card can group them. The four are
/// the record's own four, in his words: added, changed, fixed, removed.
enum ChangeKind { feature, change, fix, removed }

class ChangeItem {
  final IconData icon;
  final String title;
  final String detail;
  final ChangeKind kind;
  final String? titleAr;
  final String? detailAr;
  const ChangeItem(this.icon, this.title, this.detail,
      {this.kind = ChangeKind.change, this.titleAr, this.detailAr});
}

class ReleaseNotes {
  final String version;
  final String headline;
  final String? headlineAr;
  final Color color;
  final List<ChangeItem> items;

  const ReleaseNotes(this.version, this.headline, this.color, this.items,
      {this.headlineAr});
}

/// The record, in the shape this screen already draws.
///
/// One entry per build, newest first, straight from the generated record: the
/// screen no longer carries a list of its own, so what it shows and what the
/// repository says cannot disagree.
List<ReleaseNotes> _notesFromRecord() => <ReleaseNotes>[
      for (final e in kChangelog)
        ReleaseNotes(
          e.version,
          kChangelogWorks[e.work]?.en ?? e.work,
          _colourFor(e.work),
          <ChangeItem>[
            for (final l in e.lines)
              ChangeItem(
                _iconFor(l.kind),
                l.title,
                l.detail,
                kind: _kindFor(l.kind),
                titleAr: l.titleAr,
                detailAr: l.detailAr,
              ),
          ],
          headlineAr: kChangelogWorks[e.work]?.ar,
        ),
    ];

final List<ReleaseNotes> kReleaseNotes = _notesFromRecord();

/// The accent each piece of work carries. It is picked from the work's place in
/// the record, so a work keeps its colour as it grows instead of changing it
/// with every build.
const List<Color> _workColours = <Color>[
  Color(0xFFFF6F5E),
  Color(0xFF7BD88F),
  Color(0xFF6FB6FF),
  Color(0xFFE0A0FF),
  Color(0xFFFFC46F),
  Color(0xFF6FE3D6),
];

Color _colourFor(String work) {
  final keys = kChangelogWorks.keys.toList();
  final at = keys.indexOf(work);
  return _workColours[(at < 0 ? 0 : at) % _workColours.length];
}

IconData _iconFor(String kind) {
  switch (kind) {
    case 'Added':
      return Icons.auto_awesome_rounded;
    case 'Fixed':
      return Icons.build_rounded;
    case 'Removed':
      return Icons.remove_circle_outline_rounded;
    default:
      return Icons.compare_arrows_rounded;
  }
}

ChangeKind _kindFor(String kind) {
  switch (kind) {
    case 'Added':
      return ChangeKind.feature;
    case 'Fixed':
      return ChangeKind.fix;
    case 'Removed':
      return ChangeKind.removed;
    default:
      return ChangeKind.change;
  }
}

String _kindLabel(AppLocalizations l, ChangeKind kind) {
  switch (kind) {
    case ChangeKind.feature:
      return l.whatsNew_kindAdded;
    case ChangeKind.change:
      return l.whatsNew_kindChanged;
    case ChangeKind.fix:
      return l.whatsNew_kindFixed;
    case ChangeKind.removed:
      return l.whatsNew_kindRemoved;
  }
}

/// The release a build belongs to: the first four groups of its number. The
/// fifth is the build counter and says nothing about what shipped together.
String windowKeyOf(String version) {
  final parts = version.split('.');
  if (parts.length < 5) return version;
  return parts.take(4).join('.');
}

/// The notes for a version, in the language the app is running, so an Arabic
/// screen never prints an English release body. Null when the record has no
/// entry for that version, and then the release's own body is used.
String? localizedUpdateNotes(String version, bool isAr) {
  final entry = recordFor(version);
  if (entry == null) return null;
  final lines = <String>[];
  for (final l in entry.lines) {
    final title = isAr && l.titleAr.isNotEmpty ? l.titleAr : l.title;
    final detail = isAr && l.detailAr.isNotEmpty ? l.detailAr : l.detail;
    lines.add('• $title\n$detail');
  }
  return lines.isEmpty ? null : lines.join('\n\n');
}

/// One section of the card, in the shape the screen draws.
ReleaseNotes _sectionNotes(CardSection s) => ReleaseNotes(
      s.version,
      s.nameEn,
      _colourFor(s.work),
      <ChangeItem>[
        for (final l in s.lines)
          ChangeItem(
            _iconFor(l.kind),
            l.title,
            l.detail,
            kind: _kindFor(l.kind),
            titleAr: l.titleAr,
            detailAr: l.detailAr,
          ),
      ],
      headlineAr: s.nameAr,
    );

/// The card for the build the app is running, measured from the build he was
/// on: the running version on top and each skipped version under it.
List<CardSection> cardSections(String? rangeFrom) {
  final card = cardSince(kAppVersion, rangeFrom);
  if (card.sections.isNotEmpty) return card.sections;
  final entry = recordFor(kAppVersion);
  if (entry == null) return const <CardSection>[];
  return <CardSection>[
    CardSection(entry, kChangelogWorks[entry.work]?.en ?? entry.work,
        kChangelogWorks[entry.work]?.ar ?? entry.work),
  ];
}

/// The card for the build the app is running: its piece of work, at the newest
/// number that work reached, carrying everything the work ever did.
ReleaseNotes currentReleaseNotes() {
  final card = cardFor(kAppVersion);
  if (card == null) {
    return kReleaseNotes.isEmpty
        ? const ReleaseNotes('0.0.0.0.0', '', Color(0xFFFF6F5E), <ChangeItem>[])
        : kReleaseNotes.first;
  }
  return _cardAsNotes(card);
}

/// The history as the Changelog screen shows it: one card per piece of work,
/// not one per build and not one per day.
List<ReleaseNotes> changelogCards() =>
    <ReleaseNotes>[for (final card in workCards()) _cardAsNotes(card)];

ReleaseNotes _cardAsNotes(WorkCard card) => ReleaseNotes(
      card.version,
      card.nameEn,
      _colourFor(card.key),
      <ChangeItem>[
        for (final l in card.lines)
          ChangeItem(
            _iconFor(l.kind),
            l.title,
            l.detail,
            kind: _kindFor(l.kind),
            titleAr: l.titleAr,
            detailAr: l.detailAr,
          ),
      ],
      headlineAr: card.nameAr,
    );

const String kSignature = 'Built by Mohamed Ashraf';

/// The version whose card he chose not to see again. It holds the full number,
/// build included, so the next build brings the card back with what has been
/// added, and only a build he has already silenced stays quiet.
const String _prefKey = 'whats_new_silenced_version';

/// The card keeps appearing on every open until he says "do not show again"
/// on it. Opening the card, reading it and closing it changes nothing: only
/// that control silences it, and only for this build.
Future<void> maybeShowWhatsNew(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  // The baseline, written before anything can return early. A fresh install, a
  // silenced version and a card that never drew all move the mark here.
  final range = await recordLaunch(prefs, version: kAppVersion, build: kAppBuild);
  final silenced = prefs.getString(_prefKey);
  if (silenced == kAppVersion) return;
  if (!context.mounted) return;
  final app = context.read<AppProvider>();
  // A fresh install (no data yet) records nothing and shows nothing: there is
  // no earlier version to report changes against.
  final existingInstall =
      prefs.getBool('whats_new_installed') == true || app.accounts.isNotEmpty;
  await prefs.setBool('whats_new_installed', true);
  if (!existingInstall || !context.mounted) return;
  await showWhatsNew(context, rangeFrom: range);
}

/// His "do not show again": the card stops appearing until the next build.
Future<void> silenceWhatsNewForThisVersion() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefKey, kAppVersion);
}

Future<void> showWhatsNew(BuildContext context, {String? rangeFrom}) {
  return Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, __, ___) => WhatsNewScreen(rangeFrom: rangeFrom),
    transitionsBuilder: (_, anim, __, child) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  ));
}

class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key, this.rangeFrom});

  /// The version he was running before this launch. Null when the card is
  /// reopened from Settings, and then only the running build is shown.
  final String? rangeFrom;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final data = cardSince(kAppVersion, rangeFrom);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final card = data.card;
    final sections = data.sections;
    final running = sections.isEmpty ? null : _sectionNotes(sections.first);
    final accent = card != null
        ? _colourFor(card.key)
        : (running?.color ?? const Color(0xFFFF6F5E));
    final earlier = data.earlier;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 8, 0),
            child: Row(children: [
              Expanded(
                child: Text(l.whatsNew_title,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              // Closing the card leaves it armed: it comes back on the next
              // open. Only this control silences it, and only for this build.
              IconButton(
                key: const Key('whatsNewSilence'),
                tooltip: l.whatsNew_silence,
                icon: const Icon(Icons.visibility_off_outlined),
                onPressed: () async {
                  await silenceWhatsNewForThisVersion();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
              IconButton(
                key: const Key('whatsNewClose'),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (card != null && sections.isNotEmpty)
                    CardWithSections(
                      cardName: isAr ? card.nameAr : card.nameEn,
                      sections: sections,
                      colour: accent,
                      isAr: isAr,
                    ),
                  if (earlier.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 12, 2),
                      child: Text(
                        l.whatsNew_earlier,
                        key: const Key('whatsNewEarlier'),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: accent.withValues(alpha: 0.8)),
                      ),
                    ),
                    for (final c in earlier)
                      SkippedVersionSection(
                        notes: _cardAsNotes(c),
                        isAr: isAr,
                      ),
                    if (data.capped)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                        child: Text(l.whatsNew_moreInChangelog,
                            key: const Key('whatsNewMoreInChangelog'),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white54)),
                      ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(l.whatsNew_signature,
                key: const Key('whatsNewSignature'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w800,
                    color: accent)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(l.whatsNew_basedOn,
                style: const TextStyle(fontSize: 11, color: Colors.white38)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('whatsNewDone'),
                style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.whatsNew_done,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextButton.icon(
              key: const Key('whatsNewTour'),
              icon: const Icon(Icons.explore_rounded),
              label: Text(l.whatsNew_tour),
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => const WhatsNewTour()));
              },
            ),
          ),
        ]),
      ),
    );
  }
}

/// The card itself: one subject, named for the build that started it, with
/// every build that refined it inside it as its own section, each carrying its
/// own number and its own name. The builds are rows, so the card stays one
/// card however many builds it grew through.
class CardWithSections extends StatelessWidget {
  const CardWithSections(
      {super.key,
      required this.cardName,
      required this.sections,
      required this.colour,
      required this.isAr});
  final String cardName;
  final List<CardSection> sections;
  final Color colour;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final newest = sections.first;
    return Container(
      key: const Key('whatsNewCard'),
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colour.withValues(alpha: 0.35), const Color(0xFF0B0B0B)],
        ),
        border: Border.all(color: colour.withValues(alpha: 0.55)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration:
              BoxDecoration(color: colour, borderRadius: BorderRadius.circular(20)),
          child: Text('v${newest.version}',
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 12),
        Text(cardName,
            key: const Key('whatsNewCardName'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        // One card is one piece of work, so all of it is open: the round's
        // builds and the build that carried them read as one state. A build
        // that changed nothing - a fix level, a test repair - must never be
        // the only thing he sees of a round he approved.
        for (final section in sections)
          SkippedVersionSection(
            notes: _sectionNotes(section),
            isAr: isAr,
            initiallyOpen: true,
          ),
      ]),
    );
  }
}

/// A version he skipped, under the running one: its number, its name and how
/// much it carried, closed until he opens it. It is the same card's section,
/// not a second card.
class SkippedVersionSection extends StatefulWidget {
  const SkippedVersionSection(
      {super.key,
      required this.notes,
      required this.isAr,
      this.initiallyOpen = false});
  final ReleaseNotes notes;
  final bool isAr;

  /// Every build of the running card opens on arrival: the card is the whole
  /// subject, and what he came to read is the work, not the newest number on
  /// it. An older card below starts closed, because it is a door, not the
  /// reading.
  final bool initiallyOpen;
  @override
  State<SkippedVersionSection> createState() => _SkippedVersionSectionState();
}

class _SkippedVersionSectionState extends State<SkippedVersionSection> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final n = widget.notes;
    final headline = widget.isAr && n.headlineAr != null ? n.headlineAr! : n.headline;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF0B0B0B),
        border: Border.all(color: n.color.withValues(alpha: 0.35)),
      ),
      child: Column(children: [
        InkWell(
          key: Key('whatsNewVersion_${n.version}'),
          borderRadius: BorderRadius.circular(20),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                    color: n.color.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(14)),
                child: Text('v${n.version}',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: n.color)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(headline,
                    style: const TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w700)),
              ),
              Text(
                l.whatsNew_changes(n.items.length, Numerals.count(n.items.length)),
                style: const TextStyle(fontSize: 11.5, color: Colors.white54),
              ),
              AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: const Icon(Icons.expand_more_rounded,
                    size: 20, color: Colors.white54),
              ),
            ]),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
            child: KindGroups(
              notes: n,
              isAr: widget.isAr,
              active: true,
              keyPrefix: n.version,
            ),
          ),
      ]),
    );
  }
}

/// One release as a card: version chip, the release name, and one row per
/// change that opens to its longer explanation. Shared by the What's new sheet
/// and the Changelog screen so both read the same way.
class ReleaseCard extends StatelessWidget {
  final ReleaseNotes notes;
  final bool active;
  const ReleaseCard({super.key, required this.notes, required this.active});

  @override
  Widget build(BuildContext context) {
    final n = notes;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final headline = isAr && n.headlineAr != null ? n.headlineAr! : n.headline;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          // A light sweep, not a reading direction: physical in both languages.
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [n.color.withValues(alpha: 0.35), const Color(0xFF0B0B0B)],
        ),
        border: Border.all(color: n.color.withValues(alpha: 0.55)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
              color: n.color, borderRadius: BorderRadius.circular(20)),
          child: Text('v${n.version}',
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 12),
        Text(headline,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        KindGroups(notes: n, isAr: isAr, active: active, keyPrefix: n.version),
      ]),
    );
  }
}

/// The four kind groups of one version: his order, each a header with a count
/// that opens and closes, every entry open by default.
class KindGroups extends StatefulWidget {
  const KindGroups(
      {super.key,
      required this.notes,
      required this.isAr,
      required this.active,
      required this.keyPrefix});
  final ReleaseNotes notes;
  final bool isAr;
  final bool active;
  final String keyPrefix;
  @override
  State<KindGroups> createState() => _KindGroupsState();
}

class _KindGroupsState extends State<KindGroups> {
  int? _open;

  /// Sections he closed with a tap. Deliberately not persisted and not a
  /// preference: every time the card opens, all four are open again. A card
  /// that reopens with its own content shut is a card that hides itself.
  final Set<ChangeKind> _closed = <ChangeKind>{};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final n = widget.notes;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final kind in ChangeKind.values)
        if (n.items.any((it) => it.kind == kind)) ...[
          _header(l, n, kind),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _closed.contains(kind)
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < n.items.length; i++)
                        if (n.items[i].kind == kind) _item(n, i),
                    ],
                  ),
          ),
        ],
    ]);
  }

  Widget _header(AppLocalizations l, ReleaseNotes n, ChangeKind kind) {
    final count = n.items.where((it) => it.kind == kind).length;
    final open = !_closed.contains(kind);
    return InkWell(
      // The version is in the key because more than one build of a card can
      // be open at once, and two sections would otherwise share a key.
      key: Key('whatsNewSection_${n.version}_${kind.name}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() {
        if (!_closed.remove(kind)) _closed.add(kind);
      }),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        child: Row(
          children: [
            Text(
              _kindLabel(l, kind),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: n.color.withValues(alpha: 0.95)),
            ),
            const SizedBox(width: 6),
            Text(
              Numerals.count(count),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: n.color.withValues(alpha: 0.6)),
            ),
            const Spacer(),
            // The chevron sits on the reading edge: the row follows the
            // direction of the text, so it lands on the right in English and on
            // the left in Arabic without a special case.
            AnimatedRotation(
              turns: open ? 0 : -0.25,
              duration: const Duration(milliseconds: 160),
              child: Icon(Icons.expand_more_rounded,
                  size: 18, color: n.color.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(ReleaseNotes n, int i) {
    final it = n.items[i];
    final title = widget.isAr && it.titleAr != null ? it.titleAr! : it.title;
    final detail = widget.isAr && it.detailAr != null ? it.detailAr! : it.detail;
    final open = _open == i;
    return TweenAnimationBuilder<double>(
      key: ValueKey('${widget.keyPrefix}_$i${widget.active}'),
      tween: Tween(begin: 0, end: widget.active ? 1 : 0),
      duration: Duration(milliseconds: 350 + i * 120),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child:
            Transform.translate(offset: Offset(0, (1 - t) * 24), child: child),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            key: Key('change_${widget.keyPrefix}_$i'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _open = open ? null : i),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: n.color.withValues(alpha: 0.2),
                            shape: BoxShape.circle),
                        child: Icon(it.icon, size: 19, color: n.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(title,
                            style: const TextStyle(
                                fontSize: 14.5, fontWeight: FontWeight.w700)),
                      ),
                      AnimatedRotation(
                        turns: open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more_rounded,
                            color: Colors.white54),
                      ),
                    ]),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 220),
                      crossFadeState: open
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox(width: double.infinity),
                      secondChild: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(48, 8, 4, 2),
                        child: Text(detail,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: Colors.white70)),
                      ),
                    ),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TourStep {
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final Widget Function()? open;
  const _TourStep(this.icon, this.title, this.body, [this.action, this.open]);
}

/// Optional, skippable walkthrough of the screens that changed. Each step can
/// open the real screen; Skip is on every step.
class WhatsNewTour extends StatefulWidget {
  const WhatsNewTour({super.key});
  @override
  State<WhatsNewTour> createState() => _WhatsNewTourState();
}

class _WhatsNewTourState extends State<WhatsNewTour> {
  int _i = 0;

  List<_TourStep> _steps(AppLocalizations l) => [
        _TourStep(Icons.bubble_chart_rounded, l.whatsNew_tourStep1Title,
            l.whatsNew_tourStep1Body),
        _TourStep(
            Icons.handshake_rounded,
            l.whatsNew_tourStep2Title,
            l.whatsNew_tourStep2Body,
            l.whatsNew_tourOpenDebts,
            () => const DebtsLoansScreen()),
        _TourStep(
            Icons.credit_card_rounded,
            l.whatsNew_tourStep3Title,
            l.whatsNew_tourStep3Body,
            l.whatsNew_tourOpenAccounts,
            () => const AccountsScreen()),
        _TourStep(
            Icons.filter_alt_rounded,
            l.whatsNew_tourStep4Title,
            l.whatsNew_tourStep4Body,
            l.whatsNew_tourOpenTransactions,
            () => const TransactionsScreen()),
        _TourStep(Icons.auto_awesome_rounded, l.whatsNew_tourStep5Title,
            l.whatsNew_tourStep5Body),
      ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final steps = _steps(l);
    final st = steps[_i];
    final last = _i == steps.length - 1;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(children: [
              Text(l.whatsNew_stepOf(Numerals.count(_i + 1), Numerals.count(steps.length)),
                  style: const TextStyle(color: Colors.white60)),
              const Spacer(),
              TextButton(
                key: const Key('tourSkip'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.whatsNew_skip),
              ),
            ]),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                      position:
                          Tween(begin: const Offset(0.08, 0), end: Offset.zero)
                              .animate(a),
                      child: c),
                ),
                child: Column(
                  key: ValueKey(_i),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.18),
                          shape: BoxShape.circle),
                      child: Icon(st.icon, size: 46, color: cs.primary),
                    ),
                    const SizedBox(height: 24),
                    Text(st.title,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    // The tour's body copy reads from the start edge, which
                    // is the right edge on an Arabic screen; the title above
                    // it stays centred.
                    SizedBox(
                      width: double.infinity,
                      child: Text(st.body,
                          textAlign: TextAlign.start,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.45,
                              color: Colors.white70)),
                    ),
                    if (st.open != null) ...[
                      const SizedBox(height: 20),
                      OutlinedButton(
                        key: Key('tourOpen$_i'),
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => st.open!())),
                        child: Text(st.action ?? ''),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('tourNext'),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () {
                  if (last) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() => _i++);
                  }
                },
                child: Text(last ? l.whatsNew_finish : l.whatsNew_next),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
