import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensy/changelog/launch_record.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a fresh install records where it started and has no range', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final range = await recordLaunch(prefs, version: '1.22.1.2.131', build: 131);

    expect(range, '');
    expect(prefs.getString(kRangeFrom), '');
    expect(prefs.getString(kLastRunVersion), '1.22.1.2.131');
    expect(prefs.getInt(kLastRunBuild), 131);
  });

  test('an update that shows nothing still moves the mark', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kLastRunVersion: '1.22.0.0.124',
      kLastRunBuild: 124,
      'whats_new_silenced_version': '1.22.0.0.124',
    });
    final prefs = await SharedPreferences.getInstance();

    final range = await recordLaunch(prefs, version: '1.22.1.2.131', build: 131);

    expect(range, '1.22.0.0.124');
    expect(prefs.getString(kLastRunVersion), '1.22.1.2.131');
    expect(prefs.getInt(kLastRunBuild), 131);
  });

  test('a second launch of the same build keeps the range it wrote', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kLastRunVersion: '1.22.0.0.124',
    });
    final prefs = await SharedPreferences.getInstance();

    await recordLaunch(prefs, version: '1.22.1.2.131', build: 131);
    final again = await recordLaunch(prefs, version: '1.22.1.2.131', build: 131);

    expect(again, '1.22.0.0.124');
  });

  test('two versions in a row are two ranges, never one', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    await recordLaunch(prefs, version: '1.22.0.0.124', build: 124);
    final first = await recordLaunch(prefs, version: '1.22.1.2.131', build: 131);
    final second = await recordLaunch(prefs, version: '1.22.1.2.132', build: 132);

    expect(first, '1.22.0.0.124');
    expect(second, '1.22.1.2.131');
  });
}
