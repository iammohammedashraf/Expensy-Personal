// note: the in-app updater. It asks the project's own GitHub releases for the
// newest build, and when that is newer than the running one it offers it in a
// card: the release notes, a progress bar, and one button that downloads the
// APK into the app's cache and hands it to Android's own installer. Nothing
// opens a browser or a second window. The whole feature sits behind
// [kSelfUpdaterEnabled] so a build for a store that forbids self-updaters can
// compile it out.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_version.dart';
import '../utils/build_flags.dart';

/// The package id this build runs under. The updater refuses a downloaded APK whose id differs,
/// because Android treats a different id as a different app: it would install a second copy beside
/// this one instead of updating it (D-101's sibling decision, 21 December 2026).
const String kAppPackageId = 'com.egyqirsh';

/// Where the releases live.
const String kUpdateRepo = 'iammohammedashraf/qirsh';
const String kUpdateApi = 'https://api.github.com/repos/$kUpdateRepo/releases/latest';

/// The automatic check runs at most this often: one request an hour, a
/// sixtieth of GitHub's unauthenticated allowance. The background task uses the
/// same number, because a task that runs more often than this window asks
/// nothing.
const Duration kUpdateCheckInterval = Duration(hours: 1);

/// One release, as the API describes it.
class UpdateRelease {
  final String version; // "1.19.14.0.113"
  final String notes; // the release body, shown as it is written
  final String assetName; // "qirsh-1.19.14.0.113.apk"
  final Uri assetUrl;
  final int assetSize;
  final String? sha256; // when the release carries a digest

  const UpdateRelease({
    required this.version,
    required this.notes,
    required this.assetName,
    required this.assetUrl,
    required this.assetSize,
    this.sha256,
  });
}

/// What a check came back with.
class UpdateCheck {
  final UpdateRelease? release; // null when there is nothing newer
  final String? error; // a readable reason the check could not run
  final String? newestVersion; // the newest build the feed named, update or not
  const UpdateCheck({this.release, this.error, this.newestVersion});
  bool get hasUpdate => release != null;
}

/// The version a release carries, read from its asset name: the release
/// always ships `Qirsh-v<version>.apk`. Null when no asset carries one.
String? versionFromAssets(List<Map<String, dynamic>> assets) {
  final pattern = RegExp(r'^qirsh-v(.+)\.apk$', caseSensitive: false);
  for (final a in assets) {
    final name = (a['name'] as String? ?? '').trim();
    final m = pattern.firstMatch(name);
    if (m != null) {
      final v = m.group(1)!.trim();
      if (v.isNotEmpty) return v;
    }
  }
  return null;
}

/// The asset the app downloads. It is always `app-release.apk`; a release that
/// only carries the versioned name still installs.
Map<String, dynamic>? downloadAsset(List<Map<String, dynamic>> assets) {
  for (final a in assets) {
    final name = (a['name'] as String? ?? '').trim().toLowerCase();
    if (name == 'app-release.apk') return a;
  }
  for (final a in assets) {
    final name = (a['name'] as String? ?? '').trim().toLowerCase();
    if (name.endsWith('.apk')) return a;
  }
  return null;
}

/// Compare two dotted versions, missing parts counting as zero, so
/// "1.19.14" and "1.19.14.0.0" are the same build. Returns a positive number
/// when [a] is newer.
int compareVersions(String a, String b) {
  final pa = a.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList();
  final pb = b.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList();
  final n = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < n; i++) {
    final va = i < pa.length ? pa[i] : 0;
    final vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va.compareTo(vb);
  }
  return 0;
}

/// The running version, as the app itself knows it.
String get runningVersion => kAppVersion;

/// The build number a version carries: its last component, so
/// "1.21.3.0.122" is build 122.
int buildNumberOf(String version) {
  final parts = version.trim().split('.');
  return int.tryParse(parts.last.trim()) ?? 0;
}

/// How many builds the running app is behind the newest one the feed named.
/// Read from the two version strings directly: the releases list can never
/// answer this, because it never holds the build that is running.
int buildsBehind(String running, String newest) {
  final behind = buildNumberOf(newest) - buildNumberOf(running);
  return behind > 0 ? behind : 0;
}

/// Where this build stands against the newest one the feed named.
enum VersionStatus {
  /// No answer has named a newest build yet.
  unknown,

  /// This is the newest build.
  latest,

  /// One build behind.
  oneBehind,

  /// Two builds behind or more.
  outdated,
}

VersionStatus versionStatusFor(String? newest, {String running = kAppVersion}) {
  if (newest == null || newest.trim().isEmpty) return VersionStatus.unknown;
  switch (buildsBehind(running, newest)) {
    case 0:
      return VersionStatus.latest;
    case 1:
      return VersionStatus.oneBehind;
    default:
      return VersionStatus.outdated;
  }
}

/// Where the updater stands. The card is drawn from this and nothing else.
enum UpdateStage {
  /// Nothing checked yet.
  idle,

  /// Asking the API.
  checking,

  /// A newer release exists and is waiting for him to press Update.
  available,

  /// The APK is coming down; [UpdateState.progress] moves.
  downloading,

  /// Downloaded and checked; Android's own confirmation is next.
  readyToInstall,

  /// The download failed or was cancelled. Nothing was installed, and the
  /// card can be retried.
  failed,

  /// The file did not match the release, so it was thrown away.
  rejected,

  /// Android will not install without the one-time permission, and the card
  /// says which switch to turn on.
  needsPermission,

  /// Android refused the package. A build signed with a different key than the
  /// installed one lands here, and it is not something the app can fix.
  refused,

  /// The downloaded build carries another package id, so it is another app and
  /// not an update of this one. Nothing was installed.
  differentApp,
}

class UpdateState {
  final UpdateStage stage;
  final UpdateRelease? release;
  final double progress; // 0..1 while downloading
  final String? message;
  const UpdateState(this.stage,
      {this.release, this.progress = 0, this.message});
}

/// The whole updater, with its edges injectable so it can be tested without a
/// network or a phone.
class UpdateService {
  final http.Client client;
  final DateTime Function() now;
  /// Where a download lands. Named for the seam rather than the directory: it
  /// is the app's files directory now, and a test injects its own.
  final Future<Directory> Function() cacheDir;
  final MethodChannel channel;

  UpdateService({
    http.Client? client,
    DateTime Function()? now,
    Future<Directory> Function()? cacheDir,
    MethodChannel? channel,
  })  : client = client ?? http.Client(),
        now = now ?? DateTime.now,
        cacheDir = cacheDir ?? _defaultDownloadDir,
        channel = channel ?? const MethodChannel('qirsh/updater');

  /// The app's one updater. The mark in the header and the system notice ask
  /// the same question, and with one instance they pay for one answer.
  static final UpdateService shared = UpdateService();

  /// How long an answer is reused by a second caller in the same app run.
  static const Duration answerReuseWindow = Duration(minutes: 5);

  UpdateCheck? _answer;
  DateTime? _answeredAt;
  Future<UpdateCheck>? _inFlight;

  bool get _answerIsFresh {
    final answer = _answer;
    final at = _answeredAt;
    return answer != null && at != null && now().difference(at) < answerReuseWindow;
  }

  /// The folder the APK lands in, inside the app's own files directory.
  ///
  /// FileProvider maps `files-path` to exactly that directory (see
  /// android/app/src/main/res/xml/updater_paths.xml), so the installer can be
  /// handed the file. Two directories are wrong here and both were tried:
  /// Dart's `Directory.systemTemp` is the *code* cache on Android, which no
  /// root covers, and the installer refuses the file with "Failed to find
  /// configured root that contains ..."; the cache directory is shareable but
  /// the system may reclaim it between the download and his tap. The files
  /// directory is neither reclaimed nor outside the provider, so nothing is
  /// widened to reach it.
  static const String updateFolderName = 'qirsh-update';

  static Future<Directory> _defaultDownloadDir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/$updateFolderName');
    if (!await dir.exists()) await dir.create(recursive: true);
    // A previous download is stale by definition, and an APK left in the app's
    // files directory is there until something removes it.
    await for (final entry in dir.list()) {
      if (entry is File && entry.path.toLowerCase().endsWith('.apk')) {
        try {
          await entry.delete();
        } catch (_) {
          // A file we cannot remove is not a reason to refuse the download.
        }
      }
    }
    return dir;
  }

  /// The last time a check ran, kept so the automatic one does not spend the
  /// rate limit.
  static const String _lastCheckKey = 'update_last_check_ms';

  /// True when the automatic check may run now.
  Future<bool> shouldCheckAutomatically() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_lastCheckKey);
    if (last == null) return true;
    final at = DateTime.fromMillisecondsSinceEpoch(last);
    return now().difference(at) >= kUpdateCheckInterval;
  }

  Future<void> _stampCheck() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastCheckKey, now().millisecondsSinceEpoch);
  }

  /// The newest version the feed has ever named, kept so the dot beside the
  /// version can say where this build stands without asking again.
  static const String _newestKey = 'update_newest_version';

  Future<String?> newestVersionSeen() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_newestKey);
    return (v == null || v.trim().isEmpty) ? null : v.trim();
  }

  Future<void> _rememberNewest(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_newestKey, version.trim());
  }

  /// Ask the API. Never throws: a failure comes back as [UpdateCheck.error] so
  /// the card can say what happened instead of the app dying on launch.
  Future<UpdateCheck> check({bool manual = false}) async {
    if (!kSelfUpdaterEnabled) return const UpdateCheck();
    // Two callers in one run - the mark in the header and the notice - are one
    // question, not two: the second gets the answer the first already paid for.
    if (!manual && _answerIsFresh) return _answer!;
    if (!manual && !await shouldCheckAutomatically()) {
      return _answer ?? const UpdateCheck();
    }
    final running = _inFlight;
    if (running != null) return running;
    final ask = _ask();
    _inFlight = ask;
    try {
      final answer = await ask;
      _answer = answer;
      _answeredAt = now();
      return answer;
    } finally {
      _inFlight = null;
    }
  }

  /// The ask itself, unchanged: the throttling, the caching and the sharing
  /// live above it so this is the same request the app always made.
  Future<UpdateCheck> _ask() async {
    try {
      final res = await client.get(
        Uri.parse(kUpdateApi),
        headers: const {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'Qirsh-Updater',
        },
      );
      if (res.statusCode != 200) {
        return UpdateCheck(error: 'the release feed answered ${res.statusCode}');
      }
      // The window starts when the feed answered, not when the ask went out. A
      // check that failed has bought no silence: the next one may run at once.
      await _stampCheck();
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final assets = (json['assets'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      // The release tag is `qirsh` for good, so it says nothing about the
      // build. The version is in the asset name: Qirsh-v<version>.apk. A
      // release without one is not an update - silence, not an error card in
      // his app.
      final version = versionFromAssets(assets);
      if (version == null) return const UpdateCheck();
      await _rememberNewest(version);
      final apk = downloadAsset(assets);
      if (apk == null) return const UpdateCheck();
      if (compareVersions(version, runningVersion) <= 0) {
        return UpdateCheck(newestVersion: version);
      }
      return UpdateCheck(
        release: UpdateRelease(
          version: version,
          notes: (json['body'] as String? ?? '').trim(),
          assetName: apk['name'] as String? ?? 'qirsh.apk',
          assetUrl: Uri.parse(apk['browser_download_url'] as String),
          assetSize: (apk['size'] as num?)?.toInt() ?? 0,
          sha256: (apk['digest'] as String?)?.replaceFirst('sha256:', ''),
        ),
      );
    } catch (e) {
      return UpdateCheck(error: 'the release feed could not be reached');
    }
  }

  /// Bring the APK down into the cache, reporting progress as it goes.
  /// The file is only returned when its size matches the release; when the
  /// release carries a digest the bytes are checked against it too.
  Future<File> download(
    UpdateRelease release, {
    void Function(double progress)? onProgress,
    bool Function()? cancelled,
  }) async {
    final dir = await cacheDir();
    final file = File('${dir.path}/${release.assetName}');
    if (await file.exists()) await file.delete();

    final request = http.Request('GET', release.assetUrl);
    final response = await client.send(request);
    if (response.statusCode != 200) {
      throw UpdateFailure('the download answered ${response.statusCode}');
    }
    final total = release.assetSize > 0
        ? release.assetSize
        : (response.contentLength ?? 0);
    final sink = file.openWrite();
    var received = 0;
    try {
      await for (final chunk in response.stream) {
        if (cancelled?.call() ?? false) {
          throw const UpdateFailure('cancelled');
        }
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) onProgress?.call(received / total);
      }
    } finally {
      await sink.close();
    }

    if (release.assetSize > 0 && received != release.assetSize) {
      await file.delete();
      throw const UpdateFailure('the file is not the size the release says');
    }
    if (release.sha256 != null && release.sha256!.isNotEmpty) {
      // The digest the release publishes is the check that the bytes are the
      // release's own asset and not something else answering on the way.
      final bytes = await file.readAsBytes();
      final digest = _sha256Hex(bytes);
      if (digest != release.sha256!.toLowerCase()) {
        await file.delete();
        throw const UpdateFailure('the file does not match the release');
      }
    }
    onProgress?.call(1);
    return file;
  }

  /// True when Android will let this app start an install.
  Future<bool> canInstall() async {
    if (!kSelfUpdaterEnabled) return false;
    try {
      return await channel.invokeMethod<bool>('canInstall') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false; // not on a phone: the card says so rather than pretending
    }
  }

  /// Open the one system screen that grants "install unknown apps".
  Future<void> openInstallSettings() async {
    try {
      await channel.invokeMethod('openInstallSettings');
    } on PlatformException {
      // Nothing to do: the card keeps saying what to turn on.
    } on MissingPluginException {
      // Same.
    }
  }

  /// The package id the APK at [file] declares, or null when it cannot be read.
  Future<String?> packageOf(File file) async {
    try {
      return await channel.invokeMethod<String>('packageOf', {'path': file.path});
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Hand the file to Android's package installer. The system confirmation
  /// that follows is the one step the app cannot remove.
  ///
  /// A build with another package id is refused before it reaches the installer:
  /// Android would treat it as a different app and put a second copy beside this
  /// one, which is not what an update button should do. When the id cannot be
  /// read at all, the file is handed over as before rather than blocked on a
  /// check this build cannot perform.
  Future<void> install(File file) async {
    final id = await packageOf(file);
    if (id != null && id != kAppPackageId) {
      throw const UpdateFailure('different app');
    }
    try {
      await channel.invokeMethod('install', {
        'path': file.path,
        'mime': 'application/vnd.android.package-archive',
      });
    } on PlatformException catch (e) {
      throw UpdateFailure(e.message ?? 'the installer refused the file');
    } on MissingPluginException {
      throw const UpdateFailure('no installer on this device');
    }
  }
}

/// A failure the card can print as it is.
class UpdateFailure implements Exception {
  final String message;
  const UpdateFailure(this.message);
  @override
  String toString() => message;
}

/// sha256 of the bytes, without a package: the updater has to be able to check
/// a file it just wrote.
String _sha256Hex(List<int> bytes) {
  // A compact, dependency-free implementation of SHA-256.
  const k = <int>[
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];
  var h = <int>[
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
    0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
  ];
  final bitLen = bytes.length * 8;
  final padded = <int>[...bytes, 0x80];
  while (padded.length % 64 != 56) {
    padded.add(0);
  }
  for (var i = 7; i >= 0; i--) {
    padded.add((bitLen >> (i * 8)) & 0xff);
  }
  int rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

  for (var chunk = 0; chunk < padded.length; chunk += 64) {
    final w = List<int>.filled(64, 0);
    for (var i = 0; i < 16; i++) {
      w[i] = (padded[chunk + i * 4] << 24) |
          (padded[chunk + i * 4 + 1] << 16) |
          (padded[chunk + i * 4 + 2] << 8) |
          padded[chunk + i * 4 + 3];
    }
    for (var i = 16; i < 64; i++) {
      final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
      final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }
    var a = h[0], b = h[1], c = h[2], d = h[3];
    var e = h[4], f = h[5], g = h[6], hh = h[7];
    for (var i = 0; i < 64; i++) {
      final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      final ch = (e & f) ^ ((~e & 0xffffffff) & g);
      final t1 = (hh + s1 + ch + k[i] + w[i]) & 0xffffffff;
      final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (s0 + maj) & 0xffffffff;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xffffffff;
    }
    h = [
      (h[0] + a) & 0xffffffff,
      (h[1] + b) & 0xffffffff,
      (h[2] + c) & 0xffffffff,
      (h[3] + d) & 0xffffffff,
      (h[4] + e) & 0xffffffff,
      (h[5] + f) & 0xffffffff,
      (h[6] + g) & 0xffffffff,
      (h[7] + hh) & 0xffffffff,
    ];
  }
  return h.map((x) => x.toRadixString(16).padLeft(8, '0')).join();
}

/// Exposed for the test that pins the digest against a known answer.
String sha256HexForTest(List<int> bytes) => _sha256Hex(bytes);
