// lib/main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'providers/app_provider.dart';
import 'l10n/app_localizations.dart';
import 'utils/numerals.dart';
import 'theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/lock_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/presets_screen.dart';
import 'widgets/update_card.dart';
import 'utils/build_flags.dart';
import 'services/notification_bootstrap.dart';
import 'services/quick_add_service.dart';
import 'services/update_notifier.dart';
import 'services/workmanager_service.dart';
import 'services/auto_backup_service.dart';
import 'utils/service_localizations.dart';
import 'utils/date_locale_init.dart';

/// Root navigator key so the "Quick Add Transaction" home screen widget can
/// push [AddTransactionScreen] on top of whatever's currently showing,
/// without MaterialApp itself needing to know about the widget at all.
/// See HOMESCREEN_WIDGET.md §4.2 — this is the "push on top of MainShell"
/// approach, preferred over swapping `home:` directly because it keeps
/// MainShell as the true root for every cold-start path (consistent with
/// CLAUDE.md §8) and back navigation "just works" via the normal
/// ExpensyRoute pop transition.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Awaiting [provider.load()] before [runApp] keeps the native LaunchTheme
/// window background (launch_background.xml) visible for the entire startup
/// duration.  Flutter only replaces it with the first Flutter frame, which is
/// already the real app — no intermediate loading screen, no double icon flash.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Before anything formats a date: see date_locale_init.dart.
  await initDateLocales();
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    await NotificationBootstrap.init();
    await WorkmanagerService.initialize();
    AutoBackupService.scheduleNext();
  } catch (e, stack) {
    debugPrint('Startup service initialization warning: $e\n$stack');
  }

  final provider = AppProvider();
  try {
    await provider.load(); // DB reads finish before Flutter draws anything
  } catch (e, stack) {
    debugPrint('Startup provider load warning: $e\n$stack');
  }

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const ExpensyApp(),
    ),
  );
}

class ExpensyApp extends StatefulWidget {
  const ExpensyApp({super.key});

  @override
  State<ExpensyApp> createState() => _ExpensyAppState();
}

class _ExpensyAppState extends State<ExpensyApp> with WidgetsBindingObserver {
  StreamSubscription<String?>? _quickAddSub;
  StreamSubscription<void>? _updateTapSub;

  /// When the app last asked the feed because he came back to it: flipping
  /// between apps must not become a poll.
  DateTime? _lastResumeCheck;
  static const Duration _resumeCheckInterval = Duration(minutes: 15);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // The system notice: one ask at launch, and a tap that opens the card the
    // notice is about.
    WidgetsBinding.instance.addPostFrameCallback((_) => _startUpdateNotice());

    // Cold start: were we launched directly from a widget, shortcut, or quick tile?
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initialRoute = await QuickAddService.instance.getInitialRoute();
      if (initialRoute != null) {
        _handleRoute(initialRoute);
      }
    });

    // Warm start: app already alive in the background, shortcut/widget tapped again.
    _quickAddSub = QuickAddService.instance.routeStream.listen((route) {
      if (route != null) {
        _handleRoute(route);
      }
    });
  }

  void _handleRoute(String route) {
    final app = context.read<AppProvider>();
    if (!app.settings.onboarded) return;

    final nav = rootNavigatorKey.currentState;
    if (nav == null) return;

    switch (route) {
      case QuickAddService.routeQuickAdd:
      case QuickAddService.routeExpense:
        nav.push(
          ExpensySlideUpRoute(
            builder: (_) => const AddTransactionScreen(initialType: 'expense'),
          ),
        );
        break;
      case QuickAddService.routeIncome:
        nav.push(
          ExpensySlideUpRoute(
            builder: (_) => const AddTransactionScreen(initialType: 'income'),
          ),
        );
        break;
      case QuickAddService.routeTransfer:
        nav.push(
          ExpensySlideUpRoute(
            builder: (_) =>
                const AddTransactionScreen(initialType: 'transfer'),
          ),
        );
        break;
      case QuickAddService.routePresets:
        // The shortcut is named for the templates themselves, so it opens the
        // list rather than a blank new-template form.
        nav.push(
          ExpensySlideUpRoute(builder: (_) => const PresetsScreen()),
        );
        break;
    }
  }

  Future<void> _startUpdateNotice() async {
    if (!kSelfUpdaterEnabled) return;
    final notifier = UpdateNotifier.instance;
    _updateTapSub = notifier.taps.listen((_) => _openUpdateNotice());
    // A tap that started the app is answered after the first frame, so the
    // sheet lands on a drawn screen rather than on the launch window.
    final fromNotice = await notifier.initialize();
    await notifier.run();
    if (fromNotice) await _openUpdateNotice();
  }

  /// The notice's tap opens Qirsh on the update card itself: the release notes
  /// and the one button that downloads and installs. Nothing leaves the app for
  /// a browser page, which is what the in-app updater exists to avoid.
  Future<void> _openUpdateNotice() async {
    final notifier = UpdateNotifier.instance;
    final release = await notifier.releaseForTap();
    if (release == null || !mounted) return;
    final navContext = rootNavigatorKey.currentContext;
    if (navContext == null) return;
    await showModalBottomSheet<void>(
      context: navContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(navContext).viewInsets.bottom),
        child: UpdateSheet(service: notifier.service, release: release),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _quickAddSub?.cancel();
    _updateTapSub?.cancel();
    super.dispose();
  }

  /// Coming back is the moment a build published while the app sat in the
  /// background can be told about: the background task cannot ask, and its own
  /// run is at best an hour away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !kSelfUpdaterEnabled) return;
    final now = DateTime.now();
    final last = _lastResumeCheck;
    if (last != null && now.difference(last) < _resumeCheckInterval) return;
    _lastResumeCheck = now;
    UpdateNotifier.instance.run(force: true);
  }

  @override
  Widget build(BuildContext context) {
    // Watch only the specific settings properties needed by MaterialApp.
    // This prevents the entire app from rebuilding when transactions, accounts, etc. change.
    final settingsRecord = context.select<AppProvider,
        (bool, String, String, String, String, bool, bool, bool, double,
            String)>((app) {
      final s = app.settings;
      return (
        s.dynamicColorEnabled,
        s.languageCode,
        s.themeMode,
        s.themeSeed,
        s.appFont,
        s.amoledSurfaces,
        s.onboarded,
        app.onboardingRestoreInProgress,
        s.textScale,
        s.numeralStyle,
      );
    });

    final usesDynamic = settingsRecord.$1;
    final languageCode = settingsRecord.$2;
    ServiceLocalizations.setLanguageCode(languageCode);
    final themeMode = settingsRecord.$3;
    final themeSeed = settingsRecord.$4;
    final appFont = settingsRecord.$5;
    final amoledSurfaces = settingsRecord.$6;
    final onboarded = settingsRecord.$7;
    final restoreInProgress = settingsRecord.$8;
    final textScale = settingsRecord.$9;
    final numeralStyle = settingsRecord.$10;

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return MaterialApp(
          title: 'Expensy',
          navigatorKey: rootNavigatorKey,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            // One place decides which numerals the whole app writes: the
            // language it is drawing in, unless the display setting unifies
            // them to Western 123 (D-002).
            Numerals.setLanguageCode(
                Localizations.localeOf(context).languageCode);
            Numerals.setStyle(numeralStyle);
            // The text-size setting scales every figure and every label from
            // here, so no screen has to know the setting exists.
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                alwaysUse24HourFormat: false,
                textScaler: TextScaler.linear(textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: languageCode == 'system' ? null : Locale(languageCode),
          themeMode: resolveThemeMode(themeMode),
          theme: buildTheme(
            seed: themeSeed,
            dark: false,
            appFont: appFont,
            dynamicScheme: usesDynamic ? lightDynamic : null,
          ),
          darkTheme: buildTheme(
            seed: themeSeed,
            dark: true,
            amoled: amoledSurfaces,
            appFont: appFont,
            dynamicScheme: usesDynamic ? darkDynamic : null,
          ),
          // The lock sits over the shell and leaves it mounted, so coming back
          // to the app lands on the row he was reading.
          home: onboarded && !restoreInProgress
              ? const LockGate(child: MainShell())
              : const OnboardingScreen(),
        );
      },
    );
  }
}
