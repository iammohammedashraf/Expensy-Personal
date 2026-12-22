// lib/screens/lended_screen.dart
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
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
    final people = [
      for (final p in app.lendedPeople)
        if (filter == 0 ||
            (filter == 1 && app.personBalance(p.id) > 0) ||
            (filter == 2 && app.personBalance(p.id) < 0))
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
      appBar: embedded
          ? null
          : AppBar(
              title: Text(l10n.lended_lentMoney,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
      body: Column(children: [
        if (app.lendedPeople.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: EmberCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Expanded(
                  child: _SummaryFigure(
                    label: l10n.lended_theyOweMe,
                    value: fmt(theyOwe),
                    color: Ember.ok,
                  ),
                ),
                Container(width: 1, height: 30, color: Ember.lineStrong),
                Expanded(
                  child: _SummaryFigure(
                    label: l10n.lended_iOweThem,
                    value: fmt(iOwe),
                    color: Ember.bad,
                  ),
                ),
                Container(width: 1, height: 30, color: Ember.lineStrong),
                Expanded(
                  child: _SummaryFigure(
                    label: l10n.lended_net,
                    value: fmt(theyOwe - iOwe),
                    color: (theyOwe - iOwe) >= 0 ? Ember.ok : Ember.bad,
                  ),
                ),
              ]),
            ),
          ),
        Expanded(
            child: people.isEmpty
                ? EmptyState(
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
        color: Theme.of(context).colorScheme.primary,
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
    showModalBottomSheet(
 sheetAnimationStyle: kSheetMotion,
      context: ctx,
      isScrollControlled: true,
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

/// One of the three figures above the list: its name, then the figure.
class _SummaryFigure extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryFigure(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w600, color: Ember.muted),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: EmberMoney(value, size: 14, weight: FontWeight.w800, color: color),
        ),
      ],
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

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Ember.lineStrong),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(context,
              ExpensyRoute(builder: (_) => LendedPersonScreen(person: person))),
          child: Padding(
            padding: const EdgeInsets.all(14),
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
        ),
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
    final cs = Theme.of(context).colorScheme;
    return SheetShell(
      showHandle: true,
      title: isEdit ? l10n.lended_editPerson : l10n.lended_addPerson,
      children: [
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
           
            autofocus: !isEdit,
            decoration: InputDecoration(
              labelText: l10n.lended_name,
              prefixIcon: const Icon(Icons.person_outline_rounded),
              errorText: _submitted && _nameCtrl.text.trim().isEmpty
                  ? l10n.error_required
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('personFolder'),
            controller: _folderCtrl,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Folder (optional, e.g. Family Home)',
              prefixIcon: Icon(Icons.folder_outlined),
            ),
          ),
          Builder(builder: (ctx) {
            final names = {
              for (final p in ctx.read<AppProvider>().lendedPeople)
                if (p.folder != null) p.folder!
            }.toList()
              ..sort();
            if (names.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(spacing: 6, children: [
                for (final n in names)
                  ChoiceChip(
                    label: Text(n),
                    selected: _folderCtrl.text.trim() == n,
                    onSelected: (_) => setState(() => _folderCtrl.text = n),
                  ),
              ]),
            );
          }),
          const SizedBox(height: 14),
          Text(l10n.lended_color,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(
              spacing: 10,
              runSpacing: 10,
              children: kLendedPersonColors.map((col) {
                final sel = _color == col;
                return GestureDetector(
                  onTap: () => setState(() => _color = col),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(col),
                      shape: BoxShape.circle,
                      border: sel
                          ? Border.all(color: cs.onSurface, width: 2.5)
                          : null,
                    ),
                    child: sel
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList()),
          const SizedBox(height: 14),
          TextField(
              controller: _notesCtrl,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                  labelText: l10n.lended_notesOptional,
                  prefixIcon: const Icon(Icons.sticky_note_2_outlined))),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              AppHaptics.tap(context, HapticStrength.light);
              _submit();
            },
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28))),
            child:
                Text(isEdit ? l10n.lended_saveChanges : l10n.lended_addPerson),
          ),
      ],
    );
  }
}
