// lib/screens/certificate_detail_screen.dart
// One certificate: what it holds, what it pays, when it matures and the one
// action that ends it. Ember: warm ground, near-black cards, mint for the
// interest it brings in.
import 'package:flutter/material.dart';
import '../widgets/flash_on_target.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../l10n/app_localizations.dart';
import '../utils/snackbar.dart';
import '../widgets/certificate_sheet.dart';
import '../widgets/fintech_components.dart';
import '../utils/numerals.dart';

class CertificateDetailScreen extends StatefulWidget {
  final Certificate certificate;
  const CertificateDetailScreen({super.key, required this.certificate});

  @override
  State<CertificateDetailScreen> createState() =>
      _CertificateDetailScreenState();
}

class _CertificateDetailScreenState extends State<CertificateDetailScreen> {
  late Certificate _cert;

  @override
  void initState() {
    super.initState();
    _cert = widget.certificate;
  }

  void _edit() {
    showModalBottomSheet(
      sheetAnimationStyle: kSheetMotion,
      context: context,
      isScrollControlled: true,
      backgroundColor: Ember.surface,
      barrierColor: const Color(0xCC000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: Ember.lineStrong),
      ),
      builder: (_) => EmberTheme(child: CertificateSheet(existing: _cert)),
    );
  }

  Future<void> _delete(AppProvider app) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await FintechDialog.show(
      context,
      icon: const Icon(Icons.delete_outline_rounded,
          color: Ember.danger, size: 28),
      title: l10n.certificates_deleteCertificate,
      content: l10n.certificates_confirmDeleteCertificate,
      confirmText: l10n.shared_widgets_delete_,
      cancelText: l10n.shared_widgets_cancel,
      isDestructive: true,
    );
    if (ok == true && context.mounted) {
      Navigator.pop(context);
      await app.deleteCertificate(_cert.id);
      if (context.mounted) {
        showAppSnackbar(context, l10n.certificates_deleted);
      }
    }
  }

  Future<void> _redeem(AppProvider app) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await FintechDialog.show(
      context,
      icon: const Icon(Icons.card_membership_rounded,
          color: Ember.income, size: 28),
      title: l10n.certificates_redeem,
      content: l10n.certificates_redeemConfirm(
        _cert.name,
        formatAmount(_cert.amount, _cert.currency),
      ),
      confirmText: l10n.certificates_redeem,
      cancelText: l10n.shared_widgets_cancel,
    );
    if (confirm == true && context.mounted) {
      await app.redeemCertificate(_cert.id, returnPrincipal: true);
      if (context.mounted) {
        showAppSnackbar(context, l10n.certificates_redeemedSuccess);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;

    _cert = app.certificates.firstWhere(
      (c) => c.id == _cert.id,
      orElse: () => _cert,
    );

    final bank =
        app.accounts.where((a) => a.id == _cert.accountId).firstOrNull;
    final cur = _cert.currency;
    final localeName = Localizations.localeOf(context).languageCode;
    final progress = _cert.progress.clamp(0.0, 1.0);
    final settled = _cert.isSettled;
    final accent = settled ? Ember.faint : Ember.income;

    final frequency = switch (_cert.collectionType) {
      'daily' => l10n.freq_daily,
      'yearly' => l10n.freq_yearly,
      _ => l10n.recurring_monthly,
    };

    return Scaffold(
      backgroundColor: Ember.bg,
      // No page haze here: the mint hero carries its own tint, and two
      // unrelated tints on one screen is a cast, not a design.
      body: EmberPage(
        glowColor: const Color(0x00000000),
        child: Column(
          children: [
            EmberHeader(
              title: _cert.name,
              onBack: () => Navigator.maybePop(context),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: _edit,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    color: Ember.muted,
                    tooltip: l10n.certificates_editCertificate,
                  ),
                  IconButton(
                    onPressed: () => _delete(app),
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: Ember.muted,
                    tooltip: l10n.certificates_deleteCertificate,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: staggerChildren([
                  // ── What it holds ───────────────────────────────────
                  // A tap from the activity log names this certificate by id, and
                  // the hero card says "I am here" once.
                  FlashOnTarget(
                    kind: 'certificate',
                    id: _cert.id,
                    radius: 20,
                    child: EmberCard(
                    hero: true,
                    tint: settled ? null : Ember.income,
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.certificates_amount.toUpperCase(),
                                style: const TextStyle(
                                  color: Ember.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                (settled
                                        ? l10n.certificates_settledCaps
                                        : l10n.certificates_activeCaps)
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: EmberMoney(
                            formatAmount(_cert.amount, cur),
                            size: 32,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.certificates_collectedSoFar,
                                style: const TextStyle(
                                  color: Ember.muted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            EmberMoney(
                              formatAmount(_cert.totalCollectedAmount, cur),
                              color: Ember.income,
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: Ember.surfaceAlt,
                            valueColor: AlwaysStoppedAnimation<Color>(accent),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                emberDateLong(_cert.startDate, localeName),
                                style: const TextStyle(
                                    color: Ember.faint, fontSize: 11),
                              ),
                            ),
                            Text(
                              Numerals.percent(progress * 100, decimals: 0),
                              style: const TextStyle(
                                color: Ember.muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ),
                  ),

                  EmberSectionTitle(
                    l10n.certificates_details,
                    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                  ),
                  EmberCard(
                    padding: EdgeInsets.zero,
                    child: EmberGroup(children: [
                      _StatRow(
                        icon: Icons.percent_rounded,
                        label: l10n.certificates_annualRate,
                        value: Numerals.percent(_cert.interestRate,
                            decimals: 1),
                        valueColor: Ember.income,
                      ),
                      _StatRow(
                        icon: Icons.payments_outlined,
                        label: l10n.certificates_periodicYieldLabel,
                        value: formatAmount(_cert.periodicPayout, cur),
                      ),
                      _StatRow(
                        icon: Icons.repeat_rounded,
                        label: l10n.certificates_collectionType,
                        value: l10n.certificates_collectionDayLabel(
                          frequency,
                          Numerals.count(_cert.collectionDay),
                        ),
                      ),
                      _StatRow(
                        icon: Icons.trending_up_rounded,
                        label: l10n.certificates_expectedTotal,
                        value: formatAmount(_cert.totalExpectedReturn, cur),
                      ),
                      _StatRow(
                        icon: Icons.event_available_outlined,
                        label: l10n.certificates_startDate,
                        value: emberDateLong(_cert.startDate, localeName),
                      ),
                      _StatRow(
                        icon: Icons.event_outlined,
                        label: l10n.certificates_endDate,
                        value: emberDateLong(_cert.endDate, localeName),
                      ),
                      if (bank != null)
                        _StatRow(
                          icon: Icons.account_balance_outlined,
                          label: l10n.certificates_linkedBankAccount,
                          value: bank.name,
                        ),
                    ]),
                  ),

                  if (_cert.notes.trim().isNotEmpty) ...[
                    EmberSectionTitle(
                      l10n.lended_person_notesOptional,
                      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                    ),
                    EmberCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _cert.notes,
                        style: const TextStyle(
                          color: Ember.text,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  // ── The one action that ends it ──────────────────────
                  if (settled)
                    EmberCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded,
                              color: Ember.income, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.certificates_maturedAndSettled,
                              style: const TextStyle(
                                color: Ember.muted,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    EmberSaveButton(
                      label: l10n.certificates_redeem,
                      color: Ember.saveIncome,
                      onPressed: () => _redeem(app),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── One line of the details: the label keeps its width, the value hugs ──────
class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Ember.faint),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              style: const TextStyle(
                color: Ember.muted,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor ?? Ember.text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
