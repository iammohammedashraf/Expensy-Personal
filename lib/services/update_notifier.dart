// note: the system notice that says a newer build is published. The updater
// already asks the feed on launch and offers the build in a card; this is the
// same answer, put in the phone's shade, because a notice only does its job
// when it arrives without the app being open. One notice per version, never for
// a build already installed, and it is taken away the moment that build is
// installed. Everything the system side needs sits behind [UpdateAnnouncer], so
// the rule is testable without a phone, and every string is the app's own, in
// the app's language.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/build_flags.dart';
import '../utils/numerals.dart';
import '../utils/service_localizations.dart';
import 'update_service.dart';

/// The channel the notice is posted on. Its name and description are the app's
/// own words in the language the channel was first made in: Android keeps a
/// channel as it was created, so renaming it on a language switch would leave a
/// second channel in his settings rather than a translation.
const String kUpdateNoticeChannelId = 'qirsh_updates';

/// One id for the notice, so a newer build replaces the one already in the
/// shade instead of stacking beside it.
const int kUpdateNoticeId = 900100;

/// What a tap on the notice carries back to the app.
const String kUpdateNoticePayload = 'update';

/// What the notice needs from the phone: whether it may be posted, the one ask
/// that grants it, the post itself, and taking it back.
abstract class UpdateAnnouncer {
  Future<void> initialize({void Function()? onTap});

  /// Whether this launch came from a tap on the notice.
  Future<bool> launchedFromNotice();

  Future<bool> hasPermission();

  /// The one system ask for POST_NOTIFICATIONS.
  ///
  /// False when he says no, true when he allows it, and null when the system
  /// gave no answer at all: no plugin to ask, an error, or a dialog that never
  /// drew. A null is not a refusal, and the caller must not spend the one ask
  /// on it.
  Future<bool?> requestPermission();

  Future<void> show({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  });

  Future<void> cancel();
}

/// The real announcer, on flutter_local_notifications.
class PluginUpdateAnnouncer implements UpdateAnnouncer {
  PluginUpdateAnnouncer({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  void Function()? _onTap;
  bool _initialized = false;

  @override
  Future<void> initialize({void Function()? onTap}) async {
    _onTap = onTap ?? _onTap;
    if (_initialized) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        onDidReceiveNotificationResponse: _response,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Update notice initialize warning: $e');
    }
  }

  void _response(NotificationResponse response) {
    if (response.payload == kUpdateNoticePayload) _onTap?.call();
  }

  @override
  Future<bool> launchedFromNotice() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      return (details?.didNotificationLaunchApp ?? false) &&
          details?.notificationResponse?.payload == kUpdateNoticePayload;
    } catch (_) {
      return false;
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> hasPermission() async {
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool?> requestPermission() async {
    try {
      // A null from the plugin is a platform that cannot ask, not a person
      // saying no, so it stays null all the way out.
      return await _android?.requestNotificationsPermission();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> show({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {
    await initialize();
    final details = AndroidNotificationDetails(
      kUpdateNoticeChannelId,
      channelName,
      channelDescription: channelDescription,
      // An update is not an alarm: it waits in the shade, without a sound or a
      // buzz, and it never takes the screen while he is doing something else.
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      playSound: false,
      enableVibration: false,
      autoCancel: true,
      styleInformation: const BigTextStyleInformation(''),
    );
    try {
      await _android?.createNotificationChannel(AndroidNotificationChannel(
        kUpdateNoticeChannelId,
        channelName,
        description: channelDescription,
        importance: Importance.defaultImportance,
        playSound: false,
        enableVibration: false,
      ));
      await _plugin.show(
        id: kUpdateNoticeId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: details),
        payload: kUpdateNoticePayload,
      );
    } catch (e) {
      debugPrint('Update notice show warning: $e');
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _plugin.cancel(id: kUpdateNoticeId);
    } catch (e) {
      debugPrint('Update notice cancel warning: $e');
    }
  }
}

/// What one run did, so a test and a caller can see the decision rather than
/// guess it from the shade.
class UpdateNoticeResult {
  /// The version the feed named, when it named one.
  final String? version;

  /// True when the notice was posted by this run.
  final bool posted;

  /// True when this version (or a newer one) had already been announced.
  final bool alreadyAnnounced;

  /// True when there was something to say and the app may not post it.
  final bool needsPermission;

  /// True when a notice left over from a build he has now installed was taken
  /// away.
  final bool cleared;

  const UpdateNoticeResult({
    this.version,
    this.posted = false,
    this.alreadyAnnounced = false,
    this.needsPermission = false,
    this.cleared = false,
  });
}

/// The rule, and the only place that decides to post.
class UpdateNotifier {
  UpdateNotifier({UpdateService? service, UpdateAnnouncer? announcer})
      : service = service ?? UpdateService.shared,
        announcer = announcer ?? PluginUpdateAnnouncer();

  /// The app's one notifier: the same updater instance the mark in the header
  /// uses, so one ask serves both.
  static final UpdateNotifier instance = UpdateNotifier();

  final UpdateService service;
  final UpdateAnnouncer announcer;

  /// The version a notice has been posted for. Kept across launches: that is
  /// what makes it once per version and not once per launch.
  static const String announcedKey = 'update_announced_version';

  /// Whether the app has spent its one system ask. A no is remembered so the
  /// app never asks again by itself; the in-app card still says what is new.
  static const String askedKey = 'update_permission_asked';

  final StreamController<void> _taps = StreamController<void>.broadcast();

  /// Taps on the notice, whether the app was running or started by the tap.
  Stream<void> get taps => _taps.stream;

  UpdateRelease? _lastRelease;

  /// The release a tap should open: the one the last check found, or a fresh
  /// ask when the app has just started and nothing is in memory.
  Future<UpdateRelease?> releaseForTap() async {
    final known = _lastRelease;
    if (known != null) return known;
    final check = await service.check(manual: true);
    _lastRelease = check.release;
    return check.release;
  }

  /// Wire the tap channel, and report whether this launch came from a tap.
  Future<bool> initialize() async {
    if (!kSelfUpdaterEnabled) return false;
    try {
      await announcer.initialize(onTap: () => _taps.add(null));
      return await announcer.launchedFromNotice();
    } catch (e) {
      debugPrint('Update notice wiring warning: $e');
      return false;
    }
  }

  /// Debug-only breadcrumbs for the device harness. A hang inside [run] has
  /// nothing to print otherwise: the run that proved nothing sat silent for
  /// seven minutes and named no call. Guarded by [kDebugMode], so a release
  /// build prints none of it.
  static void _trace(String step) {
    if (kDebugMode) debugPrint('QIRSH_STEP run: $step');
  }

  /// Ask the feed and post the notice when there is something to say.
  ///
  /// [answer] lets a caller hand over a check it already made. [canAsk] is
  /// false where no system dialog can be drawn: a background check may post a
  /// notice he has already allowed, and may never ask for the permission.
  Future<UpdateNoticeResult> run({
    UpdateCheck? answer,
    bool canAsk = true,
    bool force = false,
  }) async {
    if (!kSelfUpdaterEnabled) {
      _trace('self updater is off, nothing to do');
      return const UpdateNoticeResult();
    }
    _trace(answer == null ? 'asking the feed' : 'answer handed in');
    // force asks the feed even inside the window: the caller has its own
    // throttle and a person looking at the app is worth one request.
    final check = answer ?? await service.check(manual: force);
    final release = check.release;
    _trace('asking SharedPreferences');
    final prefs = await SharedPreferences.getInstance();
    _trace('SharedPreferences returned');
    final announced = (prefs.getString(announcedKey) ?? '').trim();

    if (release == null) {
      // Nothing newer than this build. A notice he can no longer act on is
      // noise: when the version he was told about is the one running, it goes.
      if (announced.isNotEmpty &&
          compareVersions(announced, runningVersion) <= 0) {
        await announcer.cancel();
        await prefs.remove(announcedKey);
        return const UpdateNoticeResult(cleared: true);
      }
      return const UpdateNoticeResult();
    }

    _lastRelease = release;
    if (announced.isNotEmpty &&
        compareVersions(release.version, announced) <= 0) {
      return UpdateNoticeResult(
          version: release.version, alreadyAnnounced: true);
    }

    _trace('asking hasPermission');
    var allowed = await announcer.hasPermission();
    _trace('hasPermission returned $allowed');
    if (!allowed && canAsk && !(prefs.getBool(askedKey) ?? false)) {
      final answer = await announcer.requestPermission();
      if (answer != null) {
        // Spent by an answer, not by the asking: a dialog that never drew, a
        // back-press or a mis-tap leaves the next launch free to ask again.
        await prefs.setBool(askedKey, true);
        allowed = answer;
      }
    }
    if (!allowed) {
      // No notice. The version is not marked as announced, so the next run
      // posts it if he turns notifications on later; the card in the app says
      // the same thing in the meantime.
      return UpdateNoticeResult(version: release.version, needsPermission: true);
    }

    final loc = ServiceLocalizations.current;
    // The version in the numerals the app is reading in: an Arabic shade shows
    // Arabic-Indic digits like every other figure (D-001).
    final version = Numerals.digits(release.version);
    _trace('asking show');
    await announcer.show(
      title: loc.notif_updateReadyTitle(version),
      body: loc.notif_updateReadyBody,
      channelName: loc.notif_updateChannelName,
      channelDescription: loc.notif_updateChannelDescription,
    );
    _trace('show returned');
    await prefs.setString(announcedKey, release.version);
    _trace('announced version written');
    return UpdateNoticeResult(version: release.version, posted: true);
  }

  /// The same rule from a background check: no dialog, the app's saved
  /// language, and a failure is only a missed check.
  Future<UpdateNoticeResult> runInBackground() async {
    if (!kSelfUpdaterEnabled) return const UpdateNoticeResult();
    await _adoptSavedLanguage();
    await initialize();
    return run(canAsk: false);
  }

  /// Whether the shade will take a notice now. The settings row reads this.
  Future<bool> noticesAllowed() async {
    await initialize();
    return announcer.hasPermission();
  }

  /// The ask, reached from Settings. A granted answer posts the notice for a
  /// build that is already waiting.
  Future<bool?> askForNotices() async {
    await initialize();
    final answer = await announcer.requestPermission();
    if (answer == true) {
      await run(force: true);
    }
    return answer;
  }

  Future<void> _adoptSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('settings');
      if (raw == null) return;
      final map = jsonDecode(raw);
      final code = map is Map ? map['languageCode'] as String? : null;
      if (code != null && code.isNotEmpty) {
        ServiceLocalizations.setLanguageCode(code);
      }
    } catch (_) {
      // A settings blob that cannot be read leaves the language as it is.
    }
  }

  void dispose() {
    _taps.close();
  }
}
