// lib/screens/bank_review_screen.dart
//
// What the reader understood, one message at a time, with the message itself
// underneath it.
//
// The raw text is always on screen, because the point of this stage is that he
// can check the reading against the words the bank actually sent: a merchant
// read wrong, a date a day out, an amount that is the remaining limit rather
// than the purchase - all of it is visible here, beside the sentence that
// caused it. Accept writes; reject writes nothing and keeps the message as a
// rejected row so the next scan does not bring it back.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/bank_message_parser.dart';
import 'bank_entry_edit_screen.dart';
import '../utils/haptics.dart';
import '../utils/bank_units.dart';
import '../utils/numerals.dart';

class BankReviewScreen extends StatefulWidget {
  const BankReviewScreen({super.key});

  @override
  State<BankReviewScreen> createState() => _BankReviewScreenState();
}

class _BankReviewScreenState extends State<BankReviewScreen> {
  bool _showDecided = false;
  final Set<String> _working = {};

  Future<void> _decide(BankMessage m, bool accept) async {
    AppHaptics.tap(context, HapticStrength.selection);
    setState(() => _working.add(m.id));
    final app = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final outcome = await app.decideBankMessage(m, accept: accept);
    if (!mounted) return;
    setState(() => _working.remove(m.id));
    final message = switch (outcome) {
      BankDecision.rejected => l10n.bank_decidedRejected,
      BankDecision.entryWritten => l10n.bank_decidedEntry,
      BankDecision.alreadyRecorded => l10n.bank_decidedAlready,
      BankDecision.statementMessage => l10n.bank_decidedStatementMessage,
      BankDecision.transferWritten => l10n.bank_decidedTransfer,
      BankDecision.needsDestination => l10n.bank_decidedNeedsDestination,
      BankDecision.needsCategory => l10n.bank_decidedNeedsCategory,
      BankDecision.needsAccount => l10n.bank_decidedNeedsAccount,
      BankDecision.acceptedNothing => l10n.bank_decidedNothing,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    // A transfer whose ends are not both his accounts is not guessed at: the
    // form opens so he can say which account, and only then is anything
    // written.
    if (outcome == BankDecision.needsCategory) {
      await _edit(m);
      return;
    }
    if (outcome == BankDecision.needsDestination) {
      await _edit(m);
      // He has now said which account. If the message can be written with his
      // choice, it is written without a second tap; if it still cannot, it
      // stays in review with the edit saved.
      final app2 = context.read<AppProvider>();
      final fresh = app2.bankMessages.where((x) => x.id == m.id).firstOrNull;
      if (fresh != null && fresh.isPending) {
        final draft = fresh.draft;
        final resolved = draft != null &&
            (draft.isTransfer == false || draft.toAccountId != null);
        if (resolved) await _decide(fresh, true);
      }
    }
  }

  Future<void> _edit(BankMessage m) async {
    final outcome = await Navigator.of(context).push<BankDecision>(
      MaterialPageRoute(builder: (_) => BankEntryEditScreen(message: m)),
    );
    if (!mounted || outcome == null) return;
    final l10n = AppLocalizations.of(context)!;
    final text = switch (outcome) {
      BankDecision.transferWritten => l10n.bank_decidedTransfer,
      BankDecision.entryWritten => l10n.bank_decidedEntry,
      BankDecision.alreadyRecorded => l10n.bank_decidedAlready,
      BankDecision.statementMessage => l10n.bank_decidedStatementMessage,
      BankDecision.needsDestination => l10n.bank_decidedNeedsDestination,
      BankDecision.needsAccount => l10n.bank_decidedNeedsAccount,
      BankDecision.needsCategory => l10n.bank_decidedNeedsCategory,
      BankDecision.rejected => l10n.bank_decidedRejected,
      BankDecision.acceptedNothing => l10n.bank_decidedNothing,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    // A message that is one leg of a transfer is not a row of its own: the
    // pair above owns that decision, and a second Accept here would write the
    // same money as an expense.
    final paired = <String>{
      for (final p in [...app.pendingTransferPairs, ...app.probableTransferPairs])
        ...[p.out.id, p.incoming.id],
    };
    final all = app.bankMessages;
    final rows = _showDecided
        ? all
        : all
            .where((m) => m.isPending && !paired.contains(m.id))
            .toList();
    final pending = app.bankPending.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.bank_reviewTitle),
        actions: [
          IconButton(
            key: const Key('bank_review_toggle'),
            tooltip: l10n.bank_reviewShowDecided,
            onPressed: () => setState(() => _showDecided = !_showDecided),
            icon: Icon(_showDecided
                ? Icons.filter_alt
                : Icons.filter_alt_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Row(children: [
            Icon(Icons.verified_user_outlined, size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pending > 0
                    ? '${l10n.bank_reviewPendingPrefix} '
                        '${bankUnitLabel(l10n, count: pending, unit: BankUnit.messages, arabic: Localizations.localeOf(context).languageCode == 'ar')}'
                    : l10n.bank_reviewNonePending,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ]),
          const SizedBox(height: 4),
          Text(l10n.bank_reviewRule,
              style: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: cs.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 14),
          ..._pairRows(context, app, l10n, cs),
          if (rows.isEmpty && paired.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  _showDecided ? l10n.bank_reviewEmptyAll : l10n.bank_reviewEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.55)),
                ),
              ),
            ),
          for (final m in rows) _messageCard(context, m, l10n, cs),
        ],
      ),
    );
  }

  /// The pairs the engine found: two messages, one transfer. The exact ones
  /// are what his rule describes; the probable ones differ by a fee and wait
  /// for his tap.
  List<Widget> _pairRows(BuildContext context, AppProvider app,
      AppLocalizations l10n, ColorScheme cs) {
    final exact = app.pendingTransferPairs;
    final probable = app.probableTransferPairs;
    if (exact.isEmpty && probable.isEmpty) return const [];
    return [
      for (final p in [...exact, ...probable])
        _pairCard(context, app, p, l10n, cs, probable: p.probableFee > 0),
      const SizedBox(height: 4),
    ];
  }

  Widget _pairCard(BuildContext context, AppProvider app, BankTransferPair p,
      AppLocalizations l10n, ColorScheme cs, {required bool probable}) {
    final working = _working.contains(p.out.id);
    final fmt =
        DateFormat('d MMM yyyy', Localizations.localeOf(context).toString());
    return Container(
      key: Key('bank_pair_${p.out.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.swap_horiz_rounded, size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                probable
                    ? l10n.bank_pairProbable
                    : l10n.bank_pairExact,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          // The line follows the interface, not its own content. Both names
          // are Latin, so a line left to the bidi algorithm stays
          // left-to-right on an Arabic screen and the transfer appears to run
          // backwards; drawn as three pieces in the locale's direction, the
          // source sits on the right in Arabic and the arrow points left.
          Row(
            children: [
              Flexible(
                child: Text(p.from.name,
                    textDirection: _ownDirection(p.from.name),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_forward_rounded,
                    size: 16,
                    color: cs.primary,
                    textDirection: Directionality.of(context)),
              ),
              Flexible(
                child: Text(p.to.name,
                    textDirection: _ownDirection(p.to.name),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            _fact(l10n.bank_factAmount, Numerals.amount(p.amount), cs),
            if (p.probableFee > 0)
              _fact(l10n.bank_factFee, Numerals.amount(p.probableFee), cs),
            _fact(l10n.bank_factDate, fmt.format(p.out.receivedAt), cs),
          ]),
          const SizedBox(height: 8),
          Text(
            '${p.out.body}\n${p.incoming.body}',
            textDirection: RegExp(r'[\u0600-\u06FF]').hasMatch(p.out.body)
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: cs.onSurface.withValues(alpha: 0.65)),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: FilledButton.tonal(
                key: Key('bank_pair_accept_${p.out.id}'),
                onPressed: working
                    ? null
                    : () async {
                        AppHaptics.tap(context, HapticStrength.selection);
                        setState(() => _working.add(p.out.id));
                        final outcome = await app.decideTransferPair(p,
                            accept: true);
                        if (!mounted) return;
                        setState(() => _working.remove(p.out.id));
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(outcome ==
                                    BankDecision.transferWritten
                                ? l10n.bank_decidedTransfer
                                : l10n.bank_decidedNeedsDestination)));
                      },
                child: Text(l10n.bank_pairConfirm),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                key: Key('bank_pair_reject_${p.out.id}'),
                onPressed: working
                    ? null
                    : () async {
                        setState(() => _working.add(p.out.id));
                        await app.decideTransferPair(p, accept: false);
                        if (!mounted) return;
                        setState(() => _working.remove(p.out.id));
                      },
                child: Text(l10n.bank_reject),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _messageCard(
      BuildContext context, BankMessage m, AppLocalizations l10n, ColorScheme cs) {
    final parse = m.parse;
    final working = _working.contains(m.id);
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).toString());

    // What will be written is the reading with his edits on top, so the row
    // shows the same figures the accept will use rather than the raw reading.
    final draft = m.draft;
    final amount = draft?.amount ?? parse?.amount;
    final date = draft?.date ?? parse?.date;
    final isTransfer =
        draft?.isTransfer ?? (parse?.kind == BankMessageKind.transfer);
    final fromLast4 = parse?.last4;
    final toLast4 = parse?.toLast4;
    final fee = draft?.feeAmount ?? parse?.feeAmount;
    final description = draft?.description ?? parse?.merchant;

    final understood = amount != null &&
        (parse != null && parse.kind != BankMessageKind.unknown);

    // A transfer the app cannot complete on its own: one end is not an
    // account it holds. The digits being present is not enough - the question
    // is whether they name one of his accounts.
    final accounts = context.watch<AppProvider>().accounts;
    bool holds(String? id, String? last4) {
      if (id != null && id.isNotEmpty) return accounts.any((a) => a.id == id);
      if (last4 == null || last4.isEmpty) return false;
      return accounts.any((a) => a.cardNumberLast4 == last4);
    }

    final transferUnclear = isTransfer &&
        !(holds(draft?.accountId, fromLast4) &&
            holds(draft?.toAccountId, toLast4));

    return Container(
      key: Key('bank_msg_${m.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(_kindIcon(parse, isTransfer), size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _kindLabel(parse, isTransfer, l10n),
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
            if (m.isAccepted || m.isRejected)
              _stateChip(m, l10n, cs),
          ]),
          const SizedBox(height: 6),
          Text('${m.sender} · ${fmt.format(m.receivedAt)}',
              style: TextStyle(
                  fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.5))),
          const SizedBox(height: 8),
          if (understood) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _fact(l10n.bank_factAmount,
                    '${Numerals.amount(amount)} ${Numerals.currency(parse.currency.isEmpty ? app0(context) : parse.currency)}',
                    cs),
                if (isTransfer) ...[
                  if (fromLast4 != null)
                    _fact(l10n.bank_factFrom, '•••• $fromLast4', cs),
                  if (toLast4 != null)
                    _fact(l10n.bank_factTo, '•••• $toLast4', cs),
                  if (fee != null && fee > 0)
                    _fact(l10n.bank_factFee, Numerals.amount(fee), cs),
                ] else ...[
                  if (fromLast4 != null)
                    _fact(l10n.bank_factCard, '•••• $fromLast4', cs),
                  if (description != null)
                    _fact(l10n.bank_factMerchant, description, cs),
                ],
                if (date != null)
                  _fact(l10n.bank_factDate, fmt.format(date), cs),
                if (parse.minimumDue != null)
                  _fact(l10n.bank_factMinimum,
                      Numerals.amount(parse.minimumDue!), cs),
                if (parse.dueDate != null)
                  _fact(l10n.bank_factDue, fmt.format(parse.dueDate!), cs),
              ],
            ),
            if (transferUnclear) ...[
              const SizedBox(height: 8),
              Text(l10n.bank_transferUnclear,
                  style: TextStyle(
                      fontSize: 12, color: cs.error.withValues(alpha: 0.85))),
            ],
            const SizedBox(height: 8),
          ] else ...[
            Text(l10n.bank_notUnderstood,
                style: TextStyle(
                    fontSize: 12, color: cs.error.withValues(alpha: 0.85))),
            const SizedBox(height: 8),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: cs.surface.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.3)),
            ),
            // The message keeps its own direction: an English SMS read on an
            // Arabic screen is still an English sentence, and laying it out
            // right-to-left moves its full stops to the wrong end.
            child: Text(
              m.body,
              textDirection: RegExp(r'[\u0600-\u06FF]').hasMatch(m.body)
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              textAlign: TextAlign.start,
              style: TextStyle(
                  fontSize: 11.5,
                  height: 1.45,
                  color: cs.onSurface.withValues(alpha: 0.7)),
            ),
          ),
          if (!m.isPending) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: Key('bank_edit_${m.id}'),
                onPressed: working ? null : () => _edit(m),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l10n.bank_edit),
              ),
            ),
          ],
          if (parse?.kind == BankMessageKind.statement &&
              !isTransfer) ...[
            const SizedBox(height: 8),
            Text(l10n.bank_statementByEmail,
                style: TextStyle(
                    fontSize: 12, color: cs.onSurface.withValues(alpha: 0.7))),
          ],
          if (m.isPending) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: FilledButton.tonal(
                  key: Key('bank_accept_${m.id}'),
                  onPressed: working ? null : () => _decide(m, true),
                  child: Text(l10n.bank_accept),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: Key('bank_reject_${m.id}'),
                  onPressed: working ? null : () => _decide(m, false),
                  child: Text(l10n.bank_reject),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                key: Key('bank_edit_${m.id}'),
                onPressed: working ? null : () => _edit(m),
                icon: const Icon(Icons.edit_outlined, size: 18),
                tooltip: l10n.bank_edit,
              ),
            ]),
          ],
        ],
      ),
    );
  }

  /// The currency a message that names none is drawn in: the app's own, so a
  /// figure is never shown without the unit it is counted in.
  String app0(BuildContext context) =>
      context.read<AppProvider>().settings.currency;

  Widget _stateChip(BankMessage m, AppLocalizations l10n, ColorScheme cs) {
    final accepted = m.isAccepted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (accepted ? cs.primary : cs.outline)
            .withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        accepted ? l10n.bank_stateAccepted : l10n.bank_stateRejected,
        style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: accepted ? cs.primary : cs.onSurface.withValues(alpha: 0.6)),
      ),
    );
  }

  Widget _fact(String label, String value, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Text.rich(
        TextSpan(
          style: TextStyle(
              fontSize: 11.5, color: cs.onSurface.withValues(alpha: 0.85)),
          children: [
            TextSpan(
                text: '$label ',
                style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.5),
                    fontSize: 11)),
            TextSpan(
                text: value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  /// A name is laid out in the direction of its own letters, so a Latin
  /// account name on an Arabic screen keeps its trailing "+" where it belongs
  /// while the line around it still runs right-to-left.
  TextDirection _ownDirection(String name) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(name)
          ? TextDirection.rtl
          : TextDirection.ltr;

  IconData _kindIcon(BankParse? p, bool isTransfer) {
    if (isTransfer) return Icons.swap_horiz_rounded;
    switch (p?.kind) {
      case BankMessageKind.charge:
        return Icons.shopping_bag_outlined;
      case BankMessageKind.payment:
        return Icons.south_west_rounded;
      case BankMessageKind.statement:
        return Icons.receipt_long_outlined;
      default:
        return Icons.help_outline;
    }
  }

  String _kindLabel(BankParse? p, bool isTransfer, AppLocalizations l10n) {
    if (isTransfer) return l10n.bank_kindTransfer;
    switch (p?.kind) {
      case BankMessageKind.charge:
        return l10n.bank_kindCharge;
      case BankMessageKind.payment:
        return l10n.bank_kindPayment;
      case BankMessageKind.statement:
        return l10n.bank_kindStatement;
      default:
        return l10n.bank_kindUnknown;
    }
  }
}
