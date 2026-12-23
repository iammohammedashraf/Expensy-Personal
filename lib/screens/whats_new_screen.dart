// note: "What's new" popup shown once after an update, and from Settings > About.
// It shows only the entry for the version the app is running; every past
// version lives in Settings > Changelog (changelog_screen.dart). No network,
// no extra packages. Content is the list below.
import 'package:flutter/material.dart';
import '../changelog/launch_record.dart';
import '../changelog/record.dart';
import '../generated/changelog.g.dart';
import '../utils/app_version.dart';
import '../utils/numerals.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import 'debts_loans_screen.dart';
import 'transactions_screen.dart';
import 'accounts_screen.dart';

/// What kind of change an entry is, so the card can group them: something
/// added, something that behaves differently, or something that was wrong.
enum ChangeKind { feature, change, fix, improved }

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
/// repository says cannot disagree. Nothing is merged here - merging is the
/// card's job, and the card groups by the work key written in the record.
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
    default:
      return ChangeKind.change;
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
/// not one per build and not one per day. Two builds of the same work are one
/// card even when other work landed between them, because the key decides.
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

/// The version whose card he chose not to see again. It holds the version
/// alone, not the build, so a new build of the same version keeps the card
/// away and the next version brings it back without any migration.
const String _prefKey = 'whats_new_silenced_version';

/// The card keeps appearing on every open until he says "do not show again"
/// on it. Opening the card, reading it and closing it changes nothing: only
/// that control silences it, and only for this version.
Future<void> maybeShowWhatsNew(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  // The baseline, written before anything can return early. A fresh install, a
  // silenced version and a card that never drew all move the mark here, so the
  // next card can never cover two versions of notes at once.
  await recordLaunch(prefs, version: kAppVersion, build: kAppBuild);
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
  await showWhatsNew(context);
}

/// His "do not show again": the card stops appearing until the next version.
Future<void> silenceWhatsNewForThisVersion() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefKey, kAppVersion);
}

Future<void> showWhatsNew(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, __, ___) => const WhatsNewScreen(),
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
  const WhatsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final notes = currentReleaseNotes();
    final accent = notes.color;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 8, 0),
            child: Row(children: [
              const Expanded(
                child: Text("What's new",
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              // Closing the card leaves it armed: it comes back on the next
              // open. Only this control silences it, and only for this
              // version.
              IconButton(
                key: const Key('whatsNewSilence'),
                tooltip: "Don't show again",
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
              child: ReleaseCard(notes: notes, active: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(kSignature,
                key: const Key('whatsNewSignature'),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w800,
                    color: cs.primary)),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Text('Based on Expensy by Mina Android, GPL-3.0',
                style: TextStyle(fontSize: 11, color: Colors.white38)),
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
                child: const Text('Done',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextButton.icon(
              key: const Key('whatsNewTour'),
              icon: const Icon(Icons.explore_rounded),
              label: const Text('Take a quick tour (optional)'),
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

/// One release as a card: version chip, the release name, and one row per
/// change that opens to its longer explanation. Shared by the What's new sheet
/// and the Changelog screen so both read the same way.
class ReleaseCard extends StatefulWidget {
  final ReleaseNotes notes;
  final bool active;
  const ReleaseCard({super.key, required this.notes, required this.active});
  @override
  State<ReleaseCard> createState() => _ReleaseCardState();
}

class _ReleaseCardState extends State<ReleaseCard> {
  int? _open;

  /// Sections he closed with a tap. Deliberately not persisted and not a
  /// preference: every time the card opens, all four are open again. A card
  /// that reopens with its own content shut is a card that hides itself.
  final Set<ChangeKind> _closed = <ChangeKind>{};

  static const Map<ChangeKind, String> _kindEn = {
    ChangeKind.feature: 'New',
    ChangeKind.change: 'Changed',
    ChangeKind.fix: 'Fixed',
    ChangeKind.improved: 'Improved',
  };
  static const Map<ChangeKind, String> _kindAr = {
    ChangeKind.feature: 'جديد',
    ChangeKind.change: 'اتغير',
    ChangeKind.fix: 'اتصلح',
    ChangeKind.improved: 'اتحسن',
  };

  @override
  Widget build(BuildContext context) {
    final n = widget.notes;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final kindLabel = isAr ? _kindAr : _kindEn;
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
        // Four sections in his order: New, Changed, Fixed, Improved. An entry
        // that fits none of them is not written, and a section with nothing in
        // it prints no heading. Improved lives here only - it is not a level on
        // the ladder.
        for (final kind in ChangeKind.values)
          if (n.items.any((it) => it.kind == kind)) ...[
            // The whole header row is the tap target, and it carries the count
            // so a closed section still says how much it holds.
            _sectionHeader(n, kind, kindLabel[kind]!, isAr: isAr),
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
                          if (n.items[i].kind == kind) _item(n, i, isAr: isAr),
                      ],
                    ),
            ),
          ],
      ]),
    );
  }

  Widget _sectionHeader(
    ReleaseNotes n,
    ChangeKind kind,
    String label, {
    required bool isAr,
  }) {
    final count = n.items.where((it) => it.kind == kind).length;
    final open = !_closed.contains(kind);
    return InkWell(
      key: Key('whatsNewSection_${kind.name}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() {
        if (!_closed.remove(kind)) _closed.add(kind);
      }),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
        child: Row(
          children: [
            Text(
              label,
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

  Widget _item(ReleaseNotes n, int i, {required bool isAr}) {
    final it = n.items[i];
    final title = isAr && it.titleAr != null ? it.titleAr! : it.title;
    final detail = isAr && it.detailAr != null ? it.detailAr! : it.detail;
    final open = _open == i;
    return TweenAnimationBuilder<double>(
      key: ValueKey('${n.version}_$i${widget.active}'),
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
            key: Key('change_${n.version}_$i'),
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
  static final List<_TourStep> _steps = [
    _TourStep(Icons.bubble_chart_rounded, 'Home bubbles',
        'Each bubble is an account. Bigger means a bigger share of your total, and the percentage is on it. Tap one to open it.'),
    _TourStep(
        Icons.handshake_rounded,
        'Debts & Lending',
        'One hub with tabs: All, Owed to me, I owe, Loans. Put people in folders like Family Home.',
        'Open Debts & Lending',
        () => const DebtsLoansScreen()),
    _TourStep(
        Icons.credit_card_rounded,
        'Cards',
        'Open a card to see statement and due dates, instalments by month, and Reconcile balance if a balance drifts.',
        'Open Accounts',
        () => const AccountsScreen()),
    _TourStep(
        Icons.filter_alt_rounded,
        'Filters',
        'On Transactions, the filter button has account and debt chips with colour dots, Min and Max EGP, and a separate Adjustments section.',
        'Open Transactions',
        () => const TransactionsScreen()),
    _TourStep(Icons.auto_awesome_rounded, 'Come back any time',
        "Settings > About > What's new reopens this one, and Settings > Changelog holds every past version."),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final st = _steps[_i];
    final last = _i == _steps.length - 1;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(children: [
              Text('Step ${_i + 1} of ${_steps.length}',
                  style: const TextStyle(color: Colors.white60)),
              const Spacer(),
              TextButton(
                key: const Key('tourSkip'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Skip'),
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
                    Text(st.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 15, height: 1.45, color: Colors.white70)),
                    if (st.open != null) ...[
                      const SizedBox(height: 20),
                      OutlinedButton(
                        key: Key('tourOpen$_i'),
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => st.open!())),
                        child: Text(st.action ?? 'Open'),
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
                child: Text(last ? 'Finish' : 'Next'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
