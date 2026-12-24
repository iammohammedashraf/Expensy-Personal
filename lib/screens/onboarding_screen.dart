// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../theme/ember.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/app_numeric_keypad.dart';
import '../utils/haptics.dart';
import '../utils/service_localizations.dart';
import '../services/notification_service.dart';
import 'main_shell.dart';
import '../utils/numerals.dart';

/// Seven segments, the ones already walked dimmed, the current one lit.
class _EmberStepBar extends StatelessWidget {
  final int page;
  final int total;
  const _EmberStepBar({required this.page, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final done = i < page;
        final current = i == page;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: 4,
            margin: EdgeInsetsDirectional.only(end: i < total - 1 ? 6 : 0),
            decoration: BoxDecoration(
              color: current
                  ? Ember.accent
                  : (done ? Ember.tint(Ember.accent, 0.30) : Ember.line),
              borderRadius: BorderRadius.circular(2),
              boxShadow: current
                  ? [
                      BoxShadow(
                        color: Ember.tint(Ember.accent, 0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

/// The quiet back step beside Continue.
class _EmberBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _EmberBackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Ember.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Ember.line),
          ),
          child: Icon(
            rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
            size: 20,
            color: Ember.muted,
          ),
        ),
      ),
    );
  }
}

/// One choice in a list: the chosen one carries the accent and a check.
class _EmberChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  const _EmberChoice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 15, 14, 15),
        decoration: BoxDecoration(
          color: selected ? Ember.tint(Ember.accent, 0.07) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 20, color: selected ? Ember.accent : Ember.muted),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Ember.text : Ember.muted,
                  fontSize: 15.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_rounded, size: 20, color: Ember.accent),
          ],
        ),
      ),
    );
  }
}

const List<int> _kColors = [
  0xFF6750A4,
  0xFF7D5260,
  kAssetsColorValue,
  kSuccessColorValue,
  kWarningColorValue,
  kCertificateColorValue,
  kDangerColorValue,
  0xFF37474F,
  0xFF0077B6,
  0xFF9C27B0,
  0xFF00BFA5,
  0xFFF9A825,
  0xFF6D4C41,
  0xFF283593,
  0xFFAD1457,
  0xFF558B2F,
  0xFF00838F,
  0xFFBF360C,
  0xFF4527A0,
  0xFF1B5E20,
  0xFF880E4F,
  0xFF33691E,
  0xFF004D40,
  0xFFB71C1C,
];


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _page = 0;

  // 7 Pages total:
  // 0: Language
  // 1: Welcome & Restore
  // 2: Name
  // 3: Currency
  // 4: First Account
  // 5: Debit Card (if Bank selected)
  // 6: Notifications Access Request
  static const int _totalPages = 7;

  bool _restoring = false;
  bool _restoredFromBackup = false;
  String? _restoreError;

  // Step 2 — Name
  final _nameCtrl = TextEditingController();
  String? _nameError;

  // Step 3 — Currency
  String _currency = 'USD';

  // Step 4 — First account
  String _defaultBankNameSeed =
      ServiceLocalizations.current.onboarding_defaultBankName;
  late final _accNameCtrl =
      TextEditingController(text: _defaultBankNameSeed);
  final _accBalCtrl = TextEditingController(text: '0');
  String _accType = 'bank';
  String _accCur = 'USD';
  int _accColor = kAssetsColorValue;
  bool _accExcludeFromTotal = false;

  // Step 5 — Debit Card
  String _defaultCardNameSeed =
      ServiceLocalizations.current.accounts_debitCard;
  String _defaultCardholderSeed =
      ServiceLocalizations.current.onboarding_defaultCardholder;
  late final _cardNameCtrl =
      TextEditingController(text: _defaultCardNameSeed);
  final _cardHolderCtrl = TextEditingController();
  final _cardDigitsCtrl = TextEditingController(text: '1234');
  int _cardColor = kAssetsColorValue;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() {
      if (_nameError != null && _nameCtrl.text.trim().isNotEmpty) {
        setState(() => _nameError = null);
      }
      if (_cardHolderCtrl.text.isEmpty ||
          _cardHolderCtrl.text == 'EXPENSY MEMBER' ||
          _cardHolderCtrl.text == _defaultCardholderSeed) {
        _cardHolderCtrl.text = _nameCtrl.text.trim().toUpperCase();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    if (_accNameCtrl.text == _defaultBankNameSeed ||
        _accNameCtrl.text == 'Main Bank') {
      _defaultBankNameSeed = l10n.onboarding_defaultBankName;
      _accNameCtrl.text = _defaultBankNameSeed;
    }
    if (_cardNameCtrl.text == _defaultCardNameSeed ||
        _cardNameCtrl.text == 'Debit Card') {
      _defaultCardNameSeed = l10n.accounts_debitCard;
      _cardNameCtrl.text = _defaultCardNameSeed;
    }
    _defaultCardholderSeed = l10n.onboarding_defaultCardholder;
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _accNameCtrl.dispose();
    _accBalCtrl.dispose();
    _cardNameCtrl.dispose();
    _cardHolderCtrl.dispose();
    _cardDigitsCtrl.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    AppHaptics.tap(context, HapticStrength.light);
    _pageCtrl.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _next() {
    AppHaptics.tap(context, HapticStrength.light);
    if (_page == 2) {
      if (_nameCtrl.text.trim().isEmpty) {
        setState(() => _nameError = AppLocalizations.of(context)!.onboarding_nameRequired);
        return;
      }
    }

    if (_page == 4) {
      // Branching: If bank, advance to Debit Card (page 5). Else, jump to Notifications (page 6).
      if (_accType == 'bank') {
        _goTo(5);
      } else {
        _goTo(6);
      }
      return;
    }

    if (_page == 5) {
      _goTo(6);
      return;
    }

    if (_page < _totalPages - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void _skip() {
    AppHaptics.tap(context, HapticStrength.light);
    if (_page == 4) {
      _accNameCtrl.clear();
      _accBalCtrl.clear();
      _goTo(6); // Skip account setup entirely, go to notifications
    } else if (_page == 5) {
      _cardNameCtrl.clear();
      _goTo(6); // Skip debit card setup, go to notifications
    }
  }

  Future<void> _restoreFromWelcome() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _restoring = true;
      _restoreError = null;
    });
    final app = context.read<AppProvider>();
    // A backup from an onboarded device flips settings.onboarded mid-await;
    // this flag keeps main.dart from swapping this screen for MainShell
    // before the notification page. Cleared in _finish() and on failure.
    app.onboardingRestoreInProgress = true;
    try {
      final originalVersion = await app.restoreBackup(
        onPasswordRequired: () => showBackupPasswordDialog(context),
      );
      if (originalVersion == 0) {
        app.onboardingRestoreInProgress = false;
        if (mounted) setState(() => _restoring = false);
        return;
      }
      if (mounted) {
        setState(() {
          _restoring = false;
          _restoredFromBackup = true;
        });
        // Direct to notification request page instead of immediately pushing MainShell
        _goTo(6);
      }
    } on FormatException catch (e) {
      app.onboardingRestoreInProgress = false;
      if (mounted) {
        setState(() {
          _restoring = false;
          _restoreError = e.message;
        });
      }
    } catch (_) {
      app.onboardingRestoreInProgress = false;
      if (mounted) {
        setState(() {
          _restoring = false;
          _restoreError = l10n.onboarding_restoreFailed;
        });
      }
    }
  }

  Future<void> _restoreExternal(String source) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _restoring = true;
      _restoreError = null;
    });
    final app = context.read<AppProvider>();
    app.onboardingRestoreInProgress = true;
    try {
      final success = await app.restoreExternalBackup(source);

      if (!success) {
        app.onboardingRestoreInProgress = false;
        if (mounted) setState(() => _restoring = false);
        return;
      }

      if (mounted) {
        setState(() {
          _restoring = false;
          _restoredFromBackup = true;
        });
        _goTo(6);
      }
    } on FormatException catch (e) {
      app.onboardingRestoreInProgress = false;
      if (mounted) {
        setState(() {
          _restoring = false;
          _restoreError = e.message;
        });
      }
    } catch (_) {
      app.onboardingRestoreInProgress = false;
      if (mounted) {
        setState(() {
          _restoring = false;
          _restoreError = l10n.onboarding_restoreFailed;
        });
      }
    }
  }

  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context)!;
    final app = context.read<AppProvider>();
    if (!app.settings.onboarded) {
      if (_restoredFromBackup) {
        // Keep the name and currency that came with the backup.
        await app.completeOnboarding(
          name: app.settings.userName,
          currency: app.settings.currency,
        );
      } else {
        await app.completeOnboarding(
          name: _nameCtrl.text.trim().isEmpty
              ? l10n.onboarding_defaultUser
              : _nameCtrl.text.trim(),
          currency: _currency,
        );
      }
    }
    app.onboardingRestoreInProgress = false;

    if (!_restoredFromBackup) {
      final accName = _accNameCtrl.text.trim();
      String? bankAccId;
      if (accName.isNotEmpty) {
        bankAccId = app.newId();
        await app.addAccount(Account(
          id: bankAccId,
          name: accName,
          type: _accType,
          currency: _accCur,
          balance: ExpressionEvaluator.evaluate(_accBalCtrl.text) ?? 0,
          colorValue: _accColor,
          excludeFromTotal: _accExcludeFromTotal,
        ));
      }

      final cardName = _cardNameCtrl.text.trim();
      if (cardName.isNotEmpty && _accType == 'bank' && bankAccId != null) {
        await app.addAccount(Account(
          id: app.newId(),
          name: cardName,
          type: 'debit',
          currency: _accCur,
          balance: 0,
          colorValue: _cardColor,
          linkedAccountId: bankAccId,
          cardHolderName: _cardHolderCtrl.text.trim().isNotEmpty
              ? _cardHolderCtrl.text.trim()
              : _nameCtrl.text.trim(),
          cardNumberLast4: _cardDigitsCtrl.text.trim().isNotEmpty
              ? _cardDigitsCtrl.text.trim()
              : '1234',
        ));
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        ExpensyRoute(builder: (_) => const MainShell()),
      );
    }
  }

  void _back() {
    AppHaptics.tap(context, HapticStrength.light);
    if (_page == 5) {
      _goTo(4);
    } else if (_page == 6) {
      _goTo(_accType == 'bank' ? 5 : 4);
    } else {
      _pageCtrl.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // The welcome and the notification ask are full-screen moments: they carry
    // their own actions, so the step bar and the nav row step out of the way.
    final showChrome = _page != 1 && _page != 6;

    return Scaffold(
      backgroundColor: Ember.bg,
      body: EmberPage(
        child: SafeArea(
          child: Column(children: [
            AnimatedOpacity(
              opacity: showChrome ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 0),
                child: _EmberStepBar(page: _page, total: _totalPages),
              ),
            ),
            Expanded(
              child: PageView(
                key: const PageStorageKey('onboarding_pageview'),
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _PageLanguage(onNext: _next),
                  _PageWelcome(
                    restoring: _restoring,
                    error: _restoreError,
                    onRestore: _restoreFromWelcome,
                    onRestoreExternal: _restoreExternal,
                    onStartFresh: _next,
                  ),
                  _PageName(
                    nameCtrl: _nameCtrl,
                    nameError: _nameError,
                  ),
                  _PageCurrency(
                    currency: _currency,
                    onChanged: (v) => setState(() {
                      _currency = v;
                      _accCur = v;
                    }),
                  ),
                  _PageAccount(
                    nameCtrl: _accNameCtrl,
                    balCtrl: _accBalCtrl,
                    type: _accType,
                    currency: _accCur,
                    color: _accColor,
                    excludeFromTotal: _accExcludeFromTotal,
                    onType: (v) => setState(() => _accType = v),
                    onCurrency: (v) => setState(() => _accCur = v),
                    onColor: (v) => setState(() => _accColor = v),
                    onExcludeFromTotal: (v) =>
                        setState(() => _accExcludeFromTotal = v),
                  ),
                  _PageDebitCard(
                    nameCtrl: _cardNameCtrl,
                    holderCtrl: _cardHolderCtrl,
                    digitsCtrl: _cardDigitsCtrl,
                    color: _cardColor,
                    currency: _accCur,
                    bankName: _accNameCtrl.text.trim(),
                    onColor: (c) => setState(() => _cardColor = c),
                  ),
                  _PageNotification(
                    onAllow: () async {
                      AppHaptics.tap(context, HapticStrength.light);
                      try {
                        await NotificationService().requestPermissions();
                      } catch (_) {}
                      await _finish();
                    },
                    onSkip: () async {
                      AppHaptics.tap(context, HapticStrength.light);
                      await _finish();
                    },
                  ),
                ],
              ),
            ),
            if (showChrome)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      if (_page > 0) ...[
                        _EmberBackButton(onPressed: _back),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: EmberSaveButton(
                          label: l10n.onboarding_continue,
                          onPressed: _next,
                        ),
                      ),
                    ]),
                    if (_page == 4 || _page == 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        // A plain Text on the Ember ground: a TextButton's
                        // own text style replaces the ambient one, and the
                        // family it lands on is not the app's.
                        child: InkWell(
                          onTap: _skip,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            child: Text(
                              l10n.onboarding_skipForNow,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Ember.faint,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

// ── Page 0: Language ─────────────────────────────────────────────────────────
class _PageLanguage extends StatelessWidget {
  final VoidCallback onNext;
  const _PageLanguage({required this.onNext});

  // Each language in its own script where the bundled fonts draw that script,
  // and in Latin where they do not. The fonts carry Latin, Arabic and Cyrillic
  // and nothing else, so Hindi, Bengali, Chinese and Japanese are named in
  // Latin rather than printed as a row of empty boxes on the first screen of a
  // new install. Checked by rendering the whole list, not by reading the names.
  static const List<List<String>> _languages = [
    ['system', ''],
    ['en', 'English'],
    ['ar', 'العربية'],
    ['fr', 'Français'],
    ['de', 'Deutsch'],
    ['es', 'Español'],
    ['hi', 'Hindi'],
    ['bn', 'Bengali'],
    ['pt', 'Português'],
    ['zh', 'Chinese'],
    ['ja', 'Japanese'],
    ['ru', 'Русский'],
    ['it', 'Italiano'],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = context.watch<AppProvider>().settings;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            l10n.onboarding_chooseLanguage,
            style: const TextStyle(
              color: Ember.text,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.settings_language,
            style: const TextStyle(
                color: Ember.muted, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ]),
      ),
      const SizedBox(height: 18),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
          child: EmberGroup(
            children: [
              for (final lang in _languages)
                _EmberChoice(
                  label: lang[0] == 'system'
                      ? l10n.settings_systemDefault
                      : lang[1],
                  icon: lang[0] == 'system' ? Icons.phone_android_rounded : null,
                  selected: lang[0] == s.languageCode,
                  onTap: () {
                    AppHaptics.tap(context, HapticStrength.light);
                    context
                        .read<AppProvider>()
                        .updateSetting('languageCode', lang[0]);
                    onNext();
                  },
                ),
            ],
          ),
        ),
      ),
    ]);
  }
}

// ── Page 1: Welcome / Restore backup ──────────────────────────────────────────
class _PageWelcome extends StatelessWidget {
  final bool restoring;
  final String? error;
  final VoidCallback onRestore;
  final void Function(String) onRestoreExternal;
  final VoidCallback onStartFresh;
  const _PageWelcome({
    required this.restoring,
    required this.error,
    required this.onRestore,
    required this.onRestoreExternal,
    required this.onStartFresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          l10n.onboarding_welcomeToExpensy,
          style: const TextStyle(
            color: Ember.text,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.onboarding_yourPersonalTracker(Numerals.count(100)),
          style: const TextStyle(
              color: Ember.muted, fontSize: 14.5, height: 1.35),
        ),
        const SizedBox(height: 26),

        // Restoring is the road back into an existing file, so it comes first
        // and reads as one block rather than three separate buttons.
        EmberGroup(children: [
          EmberRow(
            icon: Icons.restore_rounded,
            label: restoring
                ? l10n.onboarding_restoring
                : l10n.onboarding_restoreABackup,
            onTap: restoring ? null : onRestore,
            trailing: restoring
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Ember.accent),
                  )
                : null,
          ),
          EmberRow(
            icon: Icons.savings_outlined,
            label: l10n.onboarding_restoreGreenStash,
            onTap: restoring ? null : () => onRestoreExternal('greenstash'),
          ),
          EmberRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.onboarding_restoreTrackWallet,
            onTap: restoring ? null : () => onRestoreExternal('trackwallet'),
          ),
        ]),

        if (error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: Ember.tint(Ember.danger, 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Ember.tint(Ember.danger, 0.35)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.error_outline_rounded,
                  color: Ember.danger, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  error!,
                  style: const TextStyle(
                      fontSize: 12.5, color: Ember.text, height: 1.3),
                ),
              ),
            ]),
          ),
        ],

        const SizedBox(height: 22),
        Row(children: [
          const Expanded(child: Divider(height: 1, color: Ember.line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              l10n.onboarding_or,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Ember.faint),
            ),
          ),
          const Expanded(child: Divider(height: 1, color: Ember.line)),
        ]),
        const SizedBox(height: 22),

        EmberSaveButton(
          label: l10n.onboarding_startFresh,
          color: Ember.saveExpense,
          onPressed: restoring ? null : onStartFresh,
        ),
      ]),
    );
  }
}

// ── Page 2: Name ─────────────────────────────────────────────────────────────
class _PageName extends StatelessWidget {
  final TextEditingController nameCtrl;
  final String? nameError;
  const _PageName({
    required this.nameCtrl,
    required this.nameError,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          l10n.onboarding_letsGetYouSetUp,
          style: const TextStyle(
            color: Ember.text,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.onboarding_firstWhatShouldWeCal,
          style: const TextStyle(
              color: Ember.muted, fontSize: 14, height: 1.35),
        ),
        const SizedBox(height: 26),
        // One field, on the Ember ground: the label sits above the line rather
        // than inside a floating box, and the error replaces the helper line
        // under it so the layout does not jump.
        EmberField(
          label: l10n.onboarding_yourName,
          child: TextField(
            controller: nameCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(
              color: Ember.text,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
            cursorColor: Ember.accent,
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsetsDirectional.only(bottom: 2),
            ),
          ),
          error: nameError,
        ),
      ]),
    );
  }
}

// ── Page 3: Currency ─────────────────────────────────────────────────────────
class _PageCurrency extends StatelessWidget {
  final String currency;
  final void Function(String) onChanged;
  const _PageCurrency({required this.currency, required this.onChanged});

  static const _popularCurrencies = ['USD', 'EUR', 'EGP', 'GBP', 'SAR', 'AED'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final info = currencyInfo(currency);

    Future<void> pick() async {
      AppHaptics.tap(context, HapticStrength.light);
      final picked = await showCurrencyPicker(context, current: currency);
      if (picked != null) onChanged(picked);
    }

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          l10n.onboarding_defaultCurrency,
          style: const TextStyle(
            color: Ember.text,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.onboarding_thisWillBeUsedAcross,
          style: const TextStyle(
              color: Ember.muted, fontSize: 14, height: 1.35),
        ),
        const SizedBox(height: 22),

        // The chosen currency, big enough to read at a glance: the symbol on
        // its own tile, the code and the name beside it, and the whole row a
        // tap target for the full list.
        InkWell(
          onTap: pick,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 14, 16),
            decoration: BoxDecoration(
              color: Ember.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Ember.line),
            ),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Ember.tint(Ember.accent, 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Ember.tint(Ember.accent, 0.22)),
                ),
                child: Text(
                  info.symbol,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Ember.accent,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency,
                      style: const TextStyle(
                        color: Ember.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      info.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: Ember.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.unfold_more_rounded,
                  color: Ember.accent, size: 20),
            ]),
          ),
        ),

        const SizedBox(height: 24),
        Text(
          l10n.onboarding_popularCurrencies,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Ember.faint,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: _popularCurrencies.map((cur) {
            return EmberPill(
              label: cur,
              selected: cur == currency,
              onTap: () {
                if (cur == currency) return;
                AppHaptics.tap(context, HapticStrength.selection);
                onChanged(cur);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 22),
        EmberRow(
          icon: Icons.search_rounded,
          label: l10n.onboarding_searchAllCurrencies,
          onTap: pick,
        ),
      ]),
    );
  }
}

// ── Page 4: First Account ────────────────────────────────────────────────────
class _PageAccount extends StatefulWidget {
  final TextEditingController nameCtrl, balCtrl;
  final String type, currency;
  final int color;
  final bool excludeFromTotal;
  final void Function(String) onType, onCurrency;
  final void Function(int) onColor;
  final void Function(bool) onExcludeFromTotal;

  const _PageAccount({
    required this.nameCtrl,
    required this.balCtrl,
    required this.type,
    required this.currency,
    required this.color,
    required this.excludeFromTotal,
    required this.onType,
    required this.onCurrency,
    required this.onColor,
    required this.onExcludeFromTotal,
  });

  @override
  State<_PageAccount> createState() => _PageAccountState();
}

class _PageAccountState extends State<_PageAccount> {
  bool _showKeypad = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sym = currencyInfo(widget.currency).symbol;
    final kbOpen = MediaQuery.of(context).viewInsets.bottom > 100;
    final showPad = _showKeypad && !kbOpen;

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 24,
        end: 24,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          l10n.onboarding_yourFirstAccount,
          style: const TextStyle(
            color: Ember.text,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.onboarding_setUpYourMainAccount,
          style: const TextStyle(
              color: Ember.muted, fontSize: 13.5, height: 1.3),
        ),
        const SizedBox(height: 12),

        EmberField(
          label: l10n.onboarding_accountName,
          child: TextField(
            controller: widget.nameCtrl,
            onTap: () {
              if (_showKeypad) setState(() => _showKeypad = false);
            },
            style: const TextStyle(
                color: Ember.text, fontSize: 16.5, fontWeight: FontWeight.w600),
            cursorColor: Ember.accent,
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 16),

        Text(
          l10n.onboarding_accountType,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Ember.faint,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final opt in [
              ('bank', l10n.onboarding_bank, Icons.account_balance_rounded),
              ('cash', l10n.onboarding_cash, Icons.payments_rounded),
              ('savings', l10n.onboarding_savings, Icons.savings_rounded),
              ('wallet', l10n.onboarding_wallet,
                  Icons.account_balance_wallet_rounded),
            ])
              EmberPill(
                label: opt.$2,
                icon: opt.$3,
                compact: true,
                selected: widget.type == opt.$1,
                onTap: () {
                  AppHaptics.tap(context, HapticStrength.selection);
                  widget.onType(opt.$1);
                },
              ),
          ],
        ),

        // Only a bank goes on to a debit card, so the promise is made here,
        // where the choice is made, and disappears when it stops being true.
        if (widget.type == 'bank') ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: Ember.tint(Ember.accent, 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Ember.tint(Ember.accent, 0.20)),
            ),
            child: Row(children: [
              const Icon(Icons.credit_card_rounded,
                  size: 18, color: Ember.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.onboarding_debitCardNextStep,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Ember.text,
                    height: 1.3,
                  ),
                ),
              ),
            ]),
          ),
        ],

        const SizedBox(height: 12),
        Text(
          l10n.onboarding_currency,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Ember.faint,
          ),
        ),
        const SizedBox(height: 10),
        EmberGroup(children: [
          EmberRow(
            icon: Icons.monetization_on_outlined,
            label: widget.currency,
            value: '${currencyInfo(widget.currency).symbol}  ${currencyInfo(widget.currency).name}',
            onTap: () async {
              AppHaptics.tap(context, HapticStrength.light);
              final picked =
                  await showCurrencyPicker(context, current: widget.currency);
              if (picked != null) widget.onCurrency(picked);
            },
          ),
        ]),

        const SizedBox(height: 12),
        EmberField(
          label: l10n.onboarding_startingBalance,
          child: Row(children: [
            Text(
              sym,
              style: const TextStyle(
                  color: Ember.muted,
                  fontSize: 16,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: widget.balCtrl,
                readOnly: true,
                showCursor: true,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _showKeypad = true);
                },
                style: const TextStyle(
                    color: Ember.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w700),
                cursorColor: Ember.accent,
                decoration: const InputDecoration(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            InkWell(
              onTap: () {
                AppHaptics.tap(context, HapticStrength.light);
                FocusScope.of(context).unfocus();
                setState(() => _showKeypad = !_showKeypad);
              },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  showPad
                      ? Icons.keyboard_hide_outlined
                      : Icons.dialpad_outlined,
                  size: 20,
                  color: Ember.accent,
                ),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 14),
        EmberGroup(children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 2, 12, 2),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.accounts_excludeFromTotalBala,
                      style: const TextStyle(
                          color: Ember.text,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.accounts_wontCountTowardYourHome,
                      style: const TextStyle(
                          fontSize: 12, color: Ember.muted, height: 1.3),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: widget.excludeFromTotal,
                activeThumbColor: Ember.accent,
                activeTrackColor: Ember.tint(Ember.accent, 0.35),
                inactiveThumbColor: Ember.muted,
                inactiveTrackColor: Ember.surfaceAlt,
                onChanged: (v) {
                  AppHaptics.tap(context, HapticStrength.light);
                  widget.onExcludeFromTotal(v);
                },
              ),
            ]),
          ),
        ]),

        if (showPad) ...[
          const SizedBox(height: 16),
          AppNumericKeypad(
            controller: widget.balCtrl,
            compact: true,
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l10n.onboarding_color,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Ember.faint,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 34,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _kColors
                  .map((col) => GestureDetector(
                        onTap: () {
                          AppHaptics.tap(context, HapticStrength.selection);
                          widget.onColor(col);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          width: 32,
                          height: 32,
                          margin: const EdgeInsetsDirectional.only(end: 10),
                          decoration: BoxDecoration(
                            color: Color(col),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.color == col
                                  ? Ember.text
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: widget.color == col
                                ? [
                                    BoxShadow(
                                      color: Color(col).withValues(alpha: 0.55),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Page 5: Add a Debit Card (Linked to Bank Account) ─────────────────────────
class _PageDebitCard extends StatefulWidget {
  final TextEditingController nameCtrl, holderCtrl, digitsCtrl;
  final int color;
  final String currency;
  final String bankName;
  final void Function(int) onColor;

  const _PageDebitCard({
    required this.nameCtrl,
    required this.holderCtrl,
    required this.digitsCtrl,
    required this.color,
    required this.currency,
    required this.bankName,
    required this.onColor,
  });

  @override
  State<_PageDebitCard> createState() => _PageDebitCardState();
}

class _PageDebitCardState extends State<_PageDebitCard> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final cardName = widget.nameCtrl.text.trim().isEmpty
        ? l10n.accounts_debitCard
        : widget.nameCtrl.text.trim();
    final holderName = widget.holderCtrl.text.trim().isEmpty
        ? l10n.onboarding_defaultCardholder
        : widget.holderCtrl.text.trim().toUpperCase();
    final digits = widget.digitsCtrl.text.trim().isEmpty
        ? '1234'
        : widget.digitsCtrl.text.trim();
    final cardColor = Color(widget.color);

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: 24,
        end: 24,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          l10n.onboarding_addDebitCardTitle,
          style: const TextStyle(
            color: Ember.text,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.onboarding_addDebitCardDesc,
          style: const TextStyle(
              color: Ember.muted, fontSize: 14, height: 1.35),
        ),
        const SizedBox(height: 20),

        // The preview speaks the same language as every card in the app: a
        // near-black surface, a warm thin edge and a red haze. The chosen
        // colour shows as the chip and the haze, so the choice still reads.
        Container(
          height: 186,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Ember.surfaceAlt,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Ember.lineStrong),
            boxShadow: [
              BoxShadow(
                color: Ember.tint(cardColor, 0.30),
                blurRadius: 26,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(children: [
              PositionedDirectional(
                end: -40,
                top: -50,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      Ember.tint(cardColor, 0.35),
                      Ember.tint(cardColor, 0.0),
                    ]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Container(
                            width: 34,
                            height: 25,
                            decoration: BoxDecoration(
                              color: Ember.tint(cardColor, 0.85),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Ember.lineStrong),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.contactless_rounded,
                              color: Ember.muted, size: 20),
                        ]),
                        Container(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              10, 4, 10, 4),
                          decoration: BoxDecoration(
                            color: Ember.tint(Ember.text, 0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Ember.line),
                          ),
                          child: Text(
                            (widget.bankName.isEmpty
                                    ? l10n.accounts_debitCard
                                    : widget.bankName)
                                .toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Ember.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cardName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Ember.text,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '•••• •••• •••• $digits',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 13,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          holderName,
                          style: const TextStyle(
                            color: Ember.muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Row(children: [
                          Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Ember.tint(Ember.accent, 0.85),
                            ),
                          ),
                          Transform.translate(
                            offset: const Offset(-6, 0),
                            child: Container(
                              width: 15,
                              height: 15,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Ember.tint(Ember.income, 0.75),
                              ),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        EmberField(
          label: l10n.onboarding_cardName,
          child: TextField(
            controller: widget.nameCtrl,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
                color: Ember.text, fontSize: 16, fontWeight: FontWeight.w600),
            cursorColor: Ember.accent,
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 16),
        EmberField(
          label: l10n.onboarding_cardholderName,
          child: TextField(
            controller: widget.holderCtrl,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(
                color: Ember.text, fontSize: 16, fontWeight: FontWeight.w600),
            cursorColor: Ember.accent,
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 16),
        EmberField(
          label: l10n.onboarding_last4Digits(Numerals.count(4)),
          child: TextField(
            controller: widget.digitsCtrl,
            maxLength: 4,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            // One run of digits, the same shape the preview draws above it.
            // Spacing them apart made the field read 1 2 3 4 against a preview
            // that shows 1234.
            style: const TextStyle(
                color: Ember.text,
                fontSize: 16,
                fontWeight: FontWeight.w600),
            cursorColor: Ember.accent,
            decoration: const InputDecoration(
              counterText: '',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),

        const SizedBox(height: 18),
        Text(
          l10n.onboarding_cardColor,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Ember.faint,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _kColors
                  .map((col) => GestureDetector(
                        onTap: () {
                          AppHaptics.tap(context, HapticStrength.selection);
                          widget.onColor(col);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          width: 34,
                          height: 34,
                          margin: const EdgeInsetsDirectional.only(end: 10),
                          decoration: BoxDecoration(
                            color: Color(col),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.color == col
                                  ? Ember.text
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: widget.color == col
                                ? [
                                    BoxShadow(
                                      color: Color(col).withValues(alpha: 0.55),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),

      ]),
    );
  }
}

// ── Page 6: Notification Access Request ───────────────────────────────────────
class _PageNotification extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onSkip;

  const _PageNotification({
    required this.onAllow,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 22, 24, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The bell carries the glow the rest of the app uses for the thing
          // that matters on this screen, and nothing else competes with it.
          Center(
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: Ember.tint(Ember.accent, 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: Ember.tint(Ember.accent, 0.32)),
                boxShadow: [
                  BoxShadow(
                    color: Ember.tint(Ember.accent, 0.28),
                    blurRadius: 34,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.notifications_active_rounded,
                    size: 42, color: Ember.accent),
              ),
            ),
          ),
          const SizedBox(height: 26),

          Text(
            l10n.onboarding_stayOnTopOfFinances,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Ember.text,
              fontSize: 25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          // Body copy under a headline: it reads from the start edge, which
          // is the right edge on an Arabic screen. The headline above it stays
          // centred over the icon.
          SizedBox(
            width: double.infinity,
            child: Text(
              l10n.onboarding_stayOnTopOfFinancesDesc,
              textAlign: TextAlign.start,
              style: const TextStyle(
                  fontSize: 14, color: Ember.muted, height: 1.45),
            ),
          ),
          const SizedBox(height: 26),

          EmberGroup(children: [
            _featureTile(
              icon: Icons.event_available_rounded,
              title: l10n.onboarding_featureBillTitle,
              desc: l10n.onboarding_featureBillDesc,
            ),
            _featureTile(
              icon: Icons.pie_chart_rounded,
              title: l10n.onboarding_featureBudgetTitle,
              desc: l10n.onboarding_featureBudgetDesc(
                  Numerals.count(80), Numerals.count(100)),
            ),
            _featureTile(
              icon: Icons.repeat_rounded,
              title: l10n.onboarding_featureRecurringTitle,
              desc: l10n.onboarding_featureRecurringDesc,
            ),
          ]),
          const SizedBox(height: 30),

          EmberSaveButton(
            label: l10n.onboarding_allowNotifications,
            onPressed: onAllow,
          ),
          const SizedBox(height: 10),
          Center(
            child: InkWell(
              onTap: onSkip,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10),
                child: Text(
                  l10n.onboarding_maybeLater,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Ember.muted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureTile({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Ember.tint(Ember.accent, 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Ember.accent, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Ember.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                      fontSize: 12.5, color: Ember.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
