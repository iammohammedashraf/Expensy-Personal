// note: "What's new" popup shown once after an update, and from Settings > About.
// No network, no extra packages. Content is the list below.
import 'package:flutter/material.dart';
import '../utils/app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import 'debts_loans_screen.dart';
import 'transactions_screen.dart';
import 'accounts_screen.dart';

class ChangeItem {
  final IconData icon;
  final String title;
  final String detail;
  const ChangeItem(this.icon, this.title, this.detail);
}

class ReleaseNotes {
  final String version;
  final String headline;
  final Color color;
  final List<ChangeItem> items;
  const ReleaseNotes(this.version, this.headline, this.color, this.items);
}

const List<ReleaseNotes> kReleaseNotes = [
  ReleaseNotes('1.10.4', 'Deep Clean', Color(0xFF2E7D32), [
    ChangeItem(Icons.savings_rounded, 'Goals count in your money',
        'Savings goals now count in net worth and total assets, and moving money in or out converts at the live rate.'),
    ChangeItem(Icons.groups_rounded, 'Gam3ya stays out of totals',
        'Gam3ya flows no longer leak into income and expense totals.'),
    ChangeItem(Icons.handshake_rounded, 'Exact lent-money deletes',
        'Deleting a lent-money record restores every account it touched, exactly.'),
    ChangeItem(Icons.fact_check_rounded, 'Fuller reconcile preview',
        'The account reconcile preview now counts loans, savings and lending too.'),
    ChangeItem(Icons.calendar_month_rounded, 'Fair budget header',
        'Budgets show monthly equivalents so a weekly allowance compares fairly with monthly spend.'),
    ChangeItem(Icons.backup_rounded, 'Safer saves and restores',
        'Transfers with fees save atomically, trash restores fee and Gam3ya links, and older backups fill in missing columns.'),
  ]),
  ReleaseNotes('1.10.3.1', 'Tidy Rows', Color(0xFF00897B), [
    ChangeItem(Icons.schedule_rounded, 'Debt rows match the rest',
        'Lent and borrowed rows now show the date and time above the amount, in the same place and format as every other row.'),
  ]),
  ReleaseNotes('1.10.3', 'Tidy Transfers', Color(0xFF00897B), [
    ChangeItem(Icons.swap_horiz_rounded, 'One row per transfer',
        'A transfer now shows as a single row: source to destination, the amount, and a fee badge when a fee was charged.'),
    ChangeItem(Icons.calculate_rounded, 'Calculator stays readable',
        'Long sums in the amount box stay on one line and scroll, so the last digits are never cut off.'),
    ChangeItem(Icons.schedule_rounded, 'Time on debts and loans',
        'Lent and borrowed records, repayments and loans now keep a time next to the date.'),
    ChangeItem(Icons.label_rounded, 'Coloured debt rows',
        'Account, type and status on debt and loan rows are coloured chips like the rest.'),
  ]),
  ReleaseNotes('1.10.2.1', 'Ledger Check', Color(0xFF2E7D32), [
    ChangeItem(Icons.backup_rounded, 'Safer partial backups',
        'Gam3ya circles, lent-money payments and split-account payments are now included when you back up or restore by group.'),
    ChangeItem(Icons.restore_from_trash_rounded, 'Trash restores split payments',
        'A grouped payment paid from several accounts comes back with its account split and balances.'),
    ChangeItem(Icons.account_balance_rounded, 'Loan overpayment is blocked',
        'A loan payment larger than what is left is refused with a clear message, including when editing.'),
    ChangeItem(Icons.verified_user_rounded, 'Safer releases',
        'Builds are now checked and signed with your key only, and code checks must pass before a release.'),
  ]),
  ReleaseNotes('1.10.2.0.1', 'Settle', Color(0xFF3949AB), [
    ChangeItem(Icons.vertical_align_top_rounded, 'Softer sheets',
        'Bottom sheets rise and close with a smoother curve.'),
    ChangeItem(Icons.layers_rounded, 'Detail screens ease in',
        'Account, card, recurring, Gam3ya, certificate and net worth pages animate in.'),
    ChangeItem(Icons.inbox_outlined, 'Friendlier empty pages',
        'Empty lists show a soft badge that pops in.'),
  ]),
  ReleaseNotes('1.10.2', 'Glide', Color(0xFFD81B60), [
    ChangeItem(Icons.swap_horiz_rounded, 'Smoother screens',
        'Screens slide and fade into each other.'),
    ChangeItem(Icons.view_list_rounded, 'Lists ease in',
        'Transactions, accounts, budgets, assets, Gam3ya, wishlist and instalments animate in.'),
    ChangeItem(Icons.touch_app_rounded, 'Press feedback',
        'List cards dip slightly under your finger.'),
    ChangeItem(Icons.numbers_rounded, 'Counting totals',
        'Home widget totals count up.'),
  ]),
  ReleaseNotes('1.10.1.0.1', 'Dip', Color(0xFFEF6C00), [
    ChangeItem(Icons.touch_app_rounded, 'Press feedback',
        'Home tiles and the add button dip slightly when pressed.'),
    ChangeItem(Icons.linear_scale_rounded, 'Progress bars glide',
        'Instalment and loan bars fill in smoothly.'),
    ChangeItem(Icons.translate_rounded, 'Arabic dashboard',
        'The new Home widgets and the edit screen read in Arabic.'),
  ]),
  ReleaseNotes('1.10.1', 'Parent Link', Color(0xFF00897B), [
    ChangeItem(Icons.link_rounded, 'Saved Fawry parent link',
        'Link Fawry+ (or any paylater) to an account in Edit and it stays under it.'),
    ChangeItem(Icons.animation_rounded, 'Smoother Insights',
        'Insights sections ease in as the page opens.'),
  ]),
  ReleaseNotes('1.10', 'Dashboard', Color(0xFF5C6BC0), [
    ChangeItem(Icons.dashboard_customize_outlined, 'Customise Home',
        'Reorder widgets, resize them, remove them or add any from the gallery.'),
    ChangeItem(Icons.trending_up_rounded, 'New Home widgets',
        'Spent this month vs last, upcoming payments and budgets at a glance.'),
    ChangeItem(Icons.filter_alt_rounded, 'Instalments filter',
        'One tap in the filter shows only instalment payments.'),
    ChangeItem(Icons.animation_rounded, 'Count-up numbers',
        'Net worth counts up when you open Home.'),
  ]),
  ReleaseNotes('1.9', 'Interest', Color(0xFF26A69A), [
    ChangeItem(Icons.percent_rounded, 'Loan interest in reports',
        'Only the interest part of each loan payment counts as an expense.'),
    ChangeItem(Icons.call_received_rounded, 'Loan received row',
        'A loan you take shows in Transactions on its start date.'),
    ChangeItem(Icons.skip_next_rounded, 'Skipped counts as paid',
        'Skipped payments now fill the progress at the top.'),
    ChangeItem(Icons.add_rounded, 'One add button',
        'Borrowed and Lent share a single + with a choice.'),
    ChangeItem(Icons.animation_rounded, 'Smoother motion',
        'Cards ease in when a list opens.'),
  ]),
  ReleaseNotes('1.8.1', 'Filters', Color(0xFF7E57C2), [
    ChangeItem(Icons.filter_alt_rounded, 'Pinned Apply',
        'Apply stays at the bottom of the filter sheet while you scroll.'),
    ChangeItem(Icons.account_balance_wallet_outlined, 'Several accounts',
        'Pick more than one account in the filter.'),
    ChangeItem(Icons.savings_outlined, 'Gam3ya filter',
        'One tap shows only Gam3ya contributions.'),
  ]),
  ReleaseNotes('1.8', 'Icons', Color(0xFF42A5F5), [
    ChangeItem(Icons.grid_view_rounded, 'Icon browser',
        'Search 190+ icons in groups, tinted in the category colour.'),
    ChangeItem(Icons.auto_awesome_rounded, 'Smarter Auto icon',
        'Picks from the name, then the parent category, then the type. Works offline.'),
    ChangeItem(Icons.block_rounded, 'No-transaction repayments',
        'Every repayment can pick an account, or tap the barred circle to update only the debt, loan or plan. The ? explains it.'),
  ]),
  ReleaseNotes('1.7', 'Trash', Color(0xFFEF5350), [
    ChangeItem(Icons.delete_outline_rounded, 'Trash',
        'Deleted transactions, instalments, Gam3ya, debts, loans and accounts wait in Settings > Trash. Restore them or delete for good.'),
    ChangeItem(Icons.schedule_rounded, 'Auto-delete schedule',
        'Choose 7, 14, 30, 60 or 90 days, or turn auto-delete off.'),
    ChangeItem(Icons.auto_awesome_rounded, "This screen",
        'It shows after each update, and reopens from Settings > About.'),
  ]),
  ReleaseNotes('1.6', 'Commitments', Color(0xFF26A69A), [
    ChangeItem(Icons.rule_rounded, 'Reconcile card balance',
        'One tap on a card shows what changes, then fixes a stale balance. No transaction is touched.'),
    ChangeItem(Icons.event_repeat_rounded, 'Instalments on the card',
        'See what is still to be billed and the credit left after instalments. Pick any month to see what falls due.'),
    ChangeItem(Icons.bubble_chart_rounded, 'Compact account picker',
        'Accounts are small chips now, with no balances shown.'),
    ChangeItem(Icons.delete_sweep_outlined, 'Delete a plan cleanly',
        'Deleting an instalment plan can also remove the payments it already posted.'),
  ]),
  ReleaseNotes('1.5', 'Folders', Color(0xFFAB47BC), [
    ChangeItem(Icons.folder_rounded, 'Debt folders',
        'Group people in a folder, like Family Home with Dad and Mom. Folders are saved in backups.'),
    ChangeItem(Icons.calendar_month_rounded, 'Next statement dates',
        'When a card owes nothing it shows the next statement and due dates.'),
    ChangeItem(Icons.skip_next_rounded, 'Plain Skip confirmation',
        'Skipping uses the payment\'s own due date. No date or time to fill in.'),
    ChangeItem(Icons.person_rounded, 'Credit where it is due',
        'Settings > About now credits Mohamed Ashraf, with the original project acknowledged.'),
  ]),
  ReleaseNotes('1.4', 'Money in Motion', Color(0xFFFFB300), [
    ChangeItem(Icons.handshake_rounded, 'Debts & Lending hub',
        'All, Owed to me, I owe, and Loans in one place, kept out of real income and spending.'),
    ChangeItem(Icons.autorenew_rounded, 'Variable bills',
        'Mark a recurring item as "amount varies". You enter the amount when you pay. Income asks for the amount received.'),
    ChangeItem(Icons.pin_rounded, 'Thousands grouping',
        'Amounts group as you type: 12,345.50.'),
    ChangeItem(Icons.swap_horiz_rounded, 'Transfer hint',
        'Typing deposit or withdraw suggests a Transfer.'),
  ]),
  ReleaseNotes('1.3', 'New Look', Color(0xFF42A5F5), [
    ChangeItem(Icons.bubble_chart_outlined, 'Home bubbles',
        'Bubble size is the account\'s share of your total, with the percentage on it.'),
    ChangeItem(Icons.filter_alt_rounded, 'Advanced filters',
        'Colour dots on accounts, Min and Max EGP, a Debts & Lending group, and Balance Correction kept separate.'),
    ChangeItem(Icons.groups_rounded, 'Gam3ya, instalments, your categories',
        'Gam3ya circles, card instalment plans, and your own category scheme, all offline.'),
  ]),
];

const String kSignature = 'Built by Mohamed Ashraf';
const String _prefKey = 'whats_new_seen_version';

/// Shows the popup once after an update. Fresh installs (no data yet) only
/// record the version and show nothing.
Future<void> maybeShowWhatsNew(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  final info = await PackageInfo.fromPlatform();
  final current = '$kAppVersion+${info.buildNumber}';
  final seen = prefs.getString(_prefKey);
  if (seen == current) return;
  if (!context.mounted) return;
  final app = context.read<AppProvider>();
  final existingInstall = seen != null || app.accounts.isNotEmpty;
  await prefs.setString(_prefKey, current);
  if (!existingInstall || !context.mounted) return;
  await showWhatsNew(context);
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

class WhatsNewScreen extends StatefulWidget {
  const WhatsNewScreen({super.key});
  @override
  State<WhatsNewScreen> createState() => _WhatsNewScreenState();
}

class _WhatsNewScreenState extends State<WhatsNewScreen> {
  final _pc = PageController(viewportFraction: 0.92);
  int _page = 0;

  int get _count => kReleaseNotes.length + 1; // + signature page

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = _page < kReleaseNotes.length
        ? kReleaseNotes[_page].color
        : cs.primary;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 0),
            child: Row(children: [
              Expanded(
                child: Text("What's new",
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                key: const Key('whatsNewClose'),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: _count,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => AnimatedBuilder(
                animation: _pc,
                builder: (_, child) {
                  var delta = 0.0;
                  if (_pc.hasClients && _pc.position.haveDimensions) {
                    delta = (_pc.page ?? _page.toDouble()) - i;
                  } else {
                    delta = (_page - i).toDouble();
                  }
                  final s = (1 - delta.abs() * 0.06).clamp(0.9, 1.0);
                  return Transform.scale(scale: s, child: child);
                },
                child: i < kReleaseNotes.length
                    ? _ReleaseCard(notes: kReleaseNotes[i], active: i == _page)
                    : _SignatureCard(active: i == _page),
              ),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 12),
                height: 7,
                width: i == _page ? 22 : 7,
                decoration: BoxDecoration(
                  color: i == _page ? accent : Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('whatsNewNext'),
                style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                onPressed: () {
                  if (_page >= _count - 1) {
                    Navigator.of(context).pop();
                  } else {
                    _pc.nextPage(
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic);
                  }
                },
                child: Text(_page >= _count - 1 ? 'Done' : 'Next',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ),
          if (_page >= _count - 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextButton.icon(
                key: const Key('whatsNewTour'),
                icon: const Icon(Icons.explore_rounded),
                label: const Text('Take a quick tour (optional)'),
                onPressed: () async {
                  await Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const WhatsNewTour()));
                },
              ),
            ),
        ]),
      ),
    );
  }
}

class _ReleaseCard extends StatefulWidget {
  final ReleaseNotes notes;
  final bool active;
  const _ReleaseCard({required this.notes, required this.active});
  @override
  State<_ReleaseCard> createState() => _ReleaseCardState();
}

class _ReleaseCardState extends State<_ReleaseCard> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final n = widget.notes;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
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
        Text(n.headline,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: n.items.length,
            itemBuilder: (_, i) {
              final it = n.items[i];
              final open = _open == i;
              return TweenAnimationBuilder<double>(
                key: ValueKey('${n.version}_$i${widget.active}'),
                tween: Tween(begin: 0, end: widget.active ? 1 : 0),
                duration: Duration(milliseconds: 350 + i * 120),
                curve: Curves.easeOutCubic,
                builder: (_, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(
                      offset: Offset(0, (1 - t) * 24), child: child),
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
                                  child: Text(it.title,
                                      style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700)),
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
                                  padding:
                                      const EdgeInsets.fromLTRB(48, 8, 4, 2),
                                  child: Text(it.detail,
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
            },
          ),
        ),
      ]),
    );
  }
}

class _SignatureCard extends StatelessWidget {
  final bool active;
  const _SignatureCard({required this.active});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primary.withValues(alpha: 0.3), const Color(0xFF0B0B0B)],
        ),
        border: Border.all(color: cs.primary.withValues(alpha: 0.5)),
      ),
      child: Center(
        child: TweenAnimationBuilder<double>(
          key: ValueKey('sig$active'),
          tween: Tween(begin: 0, end: active ? 1 : 0),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (_, t, __) => Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.8 + 0.2 * t,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.auto_awesome_rounded, size: 46, color: cs.primary),
                const SizedBox(height: 18),
                const Text('Thank you for using the app',
                    style: TextStyle(fontSize: 15, color: Colors.white70)),
                const SizedBox(height: 14),
                Text(kSignature,
                    key: const Key('whatsNewSignature'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 26,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w800,
                        color: cs.primary)),
                const SizedBox(height: 8),
                const Text('Based on Expensy by Mina Android, GPL-3.0',
                    style: TextStyle(fontSize: 11, color: Colors.white38)),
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
    _TourStep(Icons.handshake_rounded, 'Debts & Lending',
        'One hub with tabs: All, Owed to me, I owe, Loans. Put people in folders like Family Home.',
        'Open Debts & Lending', () => const DebtsLoansScreen()),
    _TourStep(Icons.credit_card_rounded, 'Cards',
        'Open a card to see statement and due dates, instalments by month, and Reconcile balance if a balance drifts.',
        'Open Accounts', () => const AccountsScreen()),
    _TourStep(Icons.filter_alt_rounded, 'Filters',
        'On Transactions, the filter button has account and debt chips with colour dots, Min and Max EGP, and a separate Adjustments section.',
        'Open Transactions', () => const TransactionsScreen()),
    _TourStep(Icons.auto_awesome_rounded, 'Come back any time',
        "Settings > About > What's new reopens this."),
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
                      position: Tween(
                              begin: const Offset(0.08, 0), end: Offset.zero)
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
                            MaterialPageRoute<void>(builder: (_) => st.open!())),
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
