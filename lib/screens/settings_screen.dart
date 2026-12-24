// note: Application preferences screen controlling theme palette, AMOLED mode, typography, base currency, security lock, and notifications.
// All state mutations and queries route through AppProvider to preserve UI-DB decoupling.
// Follows Material 3 and AMOLED surface conventions via popupSurfaceColor(cs) and semantic constants.
// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../utils/app_version.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../utils/notification_permissions.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../widgets/version_indicator.dart';
import 'theming_screen.dart';
import '../l10n/app_localizations.dart';
import '../utils/haptics.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'whats_new_screen.dart';
import 'changelog_screen.dart';
import 'trash_screen.dart';
import 'categories_screen.dart';
import 'backup_screen.dart';
import 'export_screen.dart';
import '../utils/numerals.dart';
import '../widgets/motion.dart';
import '../widgets/version_sheet.dart';
import 'activity_log_screen.dart';

// ── class SettingsBody ──────────────────────────────────────────────────────
// The settings rows themselves, without a Scaffold or a scroll of their own, so
// the merged More screen can draw them under the index and a pushed route can
// still show them alone while the merge lands in pieces.
class SettingsBody extends StatefulWidget {
  const SettingsBody({super.key});

  @override
  State<SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<SettingsBody> {
  final _kTheme = GlobalKey();
  final _kLanguage = GlobalKey();
  final _kCurrency = GlobalKey();

  // A chip is a shortcut to its row, not a second control for it: tapping one
  // scrolls that row into view rather than opening a picker of its own.
  void _jump(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    AppHaptics.tap(context, HapticStrength.selection);
    Scrollable.ensureVisible(target,
        duration: const Duration(milliseconds: 260), alignment: 0.08);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = app.settings;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
              // ── The three that get changed, one tap from the top ──────────
              _SettingsChips(
                cs: cs,
                theme: s.themeMode == 'system'
                    ? l10n.settings_system
                    : s.themeMode == 'light'
                        ? l10n.settings_light
                        : l10n.settings_dark,
                language: _langName(context, s.languageCode),
                currency: Numerals.currency(s.currency),
                onTheme: () => _jump(_kTheme),
                onLanguage: () => _jump(_kLanguage),
                onCurrency: () => _jump(_kCurrency),
              ),
              // ── Display ──────────────────────────────────────────────
              SectionHeader(title: l10n.settings_sectionDisplay),
              KeyedSubtree(
                key: _kTheme,
                child:               _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(children: [
                    // Theme mode
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.brightness_6_outlined,
                                  color: cs.primary, size: 20),
                              const SizedBox(width: 10),
                              Text(l10n.settings_theme,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14)),
                            ]),
                            const SizedBox(height: 10),
                            // 3-option row: System | Light | Dark
                            Row(children: [
                              Expanded(
                                  child: _ThemeCard(
                                      icon: Icons.brightness_auto_outlined,
                                      label: l10n.settings_system,
                                      value: 'system',
                                      selected: s.themeMode,
                                      cs: cs,
                                      onTap: () => app.updateSetting(
                                          'themeMode', 'system'))),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _ThemeCard(
                                      icon: Icons.light_mode_outlined,
                                      label: l10n.settings_light,
                                      value: 'light',
                                      selected: s.themeMode,
                                      cs: cs,
                                      onTap: () => app.updateSetting(
                                          'themeMode', 'light'))),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _ThemeCard(
                                      icon: Icons.dark_mode_outlined,
                                      label: l10n.settings_dark,
                                      value: 'dark',
                                      selected: s.themeMode,
                                      cs: cs,
                                      onTap: () => app.updateSetting(
                                          'themeMode', 'dark'))),
                            ]),
                          ]),
                    ),

                    if (s.themeMode != 'light') ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 2),
                        secondary: Icon(Icons.contrast_outlined,
                            color: cs.primary, size: 20),
                        title: Text(l10n.settings_amoledTitle,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text(l10n.settings_amoledSubtitle,
                            style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurface.withValues(alpha: 0.55))),
                        value: s.amoledSurfaces,
                        onChanged: (v) {
                          AppHaptics.tap(context, HapticStrength.selection);
                          app.updateSetting('amoledSurfaces', v);
                        },
                      ),
                    ],

                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Digits: the language picks the numeral set unless this
                      // says otherwise. Shown in every language, with the
                      // subtitle saying what "app language" means, rather than
                      // hidden on an English screen where it has no effect.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.pin_outlined,
                                    color: cs.primary, size: 20),
                                const SizedBox(width: 10),
                                Text(l10n.settings_digits,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                              ]),
                              const SizedBox(height: 2),
                              Text(l10n.settings_digitsSub,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurface
                                          .withValues(alpha: 0.55))),
                              const SizedBox(height: 10),
                              Row(children: [
                                Expanded(
                                    child: _ThemeCard(
                                        key: const Key('digitsAuto'),
                                        icon: Icons.translate_rounded,
                                        label: l10n.settings_digitsAuto,
                                        value: 'auto',
                                        selected: s.numeralStyle,
                                        cs: cs,
                                        onTap: () {
                                          AppHaptics.tap(context,
                                              HapticStrength.selection);
                                          app.updateSetting(
                                              'numeralStyle', 'auto');
                                        })),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: _ThemeCard(
                                        key: const Key('digitsLatin'),
                                        icon: Icons.pin_outlined,
                                        label: l10n.settings_digitsLatin,
                                        value: 'latin',
                                        selected: s.numeralStyle,
                                        cs: cs,
                                        onTap: () {
                                          AppHaptics.tap(context,
                                              HapticStrength.selection);
                                          app.updateSetting(
                                              'numeralStyle', 'latin');
                                        })),
                              ]),
                            ]),
                      ),

                      const Divider(height: 1, indent: 16, endIndent: 16),

                      // Accent colour
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.palette_outlined,
                                    color: cs.primary, size: 20),
                                const SizedBox(width: 10),
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(l10n.settings_accentColor,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14)),
                                      Text(
                                          (Localizations.localeOf(context)
                                                      .languageCode ==
                                                  'ar'
                                              ? kSeedLabelsAr[s.themeSeed]
                                              : kSeedLabels[s.themeSeed]) ??
                                              s.themeSeed,
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.55))),
                                    ]),
                              ]),
                              const SizedBox(height: 12),
                              Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: kSeedColors.entries.map((e) {
                                    final sel = s.themeSeed == e.key;
                                    return GestureDetector(
                                      onTap: () =>
                                          app.updateSetting('themeSeed', e.key),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 100),
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: e.value,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: sel
                                                  ? cs.onSurface
                                                  : Colors.transparent,
                                              width: 3),
                                          boxShadow: sel
                                              ? [
                                                  BoxShadow(
                                                      color: e.value.withValues(
                                                          alpha: 0.5),
                                                      blurRadius: 6,
                                                      spreadRadius: 1)
                                                ]
                                              : null,
                                        ),
                                      ),
                                    );
                                  }).toList()),
                            ]),
                      ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary:
                          Icon(Icons.vibration_rounded, color: cs.primary),
                      title: Text(l10n.settings_hapticFeedback,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_hapticFeedbackSub),
                      value: s.hapticsEnabled,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('hapticsEnabled', v);
                      },
                    ),
                  ])),
              ),
              _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Icon(Icons.palette_outlined,
                      color: cs.primary, size: 22),
                  title: Text(l10n.theming_title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(l10n.theming_subtitle,
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const ThemingScreen())),
                )),
              ),
              _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.text_fields_rounded,
                              color: cs.primary, size: 20),
                          const SizedBox(width: 10),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.settings_appFont,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                                Text(
                                    kFonts[s.appFont] ??
                                        l10n.settings_systemDefault,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: cs.onSurface
                                            .withValues(alpha: 0.55))),
                              ]),
                        ]),
                        const SizedBox(height: 12),
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: kFonts.entries.map((e) {
                              final sel = s.appFont == e.key;
                              return GestureDetector(
                                onTap: () =>
                                    app.updateSetting('appFont', e.key),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 100),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? cs.primary
                                        : cs.surfaceContainerHighest.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: sel
                                          ? cs.primary
                                          : (isDark
                                              ? Colors.white.withValues(alpha: 0.08)
                                              : Colors.black.withValues(alpha: 0.06)),
                                    ),
                                  ),
                                  child: Text(e.value,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: sel
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color:
                                            sel ? cs.onPrimary : cs.onSurface,
                                      )),
                                ),
                              );
                            }).toList()),
                      ]),
                ),
              ),
              KeyedSubtree(
                key: _kLanguage,
                child:               _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading: Icon(Icons.language_outlined, color: cs.primary),
                  title: Text(l10n.settings_language,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(_langName(context, s.languageCode),
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await _showLanguagePicker(context,
                        current: s.languageCode);
                    if (picked != null && context.mounted) {
                      context
                          .read<AppProvider>()
                          .updateSetting('languageCode', picked);
                    }
                  },
                )),
              ),
              ),
              // ── Transactions ─────────────────────────────────────────
              SectionHeader(title: l10n.settings_sectionTransactions),
              KeyedSubtree(
                key: _kCurrency,
                child:               _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading:
                      Icon(Icons.monetization_on_outlined, color: cs.primary),
                  title: Text(l10n.settings_defaultCurrency,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(
                      '${currencyInfo(s.currency).name} (${currencyInfo(s.currency).symbol})',
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showCurrencyPicker(context,
                        current: s.currency);
                    if (picked != null && context.mounted) {
                      context
                          .read<AppProvider>()
                          .updateSetting('currency', picked);
                    }
                  },
                )),
              ),
              ),
              _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(children: [
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      leading:
                          Icon(Icons.date_range_outlined, color: cs.primary),
                      title: Text(l10n.settings_weekStartsOn,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      trailing: AppDropdown<String>(
                        value: s.weekStart,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        items: [
                          DropdownMenuItem(
                              value: 'monday',
                              child: Text(
                                l10n.settings_monday,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600),
                              )),
                          DropdownMenuItem(
                              value: 'sunday',
                              child: Text(
                                l10n.settings_sunday,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600),
                              )),
                        ],
                        onChanged: (v) {
                          if (v != null) app.updateSetting('weekStart', v);
                        },
                      ),
                    )),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.visibility_off_outlined,
                          color: cs.primary),
                      title: Text(l10n.settings_hideBalance,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_hideBalanceSubtitle),
                      value: s.hideBalance,
                      onChanged: (v) {
                        AppHaptics.tap(context, HapticStrength.selection);
                        app.updateSetting('hideBalance', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary: Icon(Icons.notifications_active_outlined,
                          color: cs.primary),
                      title: Text(l10n.settings_budgetAlerts,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle:
                          Text(l10n.settings_budgetAlertsSub),
                      value: s.budgetAlertsEnabled,
                      onChanged: (v) async {
                        AppHaptics.tap(context, HapticStrength.selection);
                        if (v) {
                          final granted =
                              await NotificationPermissions.ensure(context);
                          if (!granted) return;
                        }
                        app.updateSetting('budgetAlertsEnabled', v);
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    SwitchListTile.adaptive(
                      secondary:
                          Icon(Icons.access_time_rounded, color: cs.primary),
                      title: Text(l10n.settings_dailyReminder,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(l10n.settings_dailyReminderSub),
                      value: s.dailyReminderEnabled,
                      onChanged: (v) async {
                        AppHaptics.tap(context, HapticStrength.selection);
                        if (v) {
                          final granted =
                              await NotificationPermissions.ensure(context);
                          if (!granted) return;
                        }
                        app.updateSetting('dailyReminderEnabled', v);
                      },
                    ),
                    if (s.dailyReminderEnabled) ...[
                      PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                        contentPadding:
                            const EdgeInsetsDirectional.only(start: 72, end: 16),
                        title: Text(l10n.settings_reminderTime,
                            style: const TextStyle(fontSize: 14)),
                        trailing: Text(s.dailyReminderTime,
                            style: TextStyle(
                                color: cs.primary,
                                fontWeight: FontWeight.bold)),
                        onTap: () async {
                          final initial = TimeOfDay(
                            hour: int.tryParse(
                                    s.dailyReminderTime.split(':')[0]) ??
                                22,
                            minute: int.tryParse(
                                    s.dailyReminderTime.split(':')[1]) ??
                                0,
                          );
                          final picked = await showTimePicker(
                              context: context, initialTime: initial);
                          if (picked != null && context.mounted) {
                            final timeStr =
                                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            app.updateSetting('dailyReminderTime', timeStr);
                          }
                        },
                      )),
                    ],
                    const Divider(height: 1, indent: 56),
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      key: const Key('openCategories'),
                      leading:
                          Icon(Icons.label_outline_rounded, color: cs.primary),
                      title: Text(l10n.more_categories,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          l10n.more_categoriesSub(app.userCategories.length,
                              Numerals.count(app.userCategories.length))),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(ExpensyRoute(
                          builder: (_) => const CategoriesScreen())),
                    )),
                  ])),
              SectionHeader(title: l10n.settings_sectionData),
              _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(children: [
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      key: const Key('openBackup'),
                      leading: Icon(Icons.backup_outlined, color: cs.primary),
                      title: Text(l10n.more_backupRestore,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.more_backupRestoreSub),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(ExpensyRoute(
                          builder: (_) => const BackupScreen())),
                    )),
                    const Divider(height: 1, indent: 56),
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      key: const Key('openExport'),
                      leading:
                          Icon(Icons.save_alt_outlined, color: cs.primary),
                      title: Text(l10n.more_exportTransactions,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.more_exportTransactionsSub),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(ExpensyRoute(
                          builder: (_) => const ExportScreen())),
                    )),
                    const Divider(height: 1, indent: 56),
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      key: const Key('openTrash'),
                      leading: Icon(Icons.delete_outline_rounded, color: cs.primary),
                      title: Text(l10n.settings_trash,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(app.trash.isEmpty
                          ? l10n.settings_trashEmptySub
                          : l10n.settings_trashCount(app.trash.length, Numerals.count(app.trash.length))),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => const TrashScreen())),
                    )),
                    const Divider(height: 1, indent: 56),
                    // What the backup above would actually be copying: the one
                    // place where what he owns is countable before he copies it.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Row(children: [
                        Icon(Icons.storage_rounded,
                            size: 18,
                            color: cs.onSurface.withValues(alpha: 0.6)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                              l10n.settings_dataCountsLine(
                                  Numerals.count(app.transactions.length),
                                  Numerals.count(app.accounts.length),
                                  Numerals.count(app.userCategories.length)),
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.6))),
                        ),
                      ]),
                    ),
                  ])),
              // ── About ────────────────────────────────────────────────
              SectionHeader(title: l10n.settings_about),
              _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 16),
                child: PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  leading:
                      Icon(Icons.person_outline_rounded, color: cs.primary),
                  title: Text(l10n.settings_displayName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(
                      s.userName.isNotEmpty
                          ? s.userName
                          : l10n.settings_notSet,
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _editName(context, app),
                )),
              ),
              _SectionCard(
                cs: cs,
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 24),
                child: Column(children: [
                    // A row rather than a ListTile: the dot and its word sit
                    // beside the version chip, and a tile's trailing slot
                    // cannot hold both without eating the tile.
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                          start: 16, end: 16, top: 12, bottom: 12),
                      child: Row(children: [
                        Icon(Icons.info_outline_rounded, color: cs.primary),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.settings_version,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              const VersionIndicator(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        FutureBuilder<PackageInfo>(
                          future: PackageInfo.fromPlatform(),
                          builder: (context, snapshot) {
                            final versionText = snapshot.hasData
                                ? 'v$kAppVersion · b$kAppBuild'
                                : 'v...';
                            // The same two gestures as the status line on
                            // Home: a tap opens the version sheet, a long
                            // press copies the version line.
                            return GestureDetector(
                              key: const Key('versionChip'),
                              onTap: () => showVersionSheet(context),
                              onLongPress: () => copyVersionLine(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Text(versionText,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: cs.primary)),
                              ),
                            );
                          },
                        ),
                      ]),
                    ),
                    const Divider(height: 1, indent: 56),
                    const Divider(height: 1, indent: 56),
                    const Divider(height: 1, indent: 56),
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      key: const Key('openChangelog'),
                      leading: Icon(Icons.history_rounded, color: cs.primary),
                      title: Text(l10n.settings_changelog,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settings_changelogSub(
                          Numerals.count(kReleaseNotes.length))),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const ChangelogScreen())),
                    )),
                    const Divider(height: 1, indent: 56),
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      key: const Key('openActivityLog'),
                      leading: Icon(Icons.history_toggle_off_rounded,
                          color: cs.primary),
                      title: Text(l10n.settings_activityLog,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settings_activityLogSub(Numerals.count(24))),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const ActivityLogScreen())),
                    )),
                    const Divider(height: 1, indent: 56),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: Row(children: [
                        Icon(Icons.shield_outlined,
                            size: 18, color: kSuccessColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(l10n.settings_privacySubtitle(
                                  Numerals.count(100)),
                              style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.6))),
                        ),
                      ]),
                    ),
                    const Divider(height: 1, indent: 56),
                    PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
                      leading: Icon(Icons.code_rounded, color: cs.primary),
                      title: Text(l10n.settings_github,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settings_githubSubtitle),
                      trailing: Icon(Icons.open_in_new_rounded,
                          size: 18, color: cs.onSurface.withValues(alpha: 0.4)),
                      onTap: () async {
                        final uri = Uri.parse(
                            'https://github.com/iammohammedashraf/Expensy-Personal');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        }
                      },
                    )),
                  ])),
      ],
    );
  }

  // Helper method `_editName`: handles user action or computes derived UI state.
  void _editName(BuildContext context, AppProvider app) async {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final ctrl = TextEditingController(text: app.settings.userName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person_rounded, color: cs.primary, size: 24),
        ),
        title: Text(l10n.settings_displayName, textAlign: TextAlign.center),
        content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.settings_yourName,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            )),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.settings_cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    app.updateSetting('userName', ctrl.text.trim());
                    Navigator.pop(ctx);
                  },
                  child: Text(l10n.settings_save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  // Helper method `_langName`: handles user action or computes derived UI state.
  String _langName(BuildContext context, String code) {
    final l10n = AppLocalizations.of(context)!;
    switch (code) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'hi':
        return 'हिन्दी';
      case 'bn':
        return 'বাংলা';
      case 'es':
        return 'Español';
      case 'pt':
        return 'Português';
      case 'zh':
        return '中文';
      case 'ja':
        return '日本語';
      case 'ru':
        return 'Русский';
      case 'it':
        return 'Italiano';
      default:
        return l10n.settings_systemDefault;
    }
  }

  // Helper method `_showLanguagePicker`: handles user action or computes derived UI state.
  Future<String?> _showLanguagePicker(BuildContext context,
      {required String current}) {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settings_language),
        contentPadding: const EdgeInsets.only(top: 16, bottom: 8),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _langTile(l10n.settings_systemDefault, 'system', current, ctx),
              _langTile('English', 'en', current, ctx),
              _langTile('العربية', 'ar', current, ctx),
              _langTile('Français', 'fr', current, ctx),
              _langTile('Deutsch', 'de', current, ctx),
              _langTile('हिन्दी', 'hi', current, ctx),
              _langTile('বাংলা', 'bn', current, ctx),
              _langTile('Español', 'es', current, ctx),
              _langTile('Português', 'pt', current, ctx),
              _langTile('中文', 'zh', current, ctx),
              _langTile('日本語', 'ja', current, ctx),
              _langTile('Русский', 'ru', current, ctx),
              _langTile('Italiano', 'it', current, ctx),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method `_langTile`: handles user action or computes derived UI state.
  Widget _langTile(
      String label, String code, String current, BuildContext ctx) {
    final sel = code == current;
    final cs = Theme.of(ctx).colorScheme;
    return PressLift(
        listenOnly: true,
        borderRadius: BorderRadius.circular(14),
        shadowBlur: 10,
        child: ListTile(
      leading: sel
          ? Icon(Icons.check, color: cs.primary)
          : const SizedBox(width: 24),
      title: Text(label,
          style:
              TextStyle(fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
      onTap: () => Navigator.pop(ctx, code),
    ));
  }
}

// ── class _ThemeCard ──────────────────────────────────────────────────────────
// Encapsulates UI state and rendering logic for _ThemeCard.
class _ThemeCard extends StatelessWidget {
  final IconData icon;
  final String label, value, selected;
  final ColorScheme cs;
  final VoidCallback onTap;
  const _ThemeCard(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      required this.selected,
      required this.cs,
      required this.onTap});

  @override
  // Builds the widget subtree using theme-adaptive colors and localization.
  Widget build(BuildContext context) {
    final sel = selected == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 68,
        decoration: BoxDecoration(
          color: sel ? cs.primary : cs.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: sel
                ? cs.primary
                : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.06)),
            width: sel ? 0 : 1,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon,
              size: 22,
              color: sel ? Colors.white : cs.onSurface.withValues(alpha: 0.65)),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : cs.onSurface)),
        ]),
      ),
    );
  }
}

/// A settings section: the tinted rounded card, with a Material of its own so
/// the tappable rows inside it paint their ink.
class _SectionCard extends StatelessWidget {
  final ColorScheme cs;
  final bool isDark;
  final EdgeInsets margin;
  final Widget child;
  const _SectionCard({
    required this.cs,
    required this.isDark,
    required this.margin,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cs.surfaceContainer.withValues(alpha: isDark ? 0.45 : 0.65),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hairlineBorderColor(cs)),
        ),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

// ── class _SettingsChips ────────────────────────────────────────────────────
// Three shortcuts above the sections. Theme, language and currency are the
// settings that actually get changed, and they sat in three different sections
// four scrolls apart; a chip shows the current value and jumps to its row.
class _SettingsChips extends StatelessWidget {
  const _SettingsChips({
    required this.cs,
    required this.theme,
    required this.language,
    required this.currency,
    required this.onTheme,
    required this.onLanguage,
    required this.onCurrency,
  });

  final ColorScheme cs;
  final String theme;
  final String language;
  final String currency;
  final VoidCallback onTheme;
  final VoidCallback onLanguage;
  final VoidCallback onCurrency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 18),
      child: Row(children: [
        _chip(Icons.brightness_6_outlined, theme, onTheme),
        const SizedBox(width: 8),
        _chip(Icons.translate_rounded, language, onLanguage),
        const SizedBox(width: 8),
        _chip(Icons.payments_outlined, currency, onCurrency),
      ]),
    );
  }

  Widget _chip(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
          ),
          child: Row(children: [
            Icon(icon, size: 15, color: cs.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ),
    );
  }
}
