// Pins the updater's logic: how versions compare, what the check accepts and
// rejects, and that a download which does not match the release is thrown away
// rather than handed to the installer.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/services/update_service.dart';
import 'package:expensy/utils/app_version.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('versions compare part by part, missing parts counting as zero', () {
    expect(compareVersions('1.19.14.0.113', '1.19.13.0.112'), greaterThan(0));
    expect(compareVersions('1.19.13.0.112', '1.19.14.0.113'), lessThan(0));
    expect(compareVersions('1.19.13', '1.19.13.0.0'), 0);
    expect(compareVersions('1.19.13.0.112', '1.19.13.0.112'), 0);
    expect(compareVersions('1.20', '1.19.99'), greaterThan(0));
    expect(compareVersions('2.0.0.0.0', '1.99.99.99.99'), greaterThan(0));
  });

  test('the digest matches the published answer for known bytes', () {
    // sha256("abc") is a well-known value.
    expect(sha256HexForTest(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    expect(sha256HexForTest(const []),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
  });

  UpdateService serviceWith(http.Client client,
          {DateTime Function()? now, Future<Directory> Function()? dir}) =>
      UpdateService(client: client, now: now, cacheDir: dir);

  String releaseJson({
    String tag = 'v99.0.0.0.1',
    int size = 4,
    String? digest,
  }) =>
      jsonEncode({
        'tag_name': tag,
        'body': 'The cards page answers two questions.',
        'assets': [
          {
            'name': 'qirsh-$tag.apk',
            'size': size,
            'browser_download_url':
                'https://example.test/qirsh-$tag.apk',
            if (digest != null) 'digest': digest,
          }
        ],
      });

  test('a newer release comes back with its notes and its asset', () async {
    final svc = serviceWith(MockClient((_) async =>
        http.Response(releaseJson(), 200)));
    final check = await svc.check(manual: true);
    expect(check.hasUpdate, isTrue);
    expect(check.release!.version, '99.0.0.0.1');
    expect(check.release!.notes, contains('cards page'));
    expect(check.release!.assetName, endsWith('.apk'));
  });

  test('the running version, or an older one, is not an update', () async {
    final same = serviceWith(MockClient((_) async =>
        http.Response(releaseJson(tag: 'v\$runningVersion'), 200)));
    expect((await same.check(manual: true)).hasUpdate, isFalse);

    final older = serviceWith(MockClient((_) async =>
        http.Response(releaseJson(tag: 'v1.0.0.0.1'), 200)));
    expect((await older.check(manual: true)).hasUpdate, isFalse);
  });

  test('the version is read from the asset name, not the tag', () async {
    // The tag is `qirsh` for good and never a version; the build names itself
    // in the asset. The fixture is one build above whatever this build is, so
    // the test keeps meaning something as the version moves.
    final parts = kAppVersion.split('.');
    final newer =
        '${parts[0]}.${parts[1]}.${parts[2]}.${parts[3]}.${int.parse(parts[4]) + 1}';
    final svc = serviceWith(MockClient((_) async => http.Response(
        jsonEncode({
          'tag_name': 'qirsh',
          'body': 'One build.',
          'assets': [
            {
              'name': 'Qirsh-v$newer.apk',
              'size': 4,
              'browser_download_url': 'https://example.test/Qirsh-v$newer.apk',
            },
            {
              'name': 'app-release.apk',
              'size': 4,
              'browser_download_url': 'https://example.test/app-release.apk',
            },
          ],
        }),
        200)));
    final check = await svc.check(manual: true);
    expect(check.release?.version, newer);
    expect(check.release?.assetName, 'app-release.apk',
        reason: 'the download stays the stable name');
  });

  test('a release with no parseable asset name offers nothing, quietly',
      () async {
    for (final assets in <List<Map<String, dynamic>>>[
      [],
      [
        {'name': 'app-release.apk', 'size': 4, 'browser_download_url': 'https://example.test/app-release.apk'},
      ],
      [
        {'name': 'notes.txt', 'size': 4, 'browser_download_url': 'https://example.test/notes.txt'},
      ],
    ]) {
      final svc = serviceWith(MockClient((_) async => http.Response(
          jsonEncode({'tag_name': 'qirsh', 'assets': assets}), 200)));
      final check = await svc.check(manual: true);
      expect(check.hasUpdate, isFalse);
      expect(check.error, isNull,
          reason: 'a release that says nothing about its version is not a defect');
    }
  });

  test('a release with no apk, or a failing feed, is an error and not a crash',
      () async {
    final noApk = serviceWith(MockClient((_) async => http.Response(
        jsonEncode({'tag_name': 'qirsh', 'assets': []}), 200)));
    final a = await noApk.check(manual: true);
    expect(a.hasUpdate, isFalse);

    final failing = serviceWith(
        MockClient((_) async => http.Response('nope', 403)));
    final b = await failing.check(manual: true);
    expect(b.hasUpdate, isFalse);
    expect(b.error, contains('403'));
  });

  test('the automatic check is throttled, the manual one is not', () async {
    var calls = 0;
    var clock = DateTime(2026, 12, 21, 18);
    final svc = serviceWith(
      MockClient((_) async {
        calls++;
        return http.Response(releaseJson(tag: 'v1.0.0.0.1'), 200);
      }),
      now: () => clock,
    );
    expect(await svc.shouldCheckAutomatically(), isTrue);
    await svc.check();
    expect(calls, 1);
    // Straight away again: the throttle holds.
    expect(await svc.shouldCheckAutomatically(), isFalse);
    await svc.check();
    expect(calls, 1);
    // After the window it runs again.
    clock = clock.add(kUpdateCheckInterval + const Duration(minutes: 1));
    expect(await svc.shouldCheckAutomatically(), isTrue);
    await svc.check();
    expect(calls, 2);
    // A manual check ignores the throttle.
    await svc.check(manual: true);
    expect(calls, 3);
  });

  test('a download that matches the release is kept, with progress', () async {
    final dir = await Directory.systemTemp.createTemp('upd_ok');
    final svc = serviceWith(
      MockClient((req) async => http.Response.bytes([1, 2, 3, 4], 200)),
      dir: () async => dir,
    );
    final release = UpdateRelease(
      version: '1.19.14.0.113',
      notes: '',
      assetName: 'qirsh.apk',
      assetUrl: Uri.parse('https://example.test/qirsh.apk'),
      assetSize: 4,
      sha256: sha256HexForTest([1, 2, 3, 4]),
    );
    final seen = <double>[];
    final file = await svc.download(release, onProgress: seen.add);
    expect(await file.exists(), isTrue);
    expect(await file.length(), 4);
    expect(seen.last, 1);
    expect(seen, isNotEmpty);
  });

  test('a file that does not match the release is deleted, not installed',
      () async {
    final dir = await Directory.systemTemp.createTemp('upd_bad');
    final svc = serviceWith(
      MockClient((req) async => http.Response.bytes([9, 9, 9, 9], 200)),
      dir: () async => dir,
    );
    final wrongDigest = UpdateRelease(
      version: '1.19.14.0.113',
      notes: '',
      assetName: 'qirsh.apk',
      assetUrl: Uri.parse('https://example.test/qirsh.apk'),
      assetSize: 4,
      sha256: sha256HexForTest([1, 2, 3, 4]),
    );
    await expectLater(
        svc.download(wrongDigest), throwsA(isA<UpdateFailure>()));
    expect(await File('${dir.path}/qirsh.apk').exists(), isFalse);

    final wrongSize = UpdateRelease(
      version: '1.19.14.0.113',
      notes: '',
      assetName: 'qirsh2.apk',
      assetUrl: Uri.parse('https://example.test/qirsh2.apk'),
      assetSize: 400,
    );
    await expectLater(svc.download(wrongSize), throwsA(isA<UpdateFailure>()));
    expect(await File('${dir.path}/qirsh2.apk').exists(), isFalse);
  });

  test('a cancelled download leaves nothing behind and can be retried',
      () async {
    final dir = await Directory.systemTemp.createTemp('upd_cancel');
    var cancelled = true;
    final svc = serviceWith(
      MockClient((req) async => http.Response.bytes([1, 2, 3, 4], 200)),
      dir: () async => dir,
    );
    final release = UpdateRelease(
      version: '1.19.14.0.113',
      notes: '',
      assetName: 'qirsh.apk',
      assetUrl: Uri.parse('https://example.test/qirsh.apk'),
      assetSize: 4,
    );
    await expectLater(
      svc.download(release, cancelled: () => cancelled),
      throwsA(isA<UpdateFailure>()),
    );
    // The same call, not cancelled, brings it down.
    cancelled = false;
    final file = await svc.download(release);
    expect(await file.exists(), isTrue);
  });

  // ── The six-hour window, and the dot that reads it ──────────────────────
  String nextBuild(int plus) {
    final parts = kAppVersion.split('.');
    parts[parts.length - 1] = '${int.parse(parts.last) + plus}';
    return parts.join('.');
  }

  test('a check that got no answer buys no silence', () async {
    final fixed = DateTime(2026, 12, 22, 2, 0);
    final failing = serviceWith(
        MockClient((_) async => http.Response('nope', 500)),
        now: () => fixed);
    final bad = await failing.check(manual: true);
    expect(bad.error, isNotNull);
    expect(await failing.shouldCheckAutomatically(), isTrue,
        reason: 'the six hours must not start on a check that failed');

    final unreachable = serviceWith(
        MockClient((_) async => throw const SocketException('no route')),
        now: () => fixed);
    expect((await unreachable.check(manual: true)).error, isNotNull);
    expect(await unreachable.shouldCheckAutomatically(), isTrue);
  });

  test('an answered check starts the six hours', () async {
    final fixed = DateTime(2026, 12, 22, 2, 0);
    final svc = serviceWith(
        MockClient((_) async =>
            http.Response(releaseJson(tag: 'v1.0.0.0.1'), 200)),
        now: () => fixed);
    await svc.check(manual: true);
    expect(await svc.shouldCheckAutomatically(), isFalse);
  });

  test('the automatic check stays inside the window, the tap never does',
      () async {
    final fixed = DateTime(2026, 12, 22, 2, 0);
    var calls = 0;
    final svc = serviceWith(
        MockClient((_) async {
          calls++;
          return http.Response(releaseJson(tag: 'v1.0.0.0.1'), 200);
        }),
        now: () => fixed);
    await svc.check(manual: true);
    expect(calls, 1);
    await svc.check();
    expect(calls, 1, reason: 'the automatic check is inside the window');
    await svc.check(manual: true);
    expect(calls, 2, reason: 'the tap asks the feed regardless of the window');
  });

  test('an answered check remembers the newest version it named', () async {
    final svc = serviceWith(MockClient(
        (_) async => http.Response(releaseJson(tag: 'v1.0.0.0.1'), 200)));
    await svc.check(manual: true);
    expect(await svc.newestVersionSeen(), '1.0.0.0.1');

    final newer = serviceWith(MockClient(
        (_) async => http.Response(releaseJson(tag: 'v$kAppVersion'), 200)));
    expect((await newer.check(manual: true)).newestVersion, kAppVersion);
    expect(await newer.newestVersionSeen(), kAppVersion,
        reason: 'a release that is not newer still says which build is newest');
  });

  test('a failed check remembers nothing', () async {
    final svc = serviceWith(
        MockClient((_) async => http.Response('nope', 503)));
    await svc.check(manual: true);
    expect(await svc.newestVersionSeen(), isNull);
  });

  test('the dot counts builds from the last component alone', () {
    expect(buildNumberOf('1.21.3.0.122'), 122);
    expect(buildsBehind('1.21.2.0.121', '1.21.3.0.122'), 1);
    expect(buildsBehind('1.21.3.0.122', '1.21.3.0.122'), 0);
    expect(buildsBehind('1.21.1.0.120', '1.21.3.0.122'), 2);
    expect(buildsBehind('1.21.3.0.122', '1.21.1.0.120'), 0,
        reason: 'running ahead of the feed is not being behind it');
  });

  test('the three states follow from the newest version', () {
    expect(versionStatusFor(null), VersionStatus.unknown);
    expect(versionStatusFor('   '), VersionStatus.unknown);
    expect(versionStatusFor(kAppVersion), VersionStatus.latest);
    expect(versionStatusFor(nextBuild(1)), VersionStatus.oneBehind);
    expect(versionStatusFor(nextBuild(2)), VersionStatus.outdated);
    expect(versionStatusFor(nextBuild(7)), VersionStatus.outdated);
  });
}
