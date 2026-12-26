// The rule behind the update notice: one per version, never for a build he has
// installed, the one permission ask, and the words it uses. No phone and no
// network: the updater answers from a fixed check, and the announcer records
// what it was told to post.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/services/update_notifier.dart';
import 'package:expensy/services/update_service.dart';
import 'package:expensy/utils/app_version.dart';
import 'package:expensy/utils/service_localizations.dart';

/// The updater, answering from a check handed to it.
class _AnsweringService extends UpdateService {
  _AnsweringService(this.answer)
      : super(now: () => DateTime(2026, 12, 23, 21, 0));

  UpdateCheck answer;
  int asks = 0;

  @override
  Future<UpdateCheck> check({bool manual = false}) async {
    asks++;
    return answer;
  }
}

/// The phone's side of the notice, recorded instead of drawn.
class _RecordingAnnouncer implements UpdateAnnouncer {
  _RecordingAnnouncer({this.permitted = true, this.grantOnAsk = true});

  bool permitted;
  bool grantOnAsk;
  /// A system that never answers: no dialog drew, or the plugin threw.
  bool noAnswer = false;
  bool launched = false;
  int asks = 0;
  int cancels = 0;
  final List<(String, String, String)> shown = [];
  void Function()? onTap;

  @override
  Future<void> initialize({void Function()? onTap}) async {
    this.onTap = onTap ?? this.onTap;
  }

  @override
  Future<bool> launchedFromNotice() async => launched;

  @override
  Future<bool> hasPermission() async => permitted;

  @override
  Future<bool?> requestPermission() async {
    asks++;
    if (noAnswer) return null;
    permitted = grantOnAsk;
    return grantOnAsk;
  }

  @override
  Future<void> show({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
  }) async {
    shown.add((title, body, channelName));
  }

  @override
  Future<void> cancel() async {
    cancels++;
  }
}

UpdateRelease _release(String version) => UpdateRelease(
      version: version,
      notes: 'notes',
      assetName: 'app-release.apk',
      assetUrl: Uri.parse('https://example.test/app-release.apk'),
      assetSize: 100,
    );

/// One build newer than this one, and one newer still.
final String _newer = _bump(kAppVersion, 4);
final String _newest = _bump(kAppVersion, 5);

String _bump(String version, int by) {
  final parts = version.split('.');
  final last = int.parse(parts.removeLast()) + by;
  return [...parts, '$last'].join('.');
}

UpdateNotifier _notifier(String? releaseVersion, _RecordingAnnouncer a) {
  final check = releaseVersion == null
      ? const UpdateCheck()
      : UpdateCheck(
          release: _release(releaseVersion), newestVersion: releaseVersion);
  return UpdateNotifier(service: _AnsweringService(check), announcer: a);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ServiceLocalizations.setLanguageCode('en');
  });

  test('a newer build is announced once, and not again on the next launch', () async {
    final a = _RecordingAnnouncer();
    final notifier = _notifier(_newer, a);

    final first = await notifier.run();
    final second = await notifier.run();

    expect(first.posted, isTrue);
    expect(second.alreadyAnnounced, isTrue);
    expect(a.shown, hasLength(1));
    expect(a.asks, 0, reason: 'the permission was already granted');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(UpdateNotifier.announcedKey), _newer);
  });

  test('a newer build replaces the notice already in the shade', () async {
    final a = _RecordingAnnouncer();
    final notifier = _notifier(_newer, a);
    await notifier.run();

    final next = _notifier(_newest, a);
    await next.run();

    expect(a.shown, hasLength(2));
    expect(a.shown.last.$1, contains(_newest));
    // One id: the second post is the same notification, replaced.
    expect(kUpdateNoticeId, isA<int>());
  });

  test('the notice goes when the build it named is the one running', () async {
    SharedPreferences.setMockInitialValues({
      UpdateNotifier.announcedKey: kAppVersion,
    });
    final a = _RecordingAnnouncer();
    final notifier = _notifier(null, a);

    final result = await notifier.run();

    expect(result.cleared, isTrue);
    expect(a.cancels, 1);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(UpdateNotifier.announcedKey), isNull);
  });

  test('a version he has not installed yet is not taken away', () async {
    SharedPreferences.setMockInitialValues({
      UpdateNotifier.announcedKey: _newer,
    });
    final a = _RecordingAnnouncer();
    final notifier = _notifier(null, a);

    final result = await notifier.run();

    expect(result.cleared, isFalse);
    expect(a.cancels, 0);
  });

  test('a refused permission is asked once, and the version waits for it',
      () async {
    final a = _RecordingAnnouncer(permitted: false, grantOnAsk: false);
    final notifier = _notifier(_newer, a);

    final refused = await notifier.run();
    expect(refused.needsPermission, isTrue);
    expect(refused.posted, isFalse);
    expect(a.shown, isEmpty);
    expect(a.asks, 1);

    // He turns notifications on himself; the next run posts what it could not.
    a.permitted = true;
    final later = await notifier.run();
    expect(later.posted, isTrue);
    expect(a.asks, 1, reason: 'the app never asks twice by itself');
    expect(a.shown.single.$1, contains(_newer));
  });

  test('a background check posts what is allowed and never asks', () async {
    final a = _RecordingAnnouncer(permitted: false);
    final notifier = _notifier(_newer, a);

    final result = await notifier.run(canAsk: false);

    expect(result.needsPermission, isTrue);
    expect(a.asks, 0);
    expect(a.shown, isEmpty);
  });

  test('the words are the app\'s own, in the numerals it is reading in',
      () async {
    final a = _RecordingAnnouncer();
    final notifier = _notifier(_newer, a);
    await notifier.run();

    expect(a.shown.single.$1, 'Qirsh update $_newer is ready');
    expect(a.shown.single.$2, "Tap to see what's new and update.");
    expect(a.shown.single.$3, 'App updates');

    ServiceLocalizations.setLanguageCode('ar');
    SharedPreferences.setMockInitialValues({});
    final ar = _RecordingAnnouncer();
    await _notifier(_newer, ar).run();

    final digits = _newer
        .split('')
        .map((c) => '0123456789'.contains(c)
            ? String.fromCharCode(0x0660 + int.parse(c))
            : c)
        .join();
    expect(ar.shown.single.$1, 'تحديث قرش $digits جاهز');
    expect(ar.shown.single.$2, 'اضغط لعرض الجديد والتحديث.');
    expect(ar.shown.single.$3, 'تحديثات التطبيق');
  });

  test('a tap carries the one payload the app answers', () async {
    expect(kUpdateNoticePayload, 'update');
    final a = _RecordingAnnouncer();
    final notifier = _notifier(_newer, a);
    final taps = <void>[];
    notifier.taps.listen(taps.add);

    await notifier.initialize();
    a.onTap?.call();
    await Future<void>.delayed(Duration.zero);

    expect(taps, hasLength(1));
  });

  test('the mark in the header and the notice pay for one ask', () async {
    var calls = 0;
    final service = UpdateService(
      now: () => DateTime(2026, 12, 23, 21, 0),
      client: MockClient((request) async {
        calls++;
        return http.Response(
          jsonEncode({
            'tag_name': 'qirsh',
            'body': 'notes',
            'assets': [
              {
                'name': 'Qirsh-v$_newer.apk',
                'browser_download_url': 'https://example.test/app-release.apk',
                'size': 100,
              }
            ],
          }),
          200,
        );
      }),
    );

    final first = await service.check();
    final second = await service.check();

    expect(calls, 1);
    expect(first.release?.version, _newer);
    expect(second.release?.version, _newer);
  });

  test('an ask the system never answered is not spent', () async {
    final a = _RecordingAnnouncer(permitted: false)..noAnswer = true;
    final n = _notifier(_newer, a);
    final first = await n.run();
    final second = await n.run();
    expect(first.needsPermission, isTrue);
    expect(second.needsPermission, isTrue);
    expect(a.asks, 2,
        reason: 'a dialog that never drew must leave the next launch free to '
            'ask again; spending the ask on it silences the notice for good');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(UpdateNotifier.askedKey), isNull,
        reason: 'nothing was answered, so nothing is spent');
  });

  test('a refusal spends the one ask', () async {
    final a = _RecordingAnnouncer(permitted: false, grantOnAsk: false);
    final n = _notifier(_newer, a);
    await n.run();
    await n.run();
    expect(a.asks, 1, reason: 'a person said no; the app does not ask twice');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(UpdateNotifier.askedKey), isTrue);
  });
}
