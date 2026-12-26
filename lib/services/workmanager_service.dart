// lib/services/workmanager_service.dart
// note: Workmanager dispatcher for background tasks: periodic auto-pay and nightly auto-backup.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../database/app_database.dart';
import 'recurring_payment_processor.dart';
import '../utils/date_locale_init.dart';
import 'auto_backup_service.dart';
import 'update_notifier.dart';

const String autoPayTaskKey = 'com.ma.expensy.autoPayTask';

/// The background half of the update notice: a check that runs while the app is
/// shut, so the notice arrives without him having to open Qirsh first.
const String updateCheckTaskKey = 'com.ma.expensy.updateCheck';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // This isolate starts with no widget tree and no localizations
      // delegate: a date formatted here needs its symbols loaded first.
      await initDateLocales();
      if (task == autoPayTaskKey) {
        String defaultCurrency = 'EGP';
        try {
          final prefs = await SharedPreferences.getInstance();
          final raw = prefs.getString('settings');
          if (raw != null) {
            final map = jsonDecode(raw) as Map<String, dynamic>;
            final cur = map['currency'] as String?;
            if (cur != null && cur.isNotEmpty) defaultCurrency = cur;
          }
        } catch (_) {}
        final processor = RecurringPaymentProcessor(AppDatabase.instance);
        await processor.processDuePayments(defaultCurrency: defaultCurrency);
        return true;
      } else if (task == AutoBackupService.taskKey) {
        final result = await AutoBackupService.runNow(BackupTrigger.scheduled);
        // Return true when disabled or skipped so WorkManager does not retry-storm
        return result.success || result.skipped;
      } else if (task == updateCheckTaskKey) {
        // No dialog can be drawn from here, so this may post a notice he has
        // already allowed and may never ask for the permission.
        await UpdateNotifier.instance.runInBackground();
        return true;
      }
      return true;
    } catch (e) {
      debugPrint('Workmanager task execution error ($task): $e');
      return false;
    }
  });
}

class WorkmanagerService {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false,
      );

      // Periodic Auto-Pay task (every 12 hours).
      // Nightly Auto-Backup is scheduled on-demand by AutoBackupService.scheduleNext().
      await Workmanager().registerPeriodicTask(
        'expensy_autopay_periodic',
        autoPayTaskKey,
        frequency: const Duration(hours: 12),
        constraints: Constraints(
          networkType: NetworkType.not_required,
          requiresBatteryNotLow: true,
        ),
      );

      // The update check needs the network and nothing else: one small JSON
      // request, so the battery constraint only taught Android to skip it. An
      // hour is what makes a build that lands while the app is shut reach him
      // the same day, and WorkManager's floor is fifteen minutes.
      await Workmanager().registerPeriodicTask(
        'expensy_update_check_periodic',
        updateCheckTaskKey,
        frequency: const Duration(hours: 1),
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );

      _initialized = true;
    } catch (e) {
      debugPrint('Workmanager initialize error: $e');
    }
  }
}
