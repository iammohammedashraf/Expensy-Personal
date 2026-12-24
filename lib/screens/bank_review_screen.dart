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
import '../utils/haptics.dart';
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
      BankDecision.statementStored => l10n.bank_decidedStatement,
      BankDecision.needsAccount => l10n.bank_decidedNeedsAccount,
      BankDecision.acceptedNothing => l10n.bank_decidedNothing,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    final all = app.bankMessages;
    final rows = _showDecided
        ? all
        : all.where((m) => m.isPending).toList();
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
                    ? l10n.bank_reviewPending(pending)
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
          if (rows.isEmpty)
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

  Widget _messageCard(
      BuildContext context, BankMessage m, AppLocalizations l10n, ColorScheme cs) {
    final parse = m.parse;
    final working = _working.contains(m.id);
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).toString());

    final understood = parse != null &&
        parse.kind != BankMessageKind.unknown &&
        parse.amount != null;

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
            Icon(_kindIcon(parse), size: 18, color: cs.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _kindLabel(parse, l10n),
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
                    '${Numerals.amount(parse.amount!)} ${Numerals.currency(parse.currency.isEmpty ? app0(context) : parse.currency)}',
                    cs),
                if (parse.last4 != null)
                  _fact(l10n.bank_factCard, '•••• ${parse.last4}', cs),
                if (parse.merchant != null)
                  _fact(l10n.bank_factMerchant, parse.merchant!, cs),
                if (parse.date != null)
                  _fact(l10n.bank_factDate,
                      fmt.format(parse.date!), cs),
                if (parse.minimumDue != null)
                  _fact(l10n.bank_factMinimum,
                      Numerals.amount(parse.minimumDue!), cs),
                if (parse.dueDate != null)
                  _fact(l10n.bank_factDue, fmt.format(parse.dueDate!), cs),
              ],
            ),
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

  IconData _kindIcon(BankParse? p) {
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

  String _kindLabel(BankParse? p, AppLocalizations l10n) {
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
