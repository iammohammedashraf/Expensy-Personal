// lib/widgets/home/accounts_overview.dart
//
// The Accounts section on Home: what he owns in one figure, split into the
// money he can spend now and the money he set aside, then every account as a
// full-width row. The eye on a row leaves that account out of every figure and
// drops it into a LEFT OUT group inside its own tier, one tap from coming back,
// so the totals never change without saying which account moved them.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../section_header_inset.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../screens/account_detail_screen.dart';
import '../../theme/app_theme.dart';
import '../../theme/ember.dart';
import '../../utils/haptics.dart';
import '../../utils/numerals.dart';

/// The figure on its own. [formatAmount] carries the currency code; the card
/// prints the code once, in smaller type, so the number is not repeated.
String _amountOnly(double value, String code) {
  final text = formatAmount(value, code);
  final suffix = ' ${Numerals.currency(code)}';
  return text.endsWith(suffix)
      ? text.substring(0, text.length - suffix.length)
      : text;
}

class AccountsOverview extends StatelessWidget {
  const AccountsOverview({super.key});

  /// The accounts this section counts: money he holds. A credit or debit card
  /// is money he owes and gold is valued on Net Worth, so neither is a row
  /// here; both keep their place on the Accounts screen.
  static List<Account> accountsFor(AppProvider app) => app.accounts
      .where((a) => !a.isCard && !a.isGold)
      .toList()
    ..sort((a, b) => b.balance.compareTo(a.balance));

  /// What one tier holds, in the main currency, excluded accounts left out.
  static double tierTotal(AppProvider app, {required bool setAside}) =>
      accountsFor(app)
          .where((a) => a.setAside == setAside && !a.excludeFromTotal)
          .fold(0.0, (sum, a) => sum + app.convertToMain(a.balance, a.currency));

  /// Everything he owns in these accounts, both tiers, exclusions honoured.
  static double ownedTotal(AppProvider app) =>
      tierTotal(app, setAside: false) + tierTotal(app, setAside: true);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final accounts = accountsFor(app);
    if (accounts.isEmpty) return const SizedBox.shrink();

    final counted = accounts.where((a) => !a.excludeFromTotal).toList();
    final leftOut = accounts.where((a) => a.excludeFromTotal).toList();
    final spendable = tierTotal(app, setAside: false);
    final setAside = tierTotal(app, setAside: true);
    final leftOutValue = leftOut.fold(
        0.0, (sum, a) => sum + app.convertToMain(a.balance, a.currency));

    final spendableRows = accounts
        .where((a) => !a.setAside && !a.excludeFromTotal)
        .toList();
    final spendableLeftOut = accounts
        .where((a) => !a.setAside && a.excludeFromTotal)
        .toList();
    final setAsideRows =
        accounts.where((a) => a.setAside && !a.excludeFromTotal).toList();
    final setAsideLeftOut =
        accounts.where((a) => a.setAside && a.excludeFromTotal).toList();

    return Padding(
      // The rest of Home insets its cards; this section used to be handed the
      // full width, so it has to inset itself to sit inside the page.
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeaderInset(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        Text(
          l10n.accountsOverview_title,
          style: const TextStyle(
              color: Ember.text, fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.accountsOverview_subtitle,
          style: TextStyle(
            fontSize: 12.5,
            color: Ember.muted,
          ),
        ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _OwnedCard(
          total: spendable + setAside,
          spendable: spendable,
          setAside: setAside,
          counted: counted.length,
          totalAccounts: accounts.length,
          leftOut: leftOut,
          leftOutValue: leftOutValue,
        ),
        const SizedBox(height: 12),
        _TierCard(
          currency: app.settings.currency,
          rows: spendableRows,
          leftOut: spendableLeftOut,
          leftOutValue: spendableLeftOut.fold(
              0.0, (sum, a) => sum + app.convertToMain(a.balance, a.currency)),
        ),
        if (setAsideRows.isNotEmpty || setAsideLeftOut.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TierCard(
            caption: l10n.accountsOverview_setAside,
            currency: app.settings.currency,
            rows: setAsideRows,
            leftOut: setAsideLeftOut,
            leftOutValue: setAsideLeftOut.fold(
                0.0, (sum, a) => sum + app.convertToMain(a.balance, a.currency)),
          ),
        ],
      ],
      ),
    );
  }
}

class _OwnedCard extends StatelessWidget {
  final double total;
  final double spendable;
  final double setAside;
  final int counted;
  final int totalAccounts;
  final List<Account> leftOut;
  final double leftOutValue;

  const _OwnedCard({
    required this.total,
    required this.spendable,
    required this.setAside,
    required this.counted,
    required this.totalAccounts,
    required this.leftOut,
    required this.leftOutValue,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final currency = app.settings.currency;

    return Container(
      key: const Key('accountsOwnedCard'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Ember.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Ember.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.accountsOverview_owned.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: Ember.muted,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Ember.bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Ember.line),
                ),
                child: Text(
                  l10n.accountsOverview_counted(Numerals.count(counted), Numerals.count(totalAccounts)),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Ember.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: EmberMoney(
                  _amountOnly(total, currency),
                  size: 32,
                  weight: FontWeight.w800,
                  color: Ember.text,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                Numerals.currency(currency),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Ember.muted,
                ),
              ),
            ],
          ),
          // Nothing set aside means the split repeats the figure above it, so
          // the row appears only when there is something to divide.
          if (setAside > 0.005) ...[
          const SizedBox(height: 12),
          Divider(color: Ember.line, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SplitValue(
                  label: l10n.accountsOverview_spendableNow,
                  value: _amountOnly(spendable, currency),
                  currency: currency,
                ),
              ),
              Container(
                width: 1,
                height: 34,
                color: Ember.line,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _SplitValue(
                  label: l10n.accountsOverview_setAside,
                  value: _amountOnly(setAside, currency),
                  currency: currency,
                ),
              ),
            ],
          ),
          ],
          // What this figure leaves out, said out loud. Home answers "what do
          // I own", the Accounts screen answers "what do I hold minus what the
          // cards owe", and without this line the two read as a mistake.
          if (app.totalCardsOwed > 0.005) ...[
            const SizedBox(height: 10),
            Text(
              l10n.accountsOverview_cardsNotCounted(
                  formatAmount(app.totalCardsOwed, currency)),
              key: const Key('ownedCardsNotCounted'),
              style: const TextStyle(fontSize: 11.5, color: Ember.muted),
            ),
          ],
          if (leftOut.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.visibility_off_outlined, size: 15, color: Ember.muted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    leftOut.length == 1
                        ? l10n.accountsOverview_leftOutLine(leftOut.first.name,
                            formatAmount(leftOutValue, currency))
                        : l10n.accountsOverview_leftOutMore(leftOut.first.name,
                            Numerals.count(leftOut.length - 1), formatAmount(leftOutValue, currency)),
                    maxLines: 2,
                    style: TextStyle(fontSize: 12, color: Ember.muted),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SplitValue extends StatelessWidget {
  final String label;
  final String value;
  final String currency;

  const _SplitValue({
    required this.label,
    required this.value,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            color: Ember.muted,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              Numerals.currency(currency),
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Ember.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Width of the currency suffix and of the eye, so every figure in the
/// section ends on the same right edge and the eye sits outside that column.
const double _kCurrencySlot = 30;
const double _kEyeSlot = 34;

class _TierCard extends StatelessWidget {
  /// A quiet label for a tier that needs one. The spendable tier needs none:
  /// the summary block directly above already names it and gives its total, so
  /// repeating either here only adds a second figure to read.
  final String? caption;
  final String currency;
  final List<Account> rows;
  final List<Account> leftOut;
  final double leftOutValue;

  const _TierCard({
    this.caption,
    required this.currency,
    required this.rows,
    required this.leftOut,
    required this.leftOutValue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: Ember.surfaceSunken,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Ember.line),
      ),
      child: Column(
        children: [
          if (caption != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  caption!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: Ember.muted,
                  ),
                ),
              ),
            ),
          if (caption == null) const SizedBox(height: 6),
          for (final a in rows) _AccountRow(account: a),
          if (leftOut.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 10, 4),
              child: Row(
                children: [
                  Text(
                    l10n.accountsOverview_leftOut.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: Ember.muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Divider(
                        color: Ember.line,
                        height: 1),
                  ),
                  const SizedBox(width: 8),
                  // A tier whose only account is left out reads 0.00 above;
                  // this says what that 0.00 is leaving out, in the same
                  // column as every other figure.
                  EmberMoney(
                
                    _amountOnly(leftOutValue, currency),
                size: 11,
                weight: FontWeight.w700,
                color: Ember.muted,
              ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: _kCurrencySlot,
                    child: Text(
                      Numerals.currency(currency),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Ember.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: _kEyeSlot),
                ],
              ),
            ),
            for (final a in leftOut) _AccountRow(account: a, leftOut: true),
          ],
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final Account account;
  final bool leftOut;

  const _AccountRow({required this.account, this.leftOut = false});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final color = Color(account.colorValue);

    return InkWell(
      onTap: () {
        AppHaptics.tap(context, HapticStrength.light);
        Navigator.push(
          context,
          ExpensyRoute(builder: (_) => AccountDetailScreen(accountId: account.id)),
        );
      },
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 10, 9),
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: leftOut ? color.withValues(alpha: 0.45) : color,
              ),
            ),
            const SizedBox(width: 10),
            // One expanded block for the name and its badge: with a flexible
            // name and a Spacer sharing the slack, the amount column started
            // at a different place on every row.
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      account.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color:
                            Ember.text,
                      ),
                    ),
                  ),
                  if (leftOut) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: Ember.surfaceAlt,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        l10n.accountsOverview_notCounted.toUpperCase(),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: Ember.muted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            EmberMoney(
                
              _amountOnly(account.balance, account.currency),
                size: 15,
                weight: FontWeight.w800,
                color: Ember.text,
              ),
            const SizedBox(width: 4),
            SizedBox(
              width: _kCurrencySlot,
              child: Text(
                Numerals.currency(account.currency),
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: Ember.muted,
                ),
              ),
            ),
            SizedBox(
              width: _kEyeSlot,
              child: Center(
                child: IconButton(
                  key: Key('accountEye_${account.id}'),
                  tooltip: account.excludeFromTotal
                      ? l10n.accountsOverview_include
                      : l10n.accountsOverview_exclude,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    account.excludeFromTotal
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                    color: account.excludeFromTotal
                        ? Ember.muted
                        : Ember.muted,
                  ),
                  onPressed: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    app.updateAccount(account.copyWith(
                        excludeFromTotal: !account.excludeFromTotal));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
