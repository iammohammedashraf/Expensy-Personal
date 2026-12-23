import 'package:shared_preferences/shared_preferences.dart';

/// The baseline the cards are measured from.
///
/// This is the line the app never had. It runs on every launch, before any
/// early return, so three cases all leave the mark where it belongs:
///
///  * a fresh install writes the version it started on, with no range, and the
///    next update is measured from there instead of from nothing;
///  * an update that shows nothing (silenced, dismissed, or closed before it
///    drew) still moves the mark, so the next card cannot cover two versions
///    at once;
///  * a relaunch of the same build leaves the range alone, so re-opening the
///    card from Settings reads the same range for the life of the build.
///
/// Returns the range this launch is measured from: empty for a fresh install,
/// otherwise the version that was running before this one.
Future<String?> recordLaunch(
  SharedPreferences prefs, {
  required String version,
  required int build,
}) async {
  final stored = prefs.getString(kLastRunVersion);
  if (stored != version) {
    await prefs.setString(kRangeFrom, stored ?? '');
    await prefs.setString(kLastRunVersion, version);
  }
  await prefs.setInt(kLastRunBuild, build);
  return prefs.getString(kRangeFrom);
}

const String kLastRunVersion = 'last_run_version';
const String kLastRunBuild = 'last_run_build';
const String kRangeFrom = 'range_from';
