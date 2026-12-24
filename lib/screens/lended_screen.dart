// lib/screens/lended_screen.dart
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../theme/glass.dart';
import '../widgets/entry_card.dart';
import '../theme/ember_motion.dart';
import '../widgets/fintech_components.dart';
import 'lended_person_screen.dart';
import '../utils/haptics.dart';
import '../utils/numerals.dart';

/// Color palette for [LendedPerson] avatars — same 10-color rotation used
/// to auto-assign colors during the v9→v10 legacy backfill migration, kept
/// here too so newly-created people can pick from the same set.
const List<int> kLendedPersonColors = [
  0xFF6750A4,
  kAssetsColorValue,
  kSuccessColorValue,
  kDangerColorValue,
  kWarningColorValue,
  0xFF00838F,
  0xFF6A1B9A,
  0xFF37474F,
  0xFFAD1457,
  0xFF827717,
  0xFF283593,
  0xFF00695C,
  0xFFEF6C00,
  0xFF4527A0,
];

class LendedScreen extends StatelessWidget {
  final bool embedded;

  /// 0 = everyone, 1 = only people who owe me, 2 = only people I owe.
  final int filter;
  const LendedScreen({super.key, this.embedded = false, this.filter = 0});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    String fmt(double v) => formatAmount(v, app.settings.currency);

    // Net balances across all people (mirrors the old flat-list totals).
    double theyOwe = 0, iOwe = 0;
    for (final p in app.lendedPeople) {
      final bal = app.personBalance(p.id);
      if (bal > 0) {
        theyOwe += bal;
      } else {
        iOwe += -bal;
      }
    }

    // Sort: people with an overdue balance first, then by |balance| desc,
    // then alphabetically for settled/zero-balance people.
    // A person with nothing outstanding is not a debt: they leave the list
    // rather than sitting in it at zero, which is what made it feel wrong.
    final people = [
      for (final p in app.lendedPeople)
        if ((app.personBalance(p.id).abs() > 0.005) &&
            (filter == 0 ||
                (filter == 1 && app.personBalance(p.id) > 0) ||
                (filter == 2 && app.personBalance(p.id) < 0)))
          p
    ];
    people.sort((a, b) {
      final overdueA = app.personHasOverdue(a.id);
      final overdueB = app.personHasOverdue(b.id);
      if (overdueA != overdueB) return overdueA ? -1 : 1;
      final balA = app.personBalance(a.id).abs();
      final balB = app.personBalance(b.id).abs();
      if (balA != balB) return balB.compareTo(balA);
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return Scaffold(
      // Embedded in the module, the page ground is the module's: an opaque
      // scaffold here cut the page's colour off in a hard band.
      backgroundColor: embedded ? Colors.transparent : null,
      appBar: embedded
          ? null
          : AppBar(
              title: Text(l10n.lended_lentMoney,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
      body: Column(children: [
        if (!embedded && app.lendedPeople.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: Row(children: [
              Expanded(
                child: EmberAmountTile(
                  label: l10n.lended_theyOweMe,
                  amount: fmt(theyOwe),
                  color: Ember.ok,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EmberAmountTile(
                  label: l10n.lended_iOweThem,
                  amount: fmt(iOwe),
                  color: Ember.bad,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EmberAmountTile(
                  label: l10n.lended_net,
                  amount: fmt(theyOwe - iOwe),
                  color: (theyOwe - iOwe) >= 0 ? Ember.ok : Ember.bad,
                ),
              ),
            ]),
          ),
        Expanded(
            child: people.isEmpty
                ? EmberEmptyState(
                    icon: Icons.handshake_outlined,
                    message: l10n.lended_noOneYet,
                    subMessage: l10n.lended_noOneYetSub)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 110),
                    children: _entries(people, app, fmt),
                  )),
      ]),
      floatingActionButton: embedded
          ? null
          : FintechFab(
        tooltip: l10n.lended_addPerson,
        icon: Icons.person_add_alt_1_rounded,
        color: Ember.accent,
        onPressed: () => openPersonSheet(context),
      ),
    );
  }

  /// People without a folder stay as cards; people sharing a folder collapse
  /// into one expandable folder row showing the combined balance.
  static List<Widget> _entries(List<LendedPerson> people, AppProvider app,
      String Function(double) fmt) {
    final out = <Widget>[];
    final done = <String>{};
    for (final p in people) {
      final f = p.folder;
      if (f == null) {
        out.add(_PersonCard(person: p, fmt: fmt));
        continue;
      }
      if (!done.add(f)) continue;
      final members = [for (final q in people) if (q.folder == f) q];
      out.add(_FolderCard(name: f, members: members, fmt: fmt));
    }
    return out;
  }

  static void openPersonSheet(BuildContext ctx, {LendedPerson? existing}) {
    showGlassSheet(
      ctx,
      builder: (_) => LendedPersonSheet(existing: existing),
    );
  }
}

class _FolderCard extends StatelessWidget {
  final String name;
  final List<LendedPerson> members;
  final String Function(double) fmt;
  const _FolderCard(
      {required this.name, required this.members, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final total =
        members.fold<double>(0, (a, m) => a + app.personBalance(m.id));
    final color = total > 0
        ? Ember.ok
        : (total < 0 ? Ember.bad : Ember.muted);
    return Container(
      key: Key('debtFolder_$name'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.lineStrong),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const Icon(Icons.folder_rounded, color: Ember.accent),
          title: Text(name,
              style: const TextStyle(
                  color: Ember.text, fontWeight: FontWeight.w700)),
          subtitle: Text('${members.length} people'),
          trailing: EmberMoney(
                fmt(total.abs()),
                weight: FontWeight.w800,
                color: color,
              ),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          children: [for (final m in members) _PersonCard(person: m, fmt: fmt)],
        ),
      ),
    );
  }
}

// ── Person card ────────────────────────────────────────────────────────────────
class _PersonCard extends StatelessWidget {
  final LendedPerson person;
  final String Function(double) fmt;
  const _PersonCard({required this.person, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final color = Color(person.colorValue);
    final balance = app.personBalance(person.id);
    final entries = app.lendedFor(person.id);
    final activeCount = entries.where((l) => !l.isSettled).length;
    final overdue = app.personHasOverdue(person.id);

    final balColor = balance > 0
        ? Ember.ok
        : balance < 0
            ? Ember.bad
            : Ember.muted;
    final balLabel = balance > 0
        ? l10n.lended_owesYou
        : balance < 0
            ? l10n.lended_youOwe
            : l10n.lended_settledUp;

    // A system card, so the tap ripple lives inside the surface and the
    // border is the system's, not a near-copy of it.
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EmberCard(
        padding: const EdgeInsets.all(14),
        onTap: () => Navigator.push(
            context, EmberMotion.page((_) => LendedPersonScreen(person: person))),
        child: Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(23)),
                child: Center(
                    child: Text(
                  person.name.isNotEmpty ? person.name[0].toUpperCase() : '?',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 18, color: color),
                )),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Flexible(
                          child: Text(person.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Ember.text,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15))),
                      if (overdue) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: Ember.tint(Ember.bad, 0.18),
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(l10n.lended_overdue,
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Ember.bad)),
                        ),
                      ],
                    ]),
                    const SizedBox(height: 2),
                    Text(
                      activeCount == 0
                          ? l10n.lended_noActiveRecords
                          : l10n.lended_activeRecords(
                              activeCount, Numerals.count(activeCount)),
                      style: const TextStyle(
                          fontSize: 11, color: Ember.muted),
                    ),
                  ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                EmberMoney(
                fmt(balance.abs()),
                size: 16,
                weight: FontWeight.w800,
                color: balColor,
              ),
                Text(balLabel,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: balColor)),
              ]),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Ember.faint),
            ]),
      ),
    );
  }
}

// ── Add/Edit person sheet ────────────────────────────────────────────────────
class LendedPersonSheet extends StatefulWidget {
  final LendedPerson? existing;
  const LendedPersonSheet({super.key, this.existing});
  @override
  State<LendedPersonSheet> createState() => _LendedPersonSheetState();
}

class _LendedPersonSheetState extends State<LendedPersonSheet> {
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _folderCtrl = TextEditingController();
  int _color = kLendedPersonColors.first;
  bool _submitted = false;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _notesCtrl.text = e.notes;
      _color = e.colorValue;
      _folderCtrl.text = e.folder ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    _folderCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final app = context.read<AppProvider>();

    if (isEdit) {
      await app.updateLendedPerson(widget.existing!.copyWith(
        name: name,
        colorValue: _color,
        notes: _notesCtrl.text.trim(),
        folder: _folderCtrl.text.trim().isEmpty ? null : _folderCtrl.text.trim(),
        clearFolder: _folderCtrl.text.trim().isEmpty,
      ));
    } else {
      await app.addLendedPerson(LendedPerson(
        id: app.newId(),
        name: name,
        colorValue: _color,
        notes: _notesCtrl.text.trim(),
        folder: _folderCtrl.text.trim().isEmpty ? null : _folderCtrl.text.trim(),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final folders = {
      for (final p in app.lendedPeople)
        if (p.folder != null && p.folder!.trim().isNotEmpty) p.folder!
    }.toList()
      ..sort();
    return EntryCard(
      title: isEdit ? l10n.lended_editPerson : l10n.lended_addPerson,
      rows: [
        EntryTextRow(
          rowKey: const Key('personName'),
          icon: Icons.person_outline_rounded,
          label: l10n.lended_name,
          controller: _nameCtrl,
          hint: l10n.lended_name,
          accent: Color(_color),
          showRequiredError: _submitted && _nameCtrl.text.trim().isEmpty,
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          rowKey: const Key('personFolder'),
          icon: Icons.folder_outlined,
          label: l10n.lended_person_folderOptional,
          controller: _folderCtrl,
          hint: l10n.lended_person_folderOptional,
          accent: Color(_color),
          onChanged: (_) => setState(() {}),
        ),
        EntryTextRow(
          icon: Icons.sticky_note_2_outlined,
          label: l10n.lended_notesOptional,
          controller: _notesCtrl,
          hint: l10n.lended_notesOptional,
          maxLines: 2,
          accent: Color(_color),
          onChanged: (_) => setState(() {}),
        ),
      ],
      extras: [
        // A folder he already uses, one tap away: the field above still takes
        // a new one, and these only save him typing a name he has written
        // before.
        if (folders.isNotEmpty) ...[
          Text(
            l10n.lended_person_folderOptional,
            style: const TextStyle(
                color: Ember.muted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final n in folders)
              ActionChip(
                label: Text(n),
                avatar: const Icon(Icons.folder_outlined, size: 16),
                onPressed: () => setState(() => _folderCtrl.text = n),
              ),
          ]),
          const SizedBox(height: 14),
        ],
        Text(
          l10n.lended_color,
          style: const TextStyle(
              color: Ember.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2),
        ),
        const SizedBox(height: 10),
        // One line of swatches, scrolled sideways: a second row of them pushed
        // the last colours under the save button on a phone.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: kLendedPersonColors.map((col) {
              final sel = _color == col;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: GestureDetector(
                onTap: () => setState(() => _color = col),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Color(col),
                    shape: BoxShape.circle,
                    border: sel
                        ? Border.all(color: Ember.text, width: 3)
                        : null,
                  ),
                  child: sel
                      ? Icon(Icons.check,
                          size: 18,
                          color: Color(col).computeLuminance() > 0.5
                              ? Colors.black
                              : Colors.white)
                      : null,
                ),
              ),
              );
            }).toList()),
        ),
      ],
      saveLabel: isEdit ? l10n.lended_saveChanges : l10n.lended_addPerson,
      saveKey: const Key('personSave'),
      onSave: () {
        AppHaptics.tap(context, HapticStrength.light);
        _submit();
      },
    );
  }

}
