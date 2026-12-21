// lib/screens/certificates_screen.dart
// Certificates of deposit: the active principal on top, then each certificate
// as a card that says what it pays and when it matures. Ember: warm ground,
// near-black cards, mint for the interest a certificate brings in.
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../l10n/app_localizations.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/certificate_sheet.dart';
import 'certificate_detail_screen.dart';
import '../utils/numerals.dart';

class CertificatesScreen extends StatelessWidget {
  const CertificatesScreen({super.key});

  static void openSheet(BuildContext context, {Certificate? existing}) {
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
      builder: (_) => EmberTheme(
        child: CertificateSheet(existing: existing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    final cur = app.settings.currency;

    final activeCerts = app.certificates.where((c) => !c.isSettled).toList();
    final settledCerts = app.certificates.where((c) => c.isSettled).toList();

    return Scaffold(
      backgroundColor: Ember.bg,
      // No page haze here: the mint hero carries its own tint, and two
      // unrelated tints on one screen is a cast, not a design.
      body: EmberPage(
      screenId: 'certificates',
        glowColor: const Color(0x00000000),
        child: Column(
          children: [
            EmberHeader(
              title: l10n.certificates_title,
              onBack: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: app.certificates.isEmpty
                  ? EmptyState(
                      icon: Icons.card_membership_rounded,
                      message: l10n.certificates_noCertificates,
                      subMessage: l10n.certificates_noCertificatesSub,
                      action: Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Ember.saveExpense,
                            foregroundColor: Ember.saveText,
                            minimumSize: const Size(0, 46),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: () => openSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: Text(l10n.certificates_addCertificate,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800)),
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      children: [
                        _PrincipalCard(
                          principal: app.totalCertificatesValue,
                          currency: cur,
                          activeCount: activeCerts.length,
                          settledCount: settledCerts.length,
                        ),
                        if (activeCerts.isNotEmpty) ...[
                          EmberSectionTitle(
                            l10n.certificates_active,
                            padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
                          ),
                          ...activeCerts.map((c) => _CertificateCard(cert: c)),
                        ],
                        if (settledCerts.isNotEmpty) ...[
                          EmberSectionTitle(
                            l10n.certificates_matured,
                            padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
                          ),
                          ...settledCerts.map((c) => _CertificateCard(cert: c)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: app.certificates.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: () => openSheet(context),
              backgroundColor: Ember.saveExpense,
              foregroundColor: Ember.saveText,
              tooltip: l10n.certificates_addCertificate,
              child: const Icon(Icons.add_rounded),
            ),
    );
  }
}

// ── What the certificates are worth together ────────────────────────────────
class _PrincipalCard extends StatelessWidget {
  final double principal;
  final String currency;
  final int activeCount;
  final int settledCount;
  const _PrincipalCard({
    required this.principal,
    required this.currency,
    required this.activeCount,
    required this.settledCount,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmberCard(
      hero: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.certificates_activePrincipal,
            style: const TextStyle(
              color: Ember.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              formatAmount(principal, currency),
              style: Ember.amountStyle(size: 34),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Count(
                  label: l10n.certificates_active, value: activeCount),
              const SizedBox(width: 26),
              _Count(
                  label: l10n.certificates_matured, value: settledCount),
            ],
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final String label;
  final int value;
  const _Count({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: Ember.surfaceAlt,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            Numerals.count(value),
            style: TextStyle(
              color: Ember.text,
              fontSize: Numerals.optical(16),
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Ember.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ── One certificate ─────────────────────────────────────────────────────────
class _CertificateCard extends StatelessWidget {
  final Certificate cert;
  const _CertificateCard({required this.cert});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final app = context.watch<AppProvider>();
    final progress = cert.progress.clamp(0.0, 1.0);
    final bank = app.accounts.where((a) => a.id == cert.accountId).firstOrNull;
    final settled = cert.isSettled;
    final accent = settled ? Ember.faint : Ember.income;

    return EmberCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      onTap: () {
        Navigator.push(
          context,
          ExpensyRoute(
              builder: (_) => CertificateDetailScreen(certificate: cert)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: settled ? 0.10 : 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  settled ? Icons.check_rounded : Icons.receipt_long_rounded,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cert.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (bank != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.certificates_linkedBank(bank.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Ember.faint,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: settled ? 0.10 : 0.14),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '${Numerals.percent(cert.interestRate, decimals: 1)} '
                  '${l10n.certificates_perAnnum}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatAmount(cert.amount, cert.currency),
            style: const TextStyle(
              color: Ember.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Ember.surfaceAlt,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.certificates_yieldSummary(
                    formatAmount(cert.periodicPayout, cert.currency),
                    switch (cert.collectionType) {
                      'daily' => l10n.freq_daily,
                      'yearly' => l10n.freq_yearly,
                      _ => l10n.recurring_monthly,
                    },
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Ember.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.certificates_maturesOn(
                  AppDate('dd MMM yyyy').format(cert.endDate),
                ),
                style: const TextStyle(
                  fontSize: 11,
                  color: Ember.faint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
