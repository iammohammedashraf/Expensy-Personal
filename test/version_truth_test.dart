// A frame names its own build in exactly one place: the version chip in the
// About block. That makes the chip the one thing in a picture a reader can
// check, and a picture that names the wrong build is worse than no picture.
// These two keep it honest: the number the app displays has to be the number
// it was built as, and no render test may hand its frame a version of its own.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:expensy/utils/app_version.dart';

void main() {
  test('the display version is the version and the build it was built as', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    final spec = line.split(':').last.trim(); // 1.22.1+132
    final pubspecVersion = spec.split('+').first;
    final buildNumber = spec.split('+').last;

    final groups = kAppVersion.split('.'); // 1.A.B.C.D
    expect(groups.length, 5,
        reason: 'the display version is 1.A.B.C.D, got "$kAppVersion"');
    expect(groups.take(3).join('.'), pubspecVersion,
        reason: 'the first three groups are the pubspec version');
    expect(groups.last, buildNumber,
        reason: 'the last group is the install counter, '
            'which is the pubspec build number');
  });

  test('no frame mocks a version of its own', () {
    final offenders = <String>[];
    // A hardcoded version starts with a digit. Reading pubspec.yaml does not:
    // `startsWith('version:')` puts a quote where the value would be.
    final literal = RegExp(r"(version|buildNumber):\s*'[0-9]");
    for (final entity in Directory('test').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      if (!text.contains('PackageInfo.setMockInitialValues')) continue;
      if (literal.hasMatch(text)) offenders.add(entity.path);
    }
    expect(offenders, isEmpty,
        reason: 'fill the mock from kAppVersion and pubspec.yaml instead of a '
            'literal, so a frame cannot draw a build it was not drawn from');
  });
}
